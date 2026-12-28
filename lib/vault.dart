import 'dart:typed_data';
import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'dart:isolate';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart';

String randomKey() =>
    base64UrlEncode(List.generate(32, (_) => Random.secure().nextInt(256)));
final cipher = AesGcm.with256bits();
Future<String> seal(String key, Object data) async => base64Encode(
  (await cipher.encrypt(
    utf8.encode(jsonEncode(data)),
    secretKey: SecretKey(base64Url.decode(key)),
  )).concatenation(),
);
Future<dynamic> openBox(String key, String data) async => jsonDecode(
  utf8.decode(
    await cipher.decrypt(
      SecretBox.fromConcatenation(
        base64Decode(data),
        nonceLength: 12,
        macLength: 16,
      ),
      secretKey: SecretKey(base64Url.decode(key)),
    ),
  ),
);
Future<String> derive(List<String> args) async => base64UrlEncode(
  await (await Pbkdf2(
        macAlgorithm: Hmac.sha256(),
        iterations: 600000,
        bits: 256,
      ).deriveKey(
        secretKey: SecretKey(utf8.encode(args.first)),
        nonce: utf8.encode(args.last),
      ))
      .extractBytes(),
);
Future<String> password(String pass, String salt) =>
    compute(derive, [pass, salt]);
typedef Data = Map<String, dynamic>;

const maxBackupBytes = 128 * 1024 * 1024;

/// Payloads whose approximate JSON size reaches this many characters are
/// encoded and encrypted on a helper isolate so the UI thread stays free.
const sealOffloadBytes = 64 * 1024;

int _weigh(Object? value) {
  if (value is String) {
    return value.length + 2;
  }
  if (value is Map) {
    var n = 2;
    for (final e in value.entries) {
      n += _weigh(e.key) + _weigh(e.value) + 2;
    }
    return n;
  }
  if (value is Iterable) {
    var n = 2;
    for (final x in value) {
      n += _weigh(x) + 1;
    }
    return n;
  }
  return 8;
}

/// Approximate JSON length of [value] used by the save offload heuristic.
int estimateJsonSize(Object? value) => _weigh(value);

class TooLarge implements Exception {
  const TooLarge();
}

final privateIp = RegExp(r'^(10\.|192\.168\.|172\.(1[6-9]|2\d|3[01])\.)');
const tooLargeStatus =
    'Данные больше 64 МБ • выключите обмен EPUB на обоих устройствах';

class Vault extends ChangeNotifier {
  /// Book records whose volumes could not be read at startup. They stay out of
  /// the loaded rows so the rest of the journal opens; the banner asks to
  /// re-import them.
  final List<String> _unreadable = [];
  List<String> get unreadableBooks => List.unmodifiable(_unreadable);

  void dismissUnreadableBooks() {
    if (_unreadable.isEmpty) {
      return;
    }
    _unreadable.clear();
    notifyListeners();
  }

  File _volume(String id) {
    if (!RegExp(r'^[a-zA-Z0-9_=-]{40,50}$').hasMatch(id)) {
      throw const FormatException();
    }
    return File('${file.path}.$id.volume');
  }

  Future<Data> readJournal() async {
    final root = await openBox(key, await file.readAsString()) as Data;
    final broken = <String>[];
    for (final e in root.entries) {
      if (!e.key.startsWith('book:')) {
        continue;
      }
      try {
        final value = e.value as Map;
        if (value['volume'] == null) {
          continue;
        }
        final record = await openBox(
          key,
          await _volume(value['volume']).readAsString(),
        );
        if (record['u'] != value['volume']) {
          throw const FormatException();
        }
        if (record['v'] is Map) {
          (record['v'] as Map).remove('raw');
        }
        root[e.key] = record;
      } catch (_) {
        broken.add(e.key);
      }
    }
    for (final id in broken) {
      root.remove(id);
      if (!_unreadable.contains(id)) {
        _unreadable.add(id);
      }
    }
    return root;
  }

  Future<(Data, int)> _persistVolumes() async {
    final root = Data.from(rows);
    var bytes = 0;
    for (final e in root.entries) {
      final weight = _weights[e.key] ?? _weigh(e.value);
      if (!e.key.startsWith('book:') || e.value['v'] == null) {
        bytes += weight;
        continue;
      }
      final dest = _volume(e.value['u']);
      if (!await dest.exists()) {
        final tmp = File('${dest.path}.tmp');
        await tmp.writeAsString(
          await _sealForSave(e.value, weight),
          flush: true,
        );
        await tmp.rename(dest.path);
      }
      root[e.key] = {'volume': e.value['u']};
      bytes += 32;
    }
    return (root, bytes);
  }

  /// Deletes volume files that are not referenced by the journal snapshot
  /// [root] that was just written to disk.
  Future<void> _dropOrphans(Data root) async {
    final used = {
      for (final e in root.entries)
        if (e.key.startsWith('book:') &&
            e.value is Map &&
            e.value['volume'] != null)
          e.value['volume'],
    };
    final prefix = '${file.uri.pathSegments.last}.';
    await for (final f in file.parent.list()) {
      final name = f.uri.pathSegments.last;
      if (f is File && name.startsWith(prefix) && name.endsWith('.volume')) {
        final id = name.substring(prefix.length, name.length - 7);
        if (!used.contains(id)) {
          await f.delete();
        }
      }
    }
  }

  /// Mutable so tests can substitute an in-memory storage; production keeps
  /// the platform secure storage with the same options.
  FlutterSecureStorage secure = const FlutterSecureStorage(
    aOptions: AndroidOptions(resetOnError: false),
  );
  late String key;
  late File file;
  Data _rows = {};
  final Map<String, int> _weights = {};
  bool _dirty = false;
  bool _pending = false;
  Future<void> _queue = Future.value();

  /// Completed root journal writes; lets tests observe save coalescing.
  int diskWrites = 0;
  bool failed = false;

  Data get rows => _rows;
  set rows(Data value) {
    _rows = value;
    _weights.clear();
    for (final e in _rows.entries) {
      _weights[e.key] = _weigh(e.value);
    }
  }

  Future<void> get queue => _queue;

  /// Replacing the tail detaches any scheduled write (tests use this to hold
  /// saves back); the next change schedules a fresh pass on the new tail.
  set queue(Future<void> value) {
    _queue = value;
    _pending = false;
  }

  String status = 'Выключено';
  HttpServer? server;
  Timer? timer;
  bool busy = false;
  String? pairing;
  Future<void> init() async {
    file = File('${(await getApplicationSupportDirectory()).path}/journal.v1');
    final old = File('${file.path}.old');
    if (!file.existsSync() && old.existsSync()) {
      await old.rename(file.path);
    }
    final saved = await secure.read(key: 'local.v1');
    if (saved == null && file.existsSync()) {
      throw StateError('Нет ключа');
    }
    key = saved ?? randomKey();
    if (saved == null) {
      await secure.write(key: 'local.v1', value: key);
    }
    _unreadable.clear();
    if (file.existsSync()) {
      rows = await readJournal();
    }
  }

  dynamic get(String id) => rows[id]?['v'];
  List<String> ids(String prefix) =>
      rows.keys.where((id) => id.startsWith(prefix) && get(id) != null).toList()
        ..sort((a, b) => rows[b]['t'].compareTo(rows[a]['t']));
  void put(String id, dynamic value, {bool history = true}) {
    final prev = rows[id];
    _unreadable.remove(id);
    rows[id] = {
      'v': value,
      't': max(
        DateTime.now().microsecondsSinceEpoch,
        ((prev?['t'] ?? 0) as int) + 1,
      ),
      'u': randomKey(),
      'h': value == null && prev != null && prev['v'] != null
          ? [
              {'v': prev['v'], 't': prev['t'], 'u': prev['u']},
              ...prev['h'],
            ].take(30).toList()
          : history && prev != null && !_recent(prev)
          ? [
              {'v': prev['v'], 't': prev['t'], 'u': prev['u']},
              ...prev['h'],
            ].take(30).toList()
          : prev != null && _recent(prev)
          ? prev['h']
          : [],
    };
    _track(id);
    save();
  }

  void _track(String id) {
    _weights[id] = _weigh(rows[id]);
  }

  bool _recent(dynamic prev) =>
      DateTime.now().microsecondsSinceEpoch - (prev['t'] as int) <
      const Duration(minutes: 2).inMicroseconds;

  Future<void> flush() => queue;

  /// Encodes and encrypts on a helper isolate when the payload is large
  /// enough to drop frames; small writes stay inline.
  Future<String> _sealForSave(Object data, int bytes) {
    if (bytes < sealOffloadBytes) {
      return seal(key, data);
    }
    final k = key;
    return Isolate.run(() => seal(k, data));
  }

  /// Writes every change made since the last pass. While a pass is pending
  /// or running, [save] only marks the vault dirty, so bursts of writes are
  /// folded into a single rewrite of the latest state.
  void save() {
    notifyListeners();
    _dirty = true;
    if (_pending) {
      return;
    }
    _pending = true;
    _queue = _queue.then((_) => _drain()).catchError((Object e) {
      _pending = false;
      failed = true;
      notifyListeners();
    });
  }

  Future<void> _drain() async {
    try {
      while (_dirty) {
        _dirty = false;
        final (root, bytes) = await _persistVolumes();
        final sealed = await _sealForSave(root, bytes);
        final tmp = File('${file.path}.tmp');
        await tmp.writeAsString(sealed, flush: true);
        final old = File('${file.path}.old');
        if (file.existsSync()) {
          await file.rename(old.path);
        }
        await tmp.rename(file.path);
        if (old.existsSync()) {
          await old.delete();
        }
        await _dropOrphans(root);
        diskWrites++;
      }
      if (failed) {
        failed = false;
        notifyListeners();
      }
    } finally {
      _pending = false;
    }
  }

  Data export(bool books) => Map.fromEntries(
    rows.entries.where(
      (e) => !e.key.startsWith('_') && (books || !e.key.startsWith('book:')),
    ),
  );
  bool merge(Data incoming, bool books) {
    bool changed = false;
    for (final e in incoming.entries) {
      if (e.key.startsWith('_') || (!books && e.key.startsWith('book:'))) {
        continue;
      }
      final before = rows[e.key];
      if (before == null) {
        rows[e.key] = e.value;
        _track(e.key);
        changed = true;
        continue;
      }
      final versions = <String, dynamic>{};
      for (final v in [before, e.value, ...before['h'], ...e.value['h']]) {
        versions[v['u']] = {'v': v['v'], 't': v['t'], 'u': v['u']};
      }
      final list = versions.values.toList()
        ..sort((a, b) {
          final c = b['t'].compareTo(a['t']);
          return c == 0 ? b['u'].compareTo(a['u']) : c;
        });
      final next = {
        ...list.first as Data,
        'h': e.key.startsWith('book:') ? [] : list.skip(1).take(30).toList(),
      };
      if (jsonEncode(next) != jsonEncode(before)) {
        rows[e.key] = next;
        _track(e.key);
        changed = true;
      }
    }
    return changed;
  }

  Future<String> backup(String pass, String recovery) async {
    final salt = randomKey(), k = randomKey();
    return jsonEncode({
      'salt': salt,
      'pass': await seal(await password(pass, salt), k),
      'code': await seal(recovery, k),
      'data': await seal(k, export(true)),
    });
  }

  Future<void> restore(String raw, String credential, bool code) async {
    final b = jsonDecode(raw);
    final k = await openBox(
      code ? credential : await password(credential, b['salt']),
      b[code ? 'code' : 'pass'],
    );
    if (merge(await openBox(k, b['data']), true)) {
      save();
    }
  }

  /// Erases every local record, book and history entry, then rotates the
  /// local vault key so leftover encrypted files cannot be opened. External
  /// backups and files chosen by the user are never touched.
  ///
  /// If the new empty journal cannot be put in place, the old key is restored
  /// and the old rows and journal stay intact before the error is rethrown.
  Future<void> wipe() async {
    await stop();
    await queue;
    final oldKey = key;
    final newKey = randomKey();
    await secure.write(key: 'local.v1', value: newKey);
    try {
      await _replaceWithEmptyJournal(newKey);
    } catch (_) {
      try {
        await secure.write(key: 'local.v1', value: oldKey);
      } catch (_) {}
      rethrow;
    }
    key = newKey;
    rows = {};
    _unreadable.clear();
    failed = false;
    await _removeLeftovers();
    notifyListeners();
  }

  Future<void> _replaceWithEmptyJournal(String newKey) async {
    final tmp = File('${file.path}.tmp');
    final old = File('${file.path}.old');
    await tmp.writeAsString(
      await seal(newKey, <String, dynamic>{}),
      flush: true,
    );
    if (await old.exists()) {
      await old.delete();
    }
    if (await file.exists()) {
      await file.rename(old.path);
    }
    try {
      await tmp.rename(file.path);
    } catch (_) {
      if (!await file.exists() && await old.exists()) {
        await old.rename(file.path);
      }
      rethrow;
    }
    try {
      if (await old.exists()) {
        await old.delete();
      }
    } catch (_) {
      // The new empty journal is already in place; any old copy is
      // unreadable with the rotated key and is removed by the cleanup below.
    }
  }

  Future<void> _removeLeftovers() async {
    final prefix = '${file.uri.pathSegments.last}.';
    try {
      if (!await file.parent.exists()) {
        return;
      }
      await for (final f in file.parent.list()) {
        final name = f.uri.pathSegments.last;
        if (f is File && name.startsWith(prefix)) {
          try {
            await f.delete();
          } catch (_) {}
        }
      }
    } catch (_) {
      // Leftover encrypted files are unreadable after the key rotation.
    }
  }

  Future<void> stop() async {
    timer?.cancel();
    pairing = null;
    await server?.close(force: true);
    server = null;
    status = 'Выключено';
    notifyListeners();
  }

  Future<String> read(Stream<List<int>> stream) async {
    final out = BytesBuilder();
    await for (final part in stream.timeout(const Duration(seconds: 30))) {
      if (out.length + part.length > 64000000) {
        throw const TooLarge();
      }
      out.add(part);
    }
    return utf8.decode(out.takeBytes());
  }

  Future<void> start(String token, String host, bool books) async {
    await stop();
    if (base64Url.decode(token).length != 32) {
      throw FormatException();
    }
    pairing = token;
    if (host.isEmpty) {
      server = await HttpServer.bind(InternetAddress.anyIPv4, 47631);
      status =
          'Ожидание • ${(await NetworkInterface.list(type: InternetAddressType.IPv4)).expand((i) => i.addresses).map((a) => a.address).where(privateIp.hasMatch).join(', ')}';
      server!.listen((r) async {
        try {
          if (r.method != 'POST' ||
              pairing != token ||
              !privateIp.hasMatch(
                r.connectionInfo?.remoteAddress.address ?? '',
              )) {
            throw FormatException();
          }
          final data = await openBox(token, await read(r));
          if (data['kind'] != 'request' ||
              pairing != token ||
              (DateTime.now().millisecondsSinceEpoch - data['time']).abs() >
                  300000) {
            throw FormatException();
          }
          if (merge(data['rows'], books)) {
            save();
          }
          r.response.write(
            await seal(token, {
              'reply': data['nonce'],
              'rows': export(books && data['books']),
            }),
          );
        } on TooLarge {
          status = tooLargeStatus;
          notifyListeners();
          r.response.statusCode = 413;
        } catch (_) {
          r.response.statusCode = 400;
        } finally {
          await r.response.close();
        }
      });
    } else {
      if (!RegExp(r'^(10\.|192\.168\.|172\.(1[6-9]|2\d|3[01])\.)')
              .hasMatch(host) ||
          InternetAddress.tryParse(host) == null) {
        throw FormatException();
      }
      Future<void> sync() async {
        if (busy || pairing != token) {
          return;
        }
        busy = true;
        final client = HttpClient()
          ..connectionTimeout = const Duration(seconds: 6)
          ..findProxy = (_) => 'DIRECT';
        try {
          final nonce = randomKey();
          final req = await client.post(host, 47631, '/');
          req.followRedirects = false;
          req.write(
            await seal(token, {
              'kind': 'request',
              'time': DateTime.now().millisecondsSinceEpoch,
              'nonce': nonce,
              'books': books,
              'rows': export(books),
            }),
          );
          final d = await openBox(
            token,
            await read(await req.close().timeout(const Duration(seconds: 30))),
          );
          if (d['reply'] != nonce || pairing != token) {
            return;
          }
          if (merge(d['rows'], books)) {
            save();
          }
          status = 'Обновлено ${DateTime.now().toString().substring(11, 19)}';
        } on TooLarge {
          status = tooLargeStatus;
        } catch (_) {
          status = 'Нет связи • повтор через 45 с';
        } finally {
          client.close(force: true);
          busy = false;
          notifyListeners();
        }
      }

      timer = Timer.periodic(const Duration(seconds: 45), (_) => sync());
      unawaited(sync());
      status = 'Соединение';
    }
    notifyListeners();
  }
}

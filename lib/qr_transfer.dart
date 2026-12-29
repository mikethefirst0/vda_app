part of 'main.dart';

// Device-to-device transfer through an animated QR code.
//
// The sender packs the selected rows (entries, optionally EPUB books) into
// gzip-compressed JSON, encrypts it with AES-GCM under a key derived from a
// 6-digit PIN (PBKDF2, see `password()`), splits the ciphertext into frames
// and shows them in a loop. The receiver scans frames in any order until all
// are collected, asks for the PIN, decrypts and merges the rows like a
// restored backup. Nothing leaves the two screens.

/// Frame prefix and protocol version.
const qrMagic = 'VDAQ1';

/// Ciphertext bytes per frame. Keeps each QR near version 20 (ECC L), which
/// phone cameras read reliably from another phone's screen.
const qrChunkBytes = 700;

/// Frames shown per second by the sender.
const qrFps = 5;

/// Hard cap on the assembled ciphertext, matching the LAN limit.
const qrMaxBytes = 64 * 1024 * 1024;

const qrSendKey = Key('qr-send');
const qrReceiveKey = Key('qr-receive');

/// Whether this platform can scan with a camera.
bool get qrCanScan =>
    kIsWeb ||
    const [
      TargetPlatform.android,
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    ].contains(defaultTargetPlatform);

/// One parsed frame.
class QrFrame {
  const QrFrame(this.session, this.index, this.count, this.salt, this.chunk);
  final String session, salt;
  final int index, count;
  final Uint8List chunk;

  /// `VDAQ1|<session>|<index>|<count>|<salt>|<base64 chunk>`.
  String encode() =>
      '$qrMagic|$session|$index|$count|$salt|${base64Encode(chunk)}';

  static QrFrame? parse(String? s) {
    if (s == null || !s.startsWith('$qrMagic|')) {
      return null;
    }
    final p = s.split('|');
    if (p.length != 6) {
      return null;
    }
    final i = int.tryParse(p[2]), n = int.tryParse(p[3]);
    if (i == null ||
        n == null ||
        n <= 0 ||
        i < 0 ||
        i >= n ||
        n * qrChunkBytes > qrMaxBytes + qrChunkBytes ||
        p[1].isEmpty ||
        p[4].isEmpty) {
      return null;
    }
    try {
      return QrFrame(p[1], i, n, p[4], base64Decode(p[5]));
    } catch (_) {
      return null;
    }
  }
}

/// Splits [cipher] into frames of [qrChunkBytes].
List<String> qrFrames(Uint8List cipher, String salt, {String? session}) {
  final id = session ?? randomKey().substring(0, 8);
  final n = math.max(1, (cipher.length / qrChunkBytes).ceil());
  return [
    for (var i = 0; i < n; i++)
      QrFrame(
        id,
        i,
        n,
        salt,
        Uint8List.sublistView(
          cipher,
          i * qrChunkBytes,
          math.min(cipher.length, (i + 1) * qrChunkBytes),
        ),
      ).encode(),
  ];
}

/// Collects frames of one session in any order.
class QrAssembler {
  String? session, salt;
  int count = 0;
  final Map<int, Uint8List> _parts = {};

  int get received => _parts.length;
  bool get done => count > 0 && _parts.length == count;
  double get progress => count == 0 ? 0 : _parts.length / count;

  /// Adds a scanned text. Returns true when it was a new frame.
  /// A frame from a different session restarts collection.
  bool add(String? text) {
    final f = QrFrame.parse(text);
    if (f == null) {
      return false;
    }
    if (f.session != session || f.count != count || f.salt != salt) {
      session = f.session;
      salt = f.salt;
      count = f.count;
      _parts.clear();
    }
    if (_parts.containsKey(f.index)) {
      return false;
    }
    _parts[f.index] = f.chunk;
    return true;
  }

  Uint8List bytes() {
    final b = BytesBuilder(copy: false);
    for (var i = 0; i < count; i++) {
      b.add(_parts[i]!);
    }
    return b.takeBytes();
  }
}

/// A random 6-digit PIN.
String qrPin() =>
    List.generate(6, (_) => math.Random.secure().nextInt(10)).join();

/// Rows to send: entries always, books only for [bookSlots].
Data qrRows(Set<int> bookSlots) => {
  ...v.export(false),
  for (final s in bookSlots)
    if (v.rows['book:$s'] != null) 'book:$s': v.rows['book:$s'],
};

/// gzip(JSON) → AES-GCM(key = PBKDF2(pin, salt)).
Future<Uint8List> qrSeal(Data rows, String pin, String salt) async {
  final key = await password(pin, salt);
  final packed = GZipEncoder().encode(
    utf8.encode(jsonEncode({'kind': 'qr', 'rows': rows})),
  );
  final box = await cipher.encrypt(
    packed,
    secretKey: SecretKey(base64Url.decode(key)),
  );
  return Uint8List.fromList(box.concatenation());
}

/// Reverses [qrSeal]. Throws on a wrong PIN or damaged data.
Future<Data> qrOpen(Uint8List data, String pin, String salt) async {
  final key = await password(pin, salt);
  final plain = await cipher.decrypt(
    SecretBox.fromConcatenation(data, nonceLength: 12, macLength: 16),
    secretKey: SecretKey(base64Url.decode(key)),
  );
  final json = jsonDecode(utf8.decode(GZipDecoder().decodeBytes(plain)));
  if (json is! Map || json['kind'] != 'qr' || json['rows'] is! Map) {
    throw const FormatException();
  }
  return Map<String, dynamic>.from(json['rows'] as Map);
}

/// Approximate JSON size of a book row, for the picker.
int qrBookBytes(int slot) => jsonEncode(v.rows['book:$slot'] ?? '').length;

String qrSizeLabel(int bytes) => bytes < 1024 * 1024
    ? L.qrSizeKb((bytes / 1024).ceil())
    : L.qrSizeMb((bytes / 1024 / 1024).toStringAsFixed(1));

/// Settings → «Отправить по QR-коду».
void qrSendPage() => page(() => L.qrSendTitle, () => const _QrSendBody());

/// Settings → «Получить по QR-коду».
void qrReceivePage() =>
    page(() => L.qrReceiveTitle, () => const _QrReceiveBody());

class _QrSendBody extends StatefulWidget {
  const _QrSendBody();
  @override
  State<_QrSendBody> createState() => _QrSendBodyState();
}

class _QrSendBodyState extends State<_QrSendBody> {
  final Set<int> _books = {};
  bool _withBooks = false, _busy = false;
  List<String>? _frames;
  String _pin = '';
  int _shown = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _start() async {
    setState(() => _busy = true);
    try {
      final pin = qrPin(), salt = randomKey();
      final data = await qrSeal(qrRows(_withBooks ? _books : {}), pin, salt);
      if (!mounted) {
        return;
      }
      setState(() {
        _pin = pin;
        _frames = qrFrames(data, salt);
        _shown = 0;
        _busy = false;
      });
      _timer = Timer.periodic(
        const Duration(milliseconds: 1000 ~/ qrFps),
        (_) => setState(() => _shown = (_shown + 1) % _frames!.length),
      );
    } catch (_) {
      if (mounted) {
        setState(() => _busy = false);
      }
      say(L.qrPrepareFailed);
    }
  }

  void _stop() {
    _timer?.cancel();
    setState(() => _frames = null);
  }

  @override
  Widget build(BuildContext context) {
    final frames = _frames;
    if (frames != null) {
      final seconds = (frames.length / qrFps).ceil();
      return list([
        Text(L.qrSendShowHint, textAlign: TextAlign.center),
        const SizedBox(height: 12),
        Center(
          child: Container(
            key: qrSendKey,
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: LayoutBuilder(
              builder: (c, box) => qr.QrImageView(
                data: frames[_shown],
                size: math.min(box.maxWidth, 420),
                backgroundColor: Colors.white,
                errorCorrectionLevel: qr.QrErrorCorrectLevel.L,
                gapless: true,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          L.qrPinLabel,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        SelectableText(
          '${_pin.substring(0, 3)} ${_pin.substring(3)}',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.displaySmall
              ?.copyWith(letterSpacing: 4),
        ),
        const SizedBox(height: 8),
        Text(
          L.qrFrameInfo(_shown + 1, frames.length, seconds),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        OutlinedButton(onPressed: _stop, child: Text(L.qrStop)),
      ]);
    }
    final slots = savedBookSlots();
    final bookBytes = _books.fold<int>(0, (s, b) => s + qrBookBytes(b));
    return list([
      Text(L.qrSendIntro),
      const SizedBox(height: 8),
      SwitchListTile(
        title: Text(L.qrBooksTitle),
        subtitle: Text(slots.isEmpty ? L.qrBooksNone : L.qrBooksSub),
        value: _withBooks && slots.isNotEmpty,
        onChanged: slots.isEmpty ? null : (x) => setState(() => _withBooks = x),
      ),
      if (_withBooks)
        for (final s in slots)
          CheckboxListTile(
            title: Text(bookTitle(s)),
            subtitle: Text(qrSizeLabel(qrBookBytes(s))),
            value: _books.contains(s),
            onChanged: (x) =>
                setState(() => x == true ? _books.add(s) : _books.remove(s)),
          ),
      if (_withBooks && bookBytes > 2 * 1024 * 1024)
        Padding(padding: const EdgeInsets.all(8), child: Text(L.qrBooksSlow)),
      const SizedBox(height: 12),
      FilledButton.icon(
        onPressed: _busy ? null : _start,
        icon: const Icon(Icons.qr_code_2),
        label: StateSwitch(
          alignment: Alignment.center,
          child: Text(
            _busy ? L.qrPreparing : L.qrShowCode,
            key: ValueKey(_busy),
          ),
        ),
      ),
    ]);
  }
}

class _QrReceiveBody extends StatefulWidget {
  const _QrReceiveBody();
  @override
  State<_QrReceiveBody> createState() => _QrReceiveBodyState();
}

class _QrReceiveBodyState extends State<_QrReceiveBody> {
  final _asm = QrAssembler();
  final _camera = scan.MobileScannerController(
    formats: const [scan.BarcodeFormat.qrCode],
    detectionSpeed: scan.DetectionSpeed.unrestricted,
  );
  bool _opening = false, _finished = false;

  @override
  void dispose() {
    _camera.dispose();
    super.dispose();
  }

  void _onDetect(scan.BarcodeCapture c) {
    if (_opening || _finished) {
      return;
    }
    var changed = false;
    for (final b in c.barcodes) {
      changed = _asm.add(b.rawValue) || changed;
    }
    if (changed) {
      setState(() {});
      if (_asm.done) {
        unawaited(_open());
      }
    }
  }

  Future<void> _open() async {
    _opening = true;
    await _camera.stop();
    final data = _asm.bytes();
    while (mounted) {
      final pin = (await ask(L.qrAskPin))?.replaceAll(RegExp(r'\s'), '');
      if (pin == null) {
        break;
      }
      try {
        final rows = await qrOpen(data, pin, _asm.salt!);
        if (v.merge(rows, true)) {
          v.save();
        }
        _finished = true;
        say(L.qrReceived(rows.length));
        break;
      } catch (_) {
        say(L.qrWrongPin);
      }
    }
    _opening = false;
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!qrCanScan) {
      return list([Text(L.qrNoCamera)]);
    }
    if (_finished) {
      return list([
        const Icon(Icons.check_circle_outline, size: 64),
        Text(L.qrDone, textAlign: TextAlign.center),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: () => Navigator.of(context).maybePop(),
          child: Text(L.done),
        ),
      ]);
    }
    return list([
      Text(L.qrReceiveIntro),
      const SizedBox(height: 12),
      AspectRatio(
        aspectRatio: 1,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: scan.MobileScanner(
            key: qrReceiveKey,
            controller: _camera,
            onDetect: _onDetect,
          ),
        ),
      ),
      const SizedBox(height: 12),
      LinearProgressIndicator(value: _asm.count == 0 ? null : _asm.progress),
      const SizedBox(height: 6),
      Text(
        _asm.count == 0 ? L.qrWaiting : L.qrProgress(_asm.received, _asm.count),
        textAlign: TextAlign.center,
      ),
      if (_asm.done && !_opening)
        TextButton(onPressed: _open, child: Text(L.qrEnterPin)),
    ]);
  }
}

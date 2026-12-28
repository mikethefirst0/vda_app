import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vda_app/vault.dart';

Vault _vault(File file) => Vault()
  ..file = file
  ..key = randomKey()
  ..queue = Future.value();

void main() {
  String token(int bytes) => base64Url.encode(List<int>.filled(bytes, 7));

  test('Обмен: ключ должен быть 32 байта, адрес — частный IPv4', () async {
    final vault = Vault();
    final valid = token(32);
    await expectLater(
      vault.start(token(16), '192.168.1.2', false),
      throwsFormatException,
    );
    await expectLater(
      vault.start('not base64!', '192.168.1.2', false),
      throwsFormatException,
    );
    for (final host in [
      '8.8.8.8',
      '172.32.0.1',
      '192.168.1',
      '10.0.0.256',
      'example.com',
    ]) {
      await expectLater(
        vault.start(valid, host, false),
        throwsFormatException,
        reason: host,
      );
    }
    await vault.stop();
    expect(vault.pairing, isNull);
    expect(vault.server, isNull);
    expect(vault.timer, isNull);
  });

  test('Обмен: остановка сбрасывает ключ, состояние и статус', () async {
    final vault = Vault()
      ..pairing = token(32)
      ..status = 'Ожидание';
    await vault.stop();
    expect(vault.pairing, isNull);
    expect(vault.status, 'Выключено');
    expect(vault.server, isNull);
    expect(vault.timer, isNull);
  });

  test(
    'Обмен: после ошибки запуска остановка убирает сохранённый ключ',
    () async {
      final vault = Vault();
      final valid = token(32);
      try {
        await vault.start(valid, '8.8.8.8', false);
        fail('Ожидалась ошибка формата');
      } on FormatException {
        // expected: public address is rejected
      }
      expect(vault.pairing, valid);
      await vault.stop();
      expect(vault.pairing, isNull);
      expect(vault.status, 'Выключено');
    },
  );

  test('Обмен: read склеивает части потока и декодирует UTF-8', () async {
    final vault = Vault();
    final stream = Stream<List<int>>.fromIterable([
      utf8.encode('привет '),
      utf8.encode('мир'),
    ]);
    expect(await vault.read(stream), 'привет мир');
  });

  test(
    'Сохранение: ошибка записи поднимает failed, успех его сбрасывает',
    () async {
      final dir = await Directory.systemTemp.createTemp('vda_save');
      addTearDown(() => dir.delete(recursive: true));
      final missing = Directory('${dir.path}/later');
      final vault = _vault(File('${missing.path}/journal.v1'));
      var notified = 0;
      vault.addListener(() => notified++);

      vault.put('note:1', 'Текст', history: false);
      await vault.flush();
      expect(vault.failed, isTrue);
      expect(vault.file.existsSync(), isFalse);

      await missing.create();
      final before = notified;
      vault.save();
      await vault.flush();
      expect(vault.failed, isFalse);
      expect(notified, greaterThan(before));
      expect(vault.file.existsSync(), isTrue);

      final check = _vault(vault.file)..key = vault.key;
      final rows = await check.readJournal();
      expect(rows['note:1']['v'], 'Текст');
    },
  );

  test('Обмен: сервер слушает порт и отклоняет чужой запрос', () async {
    final vault = _vault(File('${Directory.systemTemp.path}/vda-unused'));
    final valid = token(32);
    await vault.start(valid, '', false);
    addTearDown(vault.stop);
    expect(vault.server, isNotNull);
    expect(vault.status, startsWith('Ожидание •'));

    final client = HttpClient();
    try {
      final req = await client.post('127.0.0.1', 47631, '/');
      req.write('not an encrypted box');
      final resp = await req.close();
      await resp.drain<void>();
      expect(resp.statusCode, 400);
    } finally {
      client.close(force: true);
    }
  });

  test(
    'Обмен: второе устройство подключается и сообщает об отсутствии связи',
    () async {
      final dir = await Directory.systemTemp.createTemp('vda_lan');
      addTearDown(() => dir.delete(recursive: true));
      final token32 = token(32);
      final vault = _vault(File('${dir.path}/second.v1'));
      await vault.start(token32, '192.168.1.2', true);
      addTearDown(vault.stop);
      expect(vault.status, 'Соединение');
      expect(vault.timer, isNotNull);
      expect(vault.pairing, token32);

      for (var i = 0; i < 100 && vault.status == 'Соединение'; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      expect(vault.status, 'Нет связи • повтор через 45 с');

      await vault.stop();
      expect(vault.timer?.isActive, isFalse);
      expect(vault.status, 'Выключено');
    },
  );
}

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:vda_app/vault.dart';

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
}

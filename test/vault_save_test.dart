import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vda_app/vault.dart';

Vault open(Directory dir) => Vault()
  ..key = randomKey()
  ..file = File('${dir.path}/journal.v1');

void main() {
  late Directory dir;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('vda_save_');
  });
  tearDown(() {
    try {
      dir.deleteSync(recursive: true);
    } on FileSystemException {
      // A leftover temp file is harmless if the OS still holds a handle.
    }
  });

  test('Серия правок пишется на диск одним проходом', () async {
    final v = open(dir);
    v
      ..put('note:1', 'a')
      ..put('note:1', 'b')
      ..put('note:1', 'c');
    await v.flush();
    expect(v.failed, isFalse);
    expect(v.diskWrites, 1);
    expect(v.get('note:1'), 'c');
    expect((await v.readJournal())['note:1']['v'], 'c');

    v.put('note:1', 'd');
    await v.flush();
    expect(v.diskWrites, 2);
    expect((await v.readJournal())['note:1']['v'], 'd');
  });

  test('Правка во время записи попадает в один следующий проход', () async {
    final v = open(dir);
    final big = 'Запись. ' * 20000;
    v.put('note:big', {'text': big});
    // Let the first pass take its snapshot and start encrypting.
    await Future<void>.delayed(Duration.zero);
    v.put('note:small', 'later');
    await v.flush();
    expect(v.failed, isFalse);
    expect(v.diskWrites, 2);
    final disk = await v.readJournal();
    expect(disk['note:big']['v']['text'], big);
    expect(disk['note:small']['v'], 'later');
  });

  test(
    'Запись ждёт освобождения очереди и пишет последнее состояние',
    () async {
      final v = open(dir);
      final gate = Completer<void>();
      v.queue = gate.future;
      v
        ..put('a', 1)
        ..put('a', 2);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(v.diskWrites, 0);
      expect(v.file.existsSync(), isFalse);
      gate.complete();
      await v.flush();
      expect(v.diskWrites, 1);
      expect((await v.readJournal())['a']['v'], 2);
    },
  );

  test(
    'Большие записи и книги шифруются в изоляте и читаются обратно',
    () async {
      final v = open(dir);
      final text = 'Большая запись. ' * 8000;
      final page = 'Страница. ' * 15000;
      v.put('note:big', {'text': text});
      v.put('book:0', {
        'title': 'Книга',
        'chunks': [page],
      }, history: false);
      await v.flush();
      expect(v.failed, isFalse);
      expect(v.diskWrites, 1);
      final volumes = dir
          .listSync()
          .where((f) => f.path.endsWith('.volume'))
          .toList();
      expect(volumes, hasLength(1));
      final disk = await v.readJournal();
      expect(disk['note:big']['v']['text'], text);
      expect(disk['book:0']['v']['title'], 'Книга');
      expect(disk['book:0']['v']['chunks'][0], page);
    },
  );

  test('Оценка размера близка к длине JSON и определяет вынос в изолят', () {
    final sample = {
      'v': {
        'text': 'Привет, мир! ' * 20,
        'n': 12,
        'ok': true,
        'tags': ['a', 'b'],
      },
      't': 1234567890,
      'u': randomKey(),
      'h': <dynamic>[],
    };
    final real = jsonEncode(sample).length;
    final estimate = estimateJsonSize(sample);
    expect(estimate, greaterThan(real * 0.5));
    expect(estimate, lessThan(real * 2));
    expect(
      estimateJsonSize({'text': 'я' * 100000}),
      greaterThanOrEqualTo(sealOffloadBytes),
    );
    expect(estimateJsonSize({'text': 'коротко'}), lessThan(sealOffloadBytes));
  });

  test('Ошибка записи поднимает флаг, повторная запись его снимает', () async {
    final v = open(dir);
    v.file = File('${dir.path}/missing/journal.v1');
    v.put('a', 'first');
    await v.flush();
    expect(v.failed, isTrue);
    expect(v.diskWrites, 0);

    v.file = File('${dir.path}/journal.v1');
    v.save();
    await v.flush();
    expect(v.failed, isFalse);
    expect(v.diskWrites, 1);
    expect((await v.readJournal())['a']['v'], 'first');
  });
}

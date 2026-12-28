import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';
import 'package:vda_app/vault.dart';

void main() {
  late Directory dir;
  late Vault vault;
  late String bookId;

  Map<String, dynamic> note(String text, int t) => {
    'v': text,
    't': t,
    'u': randomKey(),
    'h': [],
  };

  Map<String, dynamic> bookRecord(Map<String, dynamic> book, String uid) => {
    'v': book,
    't': 2,
    'u': uid,
    'h': [],
  };

  File volumeFile(String id) => File('${vault.file.path}.$id.volume');

  Future<void> writeRoot(Map<String, dynamic> root) async =>
      vault.file.writeAsString(await seal(vault.key, root));

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('vda_vault_recovery');
    vault = Vault();
    vault.file = File('${dir.path}/journal.v1');
    vault.key = randomKey();
    bookId = randomKey();
  });

  tearDown(() async {
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  });

  test('Целый том открывается как раньше', () async {
    await volumeFile(
      bookId,
    ).writeAsString(await seal(vault.key, bookRecord({'id': 'abc'}, bookId)));
    await writeRoot({
      'note:1': note('Запись', 1),
      'book:0': {'volume': bookId},
    });
    final rows = await vault.readJournal();
    expect(rows.keys, containsAll(['note:1', 'book:0']));
    expect(rows['book:0']['v']['id'], 'abc');
    expect(vault.unreadableBooks, isEmpty);
  });

  test('Пропавший том не мешает открыть остальные записи', () async {
    await writeRoot({
      'note:1': note('Запись', 1),
      'book:0': {'volume': bookId},
    });
    final rows = await vault.readJournal();
    expect(rows.keys, ['note:1']);
    expect(rows.containsKey('book:0'), isFalse);
    expect(vault.unreadableBooks, ['book:0']);
  });

  test('Повреждённый том скрывается, если расшифровка не удалась', () async {
    await volumeFile(bookId).writeAsString('not a sealed volume');
    await writeRoot({
      'note:1': note('Запись', 1),
      'book:0': {'volume': bookId},
    });
    final rows = await vault.readJournal();
    expect(rows.keys, ['note:1']);
    expect(vault.unreadableBooks, ['book:0']);
  });

  test('Том с чужим идентификатором скрывается', () async {
    final other = randomKey();
    await volumeFile(bookId)
        .writeAsString(await seal(vault.key, bookRecord({'id': 'abc'}, other)));
    await writeRoot({
      'note:1': note('Запись', 1),
      'book:0': {'volume': bookId},
    });
    final rows = await vault.readJournal();
    expect(rows.keys, ['note:1']);
    expect(vault.unreadableBooks, ['book:0']);
  });

  test('Две книги: сломанная скрывается, целая открывается', () async {
    final second = randomKey();
    await volumeFile(second)
        .writeAsString(await seal(vault.key, bookRecord({'id': 'ok'}, second)));
    await writeRoot({
      'book:0': {'volume': bookId},
      'book:1': {'volume': second},
    });
    final rows = await vault.readJournal();
    expect(rows.keys, ['book:1']);
    expect(rows['book:1']['v']['id'], 'ok');
    expect(vault.unreadableBooks, ['book:0']);
  });

  test('Повторное чтение не дублирует и не стирает пометку', () async {
    await writeRoot({
      'book:0': {'volume': bookId},
    });
    await vault.readJournal();
    await writeRoot({'note:1': note('Запись', 1)});
    await vault.readJournal();
    expect(vault.unreadableBooks, ['book:0']);
  });

  test('put возвращает книгу в слот и снимает пометку', () async {
    await writeRoot({
      'book:0': {'volume': bookId},
    });
    vault.rows = await vault.readJournal();
    expect(vault.unreadableBooks, ['book:0']);
    vault.put('book:0', {'id': 'abc', 'chapters': []});
    await vault.flush();
    expect(vault.unreadableBooks, isEmpty);
    expect(vault.get('book:0')['id'], 'abc');
  });

  test('После сохранения сломанный том убирается с диска', () async {
    await volumeFile(bookId).writeAsString('broken');
    await writeRoot({
      'note:1': note('Запись', 1),
      'book:0': {'volume': bookId},
    });
    vault.rows = await vault.readJournal();
    vault.put('note:2', 'Вторая запись');
    await vault.flush();
    expect(await volumeFile(bookId).exists(), isFalse);
    final disk = await vault.readJournal();
    expect(disk.keys, containsAll(['note:1', 'note:2']));
    expect(disk.containsKey('book:0'), isFalse);
  });

  test(
    'dismissUnreadableBooks очищает пометку и уведомляет один раз',
    () async {
      await writeRoot({
        'book:0': {'volume': bookId},
      });
      await vault.readJournal();
      var calls = 0;
      vault.addListener(() => calls++);
      vault.dismissUnreadableBooks();
      expect(vault.unreadableBooks, isEmpty);
      expect(calls, 1);
      vault.dismissUnreadableBooks();
      expect(calls, 1);
    },
  );

  test('Текст плашки различает одну и несколько книг', () {
    expect(booksNotOpened(1), contains('Одна книга не открылась'));
    expect(booksNotOpened(2), contains('Не открылось книг: 2'));
  });

  group('Плашка о неоткрытой книге', () {
    setUp(() async {
      v.rows = {};
      v.queue = Completer<void>().future;
      v.file = vault.file;
      v.key = vault.key;
      final missing = randomKey();
      await writeRoot({
        'note:1': note('Запись', 1),
        'book:0': {'volume': missing},
      });
      v.rows = await v.readJournal();
    });

    tearDown(() {
      v.dismissUnreadableBooks();
      v.rows = {};
      v.queue = Completer<void>().future;
    });

    testWidgets('Показывается на главной и закрывается кнопкой', (t) async {
      t.view.physicalSize = const Size(360, 780);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(const App());
      await t.pumpAndSettle();
      expect(v.unreadableBooks, ['book:0']);
      expect(find.textContaining('Одна книга не открылась'), findsOneWidget);
      await t.tap(find.text('Понятно'));
      await t.pumpAndSettle();
      expect(find.textContaining('Одна книга не открылась'), findsNothing);
      expect(v.unreadableBooks, isEmpty);
    });
  });
}

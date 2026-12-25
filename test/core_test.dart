import 'dart:typed_data';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/vault.dart';
import 'package:vda_app/book.dart';
import 'package:vda_app/main.dart';

class Memory extends Vault {
  @override
  void save() => notifyListeners();
}

void main() {
  test('EPUB: порядок spine, дата и два вопроса одного пункта', () {
    final a = Archive()
      ..addFile(
        ArchiveFile.string(
          'META-INF/container.xml',
          '<container><rootfile full-path="O/data.opf"/></container>',
        ),
      )
      ..addFile(
        ArchiveFile.string(
          'O/data.opf',
          '<package><title>Пример</title><manifest><item id="a" href="a.xhtml"/></manifest><spine><itemref idref="a"/></spine></package>',
        ),
      )
      ..addFile(
        ArchiveFile.string(
          'O/a.xhtml',
          '<h1>25 декабря</h1><p>1. Как? Когда?</p><p>Ещё вопрос?</p><p>2. Почему?</p><h1>26 декабря</h1><p>Текст</p>',
        ),
      );
    final b = parseBook(Uint8List.fromList(ZipEncoder().encode(a)));
    expect(b['dates']['26 декабря'], 1);
    expect(b['questions'].length, 2);
    expect(b['questions'][0]['text'], contains('Ещё вопрос?'));
  });
  test('Локальные настройки и книги не попадают в обмен без согласия', () {
    final a = Memory()
      ..put('_lock', true)
      ..put('book:1', 42)
      ..put('a', 1);
    final b = Memory()..put('a', 2);
    b.rows['a']['t'] = a.rows['a']['t'] + 1;
    b.merge(a.export(false), false);
    expect(b.get('book:1'), isNull);
    expect(b.get('_lock'), isNull);
    expect(b.get('a'), 2);
    expect(b.rows['a']['h'].first['v'], 1);
    a.merge(b.export(true), true);
    expect(a.get('a'), 2);
    expect(a.merge(b.export(true), true), false);
  });
  test('Одинаковые часы: устройства сходятся, правки не пропадают', () {
    final a = Memory()..put('a', 1);
    final b = Memory()..put('a', 2);
    b.rows['a']['t'] = a.rows['a']['t'];
    a.merge(b.export(false), false);
    b.merge(a.export(false), false);
    expect(a.rows, b.rows);
    expect({a.get('a'), a.rows['a']['h'].first['v']}, {1, 2});
  });
  test('Резервная копия читается обоими способами', () async {
    final a = Memory()..put('answer', {'Ответ': 'пример'});
    final key = randomKey();
    final raw = await a.backup('достаточно длинная фраза', key);
    for (final code in [false, true]) {
      final b = Memory();
      await b.restore(raw, code ? key : 'достаточно длинная фраза', code);
      expect(b.get('answer')['Ответ'], 'пример');
    }
  }, timeout: const Timeout(Duration(minutes: 3)));
  test('Запись на диск зашифрована и обновляется', () async {
    final dir = await Directory.systemTemp.createTemp('opora_test');
    try {
      final a = Vault()
        ..key = randomKey()
        ..file = File('${dir.path}/test.v1')
        ..put('x', 'first')
        ..put('x', 'private text');
      await a.queue;
      expect(a.failed, false);
      final raw = await a.file.readAsString();
      expect(raw, isNot(contains('private text')));
      expect((await openBox(a.key, raw))['x']['v'], 'private text');
    } finally {
      await dir.delete(recursive: true);
    }
  });
  testWidgets('Кризисная: шесть полей и подсказки', (t) async {
    t.view.physicalSize = const Size(420, 2400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const App());
    await t.pump(const Duration(seconds: 3));
    await t.pumpAndSettle();
    await t.tap(find.text('Заполнить кризисную'));
    await t.pumpAndSettle();
    for (final x in [...crisis, ...hints]) {
      expect(find.text(x), findsOneWidget);
    }
    expect(find.byType(TextField), findsNWidgets(6));
  });
  testWidgets('Следующая тройка без уже взятых вопросов', (t) async {
    t.view.physicalSize = const Size(360, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    addTearDown(() => v.rows = {});
    final q = [
      for (int i = 1; i <= 7; i++) {'key': 'q$i', 'text': 'Задание $i'},
    ];
    v.rows =
        (Memory()
              ..put('pool:first:1', q)
              ..put('set:first:1:old', q.take(3).toList()))
            .rows;
    await t.pumpWidget(const App());
    await t.pumpAndSettle();
    await t.tap(find.text('Текущая работа по шагу'));
    await t.pumpAndSettle();
    for (int i = 1; i <= 7; i++) {
      expect(
        find.text('Задание $i'),
        i >= 4 && i <= 6 ? findsOneWidget : findsNothing,
      );
    }
  });
  testWidgets('Общий лист и скрытие ответов', (t) async {
    t.view.physicalSize = const Size(400, 1300);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    addTearDown(() => v.rows = {});
    const id = 'set:first:1:one';
    v.rows =
        (Memory()
              ..put('_current:first:1', id)
              ..put(id, [
                for (int i = 1; i <= 3; i++)
                  {'key': 'q$i', 'text': 'Задание $i'},
              ])
              ..put('a:$id:0', {'Ответ': 'Приватный ответ'}))
            .rows;
    await t.pumpWidget(const App());
    await t.pumpAndSettle();
    await t.tap(find.text('Текущая работа по шагу'));
    await t.pumpAndSettle();
    await t.tap(find.text('Читать на встрече'));
    await t.pumpAndSettle();
    expect(find.text('Задание 2'), findsNothing);
    expect(
      find.textContaining('Приватный ответ', findRichText: true),
      findsOneWidget,
    );
    await t.tap(find.text('Общий лист'));
    await t.pumpAndSettle();
    await t.tap(find.text('Скрыть ответы'));
    await t.pumpAndSettle();
    expect(find.text('Задание 3'), findsOneWidget);
    expect(
      find.textContaining('Приватный ответ', findRichText: true),
      findsNothing,
    );
  });
}

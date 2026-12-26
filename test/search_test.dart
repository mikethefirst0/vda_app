import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

void main() {
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
  });

  test('Записи: находит заметку с группы без учёта регистра и ё/е', () {
    final id = 'meeting:${uid()}';
    pref(id, {
      'Заметка': 'Сегодня вспомнил ОТЦА и его ёлку',
      'Группа': 'Онлайн',
    });
    final hits = searchAll('отца');
    expect(hits.single.group, 'Записи');
    expect(hits.single.snippet, contains('ОТЦА'));
    expect(searchAll('елку'), hasLength(1));
  });

  test('Преамбулы и цитаты попадают в свои группы', () {
    pref('preamble:1', {'title': 'Наша группа', 'text': 'Добро пожаловать'});
    pref('favorite:x', {'title': 'Цитата', 'preview': 'Добро и тепло'});
    final groups = searchAll('добро').map((h) => h.group).toSet();
    expect(groups, {'Преамбулы', 'Цитаты и заметки'});
  });

  test('Книги: правильная глава и лимит совпадений', () {
    pref('book:4', {
      'name': 'Проверочная',
      'chapters': [
        {
          'title': 'Первая',
          'lines': ['ничего'],
        },
        {'title': 'Вторая', 'lines': List.generate(50, (i) => 'опора $i')},
      ],
    });
    final hits = searchAll('опора', bookLimit: 5);
    expect(hits, hasLength(5));
    expect(hits.first.title, contains('Вторая'));
  });

  test('Короткий запрос и служебные ключи не ищутся', () {
    pref('_peer:1', {'Имя': 'секрет'});
    expect(searchAll('о'), isEmpty);
    expect(searchAll('секрет'), isEmpty);
  });

  test('Фрагмент обрезается вокруг совпадения', () {
    final text = '${'а' * 200} опора ${'б' * 200}';
    final s = searchSnippet(text, 201, 5);
    expect(s, startsWith('…'));
    expect(s, endsWith('…'));
    expect(s, contains('опора'));
  });

  testWidgets('Кнопка «Поиск» открывает поиск с результатами', (t) async {
    t.view.physicalSize = const Size(360, 820);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    pref('meeting:${uid()}', {'Заметка': 'Мысль про опору'});
    await t.pumpWidget(const App());
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Поиск'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'опор');
    await t.pump(const Duration(milliseconds: 300));
    await t.pumpAndSettle();
    expect(find.text('Записи'), findsOneWidget);
    expect(find.textContaining('Мысль про опору'), findsOneWidget);
  });
}

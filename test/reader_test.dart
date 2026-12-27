import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

void main() {
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
    pref('book:0', {
      'id': 'r',
      'chapters': [
        {
          'title': 'Первый',
          'lines': ['Первый', for (int i = 1; i < 60; i++) 'Абзац номер $i'],
        },
        {
          'title': 'Второй',
          'lines': ['Второй', 'Начало второго'],
        },
      ],
    });
  });

  Future<void> start(WidgetTester t) async {
    t.view.physicalSize = const Size(400, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const App());
    await t.pumpAndSettle();
    readBook(0);
    await t.pumpAndSettle();
  }

  testWidgets('Читалка запоминает абзац и продолжает с него', (t) async {
    await start(t);
    await t.drag(find.byType(CustomScrollView), const Offset(0, -1200));
    await t.pumpAndSettle();
    final line = v.get('posline:r') as int;
    expect(line, greaterThan(10));
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    readBook(0);
    await t.pumpAndSettle();
    expect(find.byKey(ValueKey('r:0:$line')).hitTestable(), findsOneWidget);
    expect(find.textContaining('Раздел 1 из 2'), findsOneWidget);
  });

  testWidgets('В конце раздела кнопка ведёт к следующему', (t) async {
    await start(t);
    await t.drag(find.byType(CustomScrollView), const Offset(0, -9000));
    await t.pumpAndSettle();
    expect(find.textContaining('конец раздела'), findsOneWidget);
    await t.tap(find.text('Второй'));
    await t.pumpAndSettle();
    expect(v.get('pos:r'), 1);
    expect(find.text('Конец книги'), findsOneWidget);
  });

  testWidgets('Тема страницы меняет фон читалки', (t) async {
    pref('_rtheme', 'Ночь');
    await start(t);
    final scaffold = t.widget<Scaffold>(find.byType(Scaffold).last);
    expect(scaffold.backgroundColor, const Color(0xff121212));
    await t.tap(find.byTooltip('Оформление'));
    await t.pumpAndSettle();
    await t.tap(find.bySemanticsLabel('Тема страницы: Бумага'));
    await t.pumpAndSettle();
    expect(v.get('_rtheme'), 'Бумага');
  });

  testWidgets('Оглавление следует тону страницы и открывает главу', (t) async {
    pref('_rtheme', 'Ночь');
    await start(t);
    final app = appTheme(Brightness.light).colorScheme;
    await t.tap(find.byIcon(Icons.format_list_bulleted));
    await t.pumpAndSettle();
    expect(find.text('Оглавление'), findsOneWidget);
    final theme = Theme.of(t.element(find.text('Первый').first));
    expect(theme.brightness, Brightness.dark);
    expect(theme.scaffoldBackgroundColor, const Color(0xff121212));
    expect(theme.colorScheme.surface, const Color(0xff121212));
    expect(theme.colorScheme.onSurface, const Color(0xffd9d4cb));
    expect(theme.appBarTheme.backgroundColor, const Color(0xff121212));
    expect(app.surface, isNot(const Color(0xff121212)));
    await t.tap(find.text('Второй'));
    await t.pumpAndSettle();
    expect(v.get('pos:r'), 1);
    expect(find.text('Оглавление'), findsNothing);
    expect(find.text('Конец книги'), findsOneWidget);
  });

  testWidgets('Поиск по книге идёт в тоне страницы', (t) async {
    pref('_rtheme', 'Бумага');
    await start(t);
    await t.tap(find.byTooltip('Поиск'));
    await t.pumpAndSettle();
    expect(find.text('Найти в книге'), findsOneWidget);
    final dialog = Theme.of(t.element(find.byType(AlertDialog)));
    expect(dialog.brightness, Brightness.light);
    expect(dialog.colorScheme.surface, const Color(0xfff8f1e3));
    await t.enterText(find.byType(TextFormField), 'второго');
    await t.pump();
    await t.tap(find.text('Готово'));
    await t.pumpAndSettle();
    expect(find.text('Найдено: 1'), findsOneWidget);
    final results = Theme.of(t.element(find.text('Найдено: 1')));
    expect(results.scaffoldBackgroundColor, const Color(0xfff8f1e3));
    expect(results.colorScheme.surface, const Color(0xfff8f1e3));
    expect(results.colorScheme.onSurface, const Color(0xff3b2f25));
    await t.tap(find.byType(Card).first);
    await t.pumpAndSettle();
    expect(v.get('pos:r'), 1);
    expect(find.byType(InputChip), findsOneWidget);
    expect(find.text('второго'), findsOneWidget);
    // Empty search state keeps the same tone.
    await t.tap(find.byTooltip('Поиск'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextFormField), 'нет такого');
    await t.pump();
    await t.tap(find.text('Готово'));
    await t.pumpAndSettle();
    expect(find.text('Найдено: 0'), findsOneWidget);
    final empty = t.element(find.text('В книге нет такой фразы'));
    expect(Theme.of(empty).colorScheme.surface, const Color(0xfff8f1e3));
  });

  testWidgets('Закладки и редактор заметки следуют тону страницы', (t) async {
    pref('_rtheme', 'Серая');
    pref('bookmark:r:0:1', {
      'c': 0,
      'i': 1,
      'preview': 'Абзац номер 1',
      'title': 'Первый',
    });
    pref('note:r:0:2', {
      'c': 0,
      'i': 2,
      'preview': 'Абзац номер 2',
      'title': 'Первый',
      'Комментарий': 'Моя заметка',
    });
    await start(t);
    await t.tap(find.byTooltip('Закладки'));
    await t.pumpAndSettle();
    expect(find.text('Закладки и заметки'), findsOneWidget);
    final list = Theme.of(t.element(find.text('Закладки и заметки')));
    expect(list.brightness, Brightness.dark);
    expect(list.scaffoldBackgroundColor, const Color(0xff48484b));
    expect(list.colorScheme.onSurface, const Color(0xffeeeeee));
    expect(list.colorScheme.onSurfaceVariant, const Color(0xffc2c2c6));
    await t.tap(find.textContaining('Моя заметка'));
    await t.pumpAndSettle();
    expect(find.text('Заметка'), findsOneWidget);
    expect(find.text('Комментарий'), findsOneWidget);
    final editor = Theme.of(t.element(find.text('Заметка')));
    expect(editor.scaffoldBackgroundColor, const Color(0xff48484b));
    expect(editor.colorScheme.onSurface, const Color(0xffeeeeee));
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    expect(find.text('Закладки и заметки'), findsOneWidget);
    expect(
      Theme.of(
        t.element(find.text('Закладки и заметки')),
      ).scaffoldBackgroundColor,
      const Color(0xff48484b),
    );
  });

  testWidgets('Тон «Как в приложении» оставляет страницам тему приложения', (
    t,
  ) async {
    await start(t);
    final app = appTheme(Brightness.light).colorScheme;
    await t.tap(find.byIcon(Icons.format_list_bulleted));
    await t.pumpAndSettle();
    final contents = Theme.of(t.element(find.text('Первый').first));
    expect(contents.colorScheme.surface, app.surface);
    expect(contents.colorScheme.onSurface, app.onSurface);
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Поиск'));
    await t.pumpAndSettle();
    final dialog = Theme.of(t.element(find.byType(AlertDialog)));
    expect(dialog.colorScheme.surface, app.surface);
  });
}

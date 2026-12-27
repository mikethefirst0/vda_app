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
}

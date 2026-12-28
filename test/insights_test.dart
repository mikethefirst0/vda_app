import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

void main() {
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
  });
  Future<void> start(WidgetTester t) async {
    t.view.physicalSize = const Size(360, 820);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const App());
    await t.pumpAndSettle();
  }

  Future<void> press(WidgetTester t, String label) async {
    final f = find.text(label).first;
    await t.ensureVisible(f);
    await t.pumpAndSettle();
    await t.tap(f);
    await t.pumpAndSettle();
  }

  test(
    'Редактирование не меняет день создания, дубли не увеличивают частоту',
    () {
      final day = DateTime(2024, 2, 29);
      final key = 'cr:${day.microsecondsSinceEpoch}';
      pref(key, {
        'Мои чувства': 'Страх, Страх, тревога',
        '_topics': ['Спешка', 'Спешка'],
      });
      pref('check:2', {'Мои чувства': 'страх'});
      pref('cr:removed', null);
      expect(entryDay(key), day);
      expect(ranked(journalIds(), moods).first.value.length, 2);
      expect(ranked(journalIds(), topics).single.value.length, 1);
    },
  );
  testWidgets('Сводка показывает источники и переключает месяцы', (t) async {
    pref('check:${uid()}', {
      'Мои чувства': 'Покой',
      '_topics': ['Семья'],
    });
    await start(t);
    await press(t, 'Календарь');
    expect(
      find.byKey(ValueKey('calendar-${DateTime.now().day}')),
      findsOneWidget,
    );
    await press(t, 'За месяц');
    expect(find.text('Семья'), findsOneWidget);
    await press(t, 'Семья');
    expect(find.text('Как я сейчас?'), findsOneWidget);
    await t.tap(find.byTooltip('Прошлый месяц'));
    await t.pumpAndSettle();
    expect(find.text('Семья'), findsNothing);
  });
  testWidgets('Запись критика сохраняет выбранную метку', (t) async {
    await start(t);
    await press(t, 'Критик');
    await t.enterText(find.byType(TextField).first, 'Моя ситуация');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.scrollUntilVisible(
      find.text('Метки ситуации'),
      270,
      scrollable: find.byType(Scrollable).first,
    );
    await press(t, 'Метки ситуации');
    await press(t, 'Критика');
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    expect(topics(v.ids('critic:').single), {'Критика'});
  });
  testWidgets('Из закладки в избранное и к абзацу в книге', (t) async {
    pref('book:0', {
      'id': 'book',
      'chapters': [
        {
          'title': 'Введение',
          'lines': [
            'Оглавление',
            for (int i = 0; i < 25; i++) 'Текст $i',
            'Выбранная цитата',
          ],
        },
      ],
    });
    pref('bookmark:book:0:26:0:9', {
      'c': 0,
      'i': 26,
      'title': 'Введение',
      'preview': 'Выбранная',
    });
    await start(t);
    await press(t, 'Цитаты');
    await press(t, 'Закладки');
    await t.tap(find.byTooltip('В избранное'));
    await t.pumpAndSettle();
    await press(t, 'Избранное');
    await press(t, 'Открыть в книге');
    expect(
      find.byKey(const ValueKey('book:0:26')).hitTestable(),
      findsOneWidget,
    );
    expect(v.ids('favorite:').length, 1);
  });
}

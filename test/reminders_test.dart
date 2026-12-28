import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';
import 'package:vda_app/book.dart';

void main() {
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
  });

  Future<void> pumpPrompts(WidgetTester t) async {
    t.view.physicalSize = const Size(360, 780);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        navigatorKey: nav,
        scaffoldMessengerKey: msg,
        theme: appTheme(Brightness.light),
        home: Scaffold(
          body: ListenableBuilder(
            listenable: v,
            builder: (_, _) => const SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(14),
                child: TodayPrompts(),
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  test('«Итог дня» — третий слот, по умолчанию время равно часу карточки', () {
    final now = DateTime(2026, 12, 27, 20);
    // Слот выключен по умолчанию, остальные слоты не затронуты.
    expect(isDue(2, now), isFalse);
    expect(reminderDefaultMinute(0), 9 * 60);
    expect(reminderDefaultMinute(1), 21 * 60);
    expect(reminderDefaultMinute(2), eveningHourDefault * 60);
    pref('_evening_hour', 21);
    expect(reminderDefaultMinute(2), 21 * 60);
    // Расписание слота 2 работает по тем же правилам, что и у первых двух.
    pref('_reminder:2', 1200);
    expect(isDue(2, now.subtract(const Duration(minutes: 1))), isFalse);
    expect(isDue(2, now), isTrue);
    expect(isDue(2, DateTime(2026, 12, 27, 21)), isTrue);
    pref('_seen:2', dayNumber(now));
    expect(isDue(2, now), isFalse);
    expect(isDue(2, DateTime(2026, 12, 28, 21)), isTrue);
    // Напоминание и скрытие карточки «Итог дня» независимы.
    pref('_reminder:2', 1200);
    hideEvening(now);
    expect(showEvening(DateTime(2026, 12, 27, 23)), isFalse);
    expect(showEvening(DateTime(2026, 12, 28, 21)), isTrue);
    expect(isDue(2, DateTime(2026, 12, 28, 21)), isTrue);
    expect(v.get('_evening_seen'), dayNumber(now));
    // Служебные ключи не попадают в экспорт.
    final exported = v.export(true).keys;
    expect(exported, isNot(contains('_reminder:2')));
    expect(exported, isNot(contains('_seen:2')));
  });

  testWidgets('Напоминание «Итог дня» открывает сводку даже вне вечера', (
    t,
  ) async {
    final now = DateTime.now();
    // Карточка на главной скрыта до завтра, но напоминание всё равно срабатывает.
    pref('_evening_hour', 23);
    pref('_evening_seen', dayNumber(now));
    pref('_reminder:2', 0);
    v.put('check:${now.microsecondsSinceEpoch}', {
      'Мои чувства': 'Тревога, усталость',
      '_topics': ['Работа'],
    });
    await pumpPrompts(t);
    expect(find.text('Чтение дня'), findsNothing);
    expect(find.text('Вечерняя инвентаризация'), findsNothing);
    expect(find.text('Итог дня'), findsOneWidget);
    await t.tap(find.text('Итог дня'));
    await t.pumpAndSettle();
    expect(v.get('_seen:2'), dayNumber(now));
    expect(find.text('Вы отметили: Тревога, усталость.'), findsOneWidget);
    expect(find.text('Метки: Работа'), findsOneWidget);
    expect(find.text('Что сегодня помогло?'), findsOneWidget);
    expect(find.text('Скрыть до завтра'), findsNothing);
    expect(find.text('Когда показывать на главной'), findsOneWidget);
    // После возврата подсказка не показывается до завтра.
    await t.tap(find.byType(BackButton).last);
    await t.pumpAndSettle();
    expect(find.text('Итог дня'), findsNothing);
    expect(isDue(2, DateTime.now()), isFalse);
  });

  testWidgets('Пустой вечер в напоминании поддерживает без оценки', (t) async {
    pref('_evening_hour', 23);
    pref('_evening_seen', dayNumber(DateTime.now()));
    pref('_reminder:2', 0);
    await pumpPrompts(t);
    await t.tap(find.text('Итог дня'));
    await t.pumpAndSettle();
    expect(
      find.text('Сегодня без записей — это тоже нормально.'),
      findsOneWidget,
    );
    expect(find.text('Вы отметили:'), findsNothing);
  });

  testWidgets('Страница напоминания проходит гайдлайны доступности', (t) async {
    pref('_evening_seen', dayNumber(DateTime.now()));
    pref('_reminder:2', 0);
    final handle = t.ensureSemantics();
    await pumpPrompts(t);
    await t.tap(find.text('Итог дня'));
    await t.pumpAndSettle();
    await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('В настройках напоминаний слоты включаются и выключаются', (
    t,
  ) async {
    pref('_evening_hour', 21);
    t.view.physicalSize = const Size(360, 820);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const App());
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Настройки'));
    await t.pumpAndSettle();
    await t.tap(find.text('Напоминания'));
    await t.pumpAndSettle();
    expect(find.text('Чтение дня'), findsOneWidget);
    expect(find.text('Вечерняя инвентаризация'), findsOneWidget);
    expect(find.text('Итог дня'), findsOneWidget);
    expect(find.text('Шаг дня'), findsOneWidget);
    expect(find.byType(SwitchListTile), findsNWidgets(4));
    expect(find.text('Выключено'), findsNWidgets(4));
    final tile = find.widgetWithText(SwitchListTile, 'Итог дня');
    await t.ensureVisible(tile);
    await t.pumpAndSettle();
    // Включаем: диалог времени предлагает час из настроек карточки (21:00).
    await t.tap(find.descendant(of: tile, matching: find.byType(Switch)));
    await t.pumpAndSettle();
    expect(find.text('ОК'), findsOneWidget);
    await t.tap(find.text('ОК'));
    await t.pumpAndSettle();
    expect(v.get('_reminder:2'), 21 * 60);
    expect(find.text('Ежедневно в 21:00 • изменить'), findsOneWidget);
    // Выключаем: время стирается, а другие слоты остаются выключенными.
    await t.tap(find.descendant(of: tile, matching: find.byType(Switch)));
    await t.pumpAndSettle();
    expect(v.get('_reminder:2'), -1);
    expect(v.get('_reminder:0'), isNull);
    expect(v.get('_reminder:1'), isNull);
    expect(v.get('_reminder:3'), isNull);
    expect(find.text('Выключено'), findsNWidgets(4));
  });

  testWidgets('Из настроек «Итог дня» открывается список напоминаний', (
    t,
  ) async {
    t.view.physicalSize = const Size(360, 820);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const App());
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Настройки'));
    await t.pumpAndSettle();
    await t.tap(find.text('Главный экран'));
    await t.pumpAndSettle();
    // Строка блока «Итог дня» в конструкторе главной открывает его настройки.
    final row = find.byKey(const ValueKey('home-evening'));
    await t.scrollUntilVisible(
      row,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await t.tap(find.descendant(of: row, matching: find.text('Итог дня')));
    await t.pumpAndSettle();
    expect(find.text('Когда показывать'), findsOneWidget);
    await t.ensureVisible(find.text('Настроить напоминание'));
    await t.pumpAndSettle();
    await t.tap(find.text('Настроить напоминание'));
    await t.pumpAndSettle();
    expect(find.text('Вечерняя инвентаризация'), findsOneWidget);
    expect(find.text('Итог дня'), findsOneWidget);
  });

  test('setReminder сохраняет время и отмечает уже прошедший слот', () async {
    if (Platform.isAndroid) {
      return;
    }
    await setReminder(0, 0);
    expect(v.get('_reminder:0'), 0);
    expect(v.get('_seen:0'), dayNumber(DateTime.now()));

    await setReminder(0, 1439);
    expect(v.get('_reminder:0'), 1439);
    final now = DateTime.now();
    if (now.hour * 60 + now.minute < 1439) {
      expect(v.get('_seen:0'), isNull);
    }
  });

  testWidgets('Подсказка «Чтение дня» скрывается до завтра', (t) async {
    pref('_reminder:0', 0);
    await pumpPrompts(t);
    expect(find.text('Чтение дня'), findsOneWidget);
    expect(find.text('Вечерняя инвентаризация'), findsNothing);
    expect(find.text('Итог дня'), findsNothing);

    await t.tap(find.byTooltip('Скрыть до завтра'));
    await t.pumpAndSettle();
    expect(find.text('Чтение дня'), findsNothing);
    expect(v.get('_seen:0'), dayNumber(DateTime.now()));
  });

  testWidgets('Напоминание вечерней инвентаризации открывает упражнение', (
    t,
  ) async {
    pref('_reminder:1', 0);
    await pumpPrompts(t);
    expect(find.text('Вечерняя инвентаризация'), findsOneWidget);
    await t.tap(find.text('Вечерняя инвентаризация'));
    await t.pumpAndSettle();
    expect(v.get('_seen:1'), dayNumber(DateTime.now()));
    expect(find.byType(TextField), findsWidgets);
  });

  test('«Шаг дня» — четвёртый слот с временем 10:00 по умолчанию', () {
    final now = DateTime(2026, 12, 27, 10);
    expect(reminderDefaultMinute(3), 10 * 60);
    expect(isDue(3, now), isFalse);
    pref('_reminder:3', 600);
    expect(isDue(3, now.subtract(const Duration(minutes: 1))), isFalse);
    expect(isDue(3, now), isTrue);
    pref('_seen:3', dayNumber(now));
    expect(isDue(3, now), isFalse);
    expect(isDue(3, DateTime(2026, 12, 28, 10)), isTrue);
    final exported = v.export(true).keys;
    expect(exported, isNot(contains('_reminder:3')));
    expect(exported, isNot(contains('_seen:3')));
  });

  testWidgets('Напоминание «Шаг дня» открывает вопрос шага', (t) async {
    pref('_reminder:3', 0);
    pref('pool:first:1', [
      {'key': 'q1', 'text': 'Вопрос дня'},
    ]);
    await pumpPrompts(t);
    expect(find.text('Шаг дня'), findsOneWidget);
    await t.tap(find.text('Шаг дня'));
    await t.pumpAndSettle();
    expect(find.text('Шаг 1 • вопрос 1'), findsOneWidget);
    expect(find.text('Вопрос дня'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('Напоминание «Чтение дня» открывает свой EPUB', (t) async {
    pref('_order', ['Мой EPUB']);
    pref('_hide:ВДА', true);
    pref('_hide:Внутренний ребёнок', true);
    pref('_reminder:0', 0);
    v.put('book:2', {
      'id': 'daily-book',
      'chapters': [
        {
          'title': 'Глава дня',
          'lines': ['Глава дня', 'Текст дня'],
        },
      ],
      'dates': <String, int>{},
    });
    await pumpPrompts(t);
    expect(find.text('Чтение дня'), findsOneWidget);
    await t.tap(find.text('Чтение дня'));
    await t.pumpAndSettle();
    expect(v.get('_seen:0'), dayNumber(DateTime.now()));
    expect(find.text('Глава дня'), findsWidgets);
  });

  testWidgets('Напоминание без включённых источников открывает настройку', (
    t,
  ) async {
    pref('_hide:ВДА', true);
    pref('_hide:Внутренний ребёнок', true);
    pref('_reminder:0', 0);
    await pumpPrompts(t);
    await t.tap(find.text('Чтение дня'));
    await t.pumpAndSettle();
    expect(v.get('_seen:0'), dayNumber(DateTime.now()));
    expect(find.text('Порядок чтения'), findsOneWidget);
  });

  testWidgets('Напоминание «Чтение дня» открывает кэшированный ежедневник', (
    t,
  ) async {
    final now = DateTime.now();
    pref('_hide:Внутренний ребёнок', true);
    pref('_reminder:0', 0);
    v.put('_reading:${dateLabel(now)}', {
      'ВДА': {
        'text': 'Текст дня',
        'published': '28 декабря',
        'url': 'https://t.me/vesta/1',
      },
    }, history: false);
    await pumpPrompts(t);
    await t.tap(find.text('Чтение дня'));
    await t.pumpAndSettle();
    expect(v.get('_seen:0'), dayNumber(now));
    expect(find.text('Чтение • ${dateLabel(now)}'), findsOneWidget);
    expect(find.text('ВДА'), findsOneWidget);
  });

  testWidgets('Настройка слота в списке напоминаний меняет время', (t) async {
    pref('_reminder:0', 540);
    t.view.physicalSize = const Size(360, 820);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const App());
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Настройки'));
    await t.pumpAndSettle();
    await t.tap(find.text('Напоминания'));
    await t.pumpAndSettle();
    await t.tap(find.text('Ежедневно в 09:00 • изменить'));
    await t.pumpAndSettle();
    expect(find.text('ОК'), findsOneWidget);
    await t.tap(find.text('ОК'));
    await t.pumpAndSettle();
    expect(v.get('_reminder:0'), 540);
  });

  testWidgets('Подсказка напоминания остаётся после обновления по таймеру', (
    t,
  ) async {
    pref('_reminder:0', 0);
    await pumpPrompts(t);
    expect(find.text('Чтение дня'), findsOneWidget);
    await t.pump(const Duration(seconds: 31));
    expect(find.text('Чтение дня'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });
}

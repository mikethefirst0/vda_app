import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/book.dart';
import 'package:vda_app/main.dart';

void main() {
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
  });

  int stampAt(DateTime d) => d.microsecondsSinceEpoch;

  Future<void> pumpCard(
    WidgetTester t, {
    Size size = const Size(360, 780),
    double textScale = 1,
  }) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        navigatorKey: nav,
        scaffoldMessengerKey: msg,
        theme: appTheme(Brightness.light),
        builder: (c, child) => MediaQuery(
          data: MediaQuery.of(c)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Scaffold(
          body: ListenableBuilder(
            listenable: v,
            builder: (_, _) => SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(14),
                // Not const: a new instance on vault changes, like the home.
                child: EveningSummary(),
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> pumpShell(
    WidgetTester t, {
    Size size = const Size(360, 780),
    double textScale = 1,
  }) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        navigatorKey: nav,
        scaffoldMessengerKey: msg,
        theme: appTheme(Brightness.light),
        builder: (c, child) => MediaQuery(
          data: MediaQuery.of(c)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: const Scaffold(),
      ),
    );
    await t.pumpAndSettle();
  }

  test('Итог дня собирает чувства и метки только за этот день', () {
    final day = DateTime(2026, 12, 27, 20);
    v.put('check:${stampAt(DateTime(2026, 12, 27, 9))}', {
      'Мои чувства': 'Тревога, усталость',
      '_topics': ['Работа'],
    });
    v.put('cr:${stampAt(DateTime(2026, 12, 27, 12))}', {
      'Мои чувства': 'тревога; Усталость',
      '_topics': ['Семья', 'Работа'],
    });
    v.put('check:${stampAt(DateTime(2026, 12, 24, 9))}', {
      'Мои чувства': 'Радость',
      '_topics': ['Отдых'],
    });
    final s = daySummary(day);
    expect(s.entries, 2);
    // Повторы без учёта регистра схлопываются, порядок — как у пользователя.
    expect(s.feelings, ['Тревога', 'усталость']);
    expect(s.topics, ['Работа', 'Семья']);
    expect(s.empty, isFalse);
  });

  test('Пустой день, запись без чувств и битые записи', () {
    final day = DateTime(2026, 12, 27, 20);
    expect(daySummary(day).empty, isTrue);
    // Запись с одними метками считается, но чувств в ней нет.
    v.put('check:${stampAt(day)}', {
      '_topics': ['Работа', null, '  '],
    });
    var s = daySummary(day);
    expect(s.entries, 1);
    expect(s.feelings, isEmpty);
    expect(s.topics, ['Работа']);
    // Запись без содержания не считается.
    v.put('check:${stampAt(day.add(const Duration(minutes: 1)))}', {
      'Мои чувства': '   ',
      '_topics': [''],
    });
    expect(daySummary(day).entries, 1);
    // Неожиданный тип в служебных полях не роняет сводку.
    v.put('check:${stampAt(day.add(const Duration(minutes: 2)))}', {
      'Мои чувства': 'Спокойствие',
      '_topics': 'не список',
    });
    s = daySummary(day);
    expect(s.entries, 2);
    expect(s.feelings, ['Спокойствие']);
    expect(s.topics, ['Работа']);
  });

  test('Цитата дня стабильна в течение дня и меняется на следующий', () {
    v.put('favorite:a', {'preview': 'Первая цитата'});
    v.put('favorite:b', {'preview': 'Вторая цитата'});
    final morning = eveningQuote(DateTime(2026, 12, 27, 8));
    expect(morning, isNotNull);
    expect(eveningQuote(DateTime(2026, 12, 27, 23)), morning);
    expect(eveningQuote(DateTime(2026, 12, 28, 8)), isNot(morning));
    expect(daySummary(DateTime(2026, 12, 27)).quote, morning);
  });

  test('Битые избранные цитаты не ломают карточку', () {
    expect(eveningQuote(DateTime(2026, 12, 27)), isNull);
    v.put('favorite:broken', 'не карта');
    v.put('favorite:empty', {'preview': '  '});
    expect(eveningQuote(DateTime(2026, 12, 27)), isNull);
    expect(daySummary(DateTime(2026, 12, 27)).quote, isNull);
  });

  test('Битые избранные пропускаются, пока есть целая цитата', () {
    v.put('favorite:a', 'не карта');
    v.put('favorite:b', {'preview': 'Живая цитата'});
    v.put('favorite:c', {'preview': '  '});
    // Слот дня перебирает избранные по кругу, поэтому проверяем все позиции.
    for (var d = 20; d <= 25; d++) {
      expect(eveningQuote(DateTime(2026, 12, d)), 'Живая цитата');
    }
    expect(daySummary(DateTime(2026, 12, 24)).quote, 'Живая цитата');
  });

  test('Записи без метки времени в id упорядочены по времени строки', () {
    final day = DateTime(2026, 12, 27, 20);
    v.put('check:legacy', {'Мои чувства': 'Первое'});
    v.rows['check:legacy']['t'] = stampAt(DateTime(2026, 12, 27, 8));
    v.put('check:${stampAt(DateTime(2026, 12, 27, 9))}', {
      'Мои чувства': 'Второе',
    });
    final s = daySummary(day);
    expect(s.entries, 2);
    expect(s.feelings, ['Первое', 'Второе']);
  });

  test('Карточка появляется вечером и скрывается до завтра', () {
    final morning = DateTime(2026, 12, 27, 9);
    final evening = DateTime(2026, 12, 27, 20);
    expect(showEvening(morning), isFalse);
    expect(showEvening(evening), isTrue);
    hideEvening(evening);
    expect(showEvening(evening), isFalse);
    expect(showEvening(DateTime(2026, 12, 28, 20)), isTrue);
    // Настраиваемый час.
    pref('_evening_hour', 22);
    expect(showEvening(DateTime(2026, 12, 28, 21)), isFalse);
    expect(showEvening(DateTime(2026, 12, 28, 22)), isTrue);
    // Мусор в настройке откатывается к значению по умолчанию.
    expect(eveningHour(), 22);
    pref('_evening_hour', 'abc');
    expect(eveningHour(), eveningHourDefault);
    expect(eveningHour(), 19);
    pref('_evening_hour', 99);
    expect(eveningHour(), 19);
    // Настройки приватные и не экспортируются.
    final exported = v.export(true).keys;
    expect(exported, isNot(contains('_evening_hour')));
    expect(exported, isNot(contains('_evening_seen')));
  });

  testWidgets('Карточка: мягкий текст без записей и «Скрыть до завтра»', (
    t,
  ) async {
    pref('_evening_hour', 0);
    await pumpCard(t);
    expect(find.text('Итог дня'), findsOneWidget);
    expect(
      find.text('Сегодня без записей — это тоже нормально.'),
      findsOneWidget,
    );
    expect(find.text('Что сегодня помогло?'), findsOneWidget);
    await t.tap(find.text('Скрыть до завтра'));
    await t.pumpAndSettle();
    expect(v.get('_evening_seen'), dayNumber(DateTime.now()));
    expect(find.text('Итог дня'), findsNothing);
  });

  testWidgets('Карточка: чувства, метки и цитата дня', (t) async {
    pref('_evening_hour', 0);
    final now = DateTime.now();
    v.put('check:${now.microsecondsSinceEpoch}', {
      'Мои чувства': 'Тревога, усталость',
      '_topics': ['Работа'],
    });
    v.put('favorite:a', {'preview': 'Я достаточно хорош'});
    await pumpCard(t);
    expect(find.text('Вы отметили: Тревога, усталость.'), findsOneWidget);
    expect(find.text('Метки: Работа'), findsOneWidget);
    expect(find.text('«Я достаточно хорош»'), findsOneWidget);
    expect(
      find.text('Сегодня без записей — это тоже нормально.'),
      findsNothing,
    );
  });

  testWidgets('Карточка: запись без чувств поддерживает без оценки', (t) async {
    pref('_evening_hour', 0);
    final now = DateTime.now();
    v.put('tool:thanks:${now.microsecondsSinceEpoch}', {
      'Что хорошего я заметил': 'Тишина утром',
    });
    await pumpCard(t);
    expect(find.text('Вы сегодня нашли время для себя.'), findsOneWidget);
    expect(find.textContaining('Вы отметили'), findsNothing);
  });

  testWidgets('Карточка сокращает длинные списки чувств и меток', (t) async {
    pref('_evening_hour', 0);
    final now = DateTime.now();
    v.put('check:${now.microsecondsSinceEpoch}', {
      'Мои чувства': 'Тревога, усталость, злость, грусть, страх, обида, вина',
      '_topics': [
        'Работа',
        'Семья',
        'Отношения',
        'Деньги',
        'Границы',
        'Спешка',
        'Отдых',
      ],
    });
    await pumpCard(t);
    expect(
      find.text(
        'Вы отметили: Тревога, усталость, злость, грусть, страх, обида…',
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        'Метки: Границы • Деньги • Отдых • Отношения • Работа • Семья …',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('вина'), findsNothing);
    expect(find.textContaining('Спешка'), findsNothing);
  });

  testWidgets('Карточка скрыта, если уже закрыта сегодня', (t) async {
    pref('_evening_hour', 0);
    pref('_evening_seen', dayNumber(DateTime.now()));
    await pumpCard(t);
    expect(find.text('Итог дня'), findsNothing);
    expect(find.byType(Card), findsNothing);
  });

  testWidgets('«Что сегодня помогло?» открывает список благодарностей', (
    t,
  ) async {
    pref('_evening_hour', 0);
    await pumpCard(t);
    await t.tap(find.text('Что сегодня помогло?'));
    await t.pumpAndSettle();
    expect(find.text('10 • Список благодарностей'), findsOneWidget);
    expect(find.text('Что хорошего я заметил'), findsOneWidget);
    await t.enterText(find.byType(TextField).first, 'Тишина утром');
    await t.ensureVisible(find.text('Сохранить и закрыть'));
    await t.pumpAndSettle();
    await t.tap(find.text('Сохранить и закрыть'));
    await t.pumpAndSettle();
    final saved = v.ids('tool:thanks:');
    expect(saved, hasLength(1));
    expect(v.get(saved.first)['Что хорошего я заметил'], 'Тишина утром');
    // Карточка на главной сразу учитывает новую запись.
    expect(find.text('Вы сегодня нашли время для себя.'), findsOneWidget);
  });

  testWidgets('Карточка проходит гайдлайны доступности и крупный шрифт', (
    t,
  ) async {
    pref('_evening_hour', 0);
    final now = DateTime.now();
    v.put('check:${now.microsecondsSinceEpoch}', {
      'Мои чувства': 'Тревога, усталость, злость, грусть, страх, обида, вина',
      '_topics': ['Работа', 'Семья'],
    });
    v.put('favorite:a', {'preview': 'Я достаточно хорош'});
    final handle = t.ensureSemantics();
    await pumpCard(t);
    await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));
    handle.dispose();
    // Крупный шрифт на узком экране: без переполнений.
    await pumpCard(t, size: const Size(320, 640), textScale: 2);
    expect(find.text('Итог дня'), findsOneWidget);
    expect(find.textContaining('Вы отметили:'), findsOneWidget);
  });

  testWidgets(
    'Время показа настраивается, блок включается в настройке главной',
    (t) async {
      t.view.physicalSize = const Size(360, 820);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(const App());
      await t.pumpAndSettle();
      // По умолчанию блок выключен: карточка не появляется сама.
      expect(homeDefault, isNot(contains('evening')));
      expect(homeOrder(), isNot(contains('evening')));
      expect(find.text('Итог дня'), findsNothing);
      await t.scrollUntilVisible(
        find.text('Настроить главный экран'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await t.ensureVisible(find.text('Настроить главный экран'));
      await t.pumpAndSettle();
      await t.tap(find.text('Настроить главный экран'));
      await t.pumpAndSettle();
      final row = find.byKey(const ValueKey('home-evening'));
      await t.scrollUntilVisible(
        row,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.descendant(
          of: row,
          matching: find.text('После 19:00 • изменить время'),
        ),
        findsOneWidget,
      );
      expect(row, findsOneWidget);
      await t.tap(find.descendant(of: row, matching: find.text('Итог дня')));
      await t.pumpAndSettle();
      expect(find.text('Когда показывать'), findsOneWidget);
      await t.tap(find.text('20:00'));
      await t.pumpAndSettle();
      expect(v.get('_evening_hour'), 20);
      await t.tap(find.byType(BackButton).last);
      await t.pumpAndSettle();
      expect(
        find.descendant(
          of: row,
          matching: find.text('После 20:00 • изменить время'),
        ),
        findsOneWidget,
      );
      await t.ensureVisible(
        find.descendant(of: row, matching: find.byType(Switch)),
      );
      await t.pumpAndSettle();
      await t.tap(find.descendant(of: row, matching: find.byType(Switch)));
      await t.pumpAndSettle();
      expect(homeOrder(), contains('evening'));
    },
  );

  test('Показ на главной: eveningOnHome учитывает набор и _home', () {
    // По умолчанию «Итог дня» на главной выключен.
    expect(homeOrder(), isNot(contains('evening')));
    expect(eveningOnHome(), isFalse);
    // Набор «Я новичок» включает блок.
    pref('_home', newcomerHome);
    expect(eveningOnHome(), isTrue);
    // Переключатель добавляет блок в конец и убирает обратно.
    pref('_home', null);
    setHomeBlock('evening', true);
    expect(eveningOnHome(), isTrue);
    expect(homeOrder().last, 'evening');
    setHomeBlock('evening', false);
    expect(eveningOnHome(), isFalse);
    expect(homeOrder(), isNot(contains('evening')));
  });

  testWidgets('Переключатель «Показывать на главной» в настройках «Итог дня»', (
    t,
  ) async {
    await pumpShell(t);
    eveningSettings();
    await t.pumpAndSettle();
    final sw = find.byKey(const ValueKey('evening-home'));
    expect(sw, findsOneWidget);
    expect(find.text('Показывать на главной'), findsOneWidget);
    expect(t.widget<SwitchListTile>(sw).value, isFalse);
    expect(
      find.text(
        'Сейчас карточка на главной выключена. Включите переключатель выше — и она будет появляться после выбранного часа.',
      ),
      findsOneWidget,
    );
    await t.tap(find.descendant(of: sw, matching: find.byType(Switch)));
    await t.pumpAndSettle();
    expect(homeOrder(), contains('evening'));
    expect(homeOrder().last, 'evening');
    expect(t.widget<SwitchListTile>(sw).value, isTrue);
    expect(
      find.text(
        'Карточка появляется на главной после выбранного часа, пока вы её не скроете. Днём её не видно.',
      ),
      findsOneWidget,
    );
    // Час по-прежнему настраивается при включённом показе.
    await t.tap(find.text('21:00'));
    await t.pumpAndSettle();
    expect(v.get('_evening_hour'), 21);
    // Выключаем обратно: блок убирается из _home.
    await t.tap(find.descendant(of: sw, matching: find.byType(Switch)));
    await t.pumpAndSettle();
    expect(eveningOnHome(), isFalse);
    expect(v.get('_home'), isNot(contains('evening')));
  });

  testWidgets('«Данные и доступ»: плитка «Итог дня» ведёт к переключателю', (
    t,
  ) async {
    t.view.physicalSize = const Size(360, 820);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const App());
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Настройки'));
    await t.pumpAndSettle();
    expect(find.text('На главной выключен'), findsOneWidget);
    await t.tap(find.text('Итог дня'));
    await t.pumpAndSettle();
    expect(find.text('Показывать на главной'), findsOneWidget);
    await t.tap(
      find.descendant(
        of: find.byKey(const ValueKey('evening-home')),
        matching: find.byType(Switch),
      ),
    );
    await t.pumpAndSettle();
    expect(eveningOnHome(), isTrue);
    await t.tap(find.byType(BackButton).last);
    await t.pumpAndSettle();
    expect(find.text('На главной после 19:00'), findsOneWidget);
  });

  testWidgets('Настройки «Итог дня»: доступность и крупный шрифт', (t) async {
    final handle = t.ensureSemantics();
    await pumpShell(t);
    eveningSettings();
    await t.pumpAndSettle();
    await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));
    handle.dispose();
    await pumpShell(t, size: const Size(320, 640), textScale: 2);
    eveningSettings();
    await t.pumpAndSettle();
    expect(find.text('Показывать на главной'), findsOneWidget);
    await t.scrollUntilVisible(
      find.text('Прошлые итоги'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await t.pumpAndSettle();
    expect(find.text('Прошлые итоги'), findsOneWidget);
    expect(find.text('Настроить напоминание'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  test('Прошлые итоги: дни с записями, новые сверху, без сегодня и пустых', () {
    final today = DateTime(2026, 12, 27, 20);
    // Сегодняшний день в историю не попадает.
    v.put('check:${stampAt(DateTime(2026, 12, 27, 9))}', {
      'Мои чувства': 'Радость',
    });
    v.put('check:${stampAt(DateTime(2026, 12, 26, 9))}', {
      'Мои чувства': 'Тревога',
    });
    // День с одними метками тоже считается итогом.
    v.put('check:${stampAt(DateTime(2026, 12, 25, 9))}', {
      '_topics': ['Работа'],
    });
    // Пустая запись и битая запись не создают карточек.
    v.put('check:${stampAt(DateTime(2026, 12, 24, 9))}', {
      'Мои чувства': '   ',
    });
    v.put('check:${stampAt(DateTime(2026, 12, 23, 9))}', 'не карта');
    v.put('check:${stampAt(DateTime(2026, 12, 20, 9))}', {
      'Мои чувства': 'Покой',
    });
    final history = eveningHistory(today);
    expect(history, [
      DateTime(2026, 12, 26),
      DateTime(2026, 12, 25),
      DateTime(2026, 12, 20),
    ]);
    expect(daySummary(history.first).feelings, ['Тревога']);
    // История ничего не сохраняет и не добавляет служебных ключей.
    expect(v.rows.keys.where((k) => k.startsWith('_')), isEmpty);
  });

  test('Прошлые итоги: окно в 14 дней, границы, будущее и смена года', () {
    final today = DateTime(2026, 1, 2, 20);
    // 19 декабря — ровно 14 дней назад: ещё в окне.
    v.put('check:${stampAt(DateTime(2025, 12, 19, 9))}', {
      'Мои чувства': 'Старое',
    });
    // 18 декабря — 15 дней назад: уже вне окна.
    v.put('check:${stampAt(DateTime(2025, 12, 18, 9))}', {
      'Мои чувства': 'Слишком старое',
    });
    v.put('check:${stampAt(DateTime(2026, 1, 1, 9))}', {
      'Мои чувства': 'Вчера',
    });
    v.put('check:${stampAt(DateTime(2026, 1, 3, 9))}', {
      'Мои чувства': 'Будущее',
    });
    expect(eveningHistory(today), [
      DateTime(2026, 1, 1),
      DateTime(2025, 12, 19),
    ]);
    expect(eveningHistory(today, days: 1), [DateTime(2026, 1, 1)]);
    expect(eveningHistory(today, days: 0), isEmpty);
    expect(eveningDayLabel(DateTime(2025, 12, 19), today), '19 декабря 2025');
    expect(eveningDayLabel(DateTime(2026, 1, 1), today), '1 января');
  });

  test('Набор «Я новичок» включает «Итог дня», обычный — нет', () {
    expect(newcomerHome, contains('evening'));
    expect(homeDefault, isNot(contains('evening')));
  });

  testWidgets('Прошлые итоги: пустое состояние без оценок', (t) async {
    await pumpShell(t);
    eveningHistoryPage();
    await t.pumpAndSettle();
    expect(find.text('Прошлые итоги'), findsOneWidget);
    expect(find.text('Пока пусто'), findsOneWidget);
    expect(
      find.text('Здесь появятся итоги прошлых дней, когда в них будут записи.'),
      findsOneWidget,
    );
    expect(find.byType(Card), findsNothing);
  });

  testWidgets('Прошлые итоги: карточки прошлых дней без «сегодня»', (t) async {
    final now = DateTime.now();
    final yesterday = DateTime(now.year, now.month, now.day - 1, 12);
    final before = DateTime(now.year, now.month, now.day - 2, 12);
    v.put('check:${stampAt(yesterday)}', {
      'Мои чувства': 'Тревога',
      '_topics': ['Работа'],
    });
    // День без чувств: на прошлой карточке текст не про «сегодня».
    v.put('tool:thanks:${stampAt(before)}', {
      'Что хорошего я заметил': 'Тишина',
    });
    // Сегодняшняя запись в историю не попадает.
    v.put('check:${stampAt(now)}', {'Мои чувства': 'Радость'});
    await pumpShell(t);
    eveningHistoryPage();
    await t.pumpAndSettle();
    expect(find.text(dateLabel(yesterday)), findsOneWidget);
    expect(find.text(dateLabel(before)), findsOneWidget);
    expect(find.text(dateLabel(now)), findsNothing);
    expect(find.text('Вы отметили: Тревога.'), findsOneWidget);
    expect(find.text('Метки: Работа'), findsOneWidget);
    expect(find.text('В этот день вы нашли время для себя.'), findsOneWidget);
    expect(find.text('Вы сегодня нашли время для себя.'), findsNothing);
    expect(find.text('Что сегодня помогло?'), findsNothing);
    expect(find.text('Скрыть до завтра'), findsNothing);
    expect(find.textContaining('Сегодня без записей'), findsNothing);
  });

  testWidgets('Из настроек «Итог дня» открываются прошлые итоги', (t) async {
    final now = DateTime.now();
    final yesterday = DateTime(now.year, now.month, now.day - 1, 12);
    v.put('check:${stampAt(yesterday)}', {'Мои чувства': 'Спокойствие'});
    await pumpShell(t);
    eveningSettings();
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Прошлые итоги'));
    await t.pumpAndSettle();
    await t.tap(find.text('Прошлые итоги'));
    await t.pumpAndSettle();
    expect(find.text('Прошлые итоги'), findsOneWidget);
    expect(find.text('Вы отметили: Спокойствие.'), findsOneWidget);
  });

  testWidgets('Прошлые итоги проходят гайдлайны доступности и крупный шрифт', (
    t,
  ) async {
    final now = DateTime.now();
    final yesterday = DateTime(now.year, now.month, now.day - 1, 12);
    v.put('check:${stampAt(yesterday)}', {
      'Мои чувства': 'Тревога, усталость',
      '_topics': ['Работа', 'Семья'],
    });
    v.put('favorite:a', {'preview': 'Я достаточно хорош'});
    final handle = t.ensureSemantics();
    await pumpShell(t);
    eveningHistoryPage();
    await t.pumpAndSettle();
    await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));
    handle.dispose();
    await pumpShell(t, size: const Size(320, 640), textScale: 2);
    eveningHistoryPage();
    await t.pumpAndSettle();
    expect(find.text('Вы отметили: Тревога, усталость.'), findsOneWidget);
    expect(find.text('«Я достаточно хорош»'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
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
      await t.pageBack();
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
}

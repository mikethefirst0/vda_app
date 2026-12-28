import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

void _setSystemLocale(List<Locale> locales) {
  final d = TestWidgetsFlutterBinding.instance.platformDispatcher;
  d.localeTestValue = locales.first;
  d.localesTestValue = locales;
}

void main() {
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
    unlockGate = null;
    welcomeEnabled = false;
    _setSystemLocale(const [Locale('ru')]);
  });

  tearDown(() {
    _setSystemLocale(const [Locale('ru')]);
    welcomeEnabled = false;
  });

  Future<void> start(
    WidgetTester t, [
    Size size = const Size(420, 3000),
  ]) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(KeyedSubtree(key: UniqueKey(), child: const App()));
    await t.pumpAndSettle();
  }

  Future<void> press(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.pumpAndSettle();
    await t.tap(f);
    await t.pumpAndSettle();
  }

  Future<void> tab(WidgetTester t, String label) async {
    await t.tap(find.text(label));
    await t.pumpAndSettle();
  }

  group('English display helpers for practices', () {
    test('fields, stages, counters and calendar are translated', () {
      v.put('_locale', 'en', history: false);
      expect(fieldLabel('Что мне нужно'), 'What I need');
      expect(fieldLabel('О чём могу попросить'), 'What I can ask for');
      expect(fieldLabel('Чего я испугался?'), 'What am I afraid of?');
      expect(fieldLabel('Где мне нужна свобода?'), L.fieldTeenFreedom);
      expect(fieldLabel('Тёплые слова себе'), L.fieldLoveWords);
      expect(fieldLabel('За что я себе благодарен?'), L.stepEveningQ1);
      expect(fieldLabel('Что произошло'), 'What happened');
      expect(fieldLabel('Что сказал Внутренний Критик'), L.fieldCriticSaid);
      expect(fieldLabel('Что мне сейчас нужно'), 'What I need right now');
      expect(fieldLabel('О чём я хочу попросить'), L.fieldAskFor);
      expect(fieldLabel('Последствия'), L.fieldHurtConsequences);
      expect(fieldLabel('Кому'), L.fieldAmendsTo);
      expect(fieldLabel('Псевдоним'), L.fieldPersonAlias);
      expect(fieldLabel('Родство'), L.fieldEdgeKin);
      expect(fieldLabel('Телефон'), L.fieldPeerPhone);
      expect(fieldLabel('Где я могу выдохнуть?'), L.parentStageQ1);
      expect(fieldLabel('Что я повторю завтра?'), L.parentStageQ16);
      expect(parentStagesL, hasLength(8));
      expect(parentStagesL.first, [
        'A safe place',
        'Where can I breathe out?',
        'What can I change around me right now?',
      ]);
      expect(parentStagesL.last.first, 'Daily care');
      expect(parentStagesL.last.last, L.parentStageQ16);
      expect(daysText(1), '1 day');
      expect(daysText(0), '0 days');
      expect(daysText(5), '5 days');
      expect(monthTitle(1), 'January');
      expect(monthTitle(12), 'December');
      expect(weekdayShort(0), 'Mon');
      expect(weekdayShort(6), 'Sun');
      expect(crisisHints, hasLength(6));
      expect(crisisHints.first, 'Briefly: what happened.');
      expect(crisisHints.last, L.crisisHint6);
      expect(feelingsUi, hasLength(24));
      expect(feelingsUi.first, 'Fear');
      expect(feelingsUi[7], 'Sadness');
      expect(feelingsUi.last, 'Gratitude');
      expect(topicOptionsUi, hasLength(12));
      expect(topicOptionsUi.first, 'Criticism');
      expect(topicOptionsUi.last, 'Money');
      expect(needWords, hasLength(12));
      expect(needWords.first, 'Safety');
      expect(requestPhrases, hasLength(4));
      expect(
        requestPhrases.first,
        'Can you listen to me for five minutes without advice?',
      );
      expect(
        composeRequestText({
          'Мои чувства': 'Fear',
          'Что мне сейчас нужно': 'Rest',
          'О чём я хочу попросить': 'Please stay.',
        }),
        'Right now I feel: Fear. What matters to me: Rest. Please stay.',
      );
      expect(
        composeRequestText({'Мои чувства': 'Fear'}),
        'Right now I feel: Fear.',
      );
      expect(composeRequestText({}), '');
    });

    test('Russian helpers keep the canonical text', () {
      v.put('_locale', 'ru', history: false);
      expect(daysText(1), '1 день');
      expect(daysText(5), '5 дней');
      expect(monthTitle(1), 'Январь');
      expect(weekdayShort(6), 'Вс');
      expect(crisisHints, same(hints));
      expect(feelingsUi, same(feelings));
      expect(topicOptionsUi, same(topicOptions));
      expect(needWords, same(needs));
      expect(requestPhrases, same(requests));
      expect(parentStagesL.first, [
        'Безопасное место',
        'Где я могу выдохнуть?',
        'Что я могу изменить вокруг себя прямо сейчас?',
      ]);
      expect(fieldLabel('Что мне нужно'), 'Что мне нужно');
      expect(fieldLabel('Неизвестное поле'), 'Неизвестное поле');
      expect(
        composeRequestText({
          'Мои чувства': 'Тревога',
          'Что мне сейчас нужно': 'Отдых',
        }),
        'Сейчас я чувствую: Тревога. Мне важно: Отдых.',
      );
      // Storage stays canonical.
      expect(needs, contains('Отдых'));
      expect(requests.first, 'Можешь послушать меня пять минут без советов?');
    });
  });

  group('English Practices tab', () {
    testWidgets('overview and crisis journal are English', (t) async {
      v.put('_locale', 'en', history: false);
      await start(t);
      await tab(t, 'Practices');
      for (final label in [
        'Overview',
        'Journal',
        'Counters',
        'Feelings calendar',
        'Days, feelings and recurring situations',
        'How I am',
        'Crisis entry',
        'How am I right now?',
        'Evening review',
        'Feelings circle and list',
        'Calming cards',
        'Week in review',
        'Inner family',
        'Map of inner parts',
        'Dialogue from the loving parent',
        'Inner child',
        'Inner teen',
        'Loving parent',
        'Inner Critic',
        'Support',
        'My support plan',
        'Companions',
        'Personal notebook',
        'From feeling to request',
        'Reminders',
        'Loving parent journey',
        'A safe place',
        'Where can I breathe out?',
        'Comforting the inner child',
        'Daily care',
        'Step tools',
        'All 12 steps',
        'Prayers and meditations',
        'Daily inventory',
        'Gratitude list',
        'Morning intention',
        'Step 12 • experience and service',
        'Family tree',
        'Resentment inventory',
        'Steps 8 and 9',
      ]) {
        expect(find.text(label), findsWidgets, reason: label);
      }
      for (final ru in [
        'Обзор',
        'Журнал',
        'Счётчики',
        'Календарь чувств',
        'Моё состояние',
        'Внутренняя семья',
        'Поддержка',
        'Путь любящего родителя',
        'Инструменты шагов',
        'Круг и список чувств',
        'Карта внутренних частей',
        'Попутчики',
        'Все 12 шагов',
        'Молитвы и медитации',
        'Семейное дерево',
        'Инвентаризация обид',
        'Шаги 8 и 9',
        'Безопасное место',
        'Где я могу выдохнуть?',
        'Кризисная',
        'Внутренний ребёнок',
      ]) {
        expect(find.text(ru), findsNothing, reason: ru);
      }

      await press(t, find.text('Crisis entry'));
      expect(find.text('Situation'), findsOneWidget);
      expect(find.text('My feelings'), findsOneWidget);
      expect(find.text('Thoughts'), findsOneWidget);
      expect(find.text('Inner Critic'), findsWidgets);
      expect(find.text('What I can do'), findsOneWidget);
      for (final hint in crisisHints) {
        expect(find.text(hint), findsOneWidget, reason: hint);
      }
      expect(find.text('All feelings'), findsOneWidget);
      expect(find.text('Fear'), findsOneWidget);
      expect(find.text('Sadness'), findsOneWidget);
      expect(find.text('Joy'), findsNothing);
      for (final ru in [
        'Ситуация',
        'Мысли',
        'Что можно сделать',
        'Все чувства',
        'Кратко: что произошло.',
      ]) {
        expect(find.text(ru), findsNothing, reason: ru);
      }
      // Tags are localized too and store their text.
      await press(t, find.text('Situation tags'));
      expect(find.text('Optional • for your personal review'), findsOneWidget);
      expect(find.text('Criticism'), findsOneWidget);
      expect(find.text('Money'), findsOneWidget);
      await press(t, find.text('My own tag'));
      expect(find.text('Short tag'), findsOneWidget);
      await press(t, find.text('Cancel'));
      expect(find.text('Критика'), findsNothing);

      // Stored field names stay Russian while the labels are English.
      await t.enterText(find.byType(TextField).first, 'At work');
      await t.pumpAndSettle();
      await press(t, find.text('Save and close'));
      final crId = v.rows.keys.firstWhere((k) => k.startsWith('cr:'));
      expect(v.get(crId)['Ситуация'], 'At work');
      await press(t, find.text('Journal'));
      expect(find.text('Crisis entry'), findsOneWidget);
      expect(find.text('At work'), findsOneWidget);
      expect(find.text('Обзор недели'), findsNothing);
    });

    testWidgets('parent stage opens a localized journal', (t) async {
      v.put('_locale', 'en', history: false);
      await start(t);
      await tab(t, 'Practices');
      await press(t, find.text('A safe place'));
      expect(find.text('A safe place'), findsWidgets);
      expect(find.text('Where can I breathe out?'), findsOneWidget);
      expect(
        find.text('What can I change around me right now?'),
        findsOneWidget,
      );
      expect(find.text('Add to a previous entry'), findsNothing);
      for (final ru in [
        'Где я могу выдохнуть?',
        'Что я могу изменить вокруг себя прямо сейчас?',
      ]) {
        expect(find.text(ru), findsNothing, reason: ru);
      }
      await t.enterText(find.byType(TextField).first, 'On the balcony');
      await t.pumpAndSettle();
      await press(t, find.text('Save and close'));
      final id = v.rows.keys.firstWhere((k) => k.startsWith('parent:0'));
      expect(v.get(id)['Где я могу выдохнуть?'], 'On the balcony');
      await press(t, find.text('Journal'));
      expect(find.text('A safe place'), findsWidgets);
      // The card title is the last occurrence (search, chips, then cards).
      await press(t, find.text('A safe place').last);
      expect(find.text('Where can I breathe out?'), findsOneWidget);
      expect(find.text('On the balcony'), findsOneWidget);
      await t.tap(find.byType(BackButton));
      await t.pumpAndSettle();
      // A new entry offers the previous one to add to.
      await press(t, find.text('Overview'));
      await press(t, find.text('A safe place'));
      expect(find.text('Add to a previous entry'), findsOneWidget);
      expect(find.text('On the balcony'), findsOneWidget);
      expect(find.text('Дополнить прошлую запись'), findsNothing);
      await t.tap(find.byType(BackButton));
      await t.pumpAndSettle();
      await press(t, find.text('Comforting the inner child'));
      expect(find.text('Inner child'), findsWidgets);
      expect(find.text('What upset or scared me?'), findsOneWidget);
      expect(
        find.text('What did I long to hear from an adult?'),
        findsOneWidget,
      );
      expect(find.text('Что меня огорчило или напугало?'), findsNothing);
    });

    testWidgets('request composer is English and keeps stored fields', (
      t,
    ) async {
      v.put('_locale', 'en', history: false);
      await start(t);
      await tab(t, 'Practices');
      await press(t, find.text('From feeling to request'));
      expect(find.text('From feeling to request'), findsWidgets);
      expect(find.text('What I need right now'), findsOneWidget);
      expect(find.text('What I want to ask for'), findsOneWidget);
      expect(find.text('My wording'), findsOneWidget);
      expect(find.text('Pick words or write your own.'), findsOneWidget);
      expect(
        find.text(
          'The text stays in the journal. Nothing is sent automatically.',
        ),
        findsOneWidget,
      );
      for (final ru in [
        'Моя формулировка',
        'Выберите слова или напишите свои.',
        'Одно конкретное действие',
        'О чём я хочу попросить',
        'Сохранить и закрыть',
      ]) {
        expect(find.text(ru), findsNothing, reason: ru);
      }
      expect(find.text('One concrete action'), findsOneWidget);
      await press(t, find.text('Rest').first);
      expect(find.text('What matters to me: Rest.'), findsOneWidget);
      await press(t, find.text('Can you just stay with me?'));
      await t.enterText(find.byType(TextField).first, 'Fear');
      await t.pumpAndSettle();
      expect(
        find.text(
          'Right now I feel: Fear. What matters to me: Rest. '
          'Can you just stay with me?',
        ),
        findsOneWidget,
      );
      await press(t, find.text('Save and close'));
      final id = v.rows.keys.firstWhere((k) => k.startsWith('request:'));
      expect(v.get(id)['Что мне сейчас нужно'], 'Rest');
      expect(v.get(id)['О чём я хочу попросить'], 'Can you just stay with me?');
      await press(t, find.text('Journal'));
      expect(find.text('From feeling to request'), findsWidgets);
    });

    testWidgets('counters are English', (t) async {
      v.put('_locale', 'en', history: false);
      final startDate = DateTime.now().subtract(const Duration(days: 5));
      v.put('date:1000', {
        'name': 'Sobriety',
        'date': startDate.toIso8601String(),
      });
      await start(t);
      await tab(t, 'Practices');
      await press(t, find.text('Counters'));
      for (final label in [
        'Add a counter',
        L.counterNote,
        'Sobriety',
        '5 days',
        'Since ${dayNumber(startDate)}',
      ]) {
        expect(find.text(label), findsWidgets, reason: label);
      }
      for (final ru in [
        'Счётчики',
        'Добавить счётчик',
        'Считаются календарные дни. В день начала счётчик показывает 0.',
        'Подпись',
      ]) {
        expect(find.text(ru), findsNothing, reason: ru);
      }
      await press(t, find.text('Add a counter'));
      expect(find.text('New counter'), findsOneWidget);
      expect(find.text('Label'), findsOneWidget);
      expect(find.text('For example, sobriety'), findsOneWidget);
      expect(find.text('Start date'), findsOneWidget);
      expect(find.text('DD.MM.YYYY'), findsOneWidget);
      await press(t, find.text('Save'));
      expect(find.text('Say what to track'), findsOneWidget);
      await t.enterText(find.byType(TextFormField).first, 'Calm days');
      await press(t, find.text('Save'));
      expect(find.text('New counter'), findsNothing);
      expect(find.text('Calm days'), findsOneWidget);
      expect(find.text('0 days'), findsOneWidget);
      expect(v.ids('date:'), hasLength(2));

      await press(t, find.text('Sobriety'));
      expect(find.text('Edit counter'), findsOneWidget);
      await press(t, find.byTooltip('Delete counter'));
      expect(find.text('Delete this counter?'), findsOneWidget);
      await press(t, find.text('Yes'));
      expect(find.text('Sobriety'), findsNothing);
      expect(v.ids('date:'), hasLength(1));
    });

    testWidgets('journal list, filters and removed entries are English', (
      t,
    ) async {
      v.put('_locale', 'en', history: false);
      final now = DateTime.now().microsecondsSinceEpoch;
      v.put('cr:$now', {'Ситуация': 'At work', 'Мои чувства': 'Fear'});
      v.put('critic:${now + 1}', {'Что произошло': 'An argument'});
      v.put('kid:${now + 2}', {'Чего я испугался?': 'The dark'});
      v.put('kid:${now + 2}', null);
      await start(t);
      await tab(t, 'Practices');
      await press(t, find.text('Journal'));
      expect(find.text('Search entries'), findsOneWidget);
      for (final label in [
        'All',
        'Crisis',
        'Inner Critic',
        'Recently removed',
        L.historyRemovedSub,
        'At work',
        'An argument',
      ]) {
        expect(find.text(label), findsWidgets, reason: label);
      }
      for (final ru in [
        'Поиск по записям',
        'Все',
        'Кризисные',
        'Недавно убранные',
        'Вернуть запись, убранную из списка',
      ]) {
        expect(find.text(ru), findsNothing, reason: ru);
      }
      // Filter by crisis entries only.
      await press(t, find.text('Crisis'));
      expect(find.text('Crisis entry'), findsOneWidget);
      expect(find.text('An argument'), findsNothing);
      // Search works over the localized title.
      await press(t, find.text('All'));
      await t.enterText(find.byType(TextField).first, 'critic');
      await t.pumpAndSettle();
      expect(find.text('An argument'), findsOneWidget);
      expect(find.text('At work'), findsNothing);
      await t.enterText(find.byType(TextField).first, 'nothing-like-this');
      await t.pumpAndSettle();
      expect(find.text('No matching entries'), findsOneWidget);
      expect(find.text('Нет подходящих записей'), findsNothing);
      await t.enterText(find.byType(TextField).first, '');
      await t.pumpAndSettle();

      // Removed entries page.
      await press(t, find.text('Recently removed'));
      expect(find.text('Recently removed'), findsWidgets);
      expect(find.text('Inner child'), findsOneWidget);
      expect(find.textContaining('The dark'), findsOneWidget);
      expect(find.text('Restore'), findsOneWidget);
      await press(t, find.text('Restore'));
      expect(find.text('Entry restored'), findsOneWidget);
      expect(v.get('kid:${now + 2}')['Чего я испугался?'], 'The dark');
      expect(find.text(L.removedEmpty), findsOneWidget);
      expect(
        find.text('Здесь появятся записи, которые вы убрали из списка.'),
        findsNothing,
      );
      await t.tap(find.byType(BackButton));
      await t.pumpAndSettle();
      expect(find.text('Inner child'), findsWidgets);
    });

    testWidgets('empty journal is English', (t) async {
      v.put('_locale', 'en', history: false);
      await start(t);
      await tab(t, 'Practices');
      await press(t, find.text('Journal'));
      expect(find.text('Your entries will appear here'), findsOneWidget);
      expect(find.text('Здесь появятся ваши записи'), findsNothing);
      expect(find.text('Recently removed'), findsNothing);
    });

    testWidgets('feelings calendar and monthly report are English', (t) async {
      v.put('_locale', 'en', history: false);
      final today = DateUtils.dateOnly(DateTime.now());
      final second = today.day >= 2
          ? today.subtract(const Duration(days: 1))
          : DateTime(today.year, today.month, 2);
      final stampNow = DateTime(
        today.year,
        today.month,
        today.day,
        12,
      ).microsecondsSinceEpoch;
      final stampSecond = DateTime(
        second.year,
        second.month,
        second.day,
        12,
      ).microsecondsSinceEpoch;
      v.put('check:$stampNow', {
        'Мои чувства': 'Fear, Sadness',
        '_topics': ['Work'],
      });
      v.put('cr:$stampSecond', {'Мои чувства': 'Fear'});
      await start(t);
      await tab(t, 'Practices');
      await press(t, find.text('Feelings calendar'));
      expect(find.text('My observations'), findsWidgets);
      expect(
        find.text('${monthTitle(today.month)} ${today.year}'),
        findsOneWidget,
      );
      expect(find.byTooltip('Previous month'), findsOneWidget);
      expect(find.byTooltip('Next month'), findsOneWidget);
      for (final w in ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']) {
        expect(find.text(w), findsOneWidget, reason: w);
      }
      expect(find.text('Calendar'), findsOneWidget);
      expect(find.text('For the month'), findsOneWidget);
      expect(find.text('To today'), findsOneWidget);
      expect(find.text('Mark feelings'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp(r'entries: 1')), findsWidgets);
      expect(find.text(dateText(today)), findsOneWidget);
      expect(find.text('How am I right now?'), findsWidgets);
      expect(find.text('Crisis entry'), findsNothing);
      for (final ru in [
        'Мои наблюдения',
        'Прошлый месяц',
        'Следующий месяц',
        'За месяц',
        'К сегодня',
        'Отметить чувства',
        'Календарь',
        'Пн',
        'Как я сейчас?',
      ]) {
        expect(find.text(ru), findsNothing, reason: ru);
      }
      await press(t, find.text('What the dots mean'));
      expect(find.text(L.calendarDotsNote), findsOneWidget);

      await press(t, find.text('For the month'));
      expect(find.text('Entries: 2 • days: 2'), findsOneWidget);
      expect(find.text(L.calendarReportNote), findsOneWidget);
      expect(find.text('Situations and triggers'), findsOneWidget);
      expect(find.text('Feelings'), findsWidgets);
      expect(find.text('Work'), findsOneWidget);
      expect(find.text('1 of 2'), findsWidgets);
      expect(find.text('2 of 2'), findsOneWidget);
      expect(find.text('Записей: 2 • дней: 2'), findsNothing);
      expect(find.text('1 из 2'), findsNothing);
      // Expanding a row shows the localized entry title.
      await press(t, find.text('Work'));
      expect(find.text('How am I right now?'), findsWidgets);
      await press(t, find.text('Calendar'));

      // A past day shows its own localized entry.
      if (second.isBefore(today)) {
        await press(t, find.byKey(ValueKey('calendar-${second.day}')));
        expect(find.text(dateText(second)), findsOneWidget);
        expect(find.text('Crisis entry'), findsOneWidget);
        await press(t, find.text('To today'));
        expect(find.text(dateText(today)), findsOneWidget);
      }

      // Previous month is shown in English and is empty.
      await press(t, find.byTooltip('Previous month'));
      final prev = DateTime(today.year, today.month - 1);
      expect(
        find.text('${monthTitle(prev.month)} ${prev.year}'),
        findsOneWidget,
      );
      expect(find.text('No entries for this day.'), findsOneWidget);
      expect(find.text('На этот день записей нет.'), findsNothing);
    });

    testWidgets('calendar report empty states are English', (t) async {
      v.put('_locale', 'en', history: false);
      await start(t);
      await tab(t, 'Practices');
      await press(t, find.text('Feelings calendar'));
      await press(t, find.text('For the month'));
      expect(find.text('Entries: 0 • days: 0'), findsOneWidget);
      expect(find.text(L.calendarSituationsEmpty), findsOneWidget);
      expect(find.text(L.calendarFeelingsEmpty), findsOneWidget);
      expect(
        find.text(
          'Добавьте метки в кризисной, самопроверке или дневнике Критика.',
        ),
        findsNothing,
      );
    });

    testWidgets('Russian Practices tab keeps its text', (t) async {
      await start(t);
      await tab(t, 'Практики');
      for (final label in [
        'Обзор',
        'Журнал',
        'Счётчики',
        'Календарь чувств',
        'Моё состояние',
        'Внутренняя семья',
        'Поддержка',
        'Путь любящего родителя',
        'Инструменты шагов',
        'Круг и список чувств',
        'Все 12 шагов',
        'Семейное дерево',
        'Шаги 8 и 9',
        'Безопасное место',
      ]) {
        expect(find.text(label), findsWidgets, reason: label);
      }
      await press(t, find.text('Счётчики'));
      expect(find.text('Добавить счётчик'), findsOneWidget);
      expect(find.text('Счётчики'), findsOneWidget);
    });
  });
}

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

  group('English display helpers for steps', () {
    test('parts, search groups, fields and step lists are translated', () {
      v.put('_locale', 'en', history: false);
      expect(partLabel('Внутренний ребёнок'), 'Inner child');
      expect(partLabel('Внутренний подросток'), 'Inner teen');
      expect(partLabel('Внутренний Критик'), 'Inner Critic');
      expect(partLabel('Любящий родитель'), 'Loving parent');
      expect(partLabel('Контролёр'), 'Контролёр');
      expect(searchGroupLabel('Записи'), 'Entries');
      expect(searchGroupLabel('Цитаты и заметки'), 'Quotes and notes');
      expect(searchGroupLabel('Преамбулы'), 'Preambles');
      expect(searchGroupLabel('Книги'), 'Books');
      expect(searchGroupLabel('Другое'), 'Другое');
      expect(fieldLabel('Ответ'), 'Answer');
      expect(fieldLabel('Запись'), 'Entry');
      expect(fieldLabel('Мои чувства'), 'My feelings');
      expect(fieldLabel('Внутренний Критик'), 'Inner Critic');
      expect(fieldLabel('Любящий родитель'), 'Loving parent');
      expect(fieldLabel('Что можно сделать'), 'What I can do');
      expect(fieldLabel('Заметка'), 'Note');
      expect(fieldLabel('Что повторялось'), L.fieldReviewRepeated);
      expect(fieldLabel('Что беру в следующую'), L.fieldWeekNoteNext);
      expect(fieldLabel('Когда появляется'), L.fieldPartWhen);
      expect(fieldLabel('Что откликнулось'), L.meetingAfterResonated);
      expect(fieldLabel('Неизвестное поле'), 'Неизвестное поле');
      expect(weekdays, ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']);
      expect(calmCards, hasLength(8));
      expect(calmCards.first.$1, 'Exhale longer than inhale');
      expect(calmCards.first.$2, L.calmBreathBody);
      expect(parentOpeners.first, L.partsOpener1);
      expect(prompts, hasLength(12));
      expect(prompts.first, 'What can I no longer control?');
      expect(parentQuestions, hasLength(8));
      expect(parentQuestions.first, hasLength(6));
      expect(parentQuestions.first.first, L.parentQ1);
      expect(parentQuestions.last.last, L.parentQ48);
      expect(stepExercises.keys, hasLength(17));
      expect(stepExercises['review']!.$2, 'Daily inventory');
      expect(stepExercises['review']!.$3[1], 'My feelings');
      expect(stepExercises['fear']!.$2, 'Fear inventory');
      // Stored values keep the Russian canonical field names.
      expect(partFields, contains('Когда появляется'));
      expect(searchGroups, contains('Записи'));
      expect(weekNote, ['Что я понял за эту неделю', 'Что беру в следующую']);
      expect(parentVoice, 'Любящий родитель');
      expect(reviewFields.first, 'Что повторялось');
      expect(practiceTitleLabel('Кризисная'), 'Crisis entry');
      expect(practiceTitleLabel('Безопасное место'), 'A safe place');
      expect(practiceTitleLabel('Неизвестная тема'), 'Неизвестная тема');
      expect(entryTitleLabel('meeting:1'), 'Meeting note');
      expect(entryTitleLabel('tool:review'), 'Daily inventory');
      expect(entryTitleLabel('parent:0'), 'A safe place');
    });
  });

  group('English Steps tab', () {
    testWidgets('empty step shows English prompt, tools and materials', (
      t,
    ) async {
      v.put('_locale', 'en', history: false);
      await start(t);
      await tab(t, 'Steps');
      for (final label in [
        'Yellow Workbook',
        'Loving parent',
        'Step 1',
        'What can I no longer control?',
        'For reflection • original prompt',
        'My answer',
        'Add my own question',
        'Step 1 tools',
        'Step materials',
        'Set up questions',
        'First round',
      ]) {
        expect(find.text(label), findsWidgets, reason: label);
      }
      for (final ru in [
        'Настроить вопросы',
        'Материалы по шагу',
        'Добавить свой вопрос',
        'Инструменты шага 1',
        'Шаг 1',
        'Первый круг',
      ]) {
        expect(find.text(ru), findsNothing, reason: ru);
      }
      await press(t, find.text('Set up questions'));
      for (final label in [
        'Week plan',
        'Split the Yellow Workbook items',
        'Add a question manually',
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      expect(find.text('План недель'), findsNothing);
      // Asking for manual input uses the English prompt.
      await press(t, find.text('Add a question manually'));
      expect(find.text('Text of the item'), findsOneWidget);
      await press(t, find.text('Cancel'));
      await press(t, find.text('Step materials'));
      expect(find.text('Big Red Book'), findsOneWidget);
      expect(find.text('Yellow Workbook'), findsWidgets);
      expect(find.text('Большая красная книга'), findsNothing);
    });

    testWidgets('week plan, answers summary and menu are English', (t) async {
      v.put('_locale', 'en', history: false);
      pref('pool:first:1', [
        for (int i = 1; i <= 4; i++) {'key': 'q$i', 'text': 'Question $i'},
      ]);
      await start(t);
      await tab(t, 'Steps');
      expect(find.text('Week 1 of 2'), findsOneWidget);
      expect(find.text('Answers: 0 of 3 • 0 of 4 overall'), findsOneWidget);
      expect(find.text('Plan'), findsOneWidget);
      await press(t, find.text('Plan'));
      expect(find.text('Week plan • Step 1'), findsOneWidget);
      for (final label in [
        'Shuffle',
        'In order',
        'Question',
        '3 per week',
        'Week 1 • current',
        'Week 2',
        'Open',
        L.weeksPlanHint,
      ]) {
        expect(find.text(label), findsWidgets, reason: label);
      }
      expect(find.byTooltip('Questions per week'), findsOneWidget);
      for (final ru in [
        'Перемешать',
        'По порядку',
        'Неделя 1 • текущая',
        'Открыть',
        'Вопросов в неделе',
        'По 3 в неделе',
      ]) {
        expect(find.text(ru), findsNothing, reason: ru);
      }
      await t.tap(find.byTooltip('Question actions').first);
      await t.pumpAndSettle();
      for (final label in [
        'To week 2',
        'To a new week',
        'Edit text',
        'Remove',
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      expect(find.text('Изменить текст'), findsNothing);
      await press(t, find.text('Remove'));
      expect(find.text('Question 1'), findsNothing);
      expect(find.byType(ActionChip), findsWidgets);
      await press(t, find.text('Undo'));
      expect(find.text('Question 1'), findsOneWidget);
      await press(t, find.text('Shuffle'));
      expect(find.text('Unanswered questions shuffled'), findsOneWidget);
      expect(find.text('Вопросы без ответа перемешаны'), findsNothing);
    });

    testWidgets('step 12 tools page is English', (t) async {
      v.put('_locale', 'en', history: false);
      v.put('_step', 12);
      await start(t);
      await tab(t, 'Steps');
      await press(t, find.text('Step 12 tools'));
      expect(find.text('Step 12 • tools'), findsOneWidget);
      for (final label in [
        'How to pass on experience',
        L.kit12ShareText,
        L.kit12GroupText,
        'What you can do for the group',
        'Where the boundary lies',
        L.kit12BoundsText,
        'Original practices',
        'Sharing experience',
        'My service',
        'Principles in daily life',
        'Sample meeting format',
        'Reading',
        '12 Steps',
      ]) {
        expect(find.text(label), findsWidgets, reason: label);
      }
      for (final ru in [
        'Шаг 12 • инструменты',
        'Авторские практики',
        'Поделиться опытом',
        'Моё служение',
        '12 Шагов',
      ]) {
        expect(find.text(ru), findsNothing, reason: ru);
      }
    });
  });

  group('English Today tools', () {
    testWidgets('calming cards deck is English', (t) async {
      v.put('_locale', 'en', history: false);
      await start(t);
      await press(t, find.text(L.homeBlockCalm));
      expect(find.text(L.calmBreathTitle), findsOneWidget);
      expect(find.text(L.calmBreathBody), findsOneWidget);
      expect(find.text('1 of ${calmCards.length}'), findsOneWidget);
      expect(find.byTooltip('Previous card'), findsOneWidget);
      expect(find.byTooltip('Next card'), findsOneWidget);
      expect(find.text(L.homeBlockQuiet), findsWidgets);
      expect(find.text('Fellows'), findsOneWidget);
      expect(find.text('My own card'), findsOneWidget);
      expect(find.text(L.calmFooter), findsOneWidget);
      expect(find.text('Самоуспокоение'), findsNothing);
      expect(find.text('Своя карточка'), findsNothing);
      await press(t, find.text('My own card'));
      expect(find.text(L.calmOwnPrompt), findsOneWidget);
      await t.enterText(find.byType(TextFormField), 'Hug the cat');
      await press(t, find.text('Done'));
      expect(v.get('calm'), ['Hug the cat']);
      expect(find.text('Hug the cat'), findsOneWidget);
      expect(find.text('1 of ${calmCards.length + 1}'), findsOneWidget);
      await press(t, find.text('Remove'));
      expect(find.text(L.calmRemoveConfirm), findsOneWidget);
      await press(t, find.text('Yes'));
      expect(v.get('calm'), isEmpty);
    });

    testWidgets('week review page is English', (t) async {
      v.put('_locale', 'en', history: false);
      final now = DateTime.now();
      v.put('cr:${now.microsecondsSinceEpoch}', {'Мои чувства': 'Тревога'});
      await start(t);
      await press(t, find.text(L.homeBlockWeek));
      final weekStartDay = weekStart(now);
      expect(find.text(L.reviewTitle), findsWidgets);
      expect(
        find.text('Entries: 1 • days with entries: 1 of 7 • step answers: 0'),
        findsOneWidget,
      );
      expect(find.text('Feelings'), findsOneWidget);
      expect(find.text('${L.feeling7} • 1'), findsOneWidget);
      expect(find.text('Тревога • 1'), findsNothing);
      expect(find.text('Crisis entry • 1'), findsOneWidget);
      expect(find.text('Кризисная • 1'), findsNothing);
      expect(find.text(weekLabel(weekStartDay)), findsOneWidget);
      expect(find.text('What I notice'), findsOneWidget);
      expect(find.text('Feelings calendar'), findsOneWidget);
      expect(find.byTooltip('Previous week'), findsOneWidget);
      expect(find.byTooltip('Next week'), findsOneWidget);
      expect(find.text('Обзор недели'), findsNothing);
      expect(find.text('Календарь чувств'), findsNothing);
      await press(t, find.text('What I notice'));
      expect(
        find.text('${L.reviewTitle} • ${weekLabel(weekStartDay)}'),
        findsOneWidget,
      );
      expect(find.text('What kept coming up'), findsWidgets);
      expect(find.text('Что повторялось'), findsNothing);
      await t.tap(find.byType(BackButton));
      await t.pumpAndSettle();
      await press(t, find.byTooltip('Previous week'));
      expect(find.text(L.reviewEmpty), findsOneWidget);
      expect(find.text('Предыдущая неделя'), findsNothing);
    });

    testWidgets('inner parts map and dialogue are English', (t) async {
      v.put('_locale', 'en', history: false);
      await start(t);
      v.put('_home', [...homeDefault, 'parts'], history: false);
      await start(t);
      await press(t, find.text(L.homeBlockParts));
      expect(find.text(L.partsTitle), findsWidgets);
      expect(find.text(L.partsIntro), findsOneWidget);
      expect(find.text('Inner child'), findsOneWidget);
      expect(find.text('Inner teen'), findsOneWidget);
      expect(find.text('Inner Critic'), findsOneWidget);
      expect(find.text('Loving parent'), findsOneWidget);
      expect(find.text('Add a part'), findsOneWidget);
      expect(find.text('For example: Controller, Rescuer'), findsOneWidget);
      expect(find.text('Внутренние части'), findsNothing);
      expect(find.text('Внутренний ребёнок'), findsNothing);
      await press(t, find.byKey(const ValueKey('part-kid')));
      expect(find.text('Inner child'), findsWidgets);
      expect(find.text('About this part'), findsOneWidget);
      expect(find.text('Questions to write on'), findsOneWidget);
      expect(find.text('Today'), findsWidgets);
      expect(find.byTooltip('Add a line'), findsOneWidget);
      expect(find.text('Speaking: Loving parent'), findsOneWidget);
      expect(find.text('О части'), findsNothing);
      expect(find.text('Говорит: Любящий родитель'), findsNothing);
      await press(t, find.byType(ActionChip).first);
      expect(find.text(L.partsOpener1), findsWidgets);
      expect(find.text('Speaking: Inner child'), findsOneWidget);
    });

    testWidgets('global search page and groups are English', (t) async {
      v.put('_locale', 'en', history: false);
      pref('meeting:${uid()}', {'Заметка': 'Мысль про опору'});
      await start(t);
      await t.tap(find.byTooltip('Search'));
      await t.pumpAndSettle();
      expect(find.text(L.searchHint), findsOneWidget);
      expect(find.text(L.searchPrompt), findsOneWidget);
      expect(find.text('Поиск'), findsNothing);
      await t.enterText(find.byType(TextField), 'опор');
      await t.pump(const Duration(milliseconds: 300));
      await t.pumpAndSettle();
      expect(find.text('Entries'), findsOneWidget);
      expect(find.text('Записи'), findsNothing);
      expect(find.text('Meeting note'), findsOneWidget);
      expect(find.text('Заметка с группы'), findsNothing);
      expect(find.textContaining('Мысль про опору'), findsOneWidget);
      await t.enterText(find.byType(TextField), 'неттакого');
      await t.pump(const Duration(milliseconds: 300));
      await t.pumpAndSettle();
      expect(find.text('Nothing found'), findsOneWidget);
      expect(find.text('Ничего не найдено'), findsNothing);
    });
  });
}

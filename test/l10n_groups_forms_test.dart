import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

/// Storage keys keep the Russian date label, so tests build the same keys.
const _ruMonths = [
  'января',
  'февраля',
  'марта',
  'апреля',
  'мая',
  'июня',
  'июля',
  'августа',
  'сентября',
  'октября',
  'ноября',
  'декабря',
];

String _ruDate(DateTime d) => '${d.day} ${_ruMonths[d.month - 1]}';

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
    meetingTimer.setBubbleEnabled(true);
    meetingTimer.reset(180);
    pref('_timer_bubble', true);
    pref('_timer_notify', false);
    pref('_timer_vibrate', false);
  });

  tearDown(() {
    _setSystemLocale(const [Locale('ru')]);
    welcomeEnabled = false;
    meetingTimer.setBubbleEnabled(true);
    meetingTimer.reset(180);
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

  Future<void> back(WidgetTester t) async {
    await t.tap(find.byType(BackButton).last);
    await t.pumpAndSettle();
  }

  void noText(Iterable<String> words) {
    for (final ru in words) {
      expect(find.text(ru), findsNothing, reason: ru);
    }
  }

  group('English display helpers for groups and forms', () {
    test('feelings, tags, reader titles and field labels are English', () {
      v.put('_locale', 'en', history: false);
      final cyr = RegExp(r'[А-Яа-яЁё]');
      expect(feelingWordLabel('Страх'), 'Fear');
      expect(feelingWordLabel('Стыд'), 'Shame');
      expect(feelingWordLabel('Благодарность'), 'Gratitude');
      expect(feelingWordLabel('Настороженность'), 'Wariness');
      expect(feelingWordLabel('Стыд за себя'), 'Shame at myself');
      expect(
        feelingWordLabel('Не знаю, что чувствую'),
        "I don't know what I feel",
      );
      expect(feelingWordLabel('Усталость'), 'Fatigue');
      expect(feelingWordLabel('Оцепенение'), 'Numbness');
      expect(feelingWordLabel('Sunset'), 'Sunset');
      expect(feelingFamilies, hasLength(8));
      for (final entry in feelingFamilies.entries) {
        final family = feelingWordLabel(entry.key);
        expect(family, isNot(entry.key), reason: entry.key);
        expect(cyr.hasMatch(family), isFalse, reason: entry.key);
        for (final word in entry.value) {
          final label = feelingWordLabel(word);
          expect(label, isNot(word), reason: word);
          expect(cyr.hasMatch(label), isFalse, reason: word);
        }
      }
      // Stored values keep the canonical Russian words.
      expect(meetingTagOptions.first, 'Шаг');
      expect(meetingTagOptionsUi, [
        'Step',
        'Tradition',
        'Experience',
        'Feelings',
        'Question',
        'Gratitude',
        'Service',
        'Sponsor',
      ]);
      expect(meetingNoteFields, ['Заметка', 'Группа']);
      const titles = {
        '12steps': '12 Steps',
        '12traditions': '12 Traditions',
        'promises': '12 Promises',
        'the_solution': 'The Solution • loving parent',
        'laundry_list': '14 characteristics',
        'flip-side-luandry-list': 'The flip side',
        'other-list': 'The other list',
        'flip-side-other-list': 'Flip side of the other list',
        'the_problem': 'The Problem',
        'aca-serenity-prayer': 'The Serenity Prayer',
        'sample-meeting-format': 'Official preamble',
        'pairs': '14 traits in pairs',
        'unknown': '14 traits in pairs',
      };
      for (final e in titles.entries) {
        expect(groupTitleLabel(e.key), e.value, reason: e.key);
      }
      for (final key in groupTitles.keys) {
        expect(cyr.hasMatch(groupTitleLabel(key)), isFalse, reason: key);
      }
      const labels = {
        'Заметка': 'Note',
        'Группа': 'Group',
        'Ситуация': 'Situation',
        'Мои чувства': 'My feelings',
        'Кто': 'Who',
        'Последствия': 'Consequences',
        'Что мне было нужно': 'What I needed',
        'Мои границы': 'My boundaries',
        'Кому': 'To whom',
        'Какой ущерб причинил я': 'What harm I caused',
        'Готовность': 'Willingness',
        'Риски для меня и других': 'Risks to me and others',
        'Безопасный способ или отказ от контакта': 'A safe way, or no contact',
        'Что сделано': 'What was done',
        'Результат': 'Result',
        'Псевдоним': 'Alias',
        'Поколение': 'Generation',
        'Роль': 'Role',
        'Повторяющиеся модели': 'Repeating patterns',
        'Сильные стороны': 'Strengths',
        'Наблюдения': 'Observations',
        'Родство': 'Relationship',
        'Близость, конфликт, контакт': 'Closeness, conflict, contact',
        'Как я замечаю, что мне трудно': 'How I notice things are hard',
        'Что помогает мне вернуться в настоящее':
            'What helps me come back to the present',
        'Куда я могу перейти, чтобы быть в безопасности':
            'Where I can go to be safe',
        'Какие слова мне важно услышать': 'What words I need to hear',
        'Мой следующий небольшой шаг': 'My next small step',
        'Имя или псевдоним': 'Name or alias',
        'Телефон': 'Phone',
        'Когда можно связаться': 'When to reach out',
        'О чём можно попросить': 'What I can ask for',
        'Что откликнулось': 'What resonated',
        'Что попробую сегодня': 'What I will try today',
        'Что я заметил': 'What I noticed',
        'Что мне сейчас нужно': 'What I need right now',
        'О чём я хочу попросить': 'What I want to ask for',
      };
      for (final e in labels.entries) {
        expect(fieldLabel(e.key), e.value, reason: e.key);
      }
      for (final f in [
        ...personFields,
        ...supportFields,
        ...peerFields,
        ...requestFields,
        ...meetingNoteFields,
      ]) {
        final label = fieldLabel(f);
        expect(label, isNot(f), reason: f);
        expect(cyr.hasMatch(label), isFalse, reason: f);
      }
      final day = DateTime(2026, 12, 27);
      expect(dateText(day), '27 December');
      expect(_ruDate(day), '27 декабря');
      expect(feedLabel('ВДА'), 'ВДА readings (Russian)');
      expect(feedLabel('Внутренний ребёнок'), 'Inner child (Russian)');
      expect(feedLabel('Мой EPUB'), 'My EPUB');
      expect(
        preambleExportText({'title': 'Our preamble', 'text': 'One\nTwo'}),
        'Our preamble\n\nOne\n\nTwo\n',
      );
      expect(preambleFileName(''), 'Preamble.txt');
      expect(preambleFileName('Our preamble'), 'Our preamble.txt');
      expect(preambleSourceLabel('docx'), 'from DOCX');
      expect(preambleSourceLabel('odt'), 'from ODT');
      expect(preambleSourceLabel('clipboard'), 'from the clipboard');
      expect(preambleSourceLabel('manual'), 'own');
      expect(traitWords(0), traitRowsEn[0]);
      expect(traitWords(0), isNot(traitRows[0]));
      expect(durationLabel(60), '1 min');
      expect(durationLabel(150), '2:30');
      expect(durationLabel(180), '3 min');
      expect(durationLabel(210), '3:30');
      expect(durationLabel(240), '4 min');
      expect(durationLabel(300), '5 min');
    });

    test('Russian helpers keep the canonical text', () {
      v.put('_locale', 'ru', history: false);
      expect(feelingWordLabel('Страх'), 'Страх');
      expect(meetingTagOptionsUi, same(meetingTagOptions));
      for (final key in groupTitles.keys) {
        expect(groupTitleLabel(key), groupTitles[key], reason: key);
      }
      expect(groupTitleLabel('pairs'), '14 черт попарно');
      expect(groupTitleLabel('unknown'), '14 черт попарно');
      expect(fieldLabel('Группа'), 'Группа');
      expect(fieldLabel('Кто'), 'Кто');
      expect(fieldLabel('Заметка'), 'Заметка');
      final day = DateTime(2026, 12, 27);
      expect(dateText(day), '27 декабря');
      expect(_ruDate(day), '27 декабря');
      expect(feedLabel('ВДА'), 'ВДА');
      expect(preambleFileName(''), 'Преамбула.txt');
      expect(preambleSourceLabel('clipboard'), 'из буфера обмена');
      expect(traitWords(0), traitRows[0]);
      expect(durationLabel(180), '3 мин');
    });
  });

  testWidgets('Groups tab shows English ACA links and participant tools', (
    t,
  ) async {
    v.put('_locale', 'en', history: false);
    await start(t);
    await tab(t, 'Groups');
    expect(find.byTooltip('Personal notebook'), findsOneWidget);
    for (final s in [
      L.groupsEnNote,
      'ACA readings in English',
      'The Problem',
      'A description of the family disease',
      'The Solution',
      'What recovery offers',
      'The Laundry List',
      '14 traits of an adult child',
      'The Twelve Steps',
      'The program of recovery',
      'The Twelve Traditions',
      'How groups and the fellowship work together',
      'The Promises',
      'What the program promises',
      'The Serenity Prayer',
      'A prayer often read at meetings',
      'ACA Readings',
      'All meeting readings in one place',
      'Find a meeting',
      'Meeting search',
      'In-person and online meetings worldwide',
      'Daily Meditations',
      'The official daily reader on adultchildren.org',
      'Free literature',
      'Official pamphlets and readings in several languages',
      'For participants',
      'Timer',
      'Minute of silence and sharing',
      'Feelings list',
      'Personal notebook',
      'Meeting notes, tags and thoughts saved as quotes',
      L.groupsEnToolsNote,
    ]) {
      expect(find.text(s), findsWidgets, reason: s);
    }
    noText([
      'Найти группу',
      '12 Шагов',
      'Проблема',
      '14 характерных особенностей',
      'Молитва о душевном покое',
      'Официальная преамбула',
      'Тексты ACA на английском',
      'Таймер',
      'Список чувств',
      'Личный блокнот',
      'Раздел для участников',
      'Поиск собраний',
    ]);
  });

  testWidgets('Sharing timer is English and keeps working', (t) async {
    v.put('_locale', 'en', history: false);
    await start(t);
    await tab(t, 'Groups');
    await press(t, find.text('Timer'));
    expect(find.text('Silent, no vibration.'), findsOneWidget);
    expect(find.text('03:00'), findsOneWidget);
    for (final s in [
      '1 min',
      '2:30',
      '3 min',
      '3:30',
      '4 min',
      '5 min',
      '+30 s',
      '+10 s',
      '−10 s',
      '−30 s',
      'Time to share',
      'Start',
      'Reset',
      'Floating bubble',
      'In the app • stays after leaving the timer screen',
      'Vibrate at the end',
      'Only on this device, no sound',
      'Bubble controls',
      L.tmrBubbleControlsSub,
      L.tmrDesktopNote,
    ]) {
      expect(find.text(s), findsOneWidget, reason: s);
    }
    expect(find.text('Pause'), findsNothing);
    expect(find.text('Next speaker'), findsNothing);
    expect(find.text('Notifications'), findsNothing);
    expect(find.text('Allow display over other apps'), findsNothing);
    noText([
      'Таймер',
      'Без звука и вибрации.',
      'Время для высказывания',
      'Начать',
      'Сбросить',
      'Плавающий кружок',
      'Вибрация в конце',
      'Управление кружком',
      '1 мин',
      '+30 с',
      '−30 с',
      'Пауза',
      'Минута молчания',
      'Уведомления',
      'Разрешить поверх других приложений',
    ]);

    // A one-minute meeting silence keeps its own status line.
    await press(t, find.text('1 min'));
    expect(find.text('01:00'), findsOneWidget);
    expect(find.text('Minute of silence'), findsOneWidget);
    noText(['Минута молчания', '1 мин']);
    expect(meetingTimer.total, 60);

    await press(t, find.text('Start'));
    expect(meetingTimer.running, isTrue);
    expect(find.text('Pause'), findsOneWidget);
    expect(find.text('Next speaker'), findsOneWidget);
    expect(find.text('Start'), findsNothing);
    noText(['Пауза', 'Начать', 'Следующий выступающий']);

    await press(t, find.text('Pause'));
    expect(meetingTimer.running, isFalse);
    expect(find.text('Resume'), findsOneWidget);
    expect(find.text('Pause'), findsNothing);
    noText(['Продолжить', 'Пауза']);

    await press(t, find.text('Reset'));
    expect(find.text('Start'), findsOneWidget);
    expect(find.text('Resume'), findsNothing);
    expect(find.text('Next speaker'), findsNothing);
    expect(meetingTimer.running, isFalse);
    expect(meetingTimer.started, isFalse);
    expect(find.text('01:00'), findsOneWidget);
  });

  testWidgets('Feelings list is English and keeps canonical words', (t) async {
    v.put('_locale', 'en', history: false);
    await start(t);
    await tab(t, 'Groups');
    await press(t, find.text('Feelings list'));
    expect(find.text('Wheel'), findsOneWidget);
    expect(find.text('Branches'), findsOneWidget);
    expect(find.text('Search'), findsOneWidget);
    expect(find.text('My own feeling'), findsOneWidget);
    expect(find.text('Tap a petal to open its feelings.'), findsOneWidget);
    expect(find.text('Fear: details'), findsOneWidget);
    for (final s in [
      'Fear',
      'Anger',
      'Sadness',
      'Shame',
      'Dislike',
      'Peace',
      'Warmth',
      'Joy',
      'Wariness',
      'Anxiety',
      'Helplessness',
      'Panic',
      'Fatigue',
      'Numbness',
      "I don't know what I feel",
      L.feelTip,
    ]) {
      expect(find.text(s), findsWidgets, reason: s);
    }
    noText([
      'Круг',
      'Ветви',
      'Поиск',
      'Своё чувство',
      'Страх: подробнее',
      'Нажмите на лепесток: откроются его чувства.',
      'Это подсказки, а не оценка. Можно испытывать несколько чувств одновременно.',
      'Выбранные чувства',
      'Очистить выбранные',
      'Подобрать потребность и просьбу',
      'Добавить в запись • 0',
      'Найти чувство',
      'Нет совпадений',
      'Отмечайте чувства — они появятся крупными буквами сверху и сохранятся.',
    ]);

    // Petal -> family details.
    await press(t, find.text('Shame').first);
    expect(find.text('Shame: details'), findsOneWidget);
    expect(find.text('Embarrassment'), findsOneWidget);
    expect(find.text('Shame at myself'), findsOneWidget);
    expect(find.text('Стыд: подробнее'), findsNothing);

    // Chips store canonical Russian words and show large English labels.
    await press(t, find.widgetWithText(FilterChip, 'Guilt'));
    expect(find.text('Selected feelings'), findsOneWidget);
    expect(find.byTooltip('Clear selected'), findsOneWidget);
    expect(find.text('Find a need and a request'), findsOneWidget);
    expect(v.get('_chosenFeelings'), ['Вина']);
    final chip = t.widget<InputChip>(find.widgetWithText(InputChip, 'Guilt'));
    final chipText = chip.label as Text;
    expect(chipText.style?.fontSize, 22);
    expect(chipText.style?.fontWeight, FontWeight.w700);
    noText(['Вина', 'Выбранные чувства', 'Очистить выбранные']);

    // A custom feeling is stored as typed.
    await press(t, find.text('My own feeling'));
    await t.enterText(find.byType(TextFormField).last, 'Sunset');
    await t.pumpAndSettle();
    await press(t, find.text('Done'));
    expect(find.widgetWithText(InputChip, 'Sunset'), findsOneWidget);
    expect(v.get('_chosenFeelings'), ['Вина', 'Sunset']);

    // From feeling to request.
    await press(t, find.text('Find a need and a request'));
    expect(find.text('From feeling to request'), findsWidgets);
    expect(find.text('My feelings'), findsOneWidget);
    expect(find.text('Guilt, Sunset'), findsOneWidget);
    expect(find.text('What I need right now'), findsOneWidget);
    expect(find.text('What I want to ask for'), findsOneWidget);
    expect(find.text('One concrete action'), findsOneWidget);
    expect(find.text('My wording'), findsOneWidget);
    expect(find.text(L.editRequestNote), findsOneWidget);
    noText([
      'От чувства к просьбе',
      'Мои чувства',
      'Что мне сейчас нужно',
      'О чём я хочу попросить',
      'Моя формулировка',
      'Выберите слова или напишите свои.',
      'Одно конкретное действие',
      'Метки ситуации',
    ]);
    await back(t);

    // Clearing removes the selection and the compose button.
    await press(t, find.byTooltip('Clear selected'));
    expect(find.text('Selected feelings'), findsNothing);
    expect(find.text('Find a need and a request'), findsNothing);
    expect(v.get('_chosenFeelings'), isEmpty);
    noText([
      'Вина',
      'Выбранные чувства',
      'Очистить выбранные',
      'Подобрать потребность и просьбу',
    ]);

    // Branches mode.
    await press(t, find.text('Branches'));
    expect(find.text(L.feelSelectHint), findsOneWidget);
    noText([
      'Ветви',
      'Отмечайте чувства — они появятся крупными буквами сверху и сохранятся.',
    ]);
    await press(t, find.widgetWithText(ExpansionTile, 'Shame'));
    expect(find.text('Shame: details'), findsOneWidget);
    expect(find.text('Embarrassment'), findsOneWidget);

    // Search mode.
    await press(t, find.text('Search'));
    expect(find.text('Find a feeling'), findsOneWidget);
    noText(['Поиск', 'Найти чувство']);
    await t.enterText(find.byType(TextField), 'zzz');
    await t.pumpAndSettle();
    expect(find.text('No matches'), findsOneWidget);
    noText(['Нет совпадений']);
    await t.enterText(find.byType(TextField), 'gui');
    await t.pumpAndSettle();
    expect(find.text('No matches'), findsNothing);
    expect(find.widgetWithText(FilterChip, 'Guilt'), findsOneWidget);
  });

  testWidgets('Feelings picker returns English words', (t) async {
    v.put('_locale', 'en', history: false);
    await start(t);
    final result = openFeelings(pick: true);
    await t.pumpAndSettle();
    expect(find.text('Add to entry • 0'), findsOneWidget);
    expect(find.text('Find a need and a request'), findsNothing);
    expect(find.text('Добавить в запись • 0'), findsNothing);
    await press(t, find.text('Shame').first);
    await press(t, find.widgetWithText(FilterChip, 'Guilt'));
    expect(find.text('Add to entry • 1'), findsOneWidget);
    noText(['Добавить в запись • 1']);
    await press(t, find.text('Add to entry • 1'));
    expect(await result, ['Guilt']);
    expect(v.get('_chosenFeelings'), isNull);
  });

  testWidgets('Personal notebook and note editor are English', (t) async {
    v.put('_locale', 'en', history: false);
    await start(t);
    await tab(t, 'Groups');
    await press(t, find.text('Personal notebook'));
    expect(find.text('New note'), findsOneWidget);
    expect(find.text('Search notes and tags'), findsOneWidget);
    expect(find.text(L.noteEmpty), findsOneWidget);
    expect(find.text(L.noteFooter), findsOneWidget);
    expect(find.text('All'), findsNothing);
    noText([
      'Личный блокнот',
      'Новая заметка',
      'Поиск по заметкам и тегам',
      'Все',
      'Здесь появятся заметки с групп. Нажмите «Новая заметка», чтобы записать мысль.',
      'Заметки хранятся только на устройстве. Их можно дополнить или убрать. Звёздочка переносит мысль в «Мои цитаты».',
      'Ничего не найдено',
    ]);

    await press(t, find.text('New note'));
    expect(find.text('Meeting note'), findsWidgets);
    expect(find.text('Note'), findsOneWidget);
    expect(find.text('Group'), findsOneWidget);
    expect(find.text('Заметка с группы'), findsNothing);
    noText(['Заметка', 'Группа', 'Теги', 'Сохранить и закрыть']);
    expect(find.byType(TextField), findsNWidgets(2));
    await t.enterText(find.byType(TextField).at(0), 'Acceptance is a practice');
    await t.enterText(find.byType(TextField).at(1), 'Online group');
    await t.pumpAndSettle();
    await press(t, find.text('Tags'));
    expect(find.text('Optional • for searching the notebook'), findsOneWidget);
    expect(find.text('Step'), findsOneWidget);
    noText([
      'Теги',
      'Необязательно • для поиска в блокноте',
      'Шаг',
      'Свой тег',
    ]);
    await press(t, find.text('Step'));
    expect(find.text('Шаг'), findsNothing);
    await press(t, find.text('Save and close'));

    expect(find.text('Acceptance is a practice'), findsWidgets);
    expect(find.textContaining('Online group'), findsWidgets);
    expect(find.text('Edit'), findsOneWidget);
    expect(find.text('Add to quotes'), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
    expect(find.text('Step'), findsWidgets);
    noText(['Изменить', 'В цитаты', 'В цитатах', 'Все', 'Шаг']);
    final id = v.ids('meeting:').single;
    expect(v.get(id)['Заметка'], 'Acceptance is a practice');
    expect(v.get(id)['Группа'], 'Online group');
    expect(v.get(id)['_topics'], ['Step']);

    // Starred thoughts go to quotes.
    await press(t, find.text('Add to quotes'));
    expect(find.text('In quotes'), findsOneWidget);
    expect(find.text('Saved to “My quotes”'), findsOneWidget);
    final star = v.get(meetingQuoteKey(id));
    expect(star['preview'], 'Acceptance is a practice');
    expect(star['title'], 'Online group • ${dayNumber(DateTime.now())}');
    noText(['В цитаты', 'Сохранено в «Мои цитаты»']);
    await press(t, find.text('In quotes'));
    expect(find.text('Add to quotes'), findsOneWidget);
    expect(find.text('Removed from “My quotes”'), findsOneWidget);
    expect(v.get(meetingQuoteKey(id)), isNull);
    noText(['Убрано из «Моих цитат»']);

    // Empty search state.
    await t.enterText(find.byType(TextField).first, 'zzz');
    await t.pumpAndSettle();
    expect(find.text('Nothing found'), findsOneWidget);
    noText(['Ничего не найдено']);
  });

  testWidgets('Speaker preamble and own preambles are English', (t) async {
    v.put('_locale', 'en', history: false);
    await start(t);
    openSpeakerPreamble();
    await t.pumpAndSettle();
    expect(find.text('Speaker meeting preamble'), findsWidgets);
    expect(find.text('Speaker meeting'), findsOneWidget);
    expect(find.byTooltip('Appearance'), findsOneWidget);
    expect(find.byTooltip('Bookmarks and notes'), findsOneWidget);
    expect(find.byTooltip('Decrease font size'), findsNothing);
    expect(find.byTooltip('Increase font size'), findsNothing);
    // The appearance sheet replaces the old inline font buttons.
    await press(t, find.byTooltip('Appearance'));
    expect(find.byTooltip('Decrease font size'), findsOneWidget);
    expect(find.byTooltip('Increase font size'), findsOneWidget);
    expect(find.text('Уменьшить шрифт'), findsNothing);
    expect(find.text('Увеличить шрифт'), findsNothing);
    await t.tapAt(const Offset(200, 60));
    await t.pumpAndSettle();
    expect(find.byTooltip('Decrease font size'), findsNothing);
    expect(
      find.textContaining('Welcome to the speaker meeting', findRichText: true),
      findsWidgets,
    );
    // The hint sits under the long template, so scroll to it.
    await t.scrollUntilVisible(
      find.text(L.preHintSpeaker),
      400,
      scrollable: find.byType(Scrollable).last,
      maxScrolls: 60,
    );
    await t.pumpAndSettle();
    expect(find.text(L.preHintSpeaker), findsOneWidget);
    noText([
      'Преамбула спикерского собрания',
      'Спикерское собрание',
      'Шаблон ведущего спикерского собрания, а не официальный текст сообщества. Свою версию можно добавить в разделе «Преамбулы».',
      'Добро пожаловать на спикерское собрание',
      'Уменьшить шрифт',
      'Увеличить шрифт',
      'Оформление',
      'Закладки и заметки',
    ]);
    await back(t);

    unawaited(addPreamble(speaker: true));
    await t.pumpAndSettle();
    expect(find.text('My own speaker preamble'), findsWidgets);
    expect(find.text('Where to take the text from'), findsOneWidget);
    expect(find.text('From a DOCX or ODT file'), findsOneWidget);
    expect(
      find.text('The document text becomes the preamble paragraphs'),
      findsOneWidget,
    );
    expect(find.text('From the clipboard'), findsOneWidget);
    expect(find.text('Paste the copied text'), findsOneWidget);
    expect(find.text('Write the text'), findsOneWidget);
    expect(find.text('An empty preamble from scratch'), findsOneWidget);
    expect(find.text(L.preStorageNote), findsOneWidget);
    noText([
      'Своя спикерская преамбула',
      'Откуда взять текст',
      'Из файла DOCX или ODT',
      'Из буфера обмена',
      'Написать текстом',
      'Файлы читаются на устройстве. Преамбула хранится только в зашифрованном журнале и попадает в резервную копию.',
    ]);

    await press(t, find.text('Write the text'));
    expect(find.text('New speaker preamble'), findsWidgets);
    expect(find.text(L.preSpeakerEditorNote), findsOneWidget);
    expect(find.text('Title'), findsOneWidget);
    expect(find.text('Preamble text'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
    expect(find.text('Delete preamble'), findsNothing);
    noText([
      'Новая спикерская преамбула',
      'Спикерская преамбула • для собрания со спикером',
      'Название',
      'Текст преамбулы',
      'Сохранить',
      'Удалить преамбулу',
    ]);
    await t.enterText(find.byType(TextField).at(0), 'Our preamble');
    await t.enterText(find.byType(TextField).at(1), 'First line\nSecond line');
    await t.pumpAndSettle();
    await press(t, find.text('Save'));
    final id = v.ids('preamble:').single;
    final row = v.get(id);
    expect(row['title'], 'Our preamble');
    expect(row['speaker'], isTrue);
    expect(row['source'], 'manual');
    expect(row['text'], 'First line\nSecond line');

    // The reader shows the saved preamble with English actions.
    openPreamble(id.substring('preamble:'.length));
    await t.pumpAndSettle();
    expect(find.text('Our preamble'), findsWidgets);
    expect(find.textContaining('First line', findRichText: true), findsWidgets);
    expect(find.text('Edit'), findsOneWidget);
    expect(find.text('Export'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
    noText(['Изменить', 'Экспортировать', 'Удалить']);

    await press(t, find.text('Delete'));
    expect(find.text('Delete the preamble?'), findsOneWidget);
    expect(find.text('Yes'), findsOneWidget);
    noText(['Удалить преамбулу?', 'Да']);
    await press(t, find.text('Yes'));
    expect(v.ids('preamble:'), isEmpty);
    expect(find.text('Preamble deleted'), findsOneWidget);
    noText(['Преамбула удалена']);
  });

  testWidgets('Family tree, resentment inventory and amends are English', (
    t,
  ) async {
    v.put('_locale', 'en', history: false);
    v.put('person:1', {
      'Псевдоним': 'Mom',
      'Поколение': '1',
      'Повторяющиеся модели': 'control',
    });
    v.put('person:2', {
      'Псевдоним': 'Dad',
      'Поколение': '1',
      'Повторяющиеся модели': 'control',
    });
    v.put('person:3', <String, dynamic>{});
    await start(t);
    family();
    await t.pumpAndSettle();
    expect(find.text('Family tree'), findsWidgets);
    expect(find.text('Add a person'), findsOneWidget);
    expect(find.text('Filter by family pattern'), findsOneWidget);
    expect(find.text('Generation 1'), findsOneWidget);
    expect(find.text('Generation 0'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Mom'), findsOneWidget);
    expect(find.widgetWithText(ActionChip, 'Mom'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Dad'), findsOneWidget);
    expect(find.text('No name'), findsWidgets);
    expect(find.text('Link two people'), findsOneWidget);
    noText([
      'Семейное дерево',
      'Добавить человека',
      'Фильтр по семейной модели',
      'Поколение 1',
      'Поколение 0',
      'Без имени',
      'Связать двух людей',
      'Псевдоним',
    ]);

    // Filtering by family pattern hides people without a match.
    await t.enterText(find.byType(TextField).first, 'zzz');
    await t.pumpAndSettle();
    expect(find.text('Mom'), findsNothing);
    expect(find.text('Dad'), findsNothing);
    await t.enterText(find.byType(TextField).first, '');
    await t.pumpAndSettle();
    expect(find.text('Mom'), findsWidgets);

    // New person form.
    await press(t, find.text('Add a person'));
    expect(find.text('Person'), findsWidgets);
    expect(find.text(L.famIntro), findsOneWidget);
    for (final label in [
      'Alias',
      'Generation',
      'Role',
      'Repeating patterns',
      'Strengths',
      'Observations',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    noText([
      'Человек',
      'Псевдоним',
      'Поколение',
      'Роль',
      'Повторяющиеся модели',
      'Сильные стороны',
      'Наблюдения',
    ]);
    await t.enterText(find.byType(TextField).at(0), 'Sister');
    await t.enterText(find.byType(TextField).at(1), '0');
    await t.pumpAndSettle();
    await press(t, find.text('Save and close'));
    expect(find.text('Sister'), findsWidgets);
    final sister = v
        .ids('person:')
        .firstWhere((k) => v.get(k)['Псевдоним'] == 'Sister');
    expect(v.get(sister)['Поколение'], '0');
    expect(v.get(sister)['Псевдоним'], 'Sister');

    // Linking two people.
    await press(t, find.text('Link two people'));
    expect(find.text('Who?'), findsWidgets);
    expect(find.text('Mom'), findsOneWidget);
    noText(['Кто?', 'С кем?']);
    await press(t, find.text('Mom'));
    expect(find.text('With whom?'), findsWidgets);
    expect(find.text('Mom'), findsNothing);
    expect(find.text('Dad'), findsOneWidget);
    await press(t, find.text('Dad'));
    expect(find.text('Mom → Dad'), findsWidgets);
    for (final label in ['Relationship', 'Closeness, conflict, contact']) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    noText(['Родство', 'Близость, конфликт, контакт', 'Связь']);
    await press(t, find.text('Save and close'));
    expect(v.ids('edge:'), hasLength(1));
    expect(find.text('Mom → Dad'), findsOneWidget);
    noText(['Связь']);

    // Resentment inventory.
    inventory();
    await t.pumpAndSettle();
    expect(find.text('Step 4 • resentments'), findsWidgets);
    expect(find.text('New situation'), findsOneWidget);
    expect(find.text('Table'), findsOneWidget);
    expect(find.text('Add a column'), findsOneWidget);
    noText(['Шаг 4 • обиды', 'Новая ситуация', 'Таблица', 'Добавить колонку']);
    await press(t, find.text('New situation'));
    expect(find.text('Inventory'), findsWidgets);
    for (final label in [
      'Who',
      'Situation',
      'My feelings',
      'Consequences',
      'What I needed',
      'My boundaries',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    noText([
      'Инвентаризация',
      'Кто',
      'Ситуация',
      'Мои чувства',
      'Последствия',
      'Что мне было нужно',
      'Мои границы',
    ]);
    await t.enterText(find.byType(TextField).at(0), 'Alex');
    await t.enterText(find.byType(TextField).at(1), 'At dinner');
    await t.pumpAndSettle();
    await press(t, find.text('Save and close'));
    expect(find.text('Alex'), findsWidgets);
    expect(find.text('At dinner'), findsWidgets);
    final hurt = v.ids('hurt:first:').single;
    expect(v.get(hurt)['Кто'], 'Alex');
    expect(v.get(hurt)['Ситуация'], 'At dinner');

    // The table view localizes its column headers.
    await press(t, find.text('Table'));
    for (final label in [
      'Who',
      'Situation',
      'My feelings',
      'Consequences',
      'What I needed',
      'My boundaries',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    expect(find.text('Alex'), findsOneWidget);
    noText(['Кто', 'Ситуация', 'Мои чувства', 'Последствия', 'Мои границы']);
    await press(t, find.text('Add a column'));
    expect(find.text('Name'), findsOneWidget);
    expect(find.text('Название'), findsNothing);
    await t.enterText(find.byType(TextFormField), 'My part');
    await t.pumpAndSettle();
    await press(t, find.text('Done'));
    expect(find.text('My part'), findsOneWidget);
    expect(List<String>.from(v.get('cols:first')), contains('My part'));

    // Amends: a clean slate form.
    amends();
    await t.pumpAndSettle();
    expect(find.text('Harm and amends'), findsWidgets);
    expect(find.text('From a clean slate'), findsOneWidget);
    expect(find.text('Pick just a name'), findsOneWidget);
    noText(['Ущерб и возмещение', 'С чистого листа', 'Выбрать только имя']);
    await press(t, find.text('From a clean slate'));
    expect(find.text('Steps 8 and 9'), findsWidgets);
    expect(find.text(L.amendIntro), findsOneWidget);
    for (final label in [
      'To whom',
      'What harm I caused',
      'Willingness',
      'Risks to me and others',
      'A safe way, or no contact',
      'What was done',
      'Result',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    noText([
      'Шаги 8 и 9',
      'Кому',
      'Какой ущерб причинил я',
      'Готовность',
      'Риски для меня и других',
      'Безопасный способ или отказ от контакта',
      'Что сделано',
      'Результат',
    ]);
    await press(t, find.text('Save and close'));
    expect(v.ids('repair:first:'), hasLength(1));

    // Amends: picking just a name gathers people from the inventory.
    await press(t, find.text('Pick just a name'));
    expect(find.text('Without carrying the resentment over'), findsWidgets);
    expect(find.text('Alex'), findsOneWidget);
    expect(find.text('Mom'), findsOneWidget);
    expect(find.text('Sister'), findsOneWidget);
    expect(find.text('Без переноса обиды'), findsNothing);
    await press(t, find.text('Alex'));
    expect(find.text('Steps 8 and 9'), findsWidgets);
    expect(find.text('Alex'), findsOneWidget);
    expect(find.text('To whom'), findsOneWidget);
    noText(['Кому']);
    await t.enterText(find.byType(TextField).at(1), 'Raised my voice');
    await t.enterText(find.byType(TextField).at(2), 'Ready to talk');
    await t.pumpAndSettle();
    await press(t, find.text('Save and close'));
    final picked = v
        .ids('repair:first:')
        .firstWhere((k) => v.get(k)['Кому'] == 'Alex');
    expect(v.get(picked)['Какой ущерб причинил я'], 'Raised my voice');
    expect(v.get(picked)['Готовность'], 'Ready to talk');
    expect(find.text('Alex'), findsWidgets);
    expect(find.text('Ready to talk'), findsOneWidget);
    noText(['Кому', 'Готовность']);
  });

  testWidgets('Loving parent journey page is English', (t) async {
    v.put('_locale', 'en', history: false);
    await start(t);
    parentPath();
    await t.pumpAndSettle();
    expect(find.text('Loving parent journey'), findsWidgets);
    expect(find.text(L.pathIntro), findsOneWidget);
    expect(find.text('Import the guide • EPUB'), findsOneWidget);
    expect(find.text('Open my guide'), findsNothing);
    expect(find.text('Questions from the guide chapters'), findsNothing);
    expect(find.text('ACA worksheets and audio'), findsOneWidget);
    expect(find.text('Official extra materials in English'), findsOneWidget);
    noText([
      'Путь любящего родителя',
      'Импортировать путеводитель • EPUB',
      'Открыть мой путеводитель',
      'Рабочие листы и аудио ACA',
      'Официальные дополнительные материалы на английском',
      'Вопросы по главам путеводителя',
      'Авторский маршрут для самостоятельной работы, не текст и не перевод книги ACA. Можно выбрать любую практику, прерваться или вернуться позже.',
    ]);
  });

  testWidgets('Loving parent journey follows a loaded guide', (t) async {
    v.put('_locale', 'en', history: false);
    v.put('book:3', {'title': 'Guide', 'chapters': <dynamic>[]});
    v.put('book:0', {
      'title': 'Workbook',
      'chapters': [
        {'title': 'Как стать любящим родителем', 'text': 'x'},
      ],
    });
    await start(t);
    parentPath();
    await t.pumpAndSettle();
    expect(find.text('Open my guide'), findsOneWidget);
    expect(find.text('Import the guide • EPUB'), findsNothing);
    expect(find.text('Как стать любящим родителем'), findsOneWidget);
    expect(find.text(bookSlotLabel(0)), findsWidgets);
    noText(['Открыть мой путеводитель', 'Импортировать путеводитель • EPUB']);
  });

  testWidgets('Workbook forms and the daily reading are English', (t) async {
    v.put('_locale', 'en', history: false);
    final day = DateTime.now();
    final date = _ruDate(day);
    v.put('_hide:Внутренний ребёнок', true);
    v.put('_reading:$date', {
      'ВДА': {
        'text': 'First reading text for today.',
        'published': 'today',
        'url': 'https://t.me/vda_vesna/1',
      },
    });
    v.put('book:1', {
      'title': 'Workbook',
      'chapters': <dynamic>[],
      'tasks': [
        {'step': 4, 'text': 'Task 4.1', 'c': 2},
      ],
      'tables': {
        '1': [
          ['Column A', 'Column B'],
        ],
      },
    });
    await start(t);
    workbookForms();
    await t.pumpAndSettle();
    expect(find.text('Step 4 • exercises'), findsWidgets);
    expect(find.text('Task 4.1'), findsOneWidget);
    expect(find.text('Open in the workbook'), findsOneWidget);
    expect(find.text('Fill in table 1'), findsOneWidget);
    expect(find.text('My notes'), findsOneWidget);
    noText([
      'Шаг 4 • упражнения',
      'Открыть в тетради',
      'Заполнить таблицу 1',
      'Мои записи',
    ]);
    await press(t, find.text('My notes'));
    expect(find.text('Task 4.1'), findsWidgets);
    expect(find.text('What I noticed'), findsOneWidget);
    expect(find.text('My feelings'), findsOneWidget);
    expect(find.text('What I need right now'), findsOneWidget);
    noText(['Что я заметил', 'Мои чувства', 'Что мне сейчас нужно']);
    await t.enterText(find.byType(TextField).at(0), 'I saw a pattern');
    await t.pumpAndSettle();
    await press(t, find.text('Save and close'));
    final ex = v.ids('ex:first:0:').single;
    expect(v.get(ex)['Что я заметил'], 'I saw a pattern');

    // Daily reading from the cached channel post.
    dayReading(day);
    await t.pumpAndSettle();
    expect(find.text(L.dayTitle(dateText(day))), findsWidgets);
    expect(find.text('My daily readers'), findsOneWidget);
    expect(find.text('ВДА readings (Russian)'), findsOneWidget);
    expect(
      find.textContaining('First reading text for today.', findRichText: true),
      findsWidgets,
    );
    expect(find.text('“Vesna” group • today'), findsOneWidget);
    expect(find.text('My thoughts'), findsOneWidget);
    // The reading is already saved, so no t.me refresh prompt.
    expect(find.text('Refresh from t.me'), findsNothing);
    expect(find.text('View posts in the channel'), findsOneWidget);
    expect(find.text('Official ACA daily reading • English'), findsOneWidget);
    expect(find.text(L.dayLoadError), findsNothing);
    noText([
      'Мои ежедневники',
      'ВДА',
      'Мои мысли',
      'Обновить с t.me',
      'Посмотреть публикации в канале',
      'Официальное чтение ACA • английский',
      'Группа «Весна» • today',
      'Чтение • $date',
      'Не удалось получить чтение на эту дату. Проверьте подключение или откройте канал.',
    ]);

    await press(t, find.text('My thoughts'));
    expect(find.text(dateText(day)), findsWidgets);
    expect(find.text('What resonated'), findsOneWidget);
    expect(find.text('What I will try today'), findsOneWidget);
    noText(['Что откликнулось', 'Что попробую сегодня']);
    await t.enterText(find.byType(TextField).at(0), 'I felt seen');
    await t.pumpAndSettle();
    await press(t, find.text('Save and close'));
    final rid = v.ids('reflection-day:${day.year}:$date:ВДА').single;
    expect(v.get(rid)['Что откликнулось'], 'I felt seen');
    expect(v.get(rid)['Что попробую сегодня'], isNull);
  });

  testWidgets('Support, companions and the 112 button are English', (t) async {
    v.put('_locale', 'en', history: false);
    v.put('support:plan', {
      'Как я замечаю, что мне трудно': 'Too much noise',
      'Мой следующий небольшой шаг': 'Step outside',
    });
    await start(t);
    support();
    await t.pumpAndSettle();
    expect(find.text('I need support'), findsWidgets);
    expect(find.text('Quiet pause'), findsOneWidget);
    expect(find.text('Call 112'), findsOneWidget);
    expect(find.text('How I notice things are hard'), findsOneWidget);
    expect(find.text('Too much noise'), findsOneWidget);
    expect(find.text('My next small step'), findsOneWidget);
    expect(find.text('Step outside'), findsOneWidget);
    expect(find.text('Edit the support plan'), findsOneWidget);
    expect(find.text('From feeling to request'), findsOneWidget);
    expect(find.text('Companions'), findsOneWidget);
    expect(find.text('Add contact'), findsOneWidget);
    expect(find.text(L.supFooter), findsOneWidget);
    expect(find.text(L.supEmptyHint), findsNothing);
    noText([
      'Мне нужна поддержка',
      'Тихая пауза',
      'Позвонить 112',
      'Как я замечаю, что мне трудно',
      'Мой следующий небольшой шаг',
      'Изменить план поддержки',
      'Составить план поддержки',
      'От чувства к просьбе',
      'Попутчики',
      'Добавить контакт',
      'При угрозе жизни или здоровью звоните 112. Кнопка открывает телефон, приложение само помощь не вызывает.',
    ]);

    await press(t, find.text('Add contact'));
    expect(find.text('Support contact'), findsWidgets);
    expect(find.text(L.supPeerIntro), findsOneWidget);
    for (final label in [
      'Name or alias',
      'Phone',
      'When to reach out',
      'What I can ask for',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    noText([
      'Контакт поддержки',
      'Указывайте только согласованные контакты. Данные остаются на этом устройстве и не входят в резервную копию.',
      'Имя или псевдоним',
      'Телефон',
      'Когда можно связаться',
      'О чём можно попросить',
    ]);
    await t.enterText(find.byType(TextField).at(0), 'Masha');
    await t.enterText(find.byType(TextField).at(1), '+79990000000');
    await t.pumpAndSettle();
    await press(t, find.text('Save and close'));
    final peer = v.ids('_peer:').single;
    expect(v.get(peer)['Имя или псевдоним'], 'Masha');
    expect(v.get(peer)['Телефон'], '+79990000000');
    expect(find.text('Masha'), findsOneWidget);
    expect(find.text('Call'), findsOneWidget);
    expect(find.text('SMS draft'), findsOneWidget);
    expect(find.byTooltip('Edit contact'), findsOneWidget);
    noText(['Набрать', 'Черновик SMS', 'Изменить контакт']);

    peers();
    await t.pumpAndSettle();
    expect(find.text('Companions'), findsWidgets);
    expect(find.text(L.supPeersIntro), findsOneWidget);
    expect(find.text('Masha'), findsOneWidget);
    expect(find.text('Call'), findsOneWidget);
    expect(find.text('SMS draft'), findsOneWidget);
    noText([
      'Попутчики',
      'Только на этом устройстве. Звонок и отправка сообщения требуют вашего действия в приложении связи.',
      'Набрать',
      'Черновик SMS',
    ]);
  });

  testWidgets('Empty support plan invites creating one in English', (t) async {
    v.put('_locale', 'en', history: false);
    await start(t);
    support();
    await t.pumpAndSettle();
    expect(find.text(L.supEmptyHint), findsOneWidget);
    expect(find.text('Create a support plan'), findsOneWidget);
    expect(find.text('Edit the support plan'), findsNothing);
    noText([
      'Если удобно, почувствуйте опору под ногами. Назовите три предмета вокруг. Что могло бы помочь прямо сейчас?',
      'Составить план поддержки',
      'Изменить план поддержки',
    ]);
  });

  testWidgets('Emergency button always reads Call 112 in English', (t) async {
    v.put('_locale', 'en', history: false);
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(body: Builder(builder: (_) => emergencyCall())),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Call 112'), findsOneWidget);
    noText(['Позвонить 112']);
  });

  testWidgets('Traits hub, prompts and paired reader are English', (t) async {
    v.put('_locale', 'en', history: false);
    await start(t);
    traitHub();
    await t.pumpAndSettle();
    expect(find.text('14 characteristics'), findsWidgets);
    expect(find.text('14 traits in pairs'), findsOneWidget);
    expect(find.text(L.grPairsSub), findsOneWidget);
    expect(find.text('The flip side'), findsOneWidget);
    expect(find.text('The other list'), findsOneWidget);
    expect(find.text('Flip side of the other list'), findsOneWidget);
    expect(find.text('Reading builder'), findsOneWidget);
    expect(find.text('Choose the versions for each number'), findsOneWidget);
    expect(find.text('App-authored prompts'), findsOneWidget);
    expect(find.text('Comparison table on the RKO site'), findsOneWidget);
    noText([
      '14 характерных особенностей',
      '14 черт попарно',
      'Оборотная сторона',
      'Другой список',
      'Оборотная сторона Другого списка',
      'Конструктор чтения',
      'Выберите варианты для каждого номера',
      'Авторские подсказки',
      'Сводная таблица РКО',
      'Мой список',
      'Читать выбранное',
    ]);

    // App-authored prompts.
    await press(t, find.text('App-authored prompts'));
    expect(find.text('14 traits'), findsWidgets);
    expect(find.text(L.traitsIntro), findsOneWidget);
    expect(find.text('1. ${traitWords(0)[0]}'), findsOneWidget);
    expect(find.text(L.traitsFlip(traitWords(0)[1])), findsOneWidget);
    noText([
      '14 черт',
      'Авторские ориентиры для размышления, не официальный перевод. Полный текст доступен в таблице РКО.',
      'Оборотная сторона: ${traitRows[0][1]}',
    ]);
    await press(t, find.text('1. ${traitWords(0)[0]}'));
    expect(find.text(L.traitsOther(traitWords(0)[2])), findsOneWidget);
    expect(find.text(L.traitsFlip(traitWords(0)[3])), findsWidgets);
    expect(find.text('Другой список: ${traitRows[0][2]}'), findsNothing);
    await back(t);

    // Paired reader with English chrome around the Russian ACA text.
    openGroup('pairs');
    await t.pumpAndSettle();
    expect(find.text('14 traits in pairs'), findsWidgets);
    expect(find.byTooltip('Appearance'), findsOneWidget);
    expect(find.byTooltip('To the start'), findsOneWidget);
    expect(find.byTooltip('Bookmarks and notes'), findsOneWidget);
    expect(find.byTooltip('Previous item'), findsOneWidget);
    expect(find.byTooltip('Next item'), findsOneWidget);
    expect(find.text('One by one'), findsOneWidget);
    expect(find.text('Whole list'), findsNothing);
    expect(find.text('Reading now'), findsOneWidget);
    expect(find.text('1 / 14'), findsOneWidget);
    expect(find.text('Previous text'), findsOneWidget);
    expect(find.text('Next text'), findsOneWidget);
    expect(find.byTooltip('The Problem'), findsOneWidget);
    expect(find.byTooltip('14 characteristics'), findsOneWidget);
    expect(find.text('The flip side'), findsNWidgets(14));
    expect(find.text('Show the second pair'), findsNWidgets(14));
    expect(find.text('Hide the second pair'), findsNothing);
    expect(find.text('The other list'), findsNothing);
    expect(find.text('Flip side of the other list'), findsNothing);
    expect(find.text('RKO (RU) • 14 characteristics'), findsOneWidget);
    expect(find.text('RKO (RU) • The flip side'), findsOneWidget);
    expect(find.text('RKO (RU) • The other list'), findsOneWidget);
    expect(find.text('RKO (RU) • Flip side of the other list'), findsOneWidget);

    // The appearance sheet replaces the old inline font buttons.
    await press(t, find.byTooltip('Appearance'));
    expect(find.byTooltip('Decrease font size'), findsOneWidget);
    expect(find.byTooltip('Increase font size'), findsOneWidget);
    expect(find.text('Уменьшить шрифт'), findsNothing);
    expect(find.text('Увеличить шрифт'), findsNothing);
    await t.tapAt(const Offset(200, 60));
    await t.pumpAndSettle();
    expect(find.byTooltip('Decrease font size'), findsNothing);
    noText([
      'Читаем сейчас',
      'Показать вторую пару',
      'Скрыть вторую пару',
      'Весь список',
      'По одному',
      'В начало',
      'Оформление',
      'Уменьшить шрифт',
      'Увеличить шрифт',
      'Предыдущий текст',
      'Следующий текст',
      'Назад',
      'Далее',
      'Предыдущий пункт',
      'Следующий пункт',
      'Закладки и заметки',
      'РКО • 14 характерных особенностей',
    ]);

    // Showing the second pair of the first trait.
    await press(t, find.text('Show the second pair').first);
    expect(find.text('The other list'), findsOneWidget);
    expect(find.text('Flip side of the other list'), findsOneWidget);
    expect(find.text('Hide the second pair'), findsOneWidget);
    expect(find.text('Show the second pair'), findsNWidgets(13));
    expect(find.text('Скрыть вторую пару'), findsNothing);

    // Bottom navigation walks to the next trait.
    await press(t, find.byTooltip('Next item'));
    expect(find.text('2 / 14'), findsOneWidget);
    expect(find.text('1 / 14'), findsNothing);
    expect(find.text('Reading now'), findsOneWidget);
    expect(find.text('Далее'), findsNothing);

    // One-by-one focus mode keeps only the current trait.
    await press(t, find.text('One by one'));
    expect(find.text('Whole list'), findsOneWidget);
    expect(find.text('One by one'), findsNothing);
    expect(find.text('Reading now'), findsOneWidget);
    expect(find.text('The flip side'), findsOneWidget);
    expect(find.text('Show the second pair'), findsOneWidget);
    expect(find.text('Hide the second pair'), findsNothing);
    expect(find.text('The other list'), findsNothing);
    expect(find.text('Весь список'), findsNothing);

    // Public readers hide bookmarks, notes and appearance settings.
    openGroup('the_problem', public: true);
    await t.pumpAndSettle();
    expect(find.text('The Problem'), findsWidgets);
    expect(find.byTooltip('Bookmarks and notes'), findsNothing);
    expect(find.byTooltip('Appearance'), findsNothing);
    expect(find.text('Previous text'), findsOneWidget);
    expect(find.text('Next text'), findsOneWidget);
    expect(find.byTooltip('Previous item'), findsOneWidget);
    expect(find.byTooltip('Next item'), findsOneWidget);
    expect(find.byTooltip('The Serenity Prayer'), findsOneWidget);
    expect(find.byTooltip('14 traits in pairs'), findsOneWidget);
    noText([
      'Предыдущий текст',
      'Следующий текст',
      'Оформление',
      'Предыдущий пункт',
      'Следующий пункт',
    ]);
  });

  testWidgets('Russian groups screens keep their text', (t) async {
    await start(t);
    await tab(t, 'Группы');
    expect(find.text('Таймер'), findsOneWidget);
    expect(find.text('Список чувств'), findsOneWidget);
    expect(find.text('Личный блокнот'), findsWidgets);
    expect(find.text('Раздел для участников'), findsOneWidget);

    await press(t, find.text('Личный блокнот').last);
    expect(find.text('Личный блокнот'), findsWidgets);
    expect(find.text('Новая заметка'), findsOneWidget);
    expect(find.text('Поиск по заметкам и тегам'), findsOneWidget);
    expect(find.text(L.noteEmpty), findsOneWidget);
    expect(find.text(L.noteFooter), findsOneWidget);
    await press(t, find.text('Новая заметка'));
    expect(find.text('Заметка с группы'), findsWidgets);
    expect(find.text('Заметка'), findsOneWidget);
    expect(find.text('Группа'), findsOneWidget);
    expect(find.text('Сохранить и закрыть'), findsOneWidget);
    expect(find.text('Теги'), findsOneWidget);
    await back(t);
    await back(t);

    await press(t, find.text('Таймер'));
    expect(find.text('Без звука и вибрации.'), findsOneWidget);
    expect(find.text('Время для высказывания'), findsOneWidget);
    expect(find.text('Начать'), findsOneWidget);
    expect(find.text('Сбросить'), findsOneWidget);
    expect(find.text('1 мин'), findsOneWidget);
    await back(t);

    unawaited(openFeelings());
    await t.pumpAndSettle();
    expect(find.text('Круг'), findsOneWidget);
    expect(find.text('Ветви'), findsOneWidget);
    expect(find.text('Поиск'), findsOneWidget);
    expect(find.text('Своё чувство'), findsOneWidget);
    expect(find.text('Страх: подробнее'), findsOneWidget);
    expect(
      find.text('Нажмите на лепесток: откроются его чувства.'),
      findsOneWidget,
    );
    expect(find.text('My own feeling'), findsNothing);
  });
}

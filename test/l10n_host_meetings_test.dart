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
  TestWidgetsFlutterBinding.ensureInitialized();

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
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(meetingReminderChannel, null);
  });

  Future<void> mockMeetings(WidgetTester t) async {
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      meetingReminderChannel,
      (call) async => switch (call.method) {
        'available' || 'allow' || 'set' || 'cancel' || 'cancelAll' => true,
        _ => null,
      },
    );
  }

  Future<void> startEn(
    WidgetTester t, [
    Size size = const Size(420, 3000),
  ]) async {
    v.put('_locale', 'en', history: false);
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

  Future<void> back(WidgetTester t) async {
    await t.tap(find.byType(BackButton).last);
    await t.pumpAndSettle();
  }

  void noRu(Iterable<String> words) {
    for (final ru in words) {
      expect(find.text(ru), findsNothing, reason: ru);
    }
  }

  group('English host mode helpers', () {
    test('stage titles, hints and action labels are English', () {
      v.put('_locale', 'en', history: false);
      final cyr = RegExp(r'[А-Яа-яЁё]');
      expect(hostStages, hasLength(7));
      expect(hostStages.map((s) => s.title), [
        'Opening',
        'Readings',
        'Newcomers and ground rules',
        'Sharing',
        'The Seventh Tradition',
        'Announcements',
        'Closing',
      ]);
      for (final s in hostStages) {
        expect(cyr.hasMatch(s.title), isFalse, reason: s.title);
        expect(cyr.hasMatch(s.hint), isFalse, reason: s.hint);
        for (final a in s.actions) {
          expect(cyr.hasMatch(a.label), isFalse, reason: a.label);
        }
      }
      String actionsOf(int stage) =>
          hostStages[stage].actions.map((a) => a.label).join(', ');
      expect(actionsOf(0), 'The Serenity Prayer');
      expect(
        actionsOf(1),
        'The Problem, 14 characteristics, The Solution, 12 Steps',
      );
      expect(actionsOf(3), 'Timer, Personal notebook');
      expect(actionsOf(4), '12 Traditions');
      expect(actionsOf(6), '12 Promises, Closing prayer');

      expect(hostChoiceLabel(hostOfficial), 'Official');
      expect(hostChoiceLabel(hostSpeaker), 'Speaker');
      expect(hostChoiceLabel('preamble:missing'), 'Custom preamble');
      pref('preamble:g1', {'title': 'Our group', 'text': 'x'});
      expect(hostChoiceLabel('preamble:g1'), 'Our group');
      expect(L.hostModeTitle, 'Run a meeting');
    });

    test('Russian titles, hints and choices keep their exact wording', () {
      expect(hostStages.map((s) => s.title), [
        'Открытие',
        'Чтения',
        'Новичкам и правила',
        'Высказывания',
        'Седьмая Традиция',
        'Объявления',
        'Завершение',
      ]);
      expect(
        hostStages.first.hint,
        'Приветствие, телефоны, цель встречи, минута молчания',
      );
      expect(hostStages[3].actions.map((a) => a.label), [
        'Таймер',
        'Личный блокнот',
      ]);
      expect(hostStages[6].actions.map((a) => a.label), [
        '12 Обещаний',
        'Заключительная молитва',
      ]);
      expect(hostChoiceLabel(hostOfficial), 'Официальная');
      expect(hostChoiceLabel(hostSpeaker), 'Спикерская');
      expect(hostChoiceLabel('preamble:missing'), 'Своя преамбула');
      expect(L.hostModeTitle, 'Провести собрание');
    });
  });

  group('English meeting schedule helpers', () {
    test('when labels, lead labels and messages are English', () {
      v.put('_locale', 'en', history: false);
      final now = DateTime(2026, 12, 28, 9);
      expect(meetingWhenLabel(DateTime(2026, 12, 28, 8), now), 'happening now');
      expect(
        meetingWhenLabel(DateTime(2026, 12, 28, 19), now),
        'today at 19:00',
      );
      expect(
        meetingWhenLabel(DateTime(2026, 12, 29, 9, 30), now),
        'tomorrow at 09:30',
      );
      expect(
        meetingWhenLabel(DateTime(2026, 12, 31, 19), now),
        'on Thursday at 19:00',
      );
      expect(meetingWhenLabel(DateTime(2027, 1, 4, 7), now), '04.01 at 07:00');
      expect(meetingLeadLabel(60), '1 hour');
      expect(meetingLeadLabel(30), '30 minutes');
      expect(
        meetingNoPermissionMessage,
        'Allow notifications in Android settings. '
        'The meeting was saved without a reminder.',
      );
      expect(
        meetingReminderFailedMessage,
        'The meeting was saved, but the reminder could not be turned on. '
        'Try again.',
      );
      expect(L.meetingPlanTitle, 'My meetings');
      expect(meetingPlanSummary(now), "Add your group's day, time and link");
      v.put(
        'meetingplan:1',
        const MeetingPlan(
          title: 'Evening group',
          day: 4,
          minute: 19 * 60,
        ).toMap(),
      );
      expect(
        meetingPlanSummary(now),
        'Nearest: on Thursday at 19:00 • Evening group',
      );
    });

    test('Russian meeting labels keep their exact wording', () {
      final now = DateTime(2026, 12, 28, 10);
      expect(meetingLeadLabel(60), '1 час');
      expect(meetingLeadLabel(15), '15 минут');
      expect(
        meetingNoPermissionMessage,
        'Разрешите уведомления в настройках Android. '
        'Собрание сохранено без напоминания.',
      );
      expect(
        meetingReminderFailedMessage,
        'Собрание сохранено, но напоминание не включилось. '
        'Попробуйте ещё раз.',
      );
      expect(L.meetingPlanTitle, 'Мои собрания');
      expect(
        meetingPlanSummary(now),
        'Добавьте день, время и ссылку своей группы',
      );
    });
  });

  testWidgets('Groups tab: Run a meeting opens the English host screen', (
    t,
  ) async {
    await startEn(t);
    await t.tap(find.text('Groups'));
    await t.pumpAndSettle();
    expect(find.text('Run a meeting'), findsOneWidget);
    expect(find.text('My meetings'), findsOneWidget);
    expect(
      find.text('The stages of the official format: host scripts and a timer'),
      findsOneWidget,
    );
    expect(find.text("Add your group's day, time and link"), findsOneWidget);
    noRu(['Провести собрание', 'Мои собрания', 'Найти группу']);

    await press(t, find.text('Run a meeting'));
    for (final s in [
      'Meeting preamble',
      'Official',
      'Speaker',
      'The host script on each stage opens at the right place in the official format.',
      'Sharing time',
      'Timer',
      'The “Timer” button on the sharing stage starts the countdown from this time.',
      'Completed 0 of 7',
      'Reset marks',
      'Marks are kept for 6 hours.',
      '1. Opening',
      'Welcome, phones, the meeting purpose, a minute of silence',
      '2. Readings',
      'Who to ask to read',
      'The Problem',
      '14 characteristics',
      'The Solution',
      '12 Steps',
      '3. Newcomers and ground rules',
      'Welcoming newcomers, anonymity, no cross talk',
      '4. Sharing',
      'The meeting topic and the sharing order',
      'Personal notebook',
      '5. The Seventh Tradition',
      'The basket and reading the 12 Traditions',
      '12 Traditions',
      '6. Announcements',
      'Secretary, treasurer, intergroup',
      '7. Closing',
      'The Promises and the closing prayer',
      '12 Promises',
      'Closing prayer',
      'Host script',
    ]) {
      expect(find.text(s), findsWidgets, reason: s);
    }
    expect(find.byTooltip('Group templates'), findsOneWidget);
    expect(find.byTooltip('Mark as done'), findsNWidgets(7));
    noRu([
      'Преамбула собрания',
      'Официальная',
      'Спикерская',
      'Сбросить отметки',
      'Отметить пройденным',
      'Пройдено 0 из 7',
      'Отметки хранятся 6 часов.',
      'Текст ведущего',
      'Открытие',
      'Чтения',
      'Высказывания',
      'Седьмая Традиция',
      'Объявления',
      'Завершение',
      'Таймер',
      'Личный блокнот',
      'Время высказывания',
      'Шаблоны группы',
    ]);

    await press(t, find.byTooltip('Mark as done').first);
    expect(find.text('Completed 1 of 7'), findsOneWidget);
    expect(find.byTooltip('Mark as not done'), findsOneWidget);
    await press(t, find.text('Reset marks'));
    expect(find.text('Completed 0 of 7'), findsOneWidget);

    // Speaker preamble choice works and relabels the stage buttons.
    await press(t, find.text('Speaker'));
    expect(hostChoice(), hostSpeaker);
    expect(v.get('_host_preamble'), hostSpeaker);
    expect(
      find.text(
        'The “Preamble” button on each stage opens the selected text in full.',
      ),
      findsOneWidget,
    );
    expect(find.text('Host script'), findsNothing);
    expect(find.text('Preamble'), findsNWidgets(7));
  });

  testWidgets('Group templates page and editor are English', (t) async {
    final id = saveHostTemplate(
      name: 'Tuesday',
      preamble: hostSpeaker,
      share: 240,
    );
    await startEn(t);
    await t.tap(find.text('Groups'));
    await t.pumpAndSettle();
    await press(t, find.text('Run a meeting'));
    await press(t, find.byTooltip('Group templates'));

    for (final s in [
      'Group templates',
      'A template keeps the preamble and the sharing time for one group. '
          'Apply it before the meeting and the choices fill in at once.',
      'New template',
      'Tuesday',
      'Speaker • 4 min',
      'Apply',
      'Edit',
      'Delete',
      'Templates are stored encrypted on the device and are included in '
          'backups. They are hidden while the app is locked.',
    ]) {
      expect(find.text(s), findsWidgets, reason: s);
    }
    noRu([
      'Шаблоны группы',
      'Новый шаблон',
      'Применить',
      'Изменить',
      'Удалить',
      'Спикерская • 4 мин',
    ]);

    await press(t, find.text('New template'));
    expect(find.text('New template'), findsWidgets);
    for (final s in [
      'Group name',
      'For example, “Tuesday” or “Speaker”',
      'Preamble',
      'Sharing time',
      'The template fills in the selected preamble and timer time when you '
          'apply it in host mode.',
      'Save',
    ]) {
      expect(find.text(s), findsWidgets, reason: s);
    }
    noRu(['Название группы', 'Введите название группы', 'Сохранить']);
    await press(t, find.text('Save'));
    expect(find.text('Enter a group name'), findsOneWidget);
    expect(hostTemplates(), hasLength(1));

    await back(t);
    await press(t, find.text('Apply'));
    expect(hostChoice(), hostSpeaker);
    expect(v.get('_host_preamble'), hostSpeaker);
    expect(meetingTimer.total, 240);
    expect(v.get('_host_template'), id);
    expect(find.byTooltip('Template: Tuesday'), findsOneWidget);
    expect(find.text('Template “Tuesday” applied'), findsOneWidget);

    await press(t, find.byTooltip('Template: Tuesday'));
    await press(t, find.text('Delete'));
    expect(find.text('Delete the template “Tuesday”?'), findsOneWidget);
    await press(t, find.text('Yes'));
    expect(
      find.text(
        'No templates yet. Create the first one, for example for a Tuesday '
        'meeting.',
      ),
      findsOneWidget,
    );
    expect(hostTemplates(), isEmpty);
    await back(t);
    expect(find.byTooltip('Group templates'), findsOneWidget);
    expect(find.byTooltip('Template: Tuesday'), findsNothing);
  });

  testWidgets('My meetings list and editor are English', (t) async {
    await mockMeetings(t);
    await startEn(t);
    await t.tap(find.text('Groups'));
    await t.pumpAndSettle();
    await press(t, find.text('My meetings'));

    for (final s in [
      'My meetings',
      'The schedule is stored only on this device and is included in backups. '
          'Meeting reminders arrive on Android.',
      'No meetings yet',
      'Add your group: the day of the week, the time and a place or link. '
          'The next meeting will show up here, and on Android a reminder '
          'arrives before it starts.',
      'Add a meeting',
    ]) {
      expect(find.text(s), findsWidgets, reason: s);
    }
    noRu([
      'Пока нет собраний',
      'Добавить собрание',
      'Расписание хранится только на этом устройстве и попадает в резервную '
          'копию.',
    ]);

    await press(t, find.text('Add a meeting'));
    expect(find.text('New meeting'), findsOneWidget);
    for (final s in [
      'The schedule is stored only on this device and is included in backups.',
      'Name',
      'For example, “Evening group”',
      'Day of the week',
      'Mon',
      'Tue',
      'Wed',
      'Thu',
      'Fri',
      'Sat',
      'Sun',
      'Start time',
      'Place or link',
      'Address or https://…',
      'Note',
      'Passcode, phone, what to bring',
      'Remind me about the meeting',
      'Off',
      'Save meeting',
    ]) {
      expect(find.text(s), findsWidgets, reason: s);
    }
    noRu([
      'Название',
      'День недели',
      'Время начала',
      'Место или ссылка',
      'Заметка',
      'Напоминать о собрании',
      'Выключено',
      'Сохранить собрание',
    ]);

    // Empty title is rejected in English.
    await press(t, find.text('Save meeting'));
    expect(find.text('Enter a meeting name'), findsOneWidget);
    expect(meetingPlans(), isEmpty);

    // Reminder labels and chips.
    await press(t, find.byKey(const ValueKey('meeting-remind')));
    expect(find.text('30 minutes before start'), findsOneWidget);
    expect(find.text('15 minutes before'), findsOneWidget);
    expect(find.text('30 minutes before'), findsOneWidget);
    expect(find.text('1 hour before'), findsOneWidget);
    await press(t, find.text('1 hour before'));
    expect(find.text('1 hour before start'), findsOneWidget);

    await t.enterText(
      find.byKey(const ValueKey('meeting-title')),
      'Evening group',
    );
    await press(t, find.text('Save meeting'));

    expect(find.byIcon(Icons.notifications_active_outlined), findsOneWidget);
    expect(find.text('Next meeting'), findsOneWidget);
    expect(find.text('All meetings'), findsOneWidget);
    expect(find.text('Evening group'), findsNWidgets(2));
    expect(find.text('Happening now'), findsNothing);
    final saved = meetingPlans().single;
    expect(saved.lead, 60);
    expect(find.text('My meetings'), findsOneWidget);

    // Editing shows the English reminder summary and delete confirmation.
    await press(t, find.byKey(ValueKey('meeting-${saved.id}')));
    expect(find.text('Meeting'), findsOneWidget);
    expect(find.text('1 hour before start'), findsOneWidget);
    noRu(['Собрание', 'За 1 час до начала', 'Удалить собрание']);
    await press(t, find.byKey(const ValueKey('meeting-delete')));
    expect(find.text('Delete the meeting from the schedule?'), findsOneWidget);
    await press(t, find.text('Yes'));
    expect(find.text('Meeting deleted'), findsOneWidget);
    expect(find.text('No meetings yet'), findsOneWidget);
    expect(meetingPlans(), isEmpty);
  });

  testWidgets('English public mode keeps host mode without private tools', (
    t,
  ) async {
    v.put('_locale', 'en', history: false);
    t.view.physicalSize = const Size(420, 3000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        navigatorKey: nav,
        scaffoldMessengerKey: msg,
        theme: appTheme(Brightness.light),
        home: Scaffold(body: resources(public: true)),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Run a meeting'), findsOneWidget);
    expect(find.text('My meetings'), findsNothing);

    await press(t, find.text('Run a meeting'));
    expect(find.byTooltip('Group templates'), findsNothing);
    expect(find.text('Personal notebook'), findsNothing);
    expect(find.text('Timer'), findsWidgets);
    expect(find.byTooltip('Mark as done'), findsNWidgets(7));
    noRu(['Шаблоны группы', 'Личный блокнот', 'Таймер']);
  });
}

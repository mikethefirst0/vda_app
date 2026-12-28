import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/book.dart';
import 'package:vda_app/main.dart';
import 'package:vda_app/vault.dart';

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

  Future<void> start(WidgetTester t, Size size) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(KeyedSubtree(key: UniqueKey(), child: const App()));
    await t.pumpAndSettle();
  }

  group('English Today tab', () {
    testWidgets('home blocks, day card and quick actions are English', (
      t,
    ) async {
      v.put('_locale', 'en', history: false);
      await start(t, const Size(420, 3000));
      expect(
        find.textContaining(RegExp(r'^Today, \d+ [A-Z][a-z]+')),
        findsOneWidget,
      );
      expect(find.textContaining('ВДА readings (Russian)'), findsOneWidget);
      expect(find.byTooltip('Set up daily readers'), findsOneWidget);
      expect(find.text('Fill in a crisis entry'), findsOneWidget);
      expect(find.text('I need support'), findsOneWidget);
      expect(find.text('How am I?'), findsOneWidget);
      expect(find.text('Calendar'), findsOneWidget);
      expect(find.text('Quotes'), findsOneWidget);
      expect(find.text('Critic'), findsOneWidget);
      expect(find.text('Current step work'), findsOneWidget);
      expect(find.textContaining(RegExp(r'^Step 1 • ')), findsOneWidget);
      expect(
        find.textContaining(
          RegExp(r'^(Morning intention|Gratitude list|Evening inventory)$'),
        ),
        findsOneWidget,
      );
      expect(find.text('A short entry'), findsOneWidget);
      expect(find.text('Quiet pause'), findsOneWidget);
      expect(find.text('Calming cards'), findsOneWidget);
      expect(find.text('Week in review'), findsOneWidget);
      expect(find.text('Tree of supports'), findsOneWidget);
      expect(find.text('Customize home screen'), findsOneWidget);
      // No Russian Today-tab labels are left behind.
      for (final ru in [
        'Заполнить кризисную',
        'Мне нужна поддержка',
        'Как я?',
        'Текущая работа по шагу',
        'Тихая пауза',
        'Карточки самоуспокоения',
        'Обзор недели',
        'Дерево опор',
        'Настроить главный экран',
        'Короткая запись',
      ]) {
        expect(find.text(ru), findsNothing, reason: ru);
      }
    });

    testWidgets('tree of supports shows English leaves', (t) async {
      v.put('_locale', 'en', history: false);
      await start(t, const Size(420, 3000));
      await t.tap(find.text('Tree of supports'));
      await t.pumpAndSettle();
      expect(find.text('Show all traits'), findsOneWidget);
      expect(
        find.text(
          'A green leaf is a support. Tap it to show the trait in red. '
          'Long press opens the full text.',
        ),
        findsOneWidget,
      );
      expect(find.text('I try safe contact'), findsOneWidget);
      await t.ensureVisible(find.text('Show all traits'));
      await t.tap(find.text('Show all traits'));
      await t.pumpAndSettle();
      expect(find.text('Show all supports'), findsOneWidget);
      expect(find.text('Isolation'), findsOneWidget);
      expect(find.text('Изоляция'), findsNothing);
    });

    testWidgets('quiet pause page is English', (t) async {
      v.put('_locale', 'en', history: false);
      await start(t, const Size(420, 1400));
      await t.tap(find.text('Quiet pause'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 400));
      await t.pump(const Duration(milliseconds: 400));
      expect(
        find.text(
          'Feel the ground under your feet.\nBreathe at your own pace.',
        ),
        findsOneWidget,
      );
      expect(find.text('Stop the motion'), findsOneWidget);
      expect(find.text('Finish'), findsOneWidget);
      await t.tap(find.text('Stop the motion'));
      await t.pump();
      expect(find.text('Resume the motion'), findsOneWidget);
      // Leave the page so the repeating animation stops with the tree.
      await t.tap(find.byType(BackButton));
      await t.pump();
      await t.pump(const Duration(milliseconds: 400));
    });

    testWidgets('settings sub-pages: home builder and reminders', (t) async {
      v.put('_locale', 'en', history: false);
      await start(t, const Size(420, 3000));
      await t.tap(find.byTooltip('Settings'));
      await t.pumpAndSettle();
      await t.tap(find.text('Home screen'));
      await t.pumpAndSettle();
      expect(find.text('Home screen'), findsOneWidget);
      expect(
        find.text(
          'Turn on the blocks you need. Drag the handle on the right to '
          'change their order. This applies to this device only.',
        ),
        findsOneWidget,
      );
      for (final label in [
        'Daily reader',
        'Crisis and support',
        'Quick actions',
        'Current step work',
        'Practice by time of day',
        'Quiet pause',
        'Calming cards',
        'Week in review',
        'Map of inner parts',
        'Tree of supports',
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      await t.ensureVisible(find.text('Reset to default'));
      expect(find.text('Reset to default'), findsOneWidget);
      await t.tap(find.byType(BackButton));
      await t.pumpAndSettle();

      await t.tap(find.text('Reminders'));
      await t.pumpAndSettle();
      expect(find.text('Reminders'), findsOneWidget);
      expect(find.text('Daily reading'), findsOneWidget);
      expect(find.text('Evening inventory'), findsOneWidget);
      expect(find.text('Day summary'), findsOneWidget);
      expect(find.text('Step of the day'), findsOneWidget);
      expect(find.text('Off'), findsNWidgets(4));
      expect(
        find.text(
          'Reminders appear on the Today tab while the app is open. '
          'There are no system notifications on this platform.',
        ),
        findsOneWidget,
      );
      expect(find.text('Выключено'), findsNothing);
      expect(find.byType(Switch), findsNWidgets(4));
    });
  });

  group('English Groups tab', () {
    testWidgets('official links replace untranslated Russian ACA texts', (
      t,
    ) async {
      v.put('_locale', 'en', history: false);
      await start(t, const Size(420, 3000));
      await t.tap(find.text('Groups'));
      await t.pumpAndSettle();
      expect(
        find.text(
          'English ACA literature is not included in the app. The buttons '
          'below open the official adultchildren.org pages in your browser.',
        ),
        findsOneWidget,
      );
      for (final label in [
        'ACA readings in English',
        'The Problem',
        'The Solution',
        'The Laundry List',
        'The Twelve Steps',
        'The Twelve Traditions',
        'The Promises',
        'The Serenity Prayer',
        'ACA Readings',
        'Find a meeting',
        'Meeting search',
        'Daily Meditations',
        'Free literature',
        'For participants',
        'Timer',
        'Feelings list',
        'Personal notebook',
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      for (final ru in [
        'В начале собрания',
        'В конце собрания',
        'Преамбулы',
        'Найти группу',
        '14 характерных особенностей',
        'Таймер',
        'Список чувств',
        'Личный блокнот',
      ]) {
        expect(find.text(ru), findsNothing, reason: ru);
      }
    });

    testWidgets('Russian Groups tab keeps the in-app ACA texts', (t) async {
      await start(t, const Size(420, 3000));
      await t.tap(find.text('Группы'));
      await t.pumpAndSettle();
      expect(find.text('В начале собрания'), findsOneWidget);
      expect(find.text('14 характерных особенностей'), findsOneWidget);
      expect(find.text('Преамбулы'), findsOneWidget);
      expect(find.text('Таймер'), findsOneWidget);
      expect(find.text('ACA readings in English'), findsNothing);
      expect(find.text('Meeting search'), findsNothing);
    });
  });

  group('English display helpers', () {
    test('LAN status text is translated for display only', () {
      v.put('_locale', 'en', history: false);
      expect(lanStatusLabel('Выключено'), 'Off');
      expect(lanStatusLabel('Соединение'), 'Connecting');
      expect(
        lanStatusLabel('Ожидание • 192.168.1.5, 10.0.0.2'),
        'Waiting • 192.168.1.5, 10.0.0.2',
      );
      expect(lanStatusLabel('Обновлено 12:00:00'), 'Updated 12:00:00');
      expect(
        lanStatusLabel('Нет связи • повтор через 45 с'),
        'No connection • retry in 45 s',
      );
      expect(
        lanStatusLabel(tooLargeStatus),
        'Data is larger than 64 MB • turn off EPUB exchange on both devices',
      );
      expect(lanStatusLabel('Неизвестный статус'), 'Неизвестный статус');
    });

    test('LAN status text stays Russian in Russian', () {
      v.put('_locale', 'ru', history: false);
      for (final s in [
        'Выключено',
        'Соединение',
        'Ожидание • 192.168.1.5',
        'Обновлено 12:00:00',
        'Нет связи • повтор через 45 с',
        tooLargeStatus,
      ]) {
        expect(lanStatusLabel(s), s);
      }
    });

    test('dates, feeds, home blocks and reminder slots', () {
      v.put('_locale', 'en', history: false);
      expect(dateText(DateTime(2026, 12, 27)), '27 December');
      expect(dateText(DateTime(2026, 1, 3)), '3 January');
      expect(dateLabel(DateTime(2026, 12, 27)), '27 декабря');
      expect(feedLabel('ВДА'), 'ВДА readings (Russian)');
      expect(feedLabel('Внутренний ребёнок'), 'Inner child (Russian)');
      expect(feedLabel('Мой EPUB'), 'My EPUB');
      expect(homeBlockLabel('day'), 'Daily reader');
      expect(homeBlockLabel('crisis'), 'Crisis and support');
      expect(homeBlockLabel('tree'), 'Tree of supports');
      expect(homeBlockLabel('unknown'), 'unknown');
      expect(L.stepSummaryLine('Step 1', 2, 1, 3), 'Step 1 • week 2 • 1 of 3');
      expect(L.firstRound, 'First round');
      expect(reminderSlotLabel(0), 'Daily reading');
      expect(reminderSlotLabel(1), 'Evening inventory');
      expect(traitWords(0)[0], 'Isolation');
      expect(traitWords(0)[1], 'I try safe contact');
      expect(traitWords(13).length, 4);

      v.put('_locale', 'ru', history: false);
      expect(dateText(DateTime(2026, 12, 27)), '27 декабря');
      expect(feedLabel('ВДА'), 'ВДА');
      expect(feedLabel('Внутренний ребёнок'), 'Внутренний ребёнок');
      expect(feedLabel('Мой EPUB'), 'Мой EPUB');
      expect(homeBlockLabel('day'), 'Ежедневник');
      expect(homeBlockLabel('tree'), 'Дерево опор');
      expect(reminderSlotLabel(0), 'Чтение дня');
      expect(reminderSlotLabel(1), 'Вечерняя инвентаризация');
      expect(traitWords(0)[0], traitRows[0][0]);
    });
  });
}

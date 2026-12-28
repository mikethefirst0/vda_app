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

  group('English display helpers for stored words and tags', () {
    test('situation tags are translated for display only', () {
      v.put('_locale', 'en', history: false);
      expect(topicLabel('Семья'), 'Family');
      expect(topicLabel('семья'), 'Family');
      expect(topicLabel('Критика'), 'Criticism');
      expect(topicLabel('Работа'), 'Work');
      expect(topicLabel('Family'), 'Family');
      expect(topicLabel('Своя метка'), 'Своя метка');
      expect(topicLabel(''), '');
      for (final (i, word) in topicOptions.indexed) {
        expect(topicLabel(word), topicOptionsUi[i]);
      }
    });

    test('Russian locale keeps canonical words unchanged', () {
      v.put('_locale', 'ru', history: false);
      for (final word in topicOptions) {
        expect(topicLabel(word), word);
      }
      expect(topicLabel('Своя метка'), 'Своя метка');
      expect(feelingWordLabel('Страх'), 'Страх');
    });
  });

  group('English leftovers on screens', () {
    testWidgets('calendar dots legend and month report show English labels', (
      t,
    ) async {
      v.put('_locale', 'en', history: false);
      pref('check:${uid()}', {
        'Мои чувства': 'Страх, Тревога',
        '_topics': ['Семья', 'Работа'],
      });
      await start(t);
      await press(t, find.text(L.quickCalendar).first);
      expect(find.text(L.calendarDotsTitle), findsOneWidget);
      await press(t, find.text(L.calendarDotsTitle));
      expect(find.text(L.feeling1), findsWidgets);
      expect(find.text(L.feelFamilyDislike), findsOneWidget);
      for (final name in feelingFamilies.keys) {
        expect(find.text(name), findsNothing, reason: name);
      }
      await press(t, find.text(L.calendarReport));
      expect(find.text(L.calendarReportNote), findsOneWidget);
      expect(find.text('Family'), findsOneWidget);
      expect(find.text('Work'), findsOneWidget);
      expect(find.text('Семья'), findsNothing);
      expect(find.text('Работа'), findsNothing);
      expect(find.text(L.feeling1), findsWidgets);
      expect(find.text(L.feeling7), findsWidgets);
      expect(find.text('Страх'), findsNothing);
      expect(find.text('Тревога'), findsNothing);
      await press(t, find.text('Family'));
      expect(find.text(L.feeling1), findsWidgets);
      expect(find.textContaining('Страх'), findsNothing);
    });

    testWidgets('week review chips show English labels', (t) async {
      v.put('_locale', 'en', history: false);
      pref('check:${uid()}', {
        'Мои чувства': 'Страх',
        '_topics': ['Семья'],
      });
      await start(t);
      await press(t, find.text(L.homeBlockWeek));
      expect(find.text(L.reviewFeelings), findsOneWidget);
      expect(find.text('${L.feeling1} • 1'), findsOneWidget);
      expect(find.text(L.reviewThemes), findsOneWidget);
      expect(find.text('Family • 1'), findsOneWidget);
      expect(find.text('${L.checkTitle} • 1'), findsOneWidget);
      expect(find.textContaining('Страх'), findsNothing);
      expect(find.textContaining('Семья'), findsNothing);
    });

    testWidgets('Russian week review keeps canonical words', (t) async {
      v.put('_locale', 'ru', history: false);
      pref('check:${uid()}', {
        'Мои чувства': 'Страх',
        '_topics': ['Семья'],
      });
      await start(t);
      await press(t, find.text(L.homeBlockWeek));
      expect(find.text('Страх • 1'), findsOneWidget);
      expect(find.text('Семья • 1'), findsOneWidget);
      expect(find.text('Fear • 1'), findsNothing);
      expect(find.text('Family • 1'), findsNothing);
    });
  });
}

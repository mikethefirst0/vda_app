import 'dart:async';
import 'dart:convert';
import 'dart:io';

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
  });

  tearDown(() {
    _setSystemLocale(const [Locale('ru')]);
    welcomeEnabled = false;
  });

  Future<void> start(WidgetTester t) async {
    t.view.physicalSize = const Size(360, 820);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(KeyedSubtree(key: UniqueKey(), child: const App()));
    await t.pumpAndSettle();
  }

  group('locale policy', () {
    test('manual choice always wins over the system language', () {
      expect(resolveAppLocale('en', const [Locale('ru')]), const Locale('en'));
      expect(resolveAppLocale('ru', const [Locale('en')]), const Locale('ru'));
    });

    test('system language is followed for supported languages', () {
      expect(resolveAppLocale(null, const [Locale('en')]), const Locale('en'));
      expect(
        resolveAppLocale(null, const [Locale('en', 'US')]),
        const Locale('en'),
      );
      expect(resolveAppLocale(null, const [Locale('ru')]), const Locale('ru'));
      expect(
        resolveAppLocale('system', const [Locale('en')]),
        const Locale('en'),
      );
    });

    test('unsupported system languages fall back to Russian', () {
      expect(resolveAppLocale(null, const [Locale('de')]), const Locale('ru'));
      expect(
        resolveAppLocale(null, const [Locale('de'), Locale('ru')]),
        const Locale('ru'),
      );
      expect(
        resolveAppLocale(null, const [Locale('de'), Locale('en')]),
        const Locale('en'),
      );
      expect(resolveAppLocale(null, const []), const Locale('ru'));
    });
  });

  test('both ARB files have the same non-empty keys', () {
    Map<String, dynamic> read(String name) =>
        jsonDecode(File('lib/l10n/$name').readAsStringSync())
            as Map<String, dynamic>;
    final ru = read('app_ru.arb');
    final en = read('app_en.arb');
    Iterable<String> keys(Map<String, dynamic> m) =>
        m.keys.where((k) => !k.startsWith('@'));
    expect(keys(en).toSet(), keys(ru).toSet());
    for (final k in keys(ru)) {
      expect((ru[k] as String).trim(), isNotEmpty, reason: 'ru.$k');
      expect((en[k] as String).trim(), isNotEmpty, reason: 'en.$k');
      expect(
        (en[k] as String).contains('{'),
        (ru[k] as String).contains('{'),
        reason: 'placeholders $k',
      );
    }
  });

  testWidgets('English override: navigation, settings and appearance', (
    t,
  ) async {
    v.put('_locale', 'en', history: false);
    await start(t);
    expect(find.text('My Support'), findsOneWidget);
    for (final label in ['Today', 'Books', 'Steps', 'Groups', 'Practices']) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    expect(find.text('Сегодня'), findsNothing);
    expect(find.byTooltip('Settings'), findsOneWidget);
    await t.tap(find.byTooltip('Settings'));
    await t.pumpAndSettle();
    expect(find.text('Data and access'), findsOneWidget);
    expect(find.text('Appearance and font'), findsOneWidget);
    expect(find.text('Privacy'), findsOneWidget);

    // Help blocks are localized too.
    final backupHelp = find.byKey(settingsBackupHelpKey);
    await t.scrollUntilVisible(
      backupHelp,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await t.ensureVisible(backupHelp);
    await t.pumpAndSettle();
    await t.tap(backupHelp);
    await t.pumpAndSettle();
    expect(find.text('How does it work?'), findsWidgets);
    expect(find.text('1. What the backup file is'), findsOneWidget);

    // Back to the top and into Appearance.
    await t.scrollUntilVisible(
      find.text('Appearance and font'),
      -200,
      scrollable: find.byType(Scrollable).last,
    );
    // Rebuilt rows slide in: let them land before aligning the tile.
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Appearance and font'));
    await t.pumpAndSettle();
    await t.tap(find.text('Appearance and font'));
    await t.pumpAndSettle();
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Cherry'), findsOneWidget);
    expect(find.text('Light'), findsOneWidget);

    // Stored preference values stay Russian while the UI is English.
    await t.tap(find.text('Light'));
    await t.pumpAndSettle();
    expect(v.get('_theme'), 'Светлая');

    // Switching the language applies immediately to the open page.
    await t.tap(find.text('Русский'));
    await t.pumpAndSettle();
    expect(v.get('_locale'), 'ru');
    expect(find.text('Внешний вид'), findsOneWidget);
    expect(find.text('Светлая'), findsOneWidget);
    expect(v.get('_theme'), 'Светлая');
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    expect(find.text('Данные и доступ'), findsOneWidget);
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    expect(find.byTooltip('Настройки'), findsOneWidget);
    expect(find.text('Сегодня'), findsOneWidget);
  });

  testWidgets(
    'system locale: English system shows English, German shows Russian',
    (t) async {
      _setSystemLocale(const [Locale('en')]);
      await start(t);
      expect(find.text('Today'), findsOneWidget);
      expect(find.byTooltip('Settings'), findsOneWidget);

      _setSystemLocale(const [Locale('de')]);
      await start(t);
      expect(find.text('Сегодня'), findsOneWidget);
      expect(find.byTooltip('Настройки'), findsOneWidget);
    },
  );

  testWidgets('welcome tour in English', (t) async {
    welcomeEnabled = true;
    v.put('_locale', 'en', history: false);
    await start(t);
    expect(find.text('Your private space'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    await t.tap(find.text('Next'));
    await t.pumpAndSettle();
    expect(find.text('Protect your entry?'), findsOneWidget);
    await t.tap(find.text('Later'));
    await t.pumpAndSettle();
    expect(find.text('What to show on the home screen?'), findsOneWidget);
    await t.tap(find.text("I'm new"));
    await t.pumpAndSettle();
    expect(homeOrder(), newcomerHome);
    await t.tap(find.text('Start'));
    await t.pumpAndSettle();
    expect(v.get('_welcomed'), true);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
  });

  testWidgets('appearance language chips: System follows the device', (
    t,
  ) async {
    _setSystemLocale(const [Locale('en')]);
    await start(t);
    expect(find.text('Today'), findsOneWidget);
    await t.tap(find.byTooltip('Settings'));
    await t.pumpAndSettle();
    await t.tap(find.text('Appearance and font'));
    await t.pumpAndSettle();
    // Manual Russian wins over the English device.
    await t.tap(find.text('Русский'));
    await t.pumpAndSettle();
    expect(v.get('_locale'), 'ru');
    expect(find.text('Внешний вид'), findsOneWidget);
    // Back to following the system language.
    await t.tap(find.text('Система'));
    await t.pumpAndSettle();
    expect(v.get('_locale'), isNull);
    expect(find.text('Appearance'), findsOneWidget);
  });
}

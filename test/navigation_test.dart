import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

void main() {
  final haptics = <String?>[];

  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
    unlockGate = null;
    welcomeEnabled = false;
    pref('_locale', 'ru');
    haptics.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (c) async {
          if (c.method == 'HapticFeedback.vibrate') haptics.add(c.arguments);
          return null;
        });
  });

  Future<void> start(
    WidgetTester t, {
    double scale = 1,
    Size size = const Size(360, 820),
  }) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    t.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearAllTestValues);
    await t.pumpWidget(const App());
    await t.pumpAndSettle();
  }

  Finder inBar(Finder f) =>
      find.descendant(of: find.byType(NavigationBar), matching: f);

  testWidgets('only the selected tab has a filled icon', (t) async {
    await start(t);
    expect(inBar(find.byIcon(Icons.spa)), findsOneWidget);
    expect(inBar(find.byIcon(Icons.menu_book_outlined)), findsOneWidget);
    await t.tap(inBar(find.text('Книги')));
    await t.pumpAndSettle();
    expect(inBar(find.byIcon(Icons.menu_book)), findsOneWidget);
    expect(inBar(find.byIcon(Icons.spa_outlined)), findsOneWidget);
  });

  testWidgets('one selection haptic per tab change, none on reselect', (
    t,
  ) async {
    await start(t);
    await t.tap(inBar(find.text('Сегодня')));
    await t.pumpAndSettle();
    expect(haptics, isEmpty);
    await t.tap(inBar(find.text('Шаги')));
    await t.pumpAndSettle();
    expect(haptics, ['HapticFeedbackType.selectionClick']);
  });

  testWidgets('tabs cross-fade and the old one leaves', (t) async {
    await start(t);
    await t.tap(inBar(find.text('Книги')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 40));
    expect(find.byType(TodayHeader), findsOneWidget);
    await t.pumpAndSettle();
    expect(find.byType(TodayHeader), findsNothing);
  });

  testWidgets('motion switch off changes tabs instantly', (t) async {
    pref('_motion', false);
    await start(t);
    await t.tap(inBar(find.text('Книги')));
    await t.pump();
    await t.pump();
    expect(find.byType(TodayHeader), findsNothing);
  });

  testWidgets('bar fits 200% text on a narrow phone', (t) async {
    await start(t, scale: 2, size: const Size(320, 700));
    for (final tab in ['Книги', 'Шаги', 'Группы', 'Практики', 'Сегодня']) {
      await t.tap(inBar(find.text(tab)));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    }
  });

  test('bar labels keep 4.5:1 in every palette and both themes', () {
    double ratio(Color a, Color b) {
      final x = a.computeLuminance() + 0.05, y = b.computeLuminance() + 0.05;
      return x > y ? x / y : y / x;
    }

    for (final paper in [false, true]) {
      pref('_paper', paper);
      for (final palette in palettes.keys) {
        pref('_palette', palette);
        for (final brightness in Brightness.values) {
          final theme = appTheme(brightness);
          final bar = theme.navigationBarTheme.backgroundColor!;
          for (final color in [
            theme.colorScheme.onSurface,
            theme.colorScheme.onSurfaceVariant,
          ]) {
            expect(
              ratio(color, bar),
              greaterThanOrEqualTo(4.5),
              reason: '$palette ${brightness.name} paper=$paper',
            );
          }
        }
      }
    }
  });
}

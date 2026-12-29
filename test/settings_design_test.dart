import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

void main() {
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
  });

  Future<void> openSettings(
    WidgetTester t, {
    Size size = const Size(420, 3000),
    Brightness brightness = Brightness.light,
    double textScale = 1,
  }) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        navigatorKey: nav,
        scaffoldMessengerKey: msg,
        theme: appTheme(brightness),
        builder: (c, child) => MediaQuery(
          data: MediaQuery.of(c)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: const Scaffold(),
      ),
    );
    settings();
    await t.pumpAndSettle();
  }

  testWidgets('rows are grouped into cards with badges and subtitles', (
    t,
  ) async {
    await openSettings(t);

    Finder cardOf(String title) =>
        find.ancestor(of: find.text(title), matching: find.byType(Card));
    Element card(String title) => cardOf(title).evaluate().single;

    expect(card(L.settingsAppearanceTile), card(L.settingsFeedsTile));
    expect(card(L.settingsRemindersTile), card(L.eveningTitle));
    expect(card(L.settingsSetPassword), card(L.settingsGroupsBeforeUnlock));
    expect(card(L.qrSendTitle), card(L.settingsAdvancedTitle));
    expect(card(L.settingsAppearanceTile), isNot(card(L.eveningTitle)));
    for (final sub in [
      L.settingsAppearanceSub,
      L.settingsHomeSub,
      L.settingsFeedsSub,
      L.settingsRemindersSub,
    ]) {
      expect(find.text(sub), findsOneWidget);
    }
    final row = find.widgetWithText(ListTile, L.settingsAppearanceTile);
    expect(t.getSize(row).height, greaterThanOrEqualTo(Space.touch));
    expect(
      find.descendant(of: row, matching: find.byIcon(Icons.palette_outlined)),
      findsOneWidget,
    );
  });

  testWidgets('wipe sits alone in its own outlined zone below the rest', (
    t,
  ) async {
    await openSettings(t);

    final wipe = find.byKey(const ValueKey('wipe-data'));
    final card = find.ancestor(of: wipe, matching: find.byType(Card));
    expect(
      find.descendant(of: card, matching: find.byType(ListTile)),
      findsOneWidget,
    );
    final shape = t.widget<Card>(card).shape! as RoundedRectangleBorder;
    expect(shape.side.color, appTheme(Brightness.light).colorScheme.error);
    expect(find.text(L.settingsDangerHead), findsOneWidget);
    expect(
      t.getTopLeft(wipe).dy,
      greaterThan(t.getTopLeft(find.text(L.updateTitle)).dy),
    );
  });

  for (final brightness in Brightness.values) {
    testWidgets('200% text on a narrow phone, ${brightness.name}', (t) async {
      await openSettings(
        t,
        size: const Size(360, 720),
        brightness: brightness,
        textScale: 2,
      );
      final scroll = find.byType(Scrollable).first;
      await t.scrollUntilVisible(
        find.text(L.aboutLine(appVersion)),
        300,
        scrollable: scroll,
      );
      expect(t.takeException(), isNull);
    });
  }
}

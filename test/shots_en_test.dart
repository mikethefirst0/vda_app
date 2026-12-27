// English screenshots for the README. Run:
// flutter test test/shots_en_test.dart --update-goldens --dart-define=SHOTS=true
import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

const shots = bool.fromEnvironment('SHOTS');

Future<void> fonts() async {
  final text = FontLoader('Roboto');
  for (final f in ['segoeui.ttf', 'segoeuib.ttf', 'seguisb.ttf']) {
    final file = File('C:/Windows/Fonts/$f');
    if (file.existsSync()) {
      text.addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
    }
  }
  await text.load();
  final icons = FontLoader('MaterialIcons')
    ..addFont(
      Future.value(
        ByteData.sublistView(
          File(
            'C:/src/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
          ).readAsBytesSync(),
        ),
      ),
    );
  await icons.load();
}

void main() {
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
    v.put('_locale', 'en', history: false);
  });

  Future<void> start(WidgetTester t) async {
    await fonts();
    t.view.physicalSize = const Size(720, 1560);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(const App());
    await t.pumpAndSettle();
  }

  Future<void> press(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.pumpAndSettle();
    await t.tap(f);
    await t.pumpAndSettle();
  }

  Future<void> shot(WidgetTester t, String name) => expectLater(
    find.byType(App),
    matchesGoldenFile('../docs/screenshots/$name.png'),
  );

  testWidgets('en-01 Today, builder and daily readers', (t) async {
    await start(t);
    await shot(t, 'en-01-home');
    await t.scrollUntilVisible(
      find.text('Customize home screen'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await press(t, find.text('Customize home screen'));
    await shot(t, 'en-02-builder');
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(
      find.byTooltip('Set up daily readers'),
      -300,
      scrollable: find.byType(Scrollable).first,
    );
    await press(t, find.byTooltip('Set up daily readers'));
    await shot(t, 'en-03-readers');
  }, skip: !shots);

  testWidgets('en-10 English Groups tab', (t) async {
    await start(t);
    await press(t, find.text('Groups'));
    await shot(t, 'en-10-groups');
  }, skip: !shots);

  testWidgets('en-12 Quiet pause and reminders', (t) async {
    await start(t);
    await t.scrollUntilVisible(
      find.text('Quiet pause'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await t.ensureVisible(find.text('Quiet pause'));
    await t.pumpAndSettle();
    await t.tap(find.text('Quiet pause'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    await t.pump(const Duration(milliseconds: 400));
    // Stop the breathing animation so the frame is stable for the golden.
    await t.tap(find.text('Stop the motion'));
    await t.pumpAndSettle();
    await shot(t, 'en-12-quiet');
    await t.tap(find.text('Finish'));
    await t.pumpAndSettle();
    await press(t, find.byTooltip('Settings'));
    await press(t, find.text('Reminders'));
    await shot(t, 'en-13-reminders');
  }, skip: !shots);
}

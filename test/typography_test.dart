import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

void main() {
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
  });

  Future<void> pumpHead(WidgetTester t, {double scale = 1}) async {
    t.view.physicalSize = const Size(360, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        theme: appTheme(Brightness.light),
        home: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: Scaffold(
            body: ListView(children: [head('A rather long section heading')]),
          ),
        ),
      ),
    );
  }

  testWidgets('head() uses the titleLarge style and is a header', (t) async {
    final handle = t.ensureSemantics();
    await pumpHead(t);
    final style = t.widget<Text>(find.byType(Text).first).style!;
    expect(style.fontSize, 21);
    expect(style.fontWeight, FontWeight.w600);
    expect(style.letterSpacing, -0.2);
    expect(
      t.getSemantics(find.byType(Text).first),
      isSemantics(isHeader: true),
    );
    handle.dispose();
  });

  testWidgets('head() wraps without overflow at 200% text', (t) async {
    await pumpHead(t, scale: 2);
    expect(t.takeException(), isNull);
  });

  testWidgets('the scale keeps the chosen reading font', (t) async {
    pref('_font', '\u041c\u043e\u043d\u043e');
    late TextTheme text;
    await t.pumpWidget(
      MaterialApp(
        theme: appTheme(Brightness.dark),
        home: Builder(
          builder: (context) {
            text = Theme.of(context).textTheme;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(text.titleLarge!.fontFamily, familyName);
    expect(text.headlineSmall!.fontSize, 22);
    expect(text.bodyMedium!.height, 1.45);
  });
}

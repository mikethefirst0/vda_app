import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

void main() {
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
  });

  Future<void> pump(WidgetTester t, VoidCallback onTap) => t.pumpWidget(
    MaterialApp(
      home: Scaffold(body: Center(child: tile('Пункт', onTap))),
    ),
  );

  double scale(WidgetTester t) =>
      t.widget<AnimatedScale>(find.byType(AnimatedScale)).scale;

  testWidgets('tile shrinks while pressed and springs back', (t) async {
    var taps = 0;
    await pump(t, () => taps++);
    final g = await t.startGesture(t.getCenter(find.text('Пункт')));
    await t.pump();
    expect(scale(t), lessThan(1));
    await g.up();
    await t.pumpAndSettle();
    expect(scale(t), 1);
    expect(taps, 1);
  });

  testWidgets('no shrink when motion is off', (t) async {
    v.put('_motion', false, history: false);
    await pump(t, () {});
    final g = await t.startGesture(t.getCenter(find.text('Пункт')));
    await t.pump();
    expect(scale(t), 1);
    await g.up();
  });
}

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

void main() {
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
    unlockGate = null;
    pref('_locale', 'ru');
  });

  Widget host(String state, {bool still = false}) => MaterialApp(
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: still),
        child: Scaffold(
          body: ListView(
            children: [
              StateSwitch(
                child: SizedBox(
                  key: ValueKey(state),
                  height: state == 'loading' ? 40 : 200,
                  child: Text(state),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  double height(WidgetTester t) => t.getSize(find.byType(StateSwitch)).height;

  testWidgets('cross-fades states and glides the height', (t) async {
    await t.pumpWidget(host('loading'));
    await t.pumpWidget(host('content'));
    await t.pump(const Duration(milliseconds: 150));
    expect(find.text('loading'), findsOneWidget);
    expect(height(t), inExclusiveRange(40, 200));
    await t.pumpAndSettle();
    expect(find.text('loading'), findsNothing);
    expect(height(t), 200);
  });

  testWidgets('a quick return to the previous state does not clash', (t) async {
    await t.pumpWidget(host('loading'));
    await t.pumpWidget(host('content'));
    await t.pump(const Duration(milliseconds: 50));
    await t.pumpWidget(host('loading'));
    await t.pump(const Duration(milliseconds: 50));
    expect(t.takeException(), isNull);
    await t.pumpAndSettle();
    expect(find.text('content'), findsNothing);
  });

  testWidgets('swaps instantly with system animations off', (t) async {
    await t.pumpWidget(host('loading', still: true));
    await t.pumpWidget(host('content', still: true));
    expect(find.text('loading'), findsNothing);
    expect(height(t), 200);
  });

  testWidgets('swaps instantly with the in-app motion switch off', (t) async {
    pref('_motion', false);
    await t.pumpWidget(host('loading'));
    await t.pumpWidget(host('content'));
    expect(find.text('loading'), findsNothing);
    expect(height(t), 200);
  });

  testWidgets('meeting badge flies from the card into the editor', (t) async {
    v.put(
      '${meetingPlanPrefix}hero',
      const MeetingPlan(
        id: '${meetingPlanPrefix}hero',
        title: 'Группа',
        day: 1,
        minute: 600,
        place: '',
        note: '',
        lead: -1,
      ).toMap(),
    );
    await t.pumpWidget(const App());
    await t.pumpAndSettle();
    meetingPlanPage();
    await t.pumpAndSettle();
    final tag = find.byWidgetPredicate(
      (w) => w is Hero && w.tag == 'meeting-badge-${meetingPlanPrefix}hero',
    );
    expect(tag, findsOneWidget);
    await t.tap(find.byKey(const ValueKey('meeting-${meetingPlanPrefix}hero')));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(tag, findsOneWidget);
    expect(find.byKey(const ValueKey('meeting-title')), findsOneWidget);
  });
}

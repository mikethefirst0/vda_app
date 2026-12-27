import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

void main() {
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
    unlockGate = null;
  });

  Future<void> host(WidgetTester t) async {
    t.view.physicalSize = const Size(360, 820);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        navigatorKey: nav,
        scaffoldMessengerKey: msg,
        home: const Scaffold(body: Text('Главная')),
      ),
    );
  }

  Finder title(String s) =>
      find.descendant(of: find.byType(AppBar), matching: find.text(s));

  testWidgets('Ярлык «Таймер» открывает таймер', (t) async {
    await host(t);
    unawaited(runShortcut('timer', locked: false));
    await t.pumpAndSettle();
    expect(title('Таймер'), findsOneWidget);
  });

  testWidgets('Ярлык «Тихая пауза» открывает паузу', (t) async {
    await host(t);
    unawaited(runShortcut('quiet', locked: false));
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));
    expect(title('Тихая пауза'), findsOneWidget);
  });

  testWidgets('Кризисная при блокировке ждёт входа', (t) async {
    await host(t);
    unawaited(runShortcut('crisis', locked: true));
    await t.pumpAndSettle();
    expect(title('Кризисная'), findsNothing);
    final gate = unlockGate!;
    unlockGate = null;
    gate.complete();
    await t.pumpAndSettle();
    expect(title('Кризисная'), findsOneWidget);
  });

  testWidgets('Кризисная до входа открывается сразу при _quick', (t) async {
    await host(t);
    pref('_quick', true);
    unawaited(runShortcut('crisis', locked: true));
    await t.pumpAndSettle();
    expect(title('Кризисная'), findsOneWidget);
    expect(unlockGate, isNull);
  });

  testWidgets('Неизвестное действие ничего не открывает', (t) async {
    await host(t);
    await runShortcut('other', locked: false);
    await runShortcut(null, locked: false);
    await t.pumpAndSettle();
    expect(find.text('Главная'), findsOneWidget);
    expect(find.byType(AppBar), findsNothing);
  });
}

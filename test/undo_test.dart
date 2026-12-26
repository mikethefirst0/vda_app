import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

void main() {
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
  });

  Future<void> host(WidgetTester t) => t.pumpWidget(
    MaterialApp(
      navigatorKey: nav,
      scaffoldMessengerKey: msg,
      home: const Scaffold(),
    ),
  );

  testWidgets('Отменить возвращает убранную отметку', (t) async {
    await host(t);
    final data = {'preview': 'Фраза', 'c': 0, 'i': 0};
    pref('mark:book-1:x', data);
    removeWithUndo('mark:book-1:x', 'Отметка убрана');
    await t.pumpAndSettle();
    expect(v.get('mark:book-1:x'), isNull);
    expect(find.text('Отметка убрана'), findsOneWidget);
    await t.tap(find.text('Отменить'));
    await t.pumpAndSettle();
    expect(v.get('mark:book-1:x'), data);
  });

  testWidgets('Нечего убирать: без уведомления', (t) async {
    await host(t);
    removeWithUndo('mark:none', 'Отметка убрана');
    await t.pumpAndSettle();
    expect(find.text('Отменить'), findsNothing);
  });
}

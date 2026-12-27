import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

void main() {
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
  });

  test('112 разрешён как короткий номер, остальные правила прежние', () {
    expect(dialNumber('112'), '112');
    expect(dialNumber('12'), isNull);
    expect(dialNumber('+7 900 000-00-00'), '+79000000000');
  });

  for (final (name, open) in [
    ('Самоуспокоение', calmDeck),
    ('Мне нужна поддержка', support),
  ]) {
    testWidgets('Кнопка «Позвонить 112»: $name', (t) async {
      t.view.physicalSize = const Size(360, 820);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        MaterialApp(
          navigatorKey: nav,
          scaffoldMessengerKey: msg,
          home: const Scaffold(),
        ),
      );
      open();
      await t.pumpAndSettle();
      final button = find.text('Позвонить 112');
      await t.scrollUntilVisible(
        button,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(button, findsOneWidget);
    });
  }
}

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

void main() {
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
  });

  for (final tab in ['Сегодня', 'Книги', 'Шаги', 'Группы', 'Практики']) {
    testWidgets('Доступность вкладки «$tab»', (t) async {
      t.view.physicalSize = const Size(360, 820);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final handle = t.ensureSemantics();
      await t.pumpWidget(const App());
      await t.pumpAndSettle();
      await t.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(tab),
        ),
      );
      await t.pumpAndSettle();
      await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(t, meetsGuideline(androidTapTargetGuideline));
      handle.dispose();
    });
  }

  testWidgets('Кнопки верхней панели подписаны', (t) async {
    t.view.physicalSize = const Size(360, 820);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const App());
    await t.pumpAndSettle();
    expect(find.byTooltip('Настройки'), findsOneWidget);
    expect(find.byTooltip('Поиск'), findsOneWidget);
    expect(find.byTooltip('Тихая пауза'), findsOneWidget);
  });
}

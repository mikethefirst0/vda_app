import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

void main() {
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
  });

  Future<void> start(WidgetTester t) async {
    t.view.physicalSize = const Size(360, 780);
    t.view.devicePixelRatio = 1;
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

  InputChip pickedChip(WidgetTester t, String word) =>
      t.widget<InputChip>(find.widgetWithText(InputChip, word));

  testWidgets(
    'Лепесток раскрывает чувства, выбранное крупно видно и удаляется',
    (t) async {
      await start(t);
      openFeelings();
      await t.pumpAndSettle();

      await press(t, find.text('Стыд'));
      expect(find.text('Стыд: подробнее'), findsOneWidget);
      expect(find.text('Неловкость'), findsOneWidget);
      expect(find.text('Стыд за себя'), findsOneWidget);

      await press(t, find.widgetWithText(FilterChip, 'Вина'));
      expect(v.get('_chosenFeelings'), ['Вина']);
      final chip = pickedChip(t, 'Вина');
      final label = chip.label as Text;
      expect(label.style?.fontSize, 22);
      expect(label.style?.fontWeight, FontWeight.w700);

      await press(t, find.byTooltip('Убрать'));
      expect(v.get('_chosenFeelings'), isEmpty);
      expect(find.byType(InputChip), findsNothing);
      expect(find.text('Выбранные чувства'), findsNothing);
      expect(find.text('Своё чувство'), findsOneWidget);
    },
  );

  testWidgets('Ручной выбор работает на всех вкладках и сохраняется', (
    t,
  ) async {
    await start(t);
    openFeelings();
    await t.pumpAndSettle();
    expect(find.text('Своё чувство'), findsOneWidget);

    await press(t, find.text('Своё чувство'));
    await t.enterText(find.byType(TextFormField), '  Своя   нежность ');
    await press(t, find.text('Готово'));
    expect(find.widgetWithText(InputChip, 'Своя нежность'), findsOneWidget);
    expect(v.get('_chosenFeelings'), ['Своя нежность']);

    await press(t, find.text('Ветви'));
    expect(find.text('Своё чувство'), findsOneWidget);
    expect(
      find.textContaining('появятся крупными буквами сверху и сохранятся'),
      findsOneWidget,
    );
    await press(t, find.text('Стыд'));
    await press(t, find.widgetWithText(FilterChip, 'Вина'));
    expect(v.get('_chosenFeelings'), contains('Вина'));

    await press(t, find.text('Поиск'));
    expect(find.text('Своё чувство'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'благод');
    await t.pumpAndSettle();
    await press(t, find.widgetWithText(FilterChip, 'Благодарность'));
    expect(v.get('_chosenFeelings'), contains('Благодарность'));

    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    openFeelings();
    await t.pumpAndSettle();
    expect(find.text('Выбранные чувства'), findsOneWidget);
    expect(find.byType(InputChip), findsNWidgets(3));
    expect(pickedChip(t, 'Вина').label, isA<Text>());
    expect(
      ((pickedChip(t, 'Благодарность').label as Text).style?.fontSize),
      22,
    );

    await press(t, find.byTooltip('Очистить выбранные'));
    expect(v.get('_chosenFeelings'), isEmpty);
    expect(find.byType(InputChip), findsNothing);
  });

  testWidgets('Своё чувство не сохраняет пустое и дубли', (t) async {
    await start(t);
    openFeelings();
    await t.pumpAndSettle();

    Future<void> add(String value) async {
      await press(t, find.text('Своё чувство'));
      await t.enterText(find.byType(TextFormField), value);
      await press(t, find.text('Готово'));
    }

    await add('   ');
    expect(v.get('_chosenFeelings'), isNull);
    expect(find.byType(InputChip), findsNothing);

    await add(' Вина ');
    expect(find.widgetWithText(InputChip, 'Вина'), findsOneWidget);

    await add(' вина ');
    expect(find.byType(InputChip), findsOneWidget);
    expect(v.get('_chosenFeelings'), ['Вина']);
  });

  testWidgets('Режимы выбора из записи и публичный список не меняют личные', (
    t,
  ) async {
    pref('_chosenFeelings', ['Смелость']);
    await start(t);

    openFeelings(pick: true);
    await t.pumpAndSettle();
    expect(find.byType(InputChip), findsNothing);
    await press(t, find.widgetWithText(FilterChip, 'Тревога'));
    expect(v.get('_chosenFeelings'), ['Смелость']);
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();

    openFeelings(public: true);
    await t.pumpAndSettle();
    expect(find.byType(InputChip), findsNothing);
    await press(t, find.widgetWithText(FilterChip, 'Тревога'));
    expect(v.get('_chosenFeelings'), ['Смелость']);
  });
}

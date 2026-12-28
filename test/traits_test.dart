import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

void main() {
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

  Future<void> openTraits(WidgetTester t) async {
    await start(t);
    await press(t, find.text('Группы'));
    await press(t, find.text('14 характерных особенностей'));
    await press(t, find.text('Авторские подсказки'));
  }

  testWidgets('«14 черт»: пункт раскрывает другой список и оборотную сторону', (
    t,
  ) async {
    await openTraits(t);
    expect(find.text('14 черт'), findsOneWidget);
    expect(find.textContaining('не официальный перевод'), findsOneWidget);
    expect(find.text('1. Изоляция'), findsOneWidget);
    expect(
      find.text('Оборотная сторона: Пробую безопасный контакт'),
      findsOneWidget,
    );
    expect(find.text('Другой список: Запугивание'), findsNothing);

    await press(t, find.text('1. Изоляция'));
    expect(find.text('Другой список: Запугивание'), findsOneWidget);
    expect(
      find.text('Оборотная сторона: Говорю о страхе без давления'),
      findsOneWidget,
    );

    await press(t, find.text('1. Изоляция'));
    expect(find.text('Другой список: Запугивание'), findsNothing);
    expect(
      find.text('Оборотная сторона: Пробую безопасный контакт'),
      findsOneWidget,
    );
  });

  testWidgets('«14 черт»: все 14 пунктов пронумерованы по порядку', (t) async {
    await openTraits(t);
    expect(traitRows, hasLength(14));
    for (var i = 0; i < traitRows.length; i++) {
      final title = find.text('${i + 1}. ${traitRows[i][0]}');
      await t.scrollUntilVisible(
        title,
        160,
        scrollable: find.byType(Scrollable).first,
      );
      expect(title, findsOneWidget);
      expect(
        find.text('Оборотная сторона: ${traitRows[i][1]}'),
        findsOneWidget,
      );
    }
  });
}

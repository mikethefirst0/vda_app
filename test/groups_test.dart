import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';
import 'package:vda_app/group_texts.dart';

void main() {
  test('Все материалы РКО есть локально, четыре списка согласованы', () {
    expect(readings.keys.toSet(), groupTitles.keys.toSet());
    for (final id in ['12steps', '12traditions', 'promises']) {
      expect(readings[id], hasLength(12));
    }
    for (final id in [
      'laundry_list',
      'flip-side-luandry-list',
      'other-list',
      'flip-side-other-list',
    ]) {
      expect(readings[id], hasLength(14));
    }
    for (final items in readings.values) {
      expect(items, isNotEmpty);
      for (final text in items) {
        expect(text.trim(), isNotEmpty);
        expect(text, isNot(contains('Макет страницы')));
      }
    }
  });
  testWidgets('Группы: чтение без сети, следующий пункт и весь список', (
    t,
  ) async {
    t.view.physicalSize = const Size(360, 740);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const App());
    await t.pump(const Duration(seconds: 3));
    await t.pumpAndSettle();
    Future<void> tap(String s) async {
      if (find.text(s).evaluate().isEmpty) {
        // Lazily built list: jump back to the top and search downwards.
        await t.drag(find.byType(ListView).first, const Offset(0, 2000));
        await t.pumpAndSettle();
        await t.scrollUntilVisible(
          find.text(s),
          120,
          scrollable: find.byType(Scrollable).first,
        );
      }
      await t.ensureVisible(find.text(s));
      await t.pumpAndSettle();
      await t.tap(find.text(s));
      await t.pumpAndSettle();
    }

    Future<void> step(String tooltip) async {
      await t.tap(find.byTooltip(tooltip));
      await t.pumpAndSettle();
    }

    await tap('Группы');
    await tap('12 Шагов');
    expect(find.text('1 / 12'), findsOneWidget);
    await step('Следующий пункт');
    await tap('По одному');
    expect(
      find.text(readings['12steps']![1], findRichText: true),
      findsWidgets,
    );
    expect(
      find.text(readings['12steps']![0], findRichText: true),
      findsNothing,
    );
    await tap('Весь список');
    await step('Предыдущий пункт');
    expect(find.text('1 / 12'), findsOneWidget);
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    expect(find.text('14 черт попарно'), findsNothing);
    await tap('14 характерных особенностей');
    await tap('14 черт попарно');
    await tap('По одному');
    final more = find.text('Показать вторую пару');
    await t.ensureVisible(more);
    await t.pumpAndSettle();
    await t.tap(more);
    await t.pumpAndSettle();
    for (final id in [
      'laundry_list',
      'flip-side-luandry-list',
      'other-list',
      'flip-side-other-list',
    ]) {
      expect(find.text(readings[id]![0], findRichText: true), findsWidgets);
    }
    await step('Следующий пункт');
    expect(find.text('2 / 14'), findsOneWidget);
  });
  testWidgets('Читалка: переход к предыдущему и следующему тексту', (t) async {
    t.view.physicalSize = const Size(360, 780);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const App());
    await t.pump(const Duration(seconds: 3));
    await t.pumpAndSettle();
    Future<void> tap(String s) async {
      if (find.text(s).evaluate().isEmpty) {
        // Lazily built list: jump back to the top and search downwards.
        await t.drag(find.byType(ListView).first, const Offset(0, 2000));
        await t.pumpAndSettle();
        await t.scrollUntilVisible(
          find.text(s),
          120,
          scrollable: find.byType(Scrollable).first,
        );
      }
      await t.ensureVisible(find.text(s));
      await t.pumpAndSettle();
      await t.tap(find.text(s));
      await t.pumpAndSettle();
    }

    Future<void> step(String tooltip) async {
      await t.tap(find.byTooltip(tooltip));
      await t.pumpAndSettle();
    }

    await tap('Группы');
    await tap('12 Шагов');
    expect(find.text('1 / 12'), findsOneWidget);
    await tap('Следующий текст');
    expect(find.text('12 Традиций'), findsOneWidget);
    expect(find.text('1 / 12'), findsOneWidget);
    await tap('Предыдущий текст');
    expect(find.text('12 Шагов'), findsOneWidget);
    await tap('По одному');
    await step('Предыдущий пункт');
    expect(find.text('Решение • любящий родитель'), findsOneWidget);
    final tail = readings['the_solution']!.length;
    expect(find.text('$tail / $tail'), findsOneWidget);
    await step('Следующий пункт');
    expect(find.text('12 Шагов'), findsOneWidget);
    expect(find.text('1 / 12'), findsOneWidget);
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await tap('14 характерных особенностей');
    await tap('14 черт попарно');
    expect(find.text('1 / 14'), findsOneWidget);
    await tap('Следующий текст');
    expect(find.text('14 характерных особенностей'), findsOneWidget);
    expect(find.text('1 / 14'), findsOneWidget);
    await tap('Следующий текст');
    expect(find.text('Оборотная сторона'), findsOneWidget);
    expect(find.text('1 / 14'), findsOneWidget);
  });
}

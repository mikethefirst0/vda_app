import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance() + 0.05;
  final y = b.computeLuminance() + 0.05;
  return x > y ? x / y : y / x;
}

void main() {
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
  });

  Future<void> start(
    WidgetTester t, {
    Size size = const Size(400, 800),
    double textScale = 1,
  }) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    t.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await t.pumpWidget(const App());
    await t.pumpAndSettle();
  }

  Color itemColor(WidgetTester t, String number) => t
      .widget<Material>(
        find
            .ancestor(of: find.text(number), matching: find.byType(Material))
            .first,
      )
      .color!;

  testWidgets('only the item being read sits on a tonal surface', (t) async {
    await start(t);
    openGroup('12steps');
    await t.pumpAndSettle();

    final scheme = Theme.of(t.element(find.text('1'))).colorScheme;
    expect(itemColor(t, '1'), scheme.surfaceContainerLow);
    expect(itemColor(t, '2'), Colors.transparent);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);

    await t.tap(find.byTooltip(L.grNextItem));
    await t.pumpAndSettle();
    expect(itemColor(t, '2'), scheme.surfaceContainerLow);
    final bar = t.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bar.value, closeTo(2 / 12, 1e-6));
  });

  testWidgets('progress jumps without a tween when motion is off', (t) async {
    pref('_motion', false);
    await start(t);
    openGroup('12steps');
    await t.pumpAndSettle();
    await t.tap(find.byTooltip(L.grNextItem));
    await t.pump();
    await t.pump();
    final bar = t.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bar.value, closeTo(2 / 12, 1e-6));
  });

  test('reader cards follow the paper tone and stay readable', () {
    for (final palette in palettes.keys) {
      for (final tone in readerTones.keys) {
        for (final brightness in Brightness.values) {
          v.rows = {};
          pref('_palette', palette);
          pref('_rtheme', tone);
          final theme = readerTheme(appTheme(brightness));
          final scheme = theme.colorScheme;
          final why = '$palette / $tone / ${brightness.name}';
          expect(
            theme.cardTheme.color,
            scheme.surfaceContainerLow,
            reason: why,
          );
          for (final ink in [scheme.onSurface, scheme.primary]) {
            expect(
              _contrast(ink, scheme.surfaceContainerLow),
              greaterThanOrEqualTo(4.5),
              reason: why,
            );
          }
        }
      }
    }
  });

  testWidgets('group readings share one card per part of the meeting', (
    t,
  ) async {
    await start(t, size: const Size(420, 3000));
    await t.tap(find.text(L.navGroups));
    await t.pumpAndSettle();

    Element card(String title) => find
        .ancestor(of: find.text(title), matching: find.byType(Card))
        .evaluate()
        .single;
    expect(card('Проблема'), card('12 Шагов'));
    expect(card('12 Традиций'), card('Заключительная молитва'));
    expect(card('Проблема'), isNot(card('12 Традиций')));
    final row = find.widgetWithText(ListTile, 'Проблема');
    expect(t.getSize(row).height, greaterThanOrEqualTo(Space.touch));
  });

  testWidgets('200% text: group reader and readings do not overflow', (
    t,
  ) async {
    await start(t, size: const Size(360, 720), textScale: 2);
    await t.tap(find.text(L.navGroups));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(
      find.text('Официальная преамбула'),
      300,
      scrollable: find.byType(Scrollable).hitTestable().first,
    );
    expect(t.takeException(), isNull);
    openGroup('12steps');
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });

  testWidgets('empty quote shelf explains itself', (t) async {
    await start(t);
    quoteShelf();
    await t.pumpAndSettle();
    expect(find.text(L.quotesEmptyFavorites), findsOneWidget);
    expect(find.byIcon(Icons.star_border_rounded), findsOneWidget);
  });

  testWidgets('saved quote has an accent edge', (t) async {
    await start(t);
    v.put('favorite:daily-x:0:0:0:5', {
      'c': 0,
      'i': 0,
      'preview': 'Тихая мысль',
      'title': 'Тема дня',
    });
    quoteShelf();
    await t.pumpAndSettle();
    final card = find.ancestor(
      of: find.text('Тихая мысль'),
      matching: find.byType(Card),
    );
    final primary = Theme.of(t.element(card)).colorScheme.primary;
    expect(
      find.descendant(
        of: card,
        matching: find.byWidgetPredicate(
          (w) => w is ColoredBox && w.color == primary,
        ),
      ),
      findsOneWidget,
    );
  });
}

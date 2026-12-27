import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (la > lb ? la + .05 : lb + .05) / (la > lb ? lb + .05 : la + .05);
}

void main() {
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
    unlockGate = null;
  });

  test('Вишня — палитра по умолчанию, остальные сохранены', () {
    expect(defaultPalette, 'Вишня');
    expect(palettes.keys.first, 'Вишня');
    expect(palettes[defaultPalette], const Color(0xff7a2e35));
    expect(palettes.keys, containsAll(['Лес', 'Лаванда', 'Море', 'Терракота']));
    expect(palettes.length, 5);
  });

  test('Без выбора используется Вишня, сохранённый Лес побеждает', () {
    for (final brightness in Brightness.values) {
      final expected = ColorScheme.fromSeed(
        seedColor: palettes[defaultPalette]!,
        brightness: brightness,
      );
      expect(appTheme(brightness).colorScheme.primary, expected.primary);
    }
    v.put('_palette', 'Лес', history: false);
    for (final brightness in Brightness.values) {
      final expected = ColorScheme.fromSeed(
        seedColor: green,
        brightness: brightness,
      );
      expect(appTheme(brightness).colorScheme.primary, expected.primary);
      expect(
        appTheme(brightness).colorScheme.primary,
        isNot(
          ColorScheme.fromSeed(
            seedColor: palettes[defaultPalette]!,
            brightness: brightness,
          ).primary,
        ),
      );
    }
  });

  test('Контраст WCAG AA для всех палитр в светлой и тёмной теме', () {
    for (final name in palettes.keys) {
      v.put('_palette', name, history: false);
      for (final brightness in Brightness.values) {
        final s = appTheme(brightness).colorScheme;
        final label = '$name / ${brightness.name}';
        expect(
          _contrast(s.primary, s.onPrimary),
          greaterThanOrEqualTo(4.5),
          reason: 'primary/onPrimary $label',
        );
        expect(
          _contrast(s.onSurface, s.surface),
          greaterThanOrEqualTo(4.5),
          reason: 'onSurface/surface $label',
        );
      }
    }
  });

  testWidgets('Все палитры перечислены в Настройки → Внешний вид', (t) async {
    t.view.physicalSize = const Size(360, 820);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const App());
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Настройки'));
    await t.pumpAndSettle();
    await t.tap(find.text('Внешний вид и шрифт'));
    await t.pumpAndSettle();
    List<ChoiceChip> paletteChips() => t
        .widgetList<ChoiceChip>(find.byType(ChoiceChip))
        .where((c) => palettes.containsKey((c.label as Text).data))
        .toList();
    String selectedPalette() => (paletteChips()
            .firstWhere((c) => c.selected)
            .label as Text)
        .data!;
    expect(
      paletteChips().map((c) => (c.label as Text).data),
      containsAll(palettes.keys),
    );
    expect(selectedPalette(), 'Вишня');
    await t.tap(find.text('Море'));
    await t.pumpAndSettle();
    expect(v.get('_palette'), 'Море');
    expect(selectedPalette(), 'Море');
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await t.tap(find.text('Внешний вид и шрифт'));
    await t.pumpAndSettle();
    expect(selectedPalette(), 'Море');
  });
}

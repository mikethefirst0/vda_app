import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vda_app/main.dart';

double _ratio(Color a, Color b) {
  final x = a.computeLuminance() + 0.05;
  final y = b.computeLuminance() + 0.05;
  return x > y ? x / y : y / x;
}

void main() {
  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
  });

  /// Every palette, theme, cream-paper setting and reading tone.
  void forEachTheme(void Function(ThemeData theme, String where) check) {
    for (final paper in [false, true]) {
      for (final palette in palettes.keys) {
        for (final brightness in Brightness.values) {
          for (final tone in readerTones.keys) {
            pref('_paper', paper);
            pref('_palette', palette);
            pref('_rtheme', tone);
            check(
              readerTheme(appTheme(brightness)),
              '$palette ${brightness.name} paper=$paper $tone',
            );
          }
        }
      }
    }
  }

  test('text keeps 4.5:1 and outlines 3:1 on every surface', () {
    forEachTheme((theme, where) {
      final s = theme.colorScheme;
      final surfaces = [
        theme.scaffoldBackgroundColor,
        s.surfaceContainerLow,
        s.surfaceContainer,
        s.surfaceContainerHigh,
        s.surfaceContainerHighest,
      ];
      for (final (i, bg) in surfaces.indexed) {
        for (final (name, fg) in [
          ('onSurface', s.onSurface),
          ('onSurfaceVariant', s.onSurfaceVariant),
          ('primary', s.primary),
          ('error', s.error),
        ]) {
          expect(
            _ratio(fg, bg),
            greaterThanOrEqualTo(4.5),
            reason: '$name on surface $i: $where',
          );
        }
        expect(
          _ratio(s.outline, bg),
          greaterThanOrEqualTo(3),
          reason: 'outline on surface $i: $where',
        );
      }
    });
  });

  test('tonal fills and their content keep 4.5:1', () {
    forEachTheme((theme, where) {
      final s = theme.colorScheme;
      for (final (name, fg, bg) in [
        ('primary', s.onPrimary, s.primary),
        ('primaryContainer', s.onPrimaryContainer, s.primaryContainer),
        ('secondaryContainer', s.onSecondaryContainer, s.secondaryContainer),
        ('tertiaryContainer', s.onTertiaryContainer, s.tertiaryContainer),
        ('errorContainer', s.onErrorContainer, s.errorContainer),
        ('error', s.onError, s.error),
      ]) {
        expect(
          _ratio(fg, bg),
          greaterThanOrEqualTo(4.5),
          reason: '$name: $where',
        );
      }
    });
  });

  test('dark cards stand apart from the page', () {
    for (final palette in palettes.keys) {
      pref('_palette', palette);
      final s = appTheme(Brightness.dark).colorScheme;
      expect(
        _ratio(s.surfaceContainerLow, s.surface),
        greaterThanOrEqualTo(1.15),
        reason: palette,
      );
    }
  });

  test('trait tree leaves stay readable', () {
    for (final positive in [true, false]) {
      for (final dark in [true, false]) {
        final t = leafTone(positive, dark);
        expect(_ratio(t.ink, t.fill), greaterThanOrEqualTo(4.5));
        expect(_ratio(t.accent, t.fill), greaterThanOrEqualTo(4.5));
      }
    }
  });
}

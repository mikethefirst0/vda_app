import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Keeps the design sweep from drifting: one icon style and token radii.
void main() {
  final sources = {
    for (final f in Directory('lib').listSync().whereType<File>())
      if (f.path.endsWith('.dart')) f.path: f.readAsStringSync(),
  };

  List<String> offenders(RegExp pattern) => [
    for (final e in sources.entries)
      for (final m in pattern.allMatches(e.value)) '${e.key}: ${m[0]}',
  ];

  test('icons use the outlined/filled family, not rounded variants', () {
    expect(offenders(RegExp(r'Icons\.\w+_(rounded|sharp)\b')), isEmpty);
  });

  test('card-sized corners come from Radii', () {
    expect(
      offenders(RegExp(r'BorderRadius\.circular\((14|16|20|24)\)')),
      isEmpty,
    );
  });
}

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final readme = File('README.md').readAsStringSync();
  final images = RegExp(r'<img\s+src="([^"]+)"')
      .allMatches(readme)
      .map((m) => m.group(1)!)
      .toList();

  test('README: все картинки существуют и лежат в docs/', () {
    expect(images, isNotEmpty);
    for (final path in images) {
      expect(path.startsWith('docs/'), isTrue, reason: path);
      expect(File(path).existsSync(), isTrue, reason: path);
    }
  });

  test('README: галереи экранов заполнены', () {
    for (final name in [
      '06-parts',
      '07-talk',
      '08-calm',
      '10-groups',
      '11-timer',
      '12-tree',
    ]) {
      expect(images, contains('docs/screenshots/$name.png'));
    }
    expect(readme, contains('## По-английски'));
    final english = images.where((p) => p.contains('/en-')).toList();
    expect(english.length, greaterThanOrEqualTo(3));
  });

  test('README: обязательные пользовательские сведения на месте', () {
    expect(readme, contains('не официальный материал ВДА (ACA)'));
    expect(readme, contains('звоните 112'));
    expect(readme, contains('](../../releases)'));
    expect(readme, contains('«Книги → Перенос книг»'));
    expect(readme, contains('«Скрывать экран в недавних»'));
    expect(readme, contains('кнопкой «Повторить»'));
  });
}

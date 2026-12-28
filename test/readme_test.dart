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
      '13-host',
      '14-meetings',
      '15-step',
      '16-evening',
      '17-wipe',
      '18-lock',
    ]) {
      expect(images, contains('docs/screenshots/$name.png'));
    }
    expect(readme, contains('## По-английски'));
    for (final name in [
      'en-34-host',
      'en-35-meetings',
      'en-36-step',
      'en-37-evening',
      'en-38-wipe',
      'en-39-lock',
    ]) {
      expect(images, contains('docs/screenshots/$name.png'));
    }
    final english = images.where((p) => p.contains('/en-')).toList();
    expect(english.length, greaterThanOrEqualTo(12));
  });

  test('README: возможности 3.0.1 описаны', () {
    for (final phrase in [
      '«Провести собрание»',
      '«Мои собрания»',
      'Шаг дня',
      'Итог дня',
      'в фоне',
      'вход по отпечатку пальца',
      '«Стереть все данные»',
      'время последней копии',
    ]) {
      expect(readme, contains(phrase), reason: phrase);
    }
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

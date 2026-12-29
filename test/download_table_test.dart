import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vda_app/main.dart';

void main() {
  final readme = File('README.md').readAsStringSync();
  final workflow = File('.github/workflows/release.yml').readAsStringSync();
  final links = RegExp(
    'https://github.com/$updateRepo/releases/latest/download/([^)\\s]+)',
  ).allMatches(readme).map((m) => m.group(1)!).toList();

  test('README starts with the download table', () {
    final first = RegExp(r'^## .*$', multiLine: true).firstMatch(readme)!;
    expect(first.group(0)!.trim(), '## Скачать / Download');
  });

  test('every direct link is a version-less copy of a built file', () {
    expect(links, hasLength(5));
    for (final name in links) {
      expect(name, startsWith('moya-opora-'));
      expect(name, isNot(matches(RegExp(r'-v?\d+\.\d+'))), reason: name);
      // The android ABI files are named in a loop over $a.
      final suffix = name
          .substring('moya-opora-'.length)
          .replaceFirst('android-arm64-v8a', r'android-$a');
      expect(
        workflow,
        contains('moya-opora-\${{ github.ref_name }}-$suffix'),
        reason: name,
      );
    }
    expect(workflow, contains('Add version-less copies'));
  });
}

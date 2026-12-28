import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vda_app/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final calls = <String?>[];

  setUp(() {
    v.rows = {};
    v.queue = Completer<void>().future;
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (c) async {
          if (c.method == 'HapticFeedback.vibrate') calls.add(c.arguments);
          return null;
        });
  });

  test('haptics are on by default and map to semantic types', () async {
    expect(Haptic.enabled, isTrue);
    Haptic.select();
    Haptic.tap();
    Haptic.confirm();
    Haptic.heavy();
    await Haptic.success();
    expect(calls, [
      'HapticFeedbackType.selectionClick',
      'HapticFeedbackType.lightImpact',
      'HapticFeedbackType.mediumImpact',
      'HapticFeedbackType.heavyImpact',
      'HapticFeedbackType.lightImpact',
      'HapticFeedbackType.mediumImpact',
    ]);
  });

  test('setting off silences every haptic', () async {
    v.put('_haptics', false, history: false);
    Haptic.select();
    Haptic.tap();
    await Haptic.success();
    expect(calls, isEmpty);
  });
}

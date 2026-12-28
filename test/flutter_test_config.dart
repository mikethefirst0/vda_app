import 'dart:async';
import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:vda_app/main.dart';

/// Existing widget tests pump `App` on an empty vault; the first-run welcome
/// would cover their screens. Welcome tests re-enable it explicitly.
/// Tests run as a Russian device by default; localization tests override the
/// system locale explicitly.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  welcomeEnabled = false;
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  binding.platformDispatcher.localeTestValue = const Locale('ru');
  binding.platformDispatcher.localesTestValue = const [Locale('ru')];
  await testMain();
}

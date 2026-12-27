import 'dart:async';

import 'package:vda_app/main.dart';

/// Existing widget tests pump `App` on an empty vault; the first-run welcome
/// would cover their screens. Welcome tests re-enable it explicitly.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  welcomeEnabled = false;
  await testMain();
}

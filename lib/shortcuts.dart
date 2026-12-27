part of 'main.dart';

const _shortcutChannel = MethodChannel('opora/shortcuts');
const shortcutActions = {'crisis', 'timer', 'quiet'};

/// Opens the screen behind an Android launcher shortcut.
///
/// While the app is locked, only a new empty crisis entry may open before
/// unlock, and only when «Новая кризисная до входа» (`_quick`) is enabled.
/// Everything else waits for the unlock gate.
Future<void> runShortcut(String? action, {required bool locked}) async {
  if (action == null || !shortcutActions.contains(action)) {
    return;
  }
  final early = action == 'crisis' && v.get('_quick') == true;
  if (locked && !early) {
    unlockGate ??= Completer<void>();
    await afterUnlock();
  }
  switch (action) {
    case 'crisis':
      edit('cr:${uid()}', 'Кризисная', crisis, tips: crisisHints);
    case 'timer':
      openTimer();
    case 'quiet':
      quiet();
  }
}

void listenShortcuts(bool Function() locked) {
  if (kIsWeb || !Platform.isAndroid) {
    return;
  }
  _shortcutChannel.setMethodCallHandler((call) async {
    if (call.method == 'action') {
      await runShortcut(call.arguments as String?, locked: locked());
    }
  });
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    try {
      final action = await _shortcutChannel.invokeMethod<String>('take');
      await runShortcut(action, locked: locked());
    } catch (_) {}
  });
}

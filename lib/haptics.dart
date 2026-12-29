part of 'main.dart';

/// Semantic haptics. One call per gesture; never on scroll or keystrokes.
/// Respects the "Тактильный отклик" setting (`_haptics`, default on).
abstract final class Haptic {
  static bool get enabled => v.get('_haptics') != false;

  /// Toggles, chips, segmented buttons, picker ticks.
  static void select() => _run(HapticFeedback.selectionClick);

  /// Primary button press, card open.
  static void tap() => _run(HapticFeedback.lightImpact);

  /// Step done, timer start/stop.
  static void confirm() => _run(HapticFeedback.mediumImpact);

  /// Destructive confirmation, long-press menus.
  static void heavy() => _run(HapticFeedback.heavyImpact);

  /// Two-beat "done" pattern: light, then medium.
  static Future<void> success() async {
    if (!enabled) return;
    await HapticFeedback.lightImpact();
    await Future<void>.delayed(const Duration(milliseconds: 80));
    await HapticFeedback.mediumImpact();
  }

  static void _run(Future<void> Function() f) {
    if (enabled) f();
  }
}

/// Saves a setting changed by a user gesture (switch, checkbox) with a click.
void hapticPref(String id, dynamic x) {
  Haptic.select();
  pref(id, x);
}

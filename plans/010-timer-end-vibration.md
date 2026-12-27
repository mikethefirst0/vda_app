# Plan 010: The timer can vibrate when time is up (opt-in)

> **Executor instructions**: Follow step by step; run every verification;
> stop on STOP conditions; update `plans/README.md` when done.
>
> **Drift check (run first)**: `git diff --stat 765e246..HEAD -- lib/timer.dart lib/meeting_tools.dart`

## Status

- **Priority**: P2
- **Effort**: S
- **Risk**: LOW
- **Depends on**: none
- **Category**: direction (UX)
- **Planned at**: commit `765e246`, 2026-12-27

## Why this matters

The meeting timer is silent by design: its Android notification channels have sound and vibration turned off (`TimerNotifier.kt:35-36, 44-45`) so that a phone does not ring during a meeting. As a result, a host who looks away misses «Время вышло». A short, opt-in vibration on the host's own device keeps the room quiet and still gives a signal.

## Current state

- `lib/timer.dart:143-154` — the end of a countdown:
  ```dart
  void _finish() {
    _tick?.cancel();
    _tick = null;
    _watch.stop();
    _afterChange(finished: true);
  }
  ```
- Timer prefs use `pref('_timer_bubble', on)` style (`lib/timer.dart:156-160`); new pref name: `_timer_vibrate` (default `false`).
- Settings cards for the timer are in `SharingTimer` (`lib/meeting_tools.dart`), below «Сбросить»: «Плавающий кружок» switch, gesture card, Android-only switches.
- Flutter offers `HapticFeedback.heavyImpact()` from `package:flutter/services.dart` (already imported in `lib/main.dart:14`). No new dependency needed.
- Decision to keep: notification channels stay silent — do NOT change `TimerNotifier.kt`.

## Commands you will need

| Purpose | Command | Expected |
|---|---|---|
| Analyze | `flutter analyze` | `No issues found!` |
| Tests | `flutter test` | `All tests passed!` |

## Scope

**In scope**: `lib/timer.dart`, `lib/meeting_tools.dart`, `test/timer_test.dart` (add tests).

**Out of scope**: `TimerNotifier.kt` and other native files; sound alerts.

## Git workflow

Branch `advisor/010-timer-end-vibration`; commit `Add opt-in vibration when timer ends`. Do not push.

## Steps

### Step 1: Vibrate on finish

In `MeetingTimer`, add `bool get vibrateEnabled => v.get('_timer_vibrate') == true;` and `void setVibrateEnabled(bool on) { pref('_timer_vibrate', on); notifyListeners(); }`. In `_finish()`, after `_watch.stop()`, add: `if (vibrateEnabled) { unawaited(_buzz()); }` with
```dart
Future<void> _buzz() async {
  for (var i = 0; i < 3; i++) {
    await HapticFeedback.heavyImpact();
    await Future<void>.delayed(const Duration(milliseconds: 350));
  }
}
```
**Verify**: `flutter analyze` → `No issues found!`

### Step 2: Switch in timer settings

In `SharingTimer` (`lib/meeting_tools.dart`) add a `SwitchListTile` «Вибрация в конце» with subtitle «Только на этом устройстве, без звука» right after the «Плавающий кружок» switch, bound to `meetingTimer.vibrateEnabled` / `setVibrateEnabled`.

**Verify**: `flutter analyze` → `No issues found!`

### Step 3: Tests

Add tests to `test/timer_test.dart`, following its existing structure.

**Verify**: `flutter test test/timer_test.dart` → all pass.

## Test plan

- Mock `SystemChannels.platform` with `TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler` and count `HapticFeedback.vibrate` calls: with `_timer_vibrate` true, finishing produces 3 calls; with false, 0.
- Widget: timer page shows «Вибрация в конце»; toggling writes `_timer_vibrate`.

## Done criteria

- [ ] analyze clean; all tests pass (≥2 new)
- [ ] `git diff --stat` shows no files under `android/`
- [ ] README row updated

## STOP conditions

- `_finish()` is also used when the user stops the timer manually (then vibration would fire on manual stop — report instead of guessing).

## Maintenance notes

- Haptics only run while the app process runs (same limitation as the timer itself; there is no foreground service).

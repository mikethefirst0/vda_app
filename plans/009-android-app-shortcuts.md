# Plan 009: Long-pressing the launcher icon offers «Новая кризисная», «Таймер», «Тихая пауза»

> **Executor instructions**: Follow step by step; run every verification;
> stop on STOP conditions; update `plans/README.md` when done.
>
> **Drift check (run first)**: `git diff --stat 765e246..HEAD -- android/app/src/main/AndroidManifest.xml android/app/src/main/kotlin/org/vdacompanion/vda_app/MainActivity.kt lib/main.dart`

## Status

- **Priority**: P2
- **Effort**: M
- **Risk**: MED (app-lock interaction)
- **Depends on**: 002 recommended first (it hardens the unlock gate). Not strictly required.
- **Category**: direction (UX)
- **Planned at**: commit `765e246`, 2026-12-27

## Why this matters

The three actions people need fastest — a crisis entry, the meeting timer, a quiet pause — each take 2–4 taps today. The app already has a setting «Новая кризисная до входа» (`lib/settings.dart:53`), which shows that quick access is wanted. Android static shortcuts give one long-press access with no new permissions.

## Current state

- `android/app/src/main/AndroidManifest.xml` — one `MainActivity` with the `MAIN/LAUNCHER` intent filter (lines ~21-41); no `android.app.shortcuts` meta-data.
- `MainActivity.kt` (`android/app/src/main/kotlin/org/vdacompanion/vda_app/MainActivity.kt`) — `configureFlutterEngine` registers `MethodChannel`s `opora/reminders` (line 21) and `opora/timer` (line 73). Exemplar for channel style.
- Dart entry points (all already exist):
  - crisis: `edit('cr:${uid()}', 'Кризисная', crisis, tips: hints)` (`lib/main.dart:730`)
  - timer: `openTimer()` (`lib/meeting_tools.dart:3`)
  - quiet pause: `quiet()` (`lib/style.dart:270`)
- Lock: `_AppState.locked` (`lib/main.dart:563`); `afterUnlock()` (`lib/main.dart:57`) waits until unlocked; locked screen shows «Новая кризисная» only when `v.get('_quick') == true` (`lib/main.dart:726-731`). In the app bar, quiet pause is disabled while locked (`onPressed: locked ? null : quiet`, line 671).

## Commands you will need

| Purpose | Command | Expected |
|---|---|---|
| Analyze | `flutter analyze` | `No issues found!` |
| Tests | `flutter test` | `All tests passed!` |
| Build | `flutter build apk --debug` | `✓ Built build\app\outputs\flutter-apk\app-debug.apk` |
| Device | `adb shell cmd shortcut get-shortcuts --user 0 org.vdacompanion.vda_app` | lists 3 shortcuts (Android 11+) |

## Scope

**In scope**: `android/app/src/main/res/xml/shortcuts.xml` (create), `android/app/src/main/res/drawable/ic_shortcut_*.xml` (create, 3 vector icons), `AndroidManifest.xml` (meta-data only), `MainActivity.kt` (new channel + intent handling), `lib/main.dart` (shortcut dispatch), `lib/shortcuts.dart` (create, `part of 'main.dart'`), `test/shortcuts_test.dart` (create).

**Out of scope**: home-screen widgets; dynamic shortcuts; iOS quick actions; `TimerNotifier.kt`/`TimerOverlay.kt`.

## Git workflow

Branch `advisor/009-android-app-shortcuts`; commit `Add Android launcher shortcuts`. Do not push.

## Steps

### Step 1: Static shortcuts

Create `res/xml/shortcuts.xml` with 3 `<shortcut>` entries (`shortcutId` `crisis`, `timer`, `quiet`; short labels «Кризисная», «Таймер», «Тихая пауза»). Each `<intent android:action="android.intent.action.VIEW" android:targetPackage="org.vdacompanion.vda_app" android:targetClass="org.vdacompanion.vda_app.MainActivity">` with `<extra android:name="opora_action" android:value="crisis|timer|quiet"/>`. Add `<meta-data android:name="android.app.shortcuts" android:resource="@xml/shortcuts"/>` inside the `MainActivity` `<activity>` element.

**Verify**: `flutter build apk --debug` succeeds.

### Step 2: Deliver the action to Dart

In `MainActivity.kt`: add `MethodChannel(..., "opora/shortcuts")` with method `take` returning and clearing a `pendingAction: String?`. Set `pendingAction = intent?.getStringExtra("opora_action")` in `configureFlutterEngine`, and in `onNewIntent(intent)` set it and call `channel.invokeMethod("action", value)`.

**Verify**: build succeeds.

### Step 3: Dispatch in Dart honoring the lock

In `lib/shortcuts.dart`:
```dart
const _shortcutChannel = MethodChannel('opora/shortcuts');
Future<void> runShortcut(String? action, {required bool locked}) async { ... }
```
Rules (must be implemented exactly):
- `crisis`: if `locked && v.get('_quick') != true` → `await afterUnlock()` first; otherwise open the crisis editor right away (same call as `lib/main.dart:730`).
- `timer`, `quiet`: if locked → `await afterUnlock()` first, then `openTimer()` / `quiet()`.
- unknown/null → do nothing.
Call `take` once from `_AppState.initState` (after first frame via `WidgetsBinding.instance.addPostFrameCallback`) and register `setMethodCallHandler` for `action`. Guard with `if (!Platform.isAndroid) return;`.

**Verify**: `flutter analyze` → `No issues found!`

### Step 4: Tests and device check

**Verify**: `flutter test` → all pass. On a device: install the debug APK, long-press the icon → 3 shortcuts; «Таймер» opens the timer page.

## Test plan

- Widget tests calling `runShortcut` directly (no channel): `timer` unlocked → `find.text('Таймер')` app bar; `crisis` with `_lock` set and `_quick` false → editor not shown until the gate completes; `crisis` with `_quick` true while locked → editor shown.
- Unknown action → nothing pushed.

## Done criteria

- [ ] analyze clean; `flutter test` all pass with ≥4 new tests
- [ ] `flutter build apk --debug` succeeds
- [ ] `rg -n "android.app.shortcuts" android/app/src/main/AndroidManifest.xml` → 1 match
- [ ] README row updated

## STOP conditions

- Opening the crisis editor while locked would show any existing personal data (it must be a new empty record only).
- `MainActivity` uses `launchMode` that breaks `onNewIntent` (check the manifest; if `singleTop`/`singleTask` is missing and intents create a second activity, report).

## Maintenance notes

- Labels must stay short (≤10 chars for `shortcutShortLabel`).
- If plan 002 changes `afterUnlock`, re-check rule 1 of Step 3.

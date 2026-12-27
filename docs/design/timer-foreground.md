# Design: reliable sharing timer in the background (foreground service)

Status: implemented in `lib/timer.dart`, `TimerNotifier.kt`, `TimerForegroundService.kt`,
`MainActivity.kt` and `AndroidManifest.xml` (see «Decisions (implemented)» below).

## Problem

The sharing timer (`MeetingTimer`, `lib/timer.dart`) is the host's main tool during the sharing
stage. In a meeting the phone usually lies on the table with the screen locked, or another app
is open (host text, reader). On Android 11+ a backgrounded process becomes cached within a few
seconds and is frozen: the Dart isolate that owns `Timer.periodic` and `Stopwatch` stops
ticking, so the "time is up" alert (notification and vibration) does not fire on time and the
floating bubble freezes. The tick in the notification shade was never driven by Dart — it is a
system chronometer — and `timerNotify` is only called on state changes anyway.

A foreground service with a silent status notification and a partial wake lock keeps the
process active while the countdown runs, so the Dart timers keep firing with the screen off.

## Decisions (implemented)

1. `TimerForegroundService` (Kotlin) runs only while the timer is actually running; pause,
   reset and finish stop it. Dart remains the only owner of the countdown state.
2. Foreground service type: `specialUse` (`FOREGROUND_SERVICE` and
   `FOREGROUND_SERVICE_SPECIAL_USE`, `<service android:foregroundServiceType="specialUse">`
   with `<property android:name="android.app.PROPERTY_SPECIAL_USE_FGS_SUBTYPE"
   android:value="meeting_sharing_timer"/>`). On API 34+ the service calls `startForeground(id,
   notification, FOREGROUND_SERVICE_TYPE_SPECIAL_USE)`, on older releases the two-argument
   `startForeground`.
3. The foreground notification is the same silent status notification (id 410) that
   `TimerNotifier` already shows: channel «Таймер», `IMPORTANCE_LOW`, system chronometer, no
   sound or vibration. `TimerNotifier.status(...)` builds it without checking
   `POST_NOTIFICATIONS` (needed for `startForeground`); `TimerNotifier.show(...)` still checks
   `allowed()`.
4. While the service is in the foreground it owns notification 410. Dart does not duplicate
   `timerNotify`; it refreshes the notification on state changes through `timerForegroundUpdate`
   → `TimerNotifier.show` (next speaker, new duration). On pause, `timerForegroundStop` leaves
   the foreground state synchronously (`stopForeground(STOP_FOREGROUND_REMOVE)` + `stopSelf` on
   the main thread) before returning, so the paused status notification that Dart posts right
   after is not cancelled by a later `onDestroy`.
5. A partial wake lock (`WAKE_LOCK`, tag `opora:timer`) is taken in `onStartCommand` and
   released in `onDestroy`. Without it the CPU sleeps with the screen off (light doze) and the
   Dart timers stall even when the process is not frozen. It is held only while the countdown
   runs (30 minutes at most).
6. `MeetingTimer` keeps `_foregroundActive` and calls `_syncForeground()` from
   `_syncNotification`: `timerForegroundStart` → `timerForegroundUpdate` → `timerForegroundStop`.
   When the timer is inactive, `init()` also calls `timerForegroundStop`. `MainActivity.onDestroy`
   stops the service together with the notifications when the activity is finishing.
7. If Android refuses a foreground start from the background
   (`ForegroundServiceStartNotAllowedException` and similar), the native code swallows the
   exception: the timer keeps working as before, without a crash.
8. A foreground service must show a notification even when the «Уведомления» switch is off.
   That notification is the silent «Таймер» status one. If the user denied notifications for the
   app in system settings, the service still runs, the notification is simply not shown. The
   timer page (Android) explains this with a card «Отсчёт не останавливается в фоне».

## Architecture

| File | Role |
|---|---|
| `android/.../TimerNotifier.kt` | `status(...)` builds the notification; `show(...)` posts it when notifications are allowed; `ONGOING_ID = 410` |
| `android/.../TimerForegroundService.kt` | `start/update/stop`; `onStartCommand` → `startForeground` + wake lock; `onDestroy` → release + `STOP_FOREGROUND_REMOVE` |
| `android/.../MainActivity.kt` | `opora/timer` methods `timerForegroundStart`, `timerForegroundUpdate`, `timerForegroundStop`; stop on `onDestroy` |
| `android/app/src/main/AndroidManifest.xml` | `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_SPECIAL_USE`, `WAKE_LOCK`; `<service>` with type `specialUse` |
| `lib/timer.dart` | `_foregroundActive`, `_syncForeground()`, branch in `_syncNotification` |
| `lib/meeting_tools.dart` | explanatory card on the timer page (Android only) |

## Non-goals

- Native countdown and alert after the process is gone (`AlarmManager` /
  `setExactAndAllowWhileIdle`).
- A separate toggle for the foreground service or a separate notification channel.
- Changing the Dart ticker frequency in the background.

## Verification

- Native: `android\gradlew.bat :app:testDebugUnitTest --console=plain --no-daemon`
  (`TimerForegroundServiceTest`: start intent, `startForeground` id/notification, wake lock
  held and released, stop, update while running, update ignored when not running, `status`
  without notification permission).
- Dart/UI: `flutter analyze`, `flutter test` (Android-only branches are covered by the
  native tests, as with the overlay and `TimerNotifier`).
- Build: `flutter build apk --debug --target-platform android-arm64`. Release builds need
  `android/key.properties` (`docs/android-release-signing.md`).

## On-device check (manual)

1. Start the timer, lock the screen, wait for the end: the «Время вышло» notification (with
   «Уведомления» on) or vibration (with «Вибрация в конце» on) fires on time.
2. With «Плавающий кружок» and the overlay permission, the bubble keeps counting outside the
   app with the screen off.
3. Pause the timer: the ongoing notification disappears (or shows «пауза» with «Уведомления»
   on) and the service stops.

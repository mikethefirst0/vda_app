# Plan 005: Add Android JVM unit-test harness and cover timer/reminder logic

> **Executor instructions**: Follow this plan step by step. Run every
> verification command and confirm the expected result before moving to the
> next step. If anything in the "STOP conditions" section occurs, stop and
> report — do not improvise. When done, update the status row for this plan
> in `plans/README.md` — unless a reviewer dispatched you and told you they
> maintain the index.
>
> **Drift check (run first)**: `git diff --stat 5401370..HEAD -- android/app/build.gradle.kts .github/workflows/check.yml android/app/src/main/kotlin/org/vdacompanion/vda_app/TimerNotifier.kt android/app/src/main/kotlin/org/vdacompanion/vda_app/TimerOverlay.kt android/app/src/main/kotlin/org/vdacompanion/vda_app/TimerBubbleView.kt android/app/src/main/kotlin/org/vdacompanion/vda_app/DailyReminder.kt android/app/src/test`
> If any in-scope file changed since this plan was written, compare the
> "Current state" excerpts against the live code before proceeding; on a
> mismatch, treat it as a STOP condition.
>
> **Dirty-baseline note**: baseline SHA-256 fingerprints of the current working
> tree:
> - `android/app/build.gradle.kts`: `6efe7290b9775d3641455e32470c9a35d35b0da881c11031f48edf340affcd02`
> - `.github/workflows/check.yml`: `c68051b90728fbbf178039ffa12e9fbe57e3d269ef79cb7ae1ea1092b0e2b923`
> - `TimerOverlay.kt`: `1972306dae441ad058b48d51b429c7c582078b1e54db9e92f91e70e26d97d066`
> - `TimerNotifier.kt`: `0774a9c969b57270c3742eab2daa1f427f6eecfbf757e0aa5b9b158aee0ee846`
> - `TimerBubbleView.kt`: `a0b66b765e6c5d9e7dd04a0537fd71ba662b8b6f653b6857afc3e8f5a3f42d55`
> - `DailyReminder.kt`: `b1bee3bed4d4e168fdb9a316e216645ff384eeb6042e1d26913621b12fdc8a0c`
> Run `Get-FileHash <paths> -Algorithm SHA256` in PowerShell. If plan 003 is
> already DONE, `android/app/build.gradle.kts` necessarily differs in its
> imports/signing config; verify the `buildTypes`/`flutter` tail and confirm no
> testOptions or test dependencies were added yet. STOP on unexpected drift.

## Status

- **Priority**: P2
- **Effort**: M
- **Risk**: MED
- **Depends on**: `plans/003-configure-release-signing.md` (both edit `android/app/build.gradle.kts`; apply 003 first and preserve its signing config/guard)
- **Category**: test coverage
- **Planned at**: commit `5401370`, 2026-12-27

## Why this matters

The Android-specific timer behavior lives in Kotlin (`TimerNotifier`,
`DailyReminder`, `TimerOverlay`, `TimerBubbleView`) and has no JVM or Android
tests at all. Flutter tests cannot cover Android notification titles/flags,
notification IDs, alarm rescheduling, or overlay clamp math. A small JVM test
harness with Robolectric and pure Kotlin extractions catches regressions in
what the user sees in the Android notification shade and floating timer, and
makes native coverage runnable in CI without a device. This plan establishes
the harness and covers the highest-value behavior without claiming full UI
instrumentation of gestures or overlay window management.

## Current state

- `android/app/build.gradle.kts` — 50 lines; has `android`, `kotlin`, and
  `flutter` blocks, no `testOptions`, no `dependencies` block, no
  `src/test/kotlin` or `src/androidTest` directories. After plan 003 it also
  has signing config/guard code; keep that intact.
- `android/app/src/main/kotlin/org/vdacompanion/vda_app/TimerNotifier.kt` —
  147 lines; notification IDs `ONGOING_ID = 410`, `ALERT_ID = 411`, private
  channels `timer_status`/`timer_alerts`, Russian notification strings.
- `android/app/src/main/kotlin/org/vdacompanion/vda_app/DailyReminder.kt` — 76
  lines; `configure`, `restore`, `onReceive`, next-time computed inline with
  `Calendar`.
- `android/app/src/main/kotlin/org/vdacompanion/vda_app/TimerOverlay.kt` — 104
  lines; overlay drag position clamped inline in `move()` at lines 76-83.
- `android/app/src/main/kotlin/org/vdacompanion/vda_app/TimerBubbleView.kt` —
  205 lines; fixed 72dp bubble, `desiredSize()`, `update()`, `onMeasure()`.
- `.github/workflows/check.yml` — 17 lines; only runs `flutter pub get`,
  `flutter analyze`, `flutter test` on `ubuntu-latest`; no Java setup or
  Android native test step.
- No Android test source directories exist (`Test-Path android/app/src/test`,
  `Test-Path android/app/src/androidTest` are both false).

Toolchain facts (verified):
- Gradle wrapper `9.5.0-all`, AGP `9.3.1`, Kotlin `2.4.20`; compile options Java
  17; `android.newDsl=false`, `android.builtInKotlin=false`.
- `.github/workflows/release.yml` already uses `actions/setup-java@v4` with
  `temurin` 17 for Android builds and `flutter build apk --release`.
- Robolectric latest stable at planning: `4.18.1` (JUnit 4 artifact
  `junit:junit:4.13.2`; `org.robolectric:robolectric:4.18.1`).
- `TimerNotifier` contract:
  - `show()` with running true, remaining 65_000, total 180_000, speaker 2:
    notification 410, title `Таймер • высказывание 2`, text
    `Осталось 01:05`, ongoing.
  - running false: title `Таймер • пауза`, text `Пауза • осталось 01:05`.
  - `finish(context, 2)`: cancels 410, posts 411 title `Время вышло`, text
    `Высказывание 2 завершено`.
  - `clear(context)`: cancels both 410 and 411.
- `DailyReminder` next-time logic:
  ```kotlin
  // DailyReminder.kt:34-41
  val next = Calendar.getInstance().apply {
      set(Calendar.HOUR_OF_DAY,minute/60)
      set(Calendar.MINUTE,minute%60)
      set(Calendar.SECOND,0)
      set(Calendar.MILLISECOND,0)
      if(timeInMillis<=System.currentTimeMillis()) add(Calendar.DATE,1)
  }
  am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP,next.timeInMillis,token)
  ```
- `TimerOverlay.move` clamp:
  ```kotlin
  // TimerOverlay.kt:71-87
  private fun move(dx: Float, dy: Float) {
      val p = params ?: return
      val v = view ?: return
      val metrics = context.resources.displayMetrics
      val size = v.desiredSize()
      p.x = (p.x + dx.toInt()).coerceIn(
          0,
          (metrics.widthPixels - size).coerceAtLeast(0)
      )
      p.y = (p.y + dy.toInt()).coerceIn(
          0,
          (metrics.heightPixels - size).coerceAtLeast(0)
      )
      try {
          wm.updateViewLayout(v, p)
      } catch (_: Exception) {
      }
  }
  ```
- `TimerBubbleView` facts:
  - constructor takes `context` and callbacks `onTap`, `onDoubleTap`,
    `onLongPress`, `onDrag`.
  - `desiredSize()` returns `sizePx = (72 * density).toInt()`.
  - `update(remainingMs, totalMs, running, speaker)` clamps remaining to
    `0..max(totalMs, 1000)`, sets running false when remaining is 0, starts a
    200 ms ticker only while running, and invalidates.
  - `onMeasure` sets both dimensions to `sizePx`.

Conventions:
- Kotlin production files are compact, package
  `org.vdacompanion.vda_app`, four-space indentation.
- Test file paths must match package:
  `android/app/src/test/kotlin/org/vdacompanion/vda_app/`.
- Do not weaken production behavior to make a test pass; extract pure functions
  only where behavior is identical.
- Flutter tests remain under `test/` and must keep passing.

## Commands you will need

| Purpose | Command | Expected on success |
|---|---|---|
| Flutter analyze | `flutter analyze` | exit 0, `No issues found!` |
| Flutter tests | `flutter test` | exit 0, 86 passed / 7 skipped baseline; no failures |
| Android debug build (also ensures SDK/local config) | `flutter build apk --debug` | exit 0 |
| Native unit tests (PowerShell) | `Push-Location android; .\gradlew.bat :app:testDebugUnitTest --no-daemon; Pop-Location` | exit 0, `BUILD SUCCESSFUL` |
| Inspect native results | `Get-ChildItem android\app\build\test-results\testDebugUnitTest\TEST-*.xml` | XML files for each new test class; no `<failure` or `<error` |
| YAML diff hygiene | `git diff --check` | exit 0 |
| Clean build check if dependencies resolve oddly | `Push-Location android; .\gradlew.bat :app:testDebugUnitTest --refresh-dependencies --no-daemon; Pop-Location` | exit 0 (network required) |

## Suggested executor toolkit

- Robolectric docs/source for the resolved version: look in the Gradle cache
  under `%USERPROFILE%\.gradle\caches\modules-2\files-2.1\org.robolectric\`
  and confirm shadow method names (`ShadowNotificationManager`,
  `ShadowApplication`, `ShadowAlarmManager`) before guessing.
- Android SDK tools: `flutter build apk --debug` initializes
  `android/local.properties` and downloads Gradle/AGP dependencies if needed.
- Use `--no-daemon` for deterministic local/CI runs; cold first run may take
  several minutes.

## Scope

**In scope** (the only files you may modify/create):
- `android/app/build.gradle.kts` — add testOptions and JUnit/Robolectric
  dependencies only; preserve plan 003 signing code.
- `android/app/src/main/kotlin/org/vdacompanion/vda_app/DailyReminder.kt` —
  extract `nextReminderMillis` pure helper and call it from `configure`.
- `android/app/src/main/kotlin/org/vdacompanion/vda_app/TimerOverlay.kt` —
  extract `OverlayPoint` and `clampOverlayPosition` pure helper and call it
  from `move`.
- `android/app/src/test/kotlin/org/vdacompanion/vda_app/TimerNotifierTest.kt`
  (create)
- `android/app/src/test/kotlin/org/vdacompanion/vda_app/TimerOverlayMathTest.kt`
  (create)
- `android/app/src/test/kotlin/org/vdacompanion/vda_app/DailyReminderNextTest.kt`
  (create)
- `android/app/src/test/kotlin/org/vdacompanion/vda_app/DailyReminderTest.kt`
  (create)
- `android/app/src/test/kotlin/org/vdacompanion/vda_app/TimerBubbleViewTest.kt`
  (create)
- `.github/workflows/check.yml` — add Java 17 setup and native unit-test step.

**Out of scope**:
- Changing notification IDs/channels/texts, alarm scheduling policy, overlay
  window type/flags, bubble drawing/gesture behavior, or timer state logic in
  `TimerService`/`TimerNotifier`/`TimerOverlay` beyond the two pure extractions
  above.
- Full gesture instrumentation tests for `TimerBubbleView` and window-manager
  instrumentation for `TimerOverlay.show/hide`; those are follow-up coverage.
- Cracking `TimerService` (foreground service) start/stop behavior or permission
  request UI; no changes to `MainActivity`/manifest.
- Adding iOS/Windows/Linux native tests, `androidTest` instrumentation, or
  changing `android/settings.gradle.kts`, Gradle wrapper, AGP, or Kotlin
  versions.
- Upgrading/downgrading Robolectric without reporting; no unbounded dependency
  version changes.
- Reverting unrelated working-tree changes.

## Git workflow

- Apply after plan 003. Branch: create `advisor/005-android-native-unit-tests`
  only if the operator requested isolation; otherwise edit in place.
- Do NOT commit unrelated working-tree changes or generated `build/` reports.
  Do not push or open a PR.
- Keep commit (if requested) to test harness, two pure refactors, new test
  files, and CI check workflow.

## Steps

### Step 1: Verify baseline and toolchain availability

1. Confirm plan 003 is applied and `android/app/build.gradle.kts` has its
   signing config; do not remove or overwrite it.
2. Confirm Java 17 and Android SDK are available:
   - `java -version` → 17.x
   - `flutter doctor -v` → Android toolchain configured if doing local Gradle
     build; if not, report the blocker before editing.
3. Run `flutter analyze` and `flutter test` baseline.

**Verify**: analyze exits 0; tests exit 0 with 86 passed / 7 skipped.

### Step 2: Add Gradle JVM test harness

In `android/app/build.gradle.kts`, inside `android { ... }` (after
`buildTypes` or before it, but inside `android`), add:

```kotlin
    testOptions {
        unitTests {
            isIncludeAndroidResources = true
        }
    }
```

After the existing `flutter { ... }` block, add:

```kotlin
dependencies {
    testImplementation("junit:junit:4.13.2")
    testImplementation("org.robolectric:robolectric:4.18.1")
}
```

Do not change plugin versions, repositories, compile options, signing config,
or applicationId. If AGP 9.3.1 rejects `isIncludeAndroidResources` under the
current DSL mode, STOP and report the exact Gradle error instead of switching
to new DSL or modifying `gradle.properties`.

**Verify**: `flutter build apk --debug` → exit 0; no resolution/configuration
error.

### Step 3: Extract pure helpers without changing behavior

1. In `DailyReminder.kt`, add imports if needed (`java.util.TimeZone`) and add
   top-level helper before the class:

   ```kotlin
   internal fun nextReminderMillis(
       nowMillis: Long,
       minute: Int,
       timeZone: TimeZone = TimeZone.getDefault(),
   ): Long {
       require(minute in 0..1439)
       val cal = Calendar.getInstance(timeZone).apply {
           timeInMillis = nowMillis
           set(Calendar.HOUR_OF_DAY, minute / 60)
           set(Calendar.MINUTE, minute % 60)
           set(Calendar.SECOND, 0)
           set(Calendar.MILLISECOND, 0)
           if (timeInMillis <= nowMillis) add(Calendar.DATE, 1)
       }
       return cal.timeInMillis
   }
   ```

   In `configure`, replace the inline `Calendar` block (lines 34-41) with:

   ```kotlin
   val next = nextReminderMillis(System.currentTimeMillis(), minute)
   am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, next, token)
   ```

   Keep `require(slot in 0..1 && minute in -1..1439)`, cancel behavior,
   `opora_times` preference write, and `restore`/`onReceive` unchanged.

2. In `TimerOverlay.kt`, add pure types before the class (or at file top after
   imports):

   ```kotlin
   internal data class OverlayPoint(val x: Int, val y: Int)

   internal fun clampOverlayPosition(
       x: Int,
       y: Int,
       size: Int,
       width: Int,
       height: Int,
   ): OverlayPoint = OverlayPoint(
       x = x.coerceIn(0, (width - size).coerceAtLeast(0)),
       y = y.coerceIn(0, (height - size).coerceAtLeast(0)),
   )
   ```

   In `move`, replace only the two clamping assignments (lines 76-83) with:

   ```kotlin
   val clamped = clampOverlayPosition(
       p.x + dx.toInt(),
       p.y + dy.toInt(),
       size,
       metrics.widthPixels,
       metrics.heightPixels,
   )
   p.x = clamped.x
   p.y = clamped.y
   ```

   Keep `show`/`hide`/`update` and the `try/catch` around
   `updateViewLayout` unchanged.

**Verify**: `flutter build apk --debug` → exit 0. (Tests compile Kotlin in the
next step; if compilation fails here, STOP.)

### Step 4: Add pure JVM tests

Create `TimerOverlayMathTest.kt` (plain JUnit 4, no Robolectric):

- `clampOverlayPosition` leaves an in-bounds point unchanged:
  `(50, 40, size=72, width=400, height=800)` → `(50, 40)`.
- clamps negative coordinates to `(0, 0)`.
- clamps beyond right/bottom to `(width - size, height - size)`:
  `(1000, 2000, size=72, width=400, height=800)` → `(328, 728)`.
- accepts exact max edges `(328, 728)` unchanged.
- returns `(0, 0)` when the bubble is larger than the screen:
  `size=100, width=60, height=50`.
Use `org.junit.Assert.assertEquals` and `org.junit.Test`.

Create `DailyReminderNextTest.kt` (plain JUnit 4):

- Use `ZoneId`/`TimeZone.getTimeZone("UTC")` and parse UTC instants with
  `java.time.Instant.parse(...).toEpochMilli()` (host JDK 17 supports it).
- Case 1: now `2026-12-27T09:00:00Z`, minute `600` (10:00) → same day
  `2026-12-27T10:00:00Z`.
- Case 2: now exactly `2026-12-27T10:00:00Z`, minute `600` → next day
  `2026-12-28T10:00:00Z` (boundary `<=` rolls forward).
- Case 3: now `2026-12-27T10:01:00Z`, minute `600` → next day 10:00 UTC.
- Case 4: now `2026-12-27T23:30:00Z`, minute `30` (00:30) → next day
  `2026-12-28T00:30:00Z`.
- Optionally assert `IllegalArgumentException` for minute `-1` and `1440`.

**Verify**: `Push-Location android; .\gradlew.bat :app:testDebugUnitTest --no-daemon; Pop-Location`
→ `BUILD SUCCESSFUL`, only the pure test classes currently present.

### Step 5: Add Robolectric notification, reminder, and bubble tests

Use `@RunWith(RobolectricTestRunner::class)` and
`@Config(sdk = [35])` on Robolectric test classes. Start with
`RuntimeEnvironment.getApplication()` as the context; grant
`Manifest.permission.POST_NOTIFICATIONS` via
`Shadows.shadowOf(application).grantPermissions(...)` and ensure notifications
are enabled in `ShadowNotificationManager` if its API requires it. Reset
notification state in `@Before` with `TimerNotifier.clear(application)` and
cancel alarms via `DailyReminder.configure(application, 0, -1)` and slot 1.

Create `TimerNotifierTest.kt` with these contract tests:
1. `show running status`: call
   `TimerNotifier.show(app, 65_000, 180_000, true, 2)`; get notification 410
   from `shadowOf(notificationManager).getNotification(410)`; assert title
   `Таймер • высказывание 2`, text `Осталось 01:05`, ongoing flag
   (`flags and Notification.FLAG_ONGOING_EVENT != 0`), channel id
   `timer_status`; channel exists with name `Таймер` and importance
   `NotificationManager.IMPORTANCE_LOW`.
2. `show paused status`: call with `running=false`; notification 410 title
   `Таймер • пауза`, text `Пауза • осталось 01:05`, ongoing flag present.
3. `finish posts alert and clears ongoing`: call show then
   `TimerNotifier.finish(app, 2)`; assert 410 is absent, 411 has title
   `Время вышло`, text `Высказывание 2 завершено`, auto-cancel flag
   (`Notification.FLAG_AUTO_CANCEL`), channel `timer_alerts` exists with name
   `Сигнал таймера` and importance `NotificationManager.IMPORTANCE_HIGH`.
4. `clear cancels both`: call show and finish, then
   `TimerNotifier.clear(app)`; assert 410 and 411 are both absent.

Use notification IDs `410`/`411` and channel names as the public contract from
`TimerNotifier.kt` (they are private constants today; do not weaken
production visibility merely to reference them).

Create `DailyReminderTest.kt` with Robolectric integration checks:
1. `configure stores minute and schedules an alarm`: call
   `DailyReminder.configure(app, 0, 600)`; assert
   `app.getSharedPreferences("opora_times", Context.MODE_PRIVATE).getInt("slot0", -1) == 600`
   and that `shadowOf(alarmManager).scheduledAlarms` is non-empty (use the
   exact accessor in resolved Robolectric 4.18.1; inspect the shadow class if
   Kotlin property syntax differs).
2. `minute -1 cancels alarm and notification`: call configure slot 0 minute
   600 then `configure(app, 0, -1)`; assert preference is `-1` and the
   previously scheduled alarm for slot 0 is gone (or scheduled alarm set is
   empty for this slot's PendingIntent), and notification 320 is absent.
3. `restore reschedules only configured slots`: set preference `slot0 = 600`
   and `slot1 = -1` directly (or configure slot 0 then cancel slot 1), clear
   scheduled state if needed, call `DailyReminder.restore(app)`; assert an
   alarm is scheduled for slot 0 and none for slot 1 (verify by scheduled
   alarm count/operation request code as supported by shadow API).
4. `onReceive with allowed notifications posts reminder`: grant notification
   permission and enable notifications; call `configure(app, 0, 600)`; call
   `DailyReminder().onReceive(app, Intent(app, DailyReminder::class.java).setAction("org.vdacompanion.vda_app.DAILY").putExtra("slot", 0))`;
   assert notification 320 exists with title `Время для себя` and text
   `Откройте приложение, когда будет удобно.`, preference remains 600, and an
   alarm is scheduled again (rescheduled after firing). Optionally verify
   `onReceive` with a wrong action does not post a notification 320.

Do not fight the framework if a shadow API cannot observe one internal detail:
assert the observable contract in SharedPreferences/notifications and at least
one alarm-count check; report any remaining unobservable detail explicitly in
the final report. Do not modify production alarm/notification behavior to fit
the shadow.

Create `TimerBubbleViewTest.kt` with Robolectric smoke tests:
1. `desired size and measure`: construct
   `TimerBubbleView(app, {}, {}, {}, { _, _ -> })`; assert `desiredSize() > 0`;
   call `measure(MeasureSpec.makeMeasureSpec(0, MeasureSpec.UNSPECIFIED), MeasureSpec.makeMeasureSpec(0, MeasureSpec.UNSPECIFIED))`;
   assert measuredWidth/Height equal `desiredSize()`.
2. `update clamps and stops cleanly`: call
   `update(65_000, 180_000, true, 2)`, then `update(0, 180_000, true, 2)`,
   then `update(-10, 100, false, -1)`; assert no exception. Do not call draw
   or inspect private fields; end with running false so the 200 ms ticker is not
   left scheduled. Gesture/drag instrumentation is out of scope.

**Verify**: run the Gradle test command from Commands; inspect
`android/app/build/test-results/testDebugUnitTest/TEST-*.xml`; all new test
classes present, zero failures/errors. If Robolectric cannot resolve or run
with AGP 9.3.1/Java 17, STOP and report the exact error/stack trace.

### Step 6: Add native tests to CI check workflow

Edit `.github/workflows/check.yml`. Keep the workflow name, triggers, and
existing steps. Add Java setup after `actions/checkout@v4`:

```yaml
      - uses: actions/setup-java@v4
        with: { distribution: temurin, java-version: '17' }
```

After the existing `- run: flutter test` step, add:

```yaml
      - run: flutter build apk --debug
      - run: (cd android && ./gradlew :app:testDebugUnitTest --no-daemon)
```

Rules:
- The debug APK build initializes Android/local configuration and compiles the
  app before Gradle unit tests; `--no-daemon` keeps CI deterministic.
- Do not remove/alter `flutter pub get`, `flutter analyze`, or `flutter test`.
- If CI/local robustly needs `gradlew` execute permissions, use `bash ./gradlew ...`
  rather than changing unrelated workflow steps; report if the wrapper is not
  executable.
- This adds Android native tests to the existing `test` job; no new job/workflow
  is required.

**Verify**: `git diff --check` → exit 0; YAML indentation aligns existing and
new steps under `steps:`.

### Step 7: Full verification

Run:
- `flutter analyze`
- `flutter test`
- `Push-Location android; .\gradlew.bat :app:testDebugUnitTest --no-daemon; Pop-Location`
- `git diff --check`
- `git status --short`

**Verify**:
- Flutter analyze exits 0; Flutter tests exit 0 with no failures (baseline
  count unchanged by this plan: 86 passed / 7 skipped, unless earlier plans
  added tests);
- Gradle prints `BUILD SUCCESSFUL` and all new test classes pass;
- test-result XMLs contain zero `<failure`/`<error`;
- only in-scope files are changed; no generated build/test files show in git
  status.

## Test plan

- Pure JVM JUnit tests:
  - `TimerOverlayMathTest`: 5 cases for in-bounds, negative, right/bottom
    clamp, exact edge, bubble larger than screen.
  - `DailyReminderNextTest`: 4 next-time cases (future today, exact boundary
    tomorrow, past today tomorrow, midnight rollover) plus optional invalid
    minute assertions.
- Robolectric tests (`@Config(sdk = [35])`):
  - `TimerNotifierTest`: running/paused status notifications, finish alert and
    channel contracts, clear cleanup (4 tests).
  - `DailyReminderTest`: configure prefs/alarm, minute -1 cancel, restore
    configured slots, onReceive posts reminder/reschedules (4 tests; adapt
    shadow accessor to resolved Robolectric 4.18.1 API without weakening
    assertions about preferences/notifications/alarms).
  - `TimerBubbleViewTest`: desired size/measure, update clamp without crash
    (2 tests; gestures/drag intentionally out of scope).
- Regression gate: `flutter test` unchanged; `flutter build apk --debug`
  passes; native Gradle test task passes locally and is wired into
  `.github/workflows/check.yml`.

## Done criteria

ALL must hold:
- [ ] `android/app/build.gradle.kts` has `testOptions.unitTests.isIncludeAndroidResources = true`,
      `junit:junit:4.13.2`, and `org.robolectric:robolectric:4.18.1`, with
      plan 003's signing config/guard preserved.
- [ ] `DailyReminder.kt` uses `nextReminderMillis` pure helper; behavior and
      prefs/alarm selection are unchanged.
- [ ] `TimerOverlay.kt` uses `clampOverlayPosition` pure helper in `move`;
      behavior and other methods are unchanged.
- [ ] New test files exist under
      `android/app/src/test/kotlin/org/vdacompanion/vda_app/` and cover the
      listed TimerNotifier, DailyReminder, TimerOverlay, and TimerBubbleView
      cases.
- [ ] `Push-Location android; .\gradlew.bat :app:testDebugUnitTest --no-daemon; Pop-Location`
      exits 0 with `BUILD SUCCESSFUL`; XML reports show zero failures/errors.
- [ ] `.github/workflows/check.yml` sets up Java 17 and runs the debug build
      plus Gradle unit-test step after Flutter test; existing steps remain.
- [ ] `flutter analyze` exits 0; `flutter test` exits 0 with no failures.
- [ ] `git diff --check` exits 0; `git status --short` shows only in-scope
      tracked changes and no generated test/build files.
- [ ] `plans/README.md` status row for `005` is updated.

## STOP conditions

Stop and report back (do not improvise) if:
- Plan 003 is not applied or its signing config/guard would be overwritten by
  this plan's Gradle edits.
- Java 17 or Android SDK is unavailable (`flutter build apk --debug` cannot
  configure), or Gradle cannot access Maven Central to resolve JUnit or
  Robolectric.
- AGP 9.3.1 rejects `testOptions { unitTests { isIncludeAndroidResources = true } }`
  or a `dependencies { testImplementation(...) }` block under
  `android.newDsl=false`; report exact error and do not upgrade/downgrade
  Gradle/AGP/Kotlin.
- Robolectric 4.18.1 cannot run with AGP 9.3.1/Java 17 or `@Config(sdk = [35])`
  cannot resolve; report exact dependency/runner error instead of pinning a
  random older version.
- A test fails because production behavior differs from the documented
  contract; report the discrepancy instead of changing production strings/IDs
  or weakening the assertion.
- Shadow APIs in resolved Robolectric cannot observe any alarm/notification
  state; assert what is observable, report unobservable details, and do not
  modify production code solely for testability.
- `flutter build apk --debug` or `flutter test` fails twice after a reasonable
  fix attempt.
- The work appears to require modifying files outside the in-scope list.

## Maintenance notes

- If notification IDs (`410`, `411`, `320`/`321`), channel names, or reminder
  strings intentionally change, update `TimerNotifierTest`/`DailyReminderTest`
  in the same commit; these tests encode the user-visible contract.
- Keep pure helpers `nextReminderMillis` and `clampOverlayPosition` free of
  Android dependencies so their tests stay fast; keep `configure`/`move` as
  the only production call sites.
- Full `TimerBubbleView` gesture tests (tap/double-tap/long-press/drag) and
  `TimerService` foreground-service tests remain follow-up work; use
  Robolectric activity/`ShadowLooper` only if those tests can be deterministic,
  and do not slow the baseline CI job with brittle timing tests.
- The check workflow now depends on Android SDK availability on
  `ubuntu-latest` via `flutter build apk --debug`; if GitHub runner images
  change, adjust the Android SDK setup/step rather than removing the native
  tests.
- If Robolectric upgrades in the future, verify `@Config(sdk = [...])` and
  shadow accessor changes against the resolved docs before editing tests.

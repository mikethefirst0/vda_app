# Implementation Plans

Generated 2026-12-27 against commit `5401370` (working tree had uncommitted
feature work; each plan contains SHA-256 drift checks and structural excerpt
comparisons). These plans are self-contained: give the executor one plan at a
time and do not combine plans that share files.

## Execution order and status

| Plan | Title | Priority | Effort | Depends on | Status |
|------|-------|----------|--------|------------|--------|
| [001](001-prefill-preamble-editor.md) | Prefill the preamble editor and preserve existing metadata on edit | P1 | S | none | DONE |
| [002](002-enforce-unlock-after-pickers.md) | Enforce the app lock after system file pickers before showing any UI | P1 | M | 001 | DONE |
| [003](003-configure-release-signing.md) | Sign Android release builds with a persistent release key | P1 | M | none | TODO |
| [004](004-bounded-picked-file-reads.md) | Bound memory when reading file-picker files before parsing | P2 | M | 002 | DONE |
| [005](005-android-native-unit-tests.md) | Add Android JVM unit-test harness and cover timer/reminder logic | P2 | M | 003 | TODO |
| [006](006-restore-removed-records.md) | Restore removed records; keep last version on removal (fixes 2-minute history loss) | P1 | M | none | DONE |
| [007](007-undo-snackbar.md) | Undo snackbar for one-tap removals | P1 | S | none | DONE |
| [008](008-emergency-call-button.md) | Tappable «Позвонить 112» on calm and support screens | P1 | S | none | DONE |
| [009](009-android-app-shortcuts.md) | Android launcher shortcuts: crisis, timer, quiet pause | P2 | M | 002 (recommended) | DONE |
| [010](010-timer-end-vibration.md) | Opt-in vibration when the timer ends | P2 | S | none | DONE |
| [011](011-global-search.md) | Global search across entries, quotes, preambles, books | P2 | M | none | DONE |
| [012](012-accessibility-pass.md) | Label icon buttons; tap-target guideline tests | P2 | M | after 009/011 if in progress | DONE |
| [013](013-first-run-welcome.md) | Skippable first-run welcome (privacy, lock, home preset) | P2 | M | none | DONE |
| [014](014-host-mode-spike.md) | Design spike: guided host mode | P3 | M | none | DONE (screenshots pending: devices locked) |
| [015](015-evening-summary-spike.md) | Design spike: gentle evening summary | P3 | S | none | DONE |

Status values: `TODO`, `IN PROGRESS`, `DONE`, `BLOCKED`, `REJECTED`.

## Dependency and ordering notes

- Dart chain: `001` → `002` → `004`. They touch overlapping call sites in
  `lib/preambles.dart`, `lib/book_transfer.dart`, `lib/reading.dart`, and
  `lib/settings.dart`; execute sequentially so each plan's drift check and
  verification run against the previous plan's result. Preserve earlier
  `afterUnlock()` waits and prefilling behavior when applying later plans.
- Android chain: `003` → `005`. Both modify `android/app/build.gradle.kts`;
  `003` adds release signing configuration and guard, and `005` must preserve
  it while adding `testOptions` and test dependencies.
- `003` is independent of the Dart chain and may run before, between, or after
  `001`/`002`/`004`, but must finish before `005`.
- Recommended full order: `001`, `002`, `004`, `003`, `005` (or `003` earlier
  if release signing is the immediate priority). Do not run `004` before `002`
  or `005` before `003`.
- `003` requires operator action outside the repository: generate and back up
  the real release keystore, add the four GitHub Actions secrets described in
  `docs/android-release-signing.md`, and follow the backup/uninstall/reinstall
  migration for existing debug-signed installs. CI end-to-end signing cannot
  be verified until those secrets exist; never commit or print secret values.
- Local verification baseline before plans (expected, not re-run here):
  `flutter analyze` → `No issues found!`; `flutter test` → 86 passed, 7 skipped.
  Skipped tests come from conditional screenshot and edition tests. Each plan
  states its expected count delta; full Flutter test runs must always have no
  failures.

## Findings selected for this batch

1. Plan `001` — Finding #1: opening an existing preamble in the editor
   initializes empty title/body and `manual` source, so saving overwrites the
   record and loses its source. Fix prefills from the stored map and adds
   regression assertions for preserved metadata.
2. Plan `002` — Finding #2: after a system file picker pauses and re-locks the
   app, preamble DOCX/ODT import and batch EPUB import can show editors or
   dialogs with private content over the lock screen. Fix gates every picker
   return and UI step with `afterUnlock()` and adds lock-gate widget tests.
3. Plan `003` — Finding #3: Android release builds use the debug signing key,
   blocking updates and shipping an insecure identity. Fix adds optional
   release signing from ignored `android/key.properties`, fails release builds
   without configuration, adds workflow secret/verification/cleanup steps, and
   documents migration and backup.
4. Plan `004` — Finding #4: file-picker imports call `readAsBytes()` before
   size checks, and backup restore has no limit. Fix adds a shared bounded
   streaming reader with early `lengthSync()` rejection and per-call caps,
   preserving existing limits and error handling.
5. Plan `005` — Finding #7: Android native timer/reminder/overlay code has no
   tests and CI runs only Flutter checks. Fix adds Gradle JUnit/Robolectric test
   setup, pure extractions for clamp and next-reminder time, contract tests for
   notifications/reminders/bubble view, and CI wiring.

## Considered and not selected (do not re-audit as new)

These findings were reviewed during the audit and intentionally left out of
this top-5 batch; they are not included in any plan here:

- Finding #5 — volume startup recovery robustness. Not selected; separate
  follow-up if prioritized.
- Finding #6 — DOCX/ODT parsing on a UI isolate. Not selected; current parsing
  remains synchronous in the preamble flow. Plan `004` deliberately only bounds
  input memory and does not move parsing to `compute`.
- Finding #8 — stale README documentation. Not selected; documentation refresh
  can be a separate small task.

Checked and dismissed as non-issues or intentional design; do not raise again
without new evidence:

- `library()` menu layout is correct as written.
- `material_ui` is a real direct dependency used by the app, not a mistaken
  import; do not replace it with `flutter/material.dart` without a separate
  migration decision.
- Timer overlay gesture handling (single/double/long-press) matches the
  intended in-app behavior; no behavior change is planned. Plan `005` only adds
  a pure clamp extraction and smoke coverage without altering gestures.
- Vault LAN exchange and AES-GCM encrypted storage design are intentional; the
  bounded backup read in plan `004` adds a size guard without changing crypto,
  pairing, or LAN protocol behavior.

## How to use a plan

1. Read the whole plan first, then run its "Drift check" and dirty-baseline
   fingerprint commands in PowerShell.
2. Follow the steps in order; after each step run its **Verify** command.
3. Stop and report if a STOP condition occurs; do not weaken tests, alter
   unrelated uncommitted work, or expand scope.
4. When finished, update this index row (`TODO` → `IN PROGRESS` → `DONE`, or
   `BLOCKED` with reason) and record any operator follow-up such as Android
   signing secrets.

## UX batch (2026-12-27, commit `765e246`)

- 006 and 007 both edit `lib/main.dart` in different places; run sequentially.
- 009 should follow 002 because shortcut handling waits on `afterUnlock()`.
- 012 should run after 009/011 so new app bar buttons get labels too.
- 013 changes what tests see when pumping `App` on an empty vault; run it last among Dart plans or update tests accordingly.
- 014/015 are design spikes: deliverables are docs plus unmerged prototype branches.

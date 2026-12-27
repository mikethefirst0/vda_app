# Plan 012: Screen readers can name every icon button, and key controls meet 48 dp targets

> **Executor instructions**: Follow step by step; run every verification;
> stop on STOP conditions; update `plans/README.md` when done.
>
> **Drift check (run first)**: `git diff --stat 765e246..HEAD -- lib/`

## Status

- **Priority**: P2
- **Effort**: M
- **Risk**: LOW
- **Depends on**: none (run after 009/011 if they are in progress, since they add app bar buttons)
- **Category**: direction (UX, accessibility)
- **Planned at**: commit `765e246`, 2026-12-27

## Why this matters

Many users of a recovery app read in low light, with tired eyes, or with TalkBack. The app has a text-size setting (`_scale`, `lib/main.dart:639-648`) but only 4 files use `Semantics`, and some icon buttons have no tooltip, so TalkBack announces them as just «кнопка». Examples: the lock and settings buttons in the main app bar (`lib/main.dart:690-698`).

## Current state

- `lib/main.dart:690-698`:
  ```dart
  if (v.get('_lock') != null)
    IconButton(onPressed: lock, icon: const Icon(Icons.lock_outline)),
  IconButton(onPressed: settings, icon: const Icon(Icons.settings_outlined)),
  ```
- Good exemplar: `IconButton(tooltip: 'Тихая пауза', ...)` at `lib/main.dart:669-671`. In Flutter, `tooltip` also becomes the semantics label.
- Flutter ships accessibility guidelines usable in widget tests: `expect(tester, meetsGuideline(labeledTapTargetGuideline))`, `androidTapTargetGuideline`, `textContrastGuideline`.

## Commands you will need

| Purpose | Command | Expected |
|---|---|---|
| Find unlabeled icon buttons | `rg -n -U "IconButton\((?s:(?!tooltip).)*?icon:" lib` | review list (multiline; may over-match — check each by hand) |
| Analyze | `flutter analyze` | `No issues found!` |
| Tests | `flutter test` | `All tests passed!` |

## Scope

**In scope**: any `lib/*.dart` file, only to add `tooltip:` to `IconButton`s, `semanticsLabel`/`Semantics(label:)` to icon-only tappables, and `test/a11y_test.dart` (create).

**Out of scope**: colours/theme changes (`lib/style.dart`), layout redesigns, native Kotlin views (`TimerBubbleView.kt` has its own content description work — separate plan).

## Git workflow

Branch `advisor/012-accessibility-pass`; commit `Label icon buttons for screen readers`. Do not push.

## Steps

### Step 1: Inventory

Run the command above and list every `IconButton` without `tooltip` in a scratch note (not committed). Also list `GestureDetector`/`InkWell` with only an `Icon` child.

### Step 2: Add Russian labels

Add a short Russian tooltip to each: «Заблокировать», «Настройки», etc. Use the verb or noun already used nearby in the UI. Do not change behaviour.

**Verify**: re-run the inventory → only intentional exceptions remain (document them in the commit message).

### Step 3: Guideline tests

Create `test/a11y_test.dart`: for each of the 5 tabs (pump `App`, tap `NavigationDestination` labels «Сегодня», «Книги», «Шаги», «Группы», «Практики»), run `await expectLater(t, meetsGuideline(labeledTapTargetGuideline));` and `androidTapTargetGuideline`. Use the `t.view.physicalSize = Size(360, 820)` setup from `test/notebook_test.dart:37-39`.

**Verify**: `flutter test test/a11y_test.dart` → all pass.

## Test plan

- 5 tabs × 2 guidelines as above.
- If `androidTapTargetGuideline` fails on a control, fix by `visualDensity`/padding only when it does not change layout noticeably; otherwise add to a documented skip list in the test with a TODO comment.

## Done criteria

- [ ] `flutter analyze` clean; `flutter test` all pass
- [ ] `test/a11y_test.dart` exists with ≥5 guideline checks
- [ ] app bar lock/settings buttons have tooltips (`rg -n "tooltip: 'Настройки'" lib/main.dart` → 1 match)
- [ ] README row updated

## STOP conditions

- `textContrastGuideline` fails broadly (that is a theme issue → report, do not change the theme here).
- More than ~60 unlabeled buttons are found (split the work: report the count and do `lib/main.dart`, `lib/reading.dart`, `lib/meeting_tools.dart` first).

## Maintenance notes

- Keep `a11y_test.dart` in CI; new screens should be added to it.

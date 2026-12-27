# Plan 008: «Позвонить 112» is a real call button on crisis surfaces

> **Executor instructions**: Follow step by step; run every verification;
> stop on STOP conditions; update `plans/README.md` when done.
>
> **Drift check (run first)**: `git diff --stat 765e246..HEAD -- lib/calm.dart lib/support.dart lib/home_blocks.dart`

## Status

- **Priority**: P1
- **Effort**: S
- **Risk**: LOW
- **Depends on**: none
- **Category**: direction (UX, safety)
- **Planned at**: commit `765e246`, 2026-12-27

## Why this matters

In a crisis the user should not have to leave the app and type a number. The calm cards say «При угрозе жизни звоните 112» only as small hint text. The app already knows how to open the dialer for support contacts (`openPeer`). A visible, tappable call button costs little and matters most at the worst moment.

## Current state

- `lib/calm.dart:196-203` — plain text:
  ```dart
  Text(
    'Короткие подсказки, не медицинская помощь. При угрозе жизни звоните 112.',
    textAlign: TextAlign.center,
    style: TextStyle(fontSize: 12.5, color: Theme.of(context).hintColor),
  ),
  ```
- `lib/support.dart:70-89` — `Future<void> openPeer(String number, {String? body})` validates with `dialNumber` and launches `tel:` via `launchUrl(..., mode: LaunchMode.externalApplication)`; on failure it says «Нет подходящего приложения. Номер можно скопировать из карточки.»
- `lib/home_blocks.dart:~115-126` — `crisisButtons()` with «Заполнить кризисную» and «Мне нужна поддержка».
- The support page («Мне нужна поддержка») is built in `lib/support.dart` (contacts list with head «Попутчики» at line ~211).

## Commands you will need

| Purpose | Command | Expected |
|---|---|---|
| Analyze | `flutter analyze` | `No issues found!` |
| Tests | `flutter test` | `All tests passed!` |

## Scope

**In scope**: `lib/support.dart`, `lib/calm.dart`, `test/emergency_test.dart` (create).

**Out of scope**: adding Russian hotline numbers (they need verified, current numbers — a human must choose them; see Maintenance notes); `home_blocks.dart` layout (no new button on the home screen in this plan).

## Git workflow

Branch `advisor/008-emergency-call-button`; commit `Add tappable emergency call button`. Do not push.

## Steps

### Step 1: Shared widget

In `lib/support.dart` add:
```dart
Widget emergencyCall() => OutlinedButton.icon(
  onPressed: () => openPeer('112'),
  icon: const Icon(Icons.phone_in_talk_outlined),
  label: const Text('Позвонить 112'),
);
```
Check `dialNumber('112')`: it requires 5–15 digits and returns null for `112`. Add a short-number exception: `if (number == '112') return number;` at the top of `dialNumber`, after normalisation.

**Verify**: `flutter analyze` → `No issues found!`

### Step 2: Show it

- In `lib/calm.dart`, put `emergencyCall()` above the hint text and change the text to `'Короткие подсказки, не медицинская помощь.'`.
- In `lib/support.dart`, show `emergencyCall()` at the top of the support page (before the contacts), with the hint `При угрозе жизни или здоровью`.

**Verify**: `rg -n "звоните 112" lib` → no matches; `rg -n "emergencyCall\(\)" lib` → 3 matches (definition + 2 uses).

### Step 3: Tests

**Verify**: `flutter test` → all pass.

## Test plan

- Unit: `dialNumber('112') == '112'`; `dialNumber('12')` is still null; `dialNumber('+7 900 000-00-00')` unchanged.
- Widget: open the calm cards page and the support page; expect `find.text('Позвонить 112')` on both.

## Done criteria

- [ ] analyze clean; all tests pass, ≥3 new
- [ ] `rg -n "звоните 112" lib` → no matches
- [ ] only in-scope files changed; README row updated

## STOP conditions

- `openPeer`/`dialNumber` signatures differ from the excerpt.
- Widget tests can't reach the support/calm pages without unlocking (then test only the unit part and report).

## Maintenance notes

- A follow-up can add a verified list of Russian helplines (for example, a free psychological help line) as tappable rows. The numbers must come from an official source and be checked on each release; do not hardcode numbers from memory.
- In locked mode, the «Новая кризисная до входа» option (`lib/settings.dart:53`) shows a crisis entry before unlock; consider adding `emergencyCall()` to the locked screen too (`lib/main.dart:702-732`) — deliberately left out here to keep this plan small.

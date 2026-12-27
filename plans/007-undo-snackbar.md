# Plan 007: Quick removals show «Отменить» in a snackbar

> **Executor instructions**: Follow this plan step by step. Run every
> verification command and confirm the expected result before moving on. On
> any STOP condition, stop and report. When done, update `plans/README.md`.
>
> **Drift check (run first)**: `git diff --stat 765e246..HEAD -- lib/main.dart lib/annotations.dart lib/emotions.dart`

## Status

- **Priority**: P1
- **Effort**: S
- **Risk**: LOW
- **Depends on**: none (can run before or after 006; both edit different parts of `lib/main.dart`)
- **Category**: direction (UX)
- **Planned at**: commit `765e246`, 2026-12-27

## Why this matters

Some actions remove data with one tap and no way back. In «Мои цитаты и закладки» the close icon removes a highlight immediately (`lib/annotations.dart:92`). A mis-tap on a small icon loses the user's saved quote. A standard «Отменить» action in the snackbar fixes this without adding more confirmation dialogs.

## Current state

- `lib/main.dart:63-67` — the global snackbar helper:
  ```dart
  final msg = GlobalKey<ScaffoldMessengerState>();
  void say(String s) => msg.currentState
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(s)));
  ```
- `lib/annotations.dart:90-94` — instant removal:
  ```dart
  : IconButton(
      tooltip: 'Убрать',
      onPressed: () => v.put(k, null),
      icon: const Icon(Icons.close),
    ),
  ```
- The only existing undo is in `lib/weeks.dart:603` (`label: const Text('Отменить')`) — reuse the same word.
- `v.get(k)` returns the current value; `v.put(k, value)` writes it (it also keeps history).

## Commands you will need

| Purpose | Command | Expected |
|---|---|---|
| Analyze | `flutter analyze` | `No issues found!` |
| Tests | `flutter test` | `All tests passed!` |

## Scope

**In scope**: `lib/main.dart` (add helper next to `say`), `lib/annotations.dart` (line ~92), `test/undo_test.dart` (create).

**Out of scope**: removals that already ask for confirmation (preambles, counters, journal records) — do not add a second safety net there; `lib/weeks.dart` undo.

## Git workflow

- Branch `advisor/007-undo-snackbar`; commit `Add undo snackbar for quick removals`. Do not push.

## Steps

### Step 1: Add `removeWithUndo`

Next to `say` in `lib/main.dart`, add:
```dart
void removeWithUndo(String id, String message) {
  final before = v.get(id);
  if (before == null) return;
  v.put(id, null);
  msg.currentState
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message),
      action: SnackBarAction(label: 'Отменить', onPressed: () => v.put(id, before)),
    ));
}
```
**Verify**: `flutter analyze` → `No issues found!`

### Step 2: Use it for highlights

Replace `onPressed: () => v.put(k, null)` in `lib/annotations.dart` with `onPressed: () => removeWithUndo(k, 'Отметка убрана')`.

**Verify**: `rg -n "v.put\(k, null\)" lib/annotations.dart` → no matches.

### Step 3: Tests

Create `test/undo_test.dart` (setup as in `test/notebook_test.dart:8-11`).

**Verify**: `flutter test` → `All tests passed!`

## Test plan

- Unit-ish widget test: pump a `MaterialApp(scaffoldMessengerKey: msg, home: Scaffold())`, `pref('note:x', {...})`, call `removeWithUndo('note:x', 'Отметка убрана')`, pump, expect `find.text('Отменить')`, tap it, expect `v.get('note:x')` equals the original.
- Calling with a missing id does nothing and shows no snackbar.

## Done criteria

- [ ] `flutter analyze` → `No issues found!`
- [ ] `flutter test` → all pass, 2 new tests
- [ ] Only in-scope files changed; README row updated

## STOP conditions

- The removal button in `lib/annotations.dart` is no longer `v.put(k, null)`.
- The app's `ScaffoldMessenger` key is not `msg`.

## Maintenance notes

- New one-tap removals should call `removeWithUndo` instead of `v.put(id, null)`. Note: `lock()` in `lib/main.dart:580` clears snackbars, so an undo is lost when the app locks — acceptable.

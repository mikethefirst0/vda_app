# Plan 013: First launch shows a short, skippable welcome that sets up privacy and the home screen

> **Executor instructions**: Follow step by step; run every verification;
> stop on STOP conditions; update `plans/README.md` when done.
>
> **Drift check (run first)**: `git diff --stat 765e246..HEAD -- lib/main.dart lib/home_blocks.dart lib/settings.dart`

## Status

- **Priority**: P2
- **Effort**: M
- **Risk**: MED (every new user sees it; existing users must NOT see it)
- **Depends on**: none
- **Category**: direction (UX)
- **Planned at**: commit `765e246`, 2026-12-27

## Why this matters

A new user opens a dense home screen with no introduction. The privacy promise (everything stays on the device, encrypted, no account), the app lock, and the home-screen builder are the app's strengths, but they are hidden under the gear icon. A 3-screen welcome turns them into choices the user makes in the first minute.

## Current state

- No onboarding exists (`rg -n -i "onboard|welcome|_intro" lib` → nothing relevant).
- Home screen builder: `homeBuilder()` (`lib/home_blocks.dart:47`), blocks map at `lib/home_blocks.dart:4-13` (`day`, `crisis`, `quick`, `step`, `ritual`, `quiet`, `calm`, `week`, `parts`, `tree`), order from `homeOrder()`.
- App lock setup lives in `settings()` (`lib/settings.dart:3`, lock creation at lines ~30-50: `v.put('_lock', {'salt': ..., 'hash': await password(p, salt)}, history: false)`).
- Prefs: `pref(key, value)` (`lib/style.dart:61`); private keys start with `_` and are not exported.
- Start of the UI: `_AppState.initState` (`lib/main.dart:565-572`).

## Commands you will need

| Purpose | Command | Expected |
|---|---|---|
| Analyze | `flutter analyze` | `No issues found!` |
| Tests | `flutter test` | `All tests passed!` |

## Scope

**In scope**: `lib/welcome.dart` (create, `part of 'main.dart'`), `lib/main.dart` (`part` + trigger), `lib/settings.dart` (extract the lock-creation dialog into a reusable `Future<void> setupLock()` if it is inline), `test/welcome_test.dart` (create).

**Out of scope**: changing home block contents; any tracking or analytics; tutorials inside other screens.

## Git workflow

Branch `advisor/013-first-run-welcome`; commit `Add first-run welcome`. Do not push.

## Steps

### Step 1: Decide who sees it

Show the welcome only when `v.get('_welcomed') == null` AND the vault has no user data: `v.rows.keys.where((k) => !k.startsWith('_')).isEmpty`. Existing users with data get `pref('_welcomed', true)` silently. This is the key rule: existing users must never see it.

### Step 2: Three pages (`PageView`, «Пропустить» on every page)

1. «Ваше личное пространство» — 3 lines: data stays on this device and is encrypted; no accounts or ads; sharing only over the local network. Not affiliated with ВДА / ACA.
2. «Защитить вход?» — buttons «Задать пароль» (calls `setupLock()`) and «Позже».
3. «Что показывать на главной?» — two presets as `ChoiceChip`s: «Новичок» (`day`, `crisis`, `quiet`, `calm`) and «В программе» (current default order), plus «Настроить подробно» → `homeBuilder()`. Save the order the same way `homeBuilder` does (read `homeOrder()`/its setter in `lib/home_blocks.dart`).
Finish → `pref('_welcomed', true)`.

### Step 3: Trigger

In `_AppState.initState`, after the first frame, if the rule from Step 1 holds and not `locked`, push the welcome page with `page(...)` or a full-screen route.

**Verify**: `flutter analyze` clean; `flutter test` all pass (existing widget tests pump `App` with empty vaults — they will now see the welcome! Set `pref('_welcomed', true)` in a shared test helper or in each affected `setUp`; list which tests needed it).

## Test plan

- Empty vault → welcome visible; «Пропустить» → `_welcomed == true`, home visible.
- Vault with one `cr:` record and no `_welcomed` → no welcome, `_welcomed` set.
- Preset «Новичок» → home order saved as expected.

## Done criteria

- [ ] analyze clean; all tests pass, ≥3 new
- [ ] existing tests pass without changes other than setting `_welcomed`
- [ ] README row updated

## STOP conditions

- More than 5 existing test files need edits to skip the welcome (propose a shared helper instead and report).
- Lock creation in settings can't be extracted without changing its behaviour.

## Maintenance notes

- Texts must stay short; review with the maintainer before release (wording about ВДА must not sound official).

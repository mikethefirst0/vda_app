# Plan 006: Removed journal records can be restored from a «Недавно убранные» screen, and removal never loses the latest version

> **Executor instructions**: Follow this plan step by step. Run every
> verification command and confirm the expected result before moving to the
> next step. If anything in the "STOP conditions" section occurs, stop and
> report — do not improvise. When done, update the status row for this plan
> in `plans/README.md`.
>
> **Drift check (run first)**: `git diff --stat 765e246..HEAD -- lib/vault.dart lib/main.dart lib/practice.dart lib/insights.dart`
> If any in-scope file changed since this plan was written, compare the
> "Current state" excerpts against the live code before proceeding; on a
> mismatch, treat it as a STOP condition.

## Status

- **Priority**: P1
- **Effort**: M
- **Risk**: MED (touches the vault write path)
- **Depends on**: none
- **Category**: bug + direction (UX)
- **Planned at**: commit `765e246`, 2026-12-27

## Why this matters

The record editor removes a record with a dialog that promises «Убрать запись из списка? История сохранится.», but the app has no screen where a removed record can be found or brought back. On top of that, `Vault.put` drops the latest version from history if the record was last saved less than 2 minutes before removal (autosave makes this the common case). So a user who writes a crisis entry and removes it right away loses it for good, even though the UI says the history is kept. After this plan, removal always keeps the last version, and Практики offers a «Недавно убранные» list with a «Вернуть» action.

## Current state

- `lib/vault.dart` — encrypted local store. Each row is `{'v': value, 't': microseconds, 'u': random id, 'h': [older versions, newest first, max 30]}`. A record counts as removed when `v` is `null`.
  ```dart
  // lib/vault.dart:151-178
  dynamic get(String id) => rows[id]?['v'];
  List<String> ids(String prefix) =>
      rows.keys.where((id) => id.startsWith(prefix) && get(id) != null).toList()
        ..sort((a, b) => rows[b]['t'].compareTo(rows[a]['t']));
  void put(String id, dynamic value, {bool history = true}) {
    final prev = rows[id];
    rows[id] = {
      'v': value,
      't': max(DateTime.now().microsecondsSinceEpoch, ((prev?['t'] ?? 0) as int) + 1),
      'u': randomKey(),
      'h': history && prev != null && !_recent(prev)
          ? [ {'v': prev['v'], 't': prev['t'], 'u': prev['u']}, ...prev['h'] ].take(30).toList()
          : prev != null && _recent(prev)
          ? prev['h']
          : [],
    };
    save();
  }
  bool _recent(dynamic prev) =>
      DateTime.now().microsecondsSinceEpoch - (prev['t'] as int) <
      const Duration(minutes: 2).inMicroseconds;
  ```
  The bug: when `value == null` and `_recent(prev)` is true, the `'h'` branch keeps `prev['h']` and drops `prev['v']`, so the latest text is lost.
- `lib/main.dart:533-545` — the removal button in the generic `edit()` page:
  ```dart
  if (v.get(id) != null)
    TextButton(
      onPressed: () async {
        if (await confirm('Убрать запись из списка? История сохранится.')) {
          dirty = false;
          timer?.cancel();
          v.put(id, null);
          nav.currentState!.pop();
        }
      },
      child: const Text('Убрать из списка'),
    ),
  ```
- `lib/insights.dart:86` — `List<String> journalIds()` returns live journal ids; `entryTitle(String id)` (`lib/insights.dart:3`) gives a human title for an id; `practiceNames` (`lib/practice.dart:25`) maps id prefixes (`cr`, `meeting`, ...) to names.
- `lib/practice.dart:218` — `Widget history()` is the Практики → Журнал list; the new screen must follow its style (`list([...])`, `tile(title, onTap, sub:, icon:)` from `lib/main.dart:153`, `page(title, builder)` from `lib/main.dart:176`).
- Conventions: all UI strings are Russian; files are `part of 'main.dart'`; tests reset the store with `v.rows = {}; v.queue = Completer<void>().future;` (see `test/notebook_test.dart:8-11`).
- Keys starting with `_` are private prefs and must never be listed. `book:` rows are large and also excluded.

## Commands you will need

| Purpose | Command | Expected on success |
|---|---|---|
| Deps | `flutter pub get` | exit 0 |
| Analyze | `flutter analyze` | `No issues found!` |
| Tests | `flutter test` | `All tests passed!` |
| One file | `flutter test test/removed_test.dart` | all pass |

## Scope

**In scope**:
- `lib/vault.dart` (only `put`)
- `lib/practice.dart` (entry tile + new screen function)
- `lib/main.dart` (only the removal dialog text, if needed)
- `test/removed_test.dart` (create)

**Out of scope**:
- `Vault.merge`, `export`, `backup`, sync code — removal tombstones must keep syncing as today.
- `annotations.dart`, `preambles.dart` removal paths (they are covered by plan 007).
- Any automatic purge of old removed rows.

## Git workflow

- Branch: `advisor/006-restore-removed-records`
- Commit message style (English, imperative): `Keep last version on removal and add restore screen`
- Do NOT push or open a PR unless instructed.

## Steps

### Step 1: Keep the latest version when a record is removed

In `Vault.put`, compute history as follows: when `value == null && prev != null && prev['v'] != null`, always prepend `{'v': prev['v'], 't': prev['t'], 'u': prev['u']}` to `prev['h']` (take 30), regardless of `_recent`. Keep the existing behaviour for every other case.

**Verify**: `flutter analyze` → `No issues found!`

### Step 2: Add a helper listing removed records

In `lib/practice.dart` add:
```dart
List<String> removedIds() => v.rows.keys.where((id) {
  final row = v.rows[id];
  return !id.startsWith('_') && !id.startsWith('book:') &&
      row['v'] == null && (row['h'] as List).isNotEmpty &&
      (row['h'] as List).first['v'] != null;
}).toList()
  ..sort((a, b) => v.rows[b]['t'].compareTo(v.rows[a]['t']));
```
and `void restoreRecord(String id) => v.put(id, (v.rows[id]['h'] as List).first['v']);`.

**Verify**: `flutter analyze` → `No issues found!`

### Step 3: Add the «Недавно убранные» screen

Add `void removedRecords()` that opens `page('Недавно убранные', ...)` with a `ListenableBuilder(listenable: v, ...)` list. Each row: `tile(entryTitle(id), ..., sub: <stamp of v.rows[id]['t']> + first line of the last version)`, trailing `TextButton('Вернуть')` calling `restoreRecord(id)` then `say('Запись возвращена')`. Empty state text: `Здесь появятся записи, которые вы убрали из списка.` Use the existing `stamp()` helper used in `lib/main.dart:516` for dates. Only list ids whose prefix is in `practiceNames` or starts with `meeting:` (journal-like records).

Add a `line('Недавно убранные', removedRecords)` entry at the end of the Журнал block in Практики (next to the history entry; find where `history()` is opened and add it in the same group).

**Verify**: `flutter analyze` → `No issues found!`

### Step 4: Tests

Create `test/removed_test.dart` following `test/notebook_test.dart` setup.

**Verify**: `flutter test test/removed_test.dart` → all pass; `flutter test` → `All tests passed!`

## Test plan

- Unit: create `cr:<uid>` with `v.put`, immediately `v.put(id, null)` → `removedIds()` contains id and `rows[id]['h'].first['v']` equals the original map (regression for the 2-minute bug).
- Unit: `restoreRecord(id)` → `v.get(id)` equals original and `removedIds()` no longer contains id.
- Unit: `_lock`, `_peer:x` and `book:5` removed rows are never returned.
- Widget: pump `App`, open Практики → «Недавно убранные», tap «Вернуть», expect snackbar «Запись возвращена».

## Done criteria

- [ ] `flutter analyze` prints `No issues found!`
- [ ] `flutter test` prints `All tests passed!` with ≥4 new tests in `test/removed_test.dart`
- [ ] `git status` shows only in-scope files changed
- [ ] `plans/README.md` row 006 updated

## STOP conditions

- `Vault.put` no longer matches the excerpt above.
- An existing test about history/versions (`rg -n "История" test`) fails after Step 1.
- Restoring requires changing `merge`/sync logic (e.g. a tombstone overrides restored rows after a LAN sync in tests).

## Maintenance notes

- Removed rows stay forever (as today). If storage growth becomes a problem, add a purge after N days in a separate plan.
- Reviewers: check that private `_` keys never appear in the list and that restore goes through `v.put` (so it syncs).

# Plan 001: Prefill the preamble editor and preserve existing metadata on edit

> **Executor instructions**: Follow this plan step by step. Run every
> verification command and confirm the expected result before moving to the
> next step. If anything in the "STOP conditions" section occurs, stop and
> report — do not improvise. When done, update the status row for this plan
> in `plans/README.md` — unless a reviewer dispatched you and told you they
> maintain the index.
>
> **Drift check (run first)**: `git diff --stat 5401370..HEAD -- lib/preambles.dart test/preambles_test.dart`
> If any in-scope file changed since this plan was written, compare the
> "Current state" excerpts against the live code before proceeding; on a
> mismatch, treat it as a STOP condition.
>
> **Dirty-baseline note**: at planning time the working tree had uncommitted
> feature work and `lib/preambles.dart` / `test/preambles_test.dart` were
> untracked, so `git diff 5401370..HEAD` does not show them. Before editing,
> confirm the SHA-256 fingerprints of the current working-tree files match:
> - `lib/preambles.dart`: `8966e4daf8e84a16f0a783d47d29100bd30e16c5898eea44d7dc6e031e676d06`
> - `test/preambles_test.dart`: `97ff3fea2a5bac245c388e78451e7f94792ef9ad8ab96945066e1d12fa4bd4fa`
> Run in PowerShell: `Get-FileHash lib/preambles.dart,test/preambles_test.dart -Algorithm SHA256`.
> If a fingerprint differs, STOP and report the drift before making changes.

## Status

- **Priority**: P1
- **Effort**: S
- **Risk**: LOW
- **Depends on**: none
- **Category**: bug
- **Planned at**: commit `5401370`, 2026-12-27

## Why this matters

When the user opens a saved personal preamble and taps "Изменить", the editor
opens with an empty title, empty body, and the source reset to `manual`. Saving
then silently replaces the full title and body and loses the original source
(`docx`, `odt`, or `clipboard`). A person can lose a long preamble while making
a small correction. The fix must pass the live stored values into the editor
and prove with a regression test that untouched metadata survives an edit.

## Current state

- `lib/preambles.dart` — all preamble list, reader, import, and editor UI.
- `test/preambles_test.dart` — Flutter widget tests for preamble behavior.

The reader opens the editor without passing the stored record:

```dart
// lib/preambles.dart:92-101
    final live = v.get(id);
    if (live is! Map) {
      return const SizedBox.shrink();
    }
    return PreambleReader(
      scope: scope,
      title: '${live['title'] ?? 'Преамбула'}',
      lines: preambleLines('${live['text'] ?? ''}'),
      speaker: speaker,
      onEdit: () => editPreamble(key, speaker: speaker),
```

`editPreamble` has empty/manual defaults, and `PreambleEditor` initializes its
controllers from those arguments and writes them back on save:

```dart
// lib/preambles.dart:233-251
Future<void> editPreamble(
  String? key, {
  required bool speaker,
  String title = '',
  String text = '',
  String source = 'manual',
  bool focusFirst = true,
}) => page<void>(
  key == null
      ? (speaker ? 'Новая спикерская преамбула' : 'Новая преамбула')
      : 'Изменить преамбулу',
  () => PreambleEditor(
    existingKey: key == null ? null : preambleId(key),
    speaker: speaker,
    initialTitle: title,
    initialText: text,
    source: source,
    focusFirst: focusFirst,
  ),
);
```

```dart
// lib/preambles.dart:276-304
class _PreambleEditorState extends State<PreambleEditor> {
  late final String storageKey = widget.existingKey ?? preambleId(uid());
  late final titleCtrl = TextEditingController(text: widget.initialTitle);
  late final textCtrl = TextEditingController(text: widget.initialText);
  bool closed = false;
...
    v.put(storageKey, {
      'title': title,
      'text': text,
      'speaker': widget.speaker,
      'source': widget.source,
    });
```

The existing widget test imports a preamble from the clipboard, edits it, and
only asserts the new body text. It never asserts the prefilled fields, the
preserved title, or the preserved source, so it passes while the bug overwrites
both title and source:

```dart
// test/preambles_test.dart:170-177
    await press('Изменить');
    final editFields = find.byType(TextField);
    await t.enterText(editFields.at(1), 'Обновлённый текст');
    await press('Сохранить');
    expect(
      find.textContaining('Обновлённый текст', findRichText: true),
      findsWidgets,
    );
```

Relevant conventions:
- `preambles.dart` and `preambles_test.dart` are Dart files; code and comments
  are in English, user-visible strings are in Russian.
- Preamble records are stored under `preamble:<id>` with keys `title`, `text`,
  `speaker`, and `source` (`lib/preambles.dart:299-304`).
- Widget tests pump `const App()` after resetting `v.rows` and `v.queue`, and
  use local `press`/`scrollTo` helpers (`test/preambles_test.dart:94-133`).

## Commands you will need

| Purpose | Command | Expected on success |
|---|---|---|
| Install deps | `flutter pub get` | exit 0 |
| Analyze | `flutter analyze` | exit 0, `No issues found!` |
| Targeted tests | `flutter test test/preambles_test.dart` | exit 0, all tests in file pass |
| Full tests | `flutter test` | exit 0, baseline is 86 passed and 7 skipped; this plan does not add a new test case, so the count may stay 86 passed / 7 skipped |

## Scope

**In scope** (the only files you may modify):
- `lib/preambles.dart`
- `test/preambles_test.dart`

**Out of scope**:
- Any change to preamble storage format, IDs, import parsers, reader layout, or
  quote integration.
- `editPreamble` defaults for creating a new preamble: they are correct for
  `key == null`; only the existing-record call site is wrong.
- Unrelated uncommitted feature work in the repository; do not revert, format,
  or stage it.

## Git workflow

- Branch: create `advisor/001-prefill-preamble-editor` from the current working
  tree only if the operator requested isolation; otherwise edit in place as
  instructed by the operator.
- Do NOT commit unrelated working-tree changes. Do not push or open a PR.
- Match the repository's existing style: plain Dart, two-space indentation,
  single quotes.

## Steps

### Step 1: Confirm the buggy call site and the existing test baseline

1. Read `lib/preambles.dart:92-108` and confirm `onEdit` calls `editPreamble`
   without `title`, `text`, or `source`.
2. Run `flutter test test/preambles_test.dart`.
3. **Verify**: exit code 0, test `'Преамбулы: встроенная спикерская, импорт из
   буфера и удаление'` passes.

### Step 2: Pass the live preamble fields into `editPreamble`

In `lib/preambles.dart`, inside `preambleTile` where `live` is already the
stored map, replace only the `onEdit` callback at line 101 with:

```dart
      onEdit: () => editPreamble(
        key,
        speaker: speaker,
        title: '${live['title'] ?? ''}',
        text: '${live['text'] ?? ''}',
        source: '${live['source'] ?? 'manual'}',
      ),
```

Rules:
- Use the exact key names already stored: `title`, `text`, `source`.
- Keep `speaker: speaker` as today.
- Do not change `editPreamble`, `PreambleEditor`, or any defaults. When
  `source` is missing from an older record, `manual` is the intended fallback.
- Do not trim or rewrite the stored text here; the editor itself trims on save.
- Do not pass `focusFirst: false`; the editor already checks
  `widget.focusFirst && widget.initialText.isEmpty`, so prefilled records will
  not autofocus.

**Verify**: `flutter analyze` → exit 0 with `No issues found!`.

### Step 3: Strengthen the existing regression test

In `test/preambles_test.dart`, replace the block at lines 170-177 with
assertions that fail on the old behavior and pass after Step 2:

```dart
    await press('Изменить');
    final editFields = find.byType(TextField);
    expect(editFields, findsNWidgets(2));
    expect(
      t.widget<TextField>(editFields.at(0)).controller!.text,
      'Наша спикерская',
    );
    expect(
      t.widget<TextField>(editFields.at(1)).controller!.text,
      'Первая строка\nВторая строка',
    );
    await t.enterText(editFields.at(1), 'Обновлённый текст');
    await press('Сохранить');
    expect(
      find.textContaining('Обновлённый текст', findRichText: true),
      findsWidgets,
    );
    final updated = v.get(id);
    expect(updated['title'], 'Наша спикерская');
    expect(updated['source'], 'clipboard');
    expect(updated['text'], 'Обновлённый текст');
    expect(updated['speaker'], true);
```

Rules:
- `find.byType(TextField)` matches both the title and body fields in this
  editor; index 0 is title and index 1 is body.
- Keep the rest of the test (creation, reader check, delete) unchanged.
- Do not change production code to satisfy a different test expectation.

**Verify**: `flutter test test/preambles_test.dart` → exit 0; the widget test
passes with the original title and `clipboard` source preserved.

### Step 4: Run full verification

Run `flutter analyze` and `flutter test`.

**Verify**:
- `flutter analyze` → exit 0, no issues.
- `flutter test` → exit 0, all tests pass; skipped count remains 7 (the existing
  conditional screenshot/edition skips).

## Test plan

- Modify the existing widget test `'Преамбулы: встроенная спикерская, импорт из
  буфера и удаление'` in `test/preambles_test.dart` (structural pattern is
  already in that file; follow its `press`/`scrollTo` helpers).
- Regression cases covered by the updated assertions:
  - opening "Изменить" on a clipboard-imported preamble prefills both title and
    body with the stored values;
  - editing only the body preserves the original title, `source: clipboard`,
    `speaker: true`, and saves the new body.
- Verification: `flutter test test/preambles_test.dart` → exit 0.

## Done criteria

ALL must hold:
- [ ] `lib/preambles.dart` `onEdit` passes `title`, `text`, and `source` from
      the stored `live` map.
- [ ] `flutter analyze` exits 0 with no issues.
- [ ] `flutter test test/preambles_test.dart` exits 0 and includes the new
      prefill/metadata assertions.
- [ ] `flutter test` exits 0; no new failures or skips.
- [ ] Only `lib/preambles.dart` and `test/preambles_test.dart` are modified by
      this plan (`git status --short` shows no unexpected files).
- [ ] `plans/README.md` status row for `001` is updated.

## STOP conditions

Stop and report back (do not improvise) if:
- The code at `lib/preambles.dart:92-108` or `:233-304` does not match the
  excerpts above.
- The working-tree SHA-256 fingerprints do not match and the live code differs
  in the affected functions.
- `test/preambles_test.dart` does not contain the edit block at lines 170-177
  or the test helper names changed.
- The fix appears to require editing files outside the in-scope list.
- A verification command fails twice after a reasonable fix attempt.

## Maintenance notes

- If new metadata keys are added to preamble records (for example, an author or
  tags field), audit both this call site and `PreambleEditor.save()` so edits
  do not drop the new fields again.
- Future prefilling of other editors (notes, quotes) should follow the same
  rule: pass the stored record into the editor and test untouched fields after
  save, not only the edited field.
- No migration is needed for existing records; missing `source` falls back to
  `manual` only for editing, without writing until the user saves.

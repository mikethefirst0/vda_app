# Plan 002: Enforce the app lock after system file pickers before showing any UI

> **Executor instructions**: Follow this plan step by step. Run every
> verification command and confirm the expected result before moving to the
> next step. If anything in the "STOP conditions" section occurs, stop and
> report — do not improvise. When done, update the status row for this plan
> in `plans/README.md` — unless a reviewer dispatched you and told you they
> maintain the index.
>
> **Drift check (run first)**: `git diff --stat 5401370..HEAD -- lib/main.dart lib/preambles.dart lib/book_transfer.dart lib/reading.dart lib/settings.dart test/lock_gate_test.dart`
> If any in-scope file changed since this plan was written, compare the
> "Current state" excerpts against the live code before proceeding; on a
> mismatch, treat it as a STOP condition.
>
> **Dirty-baseline note**: at planning time the working tree had uncommitted
> feature work and several in-scope files were untracked or modified. Confirm
> the working-tree SHA-256 fingerprints before editing:
> - `lib/main.dart`: `57ed0705fd07d7d422e2e622157f2cca2991585860b72f5ce08a0c65c4021319`
> - `lib/preambles.dart`: baseline `8966e4daf8e84a16f0a783d47d29100bd30e16c5898eea44d7dc6e031e676d06` (if plan 001 is already DONE, only lines 92-108 differ; verify the `addPreamble` excerpt below still matches)
> - `lib/book_transfer.dart`: `496e8fc60faa83efb6ea5d1602080ed80aa4e0b8490f8983a5ae0eceee5bdf9c`
> - `lib/reading.dart`: `7a45705a3a5d128687400dd8fdcc1e72332894539232da3a1060ab326e9215cb`
> - `lib/settings.dart`: `e42ff33d0de234044259d5b0de5d0880d7da7d3b2e395c0432bc15b31c03faa2`
> Run in PowerShell: `Get-FileHash <paths> -Algorithm SHA256`.
> If a fingerprint differs in the relevant functions, STOP and report drift.

## Status

- **Priority**: P1
- **Effort**: M
- **Risk**: LOW
- **Depends on**: `plans/001-prefill-preamble-editor.md` (shared `lib/preambles.dart`; run 001 first to avoid merge conflicts)
- **Category**: security
- **Planned at**: commit `5401370`, 2026-12-27

## Why this matters

With an app password enabled, opening the system file picker sends the app to
`paused`, and the app immediately locks and pops all routes. When the picker
returns, the DOCX/ODT preamble importer and the EPUB batch importer continue
their async work and can push an editor or dialogs containing private text and
filenames on top of the lock screen. This lets anyone holding the unlocked
device bypass the password gate and see private content. The fix is to wait for
the unlock gate after every file-picker return and before any reading, dialog,
navigation, snackbar, or editor route that can reveal picked content.

## Current state

- `lib/main.dart` — app shell, `lock()`, lifecycle observer, global
  `unlockGate` / `afterUnlock()`, and imports all `part` files. `settings.dart`,
  `reading.dart`, `preambles.dart`, and `book_transfer.dart` are parts of this
  library (see `lib/main.dart:48-53`), so they share `afterUnlock()`.
- `lib/preambles.dart` — DOCX/ODT preamble import through `addPreamble()` and
  `pickPreambleFile()`.
- `lib/book_transfer.dart` — single/batch EPUB import and its dialogs.
- `lib/reading.dart` — single EPUB replace flow that already calls
  `afterUnlock()` but does so after parsing and after an early validation
  snackbar.
- `lib/settings.dart` — backup restore flow that waits after picking, but does
  not wait again after the confirmation dialog and before restoring.
- `test/lock_gate_test.dart` — new regression test file to create.

The lock gate exists and the lock flow is:

```dart
// lib/main.dart:55-61
final v = Vault();
Completer<void>? unlockGate;
Future<void> afterUnlock() async {
  while (unlockGate != null) {
    await unlockGate!.future;
  }
}
```

```dart
// lib/main.dart:580-605
  void lock() {
    unlockGate ??= Completer<void>();
    nav.currentState?.popUntil((r) => r.isFirst);
    msg.currentState?.clearSnackBars();
    setState(() {
      index = 0;
      locked = true;
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    meetingTimer.handleLifecycle(state);
    ...
    if (state == AppLifecycleState.paused && v.get('_lock') != null) {
      lock();
    }
  }
```

Unlock happens from the password button in the locked body (`lib/main.dart:701-727`):
it verifies `password(p, l['salt']) == l['hash']`, sets `locked = false`, and
completes `unlockGate`.

Bug 1: preamble file import does not wait for unlock at all:

```dart
// lib/preambles.dart:388-416
      Future<void> start(
        Future<({String title, String text, String source})?> Function()
        prepare,
      ) async {
        ({String title, String text, String source})? draft;
        try {
          draft = await prepare();
        } ...
        if (draft == null) {
          return;
        }
        if (c.mounted) {
          Navigator.of(c).pop();
        }
        await editPreamble(
          null,
          speaker: speaker,
          title: draft.title,
          text: draft.text,
          source: draft.source,
          focusFirst: false,
        );
      }
```

```dart
// lib/preambles.dart:456-470
Future<({String title, String text, String source})?> pickPreambleFile() async {
  final f = await FilePicker.pickFile(
    type: FileType.custom,
    allowedExtensions: const ['docx', 'odt'],
  );
  if (f == null) {
    return null;
  }
  final name = f.name;
  ...
  final lines = parsePreambleDocument(ext, await f.readAsBytes());
```

Bug 2: EPUB batch import does not wait after its picker; `applyEpubPlan`
waits only much later, after the destination and replacement dialogs:

```dart
// lib/book_transfer.dart:484-508
Future<void> _pickAndImport({required bool multiple}) async {
  ...
    if (multiple) {
      files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['epub'],
      );
    } else {
      final file = await FilePicker.pickFile();
      files = file == null ? const [] : [file];
    }
  ...
  await importEpubFiles(files);
}
```

```dart
// lib/book_transfer.dart:513-573 (abridged, exact order matters)
Future<void> importEpubFiles(List<PlatformFile> files) async {
  if (_bookImportActive || files.isEmpty) {
    return;
  }
  _bookImportActive = true;
  bookImporting.value = true;
  try {
    ...
    for (final file in files) {
      ...
        final bytes = await file.readAsBytes();
        final b = await compute(parseBook, bytes);
    ...
    if (eligible.isNotEmpty) {
      ...
      if (needsChoice) {
        final chosen = await chooseEpubDestinations(eligible, proposed);
        ...
      }
    ...
    if (plan.items.isNotEmpty) {
      if (replacements.isNotEmpty &&
          !await confirmBookReplacements(replacements)) {
        ...
      }
      await applyEpubPlan(plan);
    }
    ...
    if (saved.isEmpty && problems.isEmpty) {
      return;
    }
    await _showBookImportReport(saved, problems);
  } finally {
    _bookImportActive = false;
    bookImporting.value = false;
  }
}
```

```dart
// lib/book_transfer.dart:287-296
Future<void> applyEpubPlan(EpubPlan plan) async {
  await afterUnlock();
  for (final item in plan.items) {
    ...
    v.put('book:${item.slot}', data, history: false);
  }
}
```

Dialogs that can leak before unlock:
- `chooseEpubDestinations`: title `'Куда добавить книги?'`, shows filenames.
- `confirmBookReplacements`: title `'Заменить книги?'`, shows filenames.
- `_showBookImportReport`: title `'Книги не загружены'` or `'Импорт завершён'`,
  shows filenames/errors.

Reading flow already for comparison (but still surfaces `'Выберите EPUB'`
before waiting if a non-EPUB is picked):

```dart
// lib/reading.dart:50-67
Future<void> load(int slot) async {
  try {
    final file = await FilePicker.pickFile();
    if (file == null) {
      return;
    }
    if (!file.name.toLowerCase().endsWith('.epub')) {
      say('Выберите EPUB');
      return;
    }
    final b = await compute(parseBook, await file.readAsBytes());
    await afterUnlock();
    ...
    await afterUnlock();
```

Settings restore flow already waits after the picker but not after the
confirmation dialog:

```dart
// lib/settings.dart:104-126
            () async {
              try {
                final f = await FilePicker.pickFile();
                if (f == null) {
                  return;
                }
                await afterUnlock();
                final p = await ask(
                  code ? 'Резервный ключ' : 'Фраза копии',
                  secret: true,
                );
                if (p == null ||
                    !await confirm('Объединить записи с этой копией?')) {
                  return;
                }
                await v.restore(utf8.decode(await f.readAsBytes()), p, code);
                ...
              } catch (_) {
                say('Не удалось открыть копию. Проверьте файл и ключ.');
              }
            },
```

Relevant conventions:
- All parts share globals and helper functions through `part of 'main.dart'`.
- Async UI checks `mounted` before `Navigator` calls.
- Tests seed globals directly (`v.rows`, `v.queue`) and pump `const App()`; see
  `test/preambles_test.dart:94-133` and `test/timer_test.dart:7-34`.
- The app's `FilePicker` is `package:file_picker/file_picker.dart`
  (`FilePicker.pickFile` / `FilePicker.pickFiles` delegate to
  `FilePickerPlatform.instance`; `PlatformFile` exposes `name`, `lengthSync()`,
  `length()`, `readAsBytes()`, and `readAsByteStream()`).
- User-visible strings are Russian; code and comments are English.

## Commands you will need

| Purpose | Command | Expected on success |
|---|---|---|
| Install deps | `flutter pub get` | exit 0 |
| Analyze | `flutter analyze` | exit 0, `No issues found!` |
| New regression tests | `flutter test test/lock_gate_test.dart` | exit 0, all tests in new file pass |
| Preamble tests | `flutter test test/preambles_test.dart` | exit 0 |
| Book tests | `flutter test test/book_transfer_test.dart` | exit 0 |
| Full tests | `flutter test` | exit 0; baseline is 86 passed / 7 skipped; this plan adds 2 tests, so expect 88 passed / 7 skipped if no other plans are applied |

## Scope

**In scope** (the only files you may modify):
- `lib/main.dart` — only if a test seam is required; prefer not to change it.
- `lib/preambles.dart`
- `lib/book_transfer.dart`
- `lib/reading.dart`
- `lib/settings.dart`
- `test/lock_gate_test.dart` (create)

**Out of scope**:
- Changing lock UX, password hashing, `_public`/`_quick` pre-lock options, or
  auto-lock timing.
- Changing file size limits, parsing logic, EPUB placement rules, or the
  storage format (plan 004 handles bounded reads).
- Refactoring dialogs or extracting a general navigation guard unrelated to
  file-picker returns.
- Reverting or formatting unrelated working-tree changes.

## Git workflow

- Branch: create `advisor/002-enforce-unlock-after-pickers` only if the operator
  requested isolation; otherwise edit in place.
- Do NOT commit unrelated working-tree changes. Do not push or open a PR.
- Keep changes minimal and preserve existing user-visible messages.

## Steps

### Step 1: Confirm the lock-gate contract and the four picker return paths

Read the current excerpts in `preambles.dart`, `book_transfer.dart`,
`reading.dart`, and `settings.dart`. Confirm:
1. `afterUnlock()` loops until `unlockGate` is cleared by successful unlock.
2. `lock()` sets `unlockGate` and pops all routes.
3. `test/lock_gate_test.dart` does not yet exist.

**Verify**: `flutter test test/preambles_test.dart` → exit 0 (baseline still
passes).

### Step 2: Gate preamble file import after the picker and before UI

In `lib/preambles.dart`:

1. In `pickPreambleFile()`, immediately after the picker returns and the null
   check, wait for unlock before touching the file or showing any message:

```dart
  final f = await FilePicker.pickFile(
    type: FileType.custom,
    allowedExtensions: const ['docx', 'odt'],
  );
  if (f == null) {
    return null;
  }
  await afterUnlock();
  final name = f.name;
```

2. In `addPreamble()`'s `start()` helper, wait again after `prepare()` returns
   and before popping/opening the editor. Keep the `draft == null` check before
   opening anything:

```dart
        if (draft == null) {
          return;
        }
        await afterUnlock();
        // The lock screen may have popped this page while the picker was open.
        // Continue by opening the editor on the unlocked navigator.
        if (c.mounted) {
          Navigator.of(c).pop();
        }
        await editPreamble(
          null,
          speaker: speaker,
          title: draft.title,
          text: draft.text,
          source: draft.source,
          focusFirst: false,
        );
```

Keep the existing behavior of opening the editor with the imported text after
the user unlocks. Do not pop a route when `c.mounted` is false.

**Verify**: `flutter analyze` → exit 0, no issues.

### Step 3: Gate every EPUB import stage before UI

In `lib/book_transfer.dart`:

1. At the very start of `importEpubFiles`, before checking
   `_bookImportActive`/`files.isEmpty` and before setting busy flags, add
   `await afterUnlock();`. This prevents reading or showing busy state while
   locked.

2. After the candidate parsing loop and before computing dialogs (before
   `if (eligible.isNotEmpty)` or inside it before `chooseEpubDestinations`),
   add `await afterUnlock();`. Add another `await afterUnlock();` immediately
   before `chooseEpubDestinations(...)` when `needsChoice` is true.

3. Immediately before `if (plan.items.isNotEmpty)` / before
   `confirmBookReplacements`, add `await afterUnlock();` so a lock that occurs
   while parsing or after choosing destinations cannot expose the replacement
   dialog.

4. Before the final UI block (`if (saved.isNotEmpty && problems.isEmpty)` /
   `readBook` / `say` / `_showBookImportReport`), add `await afterUnlock();`
   so a lock between `applyEpubPlan` and the report cannot show UI over the
   lock screen.

Keep `applyEpubPlan`'s existing `await afterUnlock()` unchanged; every dialog
and the final report must be reached only after a gate wait. Do not hold
`_bookImportActive` true while waiting if the user has not picked files; the
initial wait should occur before setting it. Ensure `finally` still resets
`_bookImportActive` and `bookImporting.value` on all exits.

**Verify**: `flutter test test/book_transfer_test.dart` → exit 0.

### Step 4: Harden the reading and restore flows at their picker returns

In `lib/reading.dart`, move the first `await afterUnlock();` to immediately
after the picker null check, before extension validation, parsing, and any
`say(...)` calls. Keep the existing wait after the replace-confirmation dialog.

In `lib/settings.dart`, keep the wait after picking and the wait before asking
for the key/phrase; add `await afterUnlock();` after the confirmation succeeds
(before `v.restore(...)`) so the restore write cannot run while locked.

Do not change the backup save flow: it already waits after picking the save
location and after saving.

**Verify**: `flutter analyze` → exit 0; `flutter test test/vault_extra_test.dart`
→ exit 0.

### Step 5: Add lock-gate regression tests

Create `test/lock_gate_test.dart` with two widget tests. Use the existing test
patterns from `test/preambles_test.dart` and `test/timer_test.dart`.

Test helper setup:
- In `setUp`, reset `v.rows = {}`, `v.queue = Completer<void>().future`,
  `unlockGate = null`, and set a known password lock in `v.rows`:
  `final salt = randomKey(); v.put('_lock', {'salt': salt, 'hash': await password('secret', salt)});`.
  Note `password()` is async; compute the hash before pumping the app.
- Create a fake `FilePickerPlatform` extending `FilePickerPlatform` and a fake
  `PlatformFile` extending `PlatformFile` (see `file_picker_platform_interface`
  API in `file_picker`; both classes are exported from
  `package:file_picker/file_picker.dart`, so no extra dependency import is
  needed): implement `name`, `uri`, `lengthSync`, `length`, `readAsBytes`,
  `readAsByteStream`, and an `xFile` getter typed `Never`
  (`Never get xFile => throw UnimplementedError();`) to avoid importing the
  transitive `cross_file` package; for the picker test, return a DOCX
  package containing `word/document.xml` with a recognizable paragraph
  (reuse the ZIP helper shape from `test/preambles_test.dart:10-14`).
- Save `final original = FilePickerPlatform.instance;` and restore it in
  `addTearDown` after setting `FilePickerPlatform.instance = fake;`.
- For the UI unlock path: from the locked screen press `'Открыть'`, enter
  `'secret'` in the dialog field, press `'Да'` (confirm the exact button label
  in `lib/main.dart` dialog `ask` / lock screen before asserting), and settle.

Test 1 — preamble import is gated:
1. Pump `const App()`; unlock the initial seeded lock through the UI.
2. Navigate to "Группы" → scroll to "Добавить свою спикерскую преамбулу" →
   press "Из файла DOCX или ODT". The fake picker should return a pending
   Future controlled by a `Completer<PlatformFile?>`.
3. While the picker is pending, simulate backgrounding:
   `t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused); await t.pumpAndSettle();`.
   Assert the lock screen header `'Личное пространство'` is present.
4. Complete the picker Future with the DOCX file and pump. Assert the lock
   header is still present and the editor title field `'Название'` is not
   present. (On the old code, the editor appears over the lock screen and this
   assertion fails.)
5. Unlock again through the UI and pumpAndSettle. Assert the editor opens with
   the imported text visible (and that no stale route remains). Clean up the
   test by pumping a fresh app or resetting globals.

Test 2 — EPUB batch import is gated:
1. Pump `const App()` while locked (seeded lock). Do not unlock yet.
2. Call `importEpubFiles([FakePlatformFile('private-notes.pdf', Uint8List(0))])`
   unawaited. Because the flow waits before processing, no report dialog should
   open while locked. Pump a few frames and assert `'Книги не загружены'` is
   not present.
3. Unlock through the UI and pumpAndSettle. Assert the report dialog
   `'Книги не загружены'` now appears (the invalid extension produces a
   problem entry) and close it with `'Понятно'`.
   On the old code, the dialog appears before unlocking and step 2 fails.

Do not over-mock: use the real `FilePickerPlatform` architecture and real
`PlatformFile` subclass so the test exercises the same async callback shape as
production.

**Verify**: `flutter test test/lock_gate_test.dart` → exit 0, 2 tests passed.

### Step 6: Run full verification

Run `flutter analyze` and `flutter test`.

**Verify**:
- `flutter analyze` → exit 0, no issues.
- `flutter test` → exit 0; if applied on the baseline alone, 88 passed and 7
  skipped (86 + 2 new); no failures.

## Test plan

- New file `test/lock_gate_test.dart` with 2 widget tests:
  - preamble DOCX import while the app locks in the picker: no editor over
    lock; editor opens only after password unlock;
  - `importEpubFiles` called while locked: no import report dialog until
    unlock; report appears after unlock.
- Pattern for widgets and `press` helpers: `test/preambles_test.dart`.
- Fake picker seam: `FilePickerPlatform.instance` setter in
  `package:file_picker_platform_interface` (verify against the installed
  version's source before writing the fake).
- Verification: `flutter test test/lock_gate_test.dart` → 2 passed;
  `flutter test` → all pass.

## Done criteria

ALL must hold:
- [ ] `pickPreambleFile()` waits via `afterUnlock()` before reading/parsing.
- [ ] `addPreamble().start()` waits via `afterUnlock()` before popping/opening
      the editor and guards `Navigator` with `mounted`.
- [ ] `importEpubFiles()` waits before processing, before every dialog, and
      before the final UI/report.
- [ ] `load()` waits immediately after the picker before validation/parsing;
      `settings()` waits before restore after confirmation.
- [ ] `flutter analyze` exits 0, no issues.
- [ ] `flutter test test/lock_gate_test.dart` exits 0 with 2 tests.
- [ ] `flutter test` exits 0; with no other plans applied, 88 passed / 7 skipped.
- [ ] Only in-scope files are modified (`git status --short`).
- [ ] `plans/README.md` status row for `002` is updated.

## STOP conditions

Stop and report back (do not improvise) if:
- `afterUnlock()` no longer loops on `unlockGate` or `lock()` no longer pops
  routes (the security model changed).
- `addPreamble().start()` does not have the `prepare()` closure structure shown
  above, or `importEpubFiles` has been refactored so its dialog order differs.
- The `file_picker` version in `pubspec.lock` is not `13.6.3` and its
  `FilePickerPlatform`/`PlatformFile` test APIs differ from the installed
  source; report the version instead of guessing.
- The new widget test cannot simulate lifecycle locking without changing
  production lock behavior; report the blocker rather than weakening the test
  to a non-regression assertion.
- A verification command fails twice after a reasonable fix attempt.
- The fix appears to require touching files outside the in-scope list.

## Maintenance notes

- Every new system picker or external activity that can pause the app must
  call `await afterUnlock()` immediately after returning and before any UI,
  snackbar, route push, or dialog. Review new importer flows for this invariant.
- `afterUnlock()` can wait while the page that initiated the flow was popped by
  `lock()`; keep the `mounted` guard and do not assume the original context is
  still in the navigator.
- Future refactoring of `_showBookImportReport` or backup restore should
  preserve the gate before visible UI; remember that `lock()` clears snackbars
  and pops dialogs, which resolves pending dialogs with `null`.
- Plan 004 will replace raw file reads with bounded reads in these same flows;
  preserve all `afterUnlock()` waits when merging it.

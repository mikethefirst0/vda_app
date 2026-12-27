# Plan 004: Bound memory when reading file-picker files before parsing

> **Executor instructions**: Follow this plan step by step. Run every
> verification command and confirm the expected result before moving to the
> next step. If anything in the "STOP conditions" section occurs, stop and
> report — do not improvise. When done, update the status row for this plan
> in `plans/README.md` — unless a reviewer dispatched you and told you they
> maintain the index.
>
> **Drift check (run first)**: `git diff --stat 5401370..HEAD -- lib/file_limits.dart lib/main.dart lib/book.dart lib/preambles.dart lib/reading.dart lib/settings.dart lib/book_transfer.dart lib/vault.dart test/file_limits_test.dart`
> If any in-scope file changed since this plan was written, compare the
> "Current state" excerpts against the live code before proceeding; on a
> mismatch, treat it as a STOP condition.
>
> **Dirty-baseline note**: baseline SHA-256 fingerprints of the current working
> tree:
> - `lib/main.dart`: `57ed0705fd07d7d422e2e622157f2cca2991585860b72f5ce08a0c65c4021319`
> - `lib/book.dart`: `d401a65cf69d21152daa23fd98f960683fd9a2eaa9b0a0ae3d5119d9d43a57e8`
> - `lib/preambles.dart`: baseline `8966e4daf8e84a16f0a783d47d29100bd30e16c5898eea44d7dc6e031e676d06`
> - `lib/reading.dart`: `7a45705a3a5d128687400dd8fdcc1e72332894539232da3a1060ab326e9215cb`
> - `lib/settings.dart`: `e42ff33d0de234044259d5b0de5d0880d7da7d3b2e395c0432bc15b31c03faa2`
> - `lib/book_transfer.dart`: `496e8fc60faa83efb6ea5d1602080ed80aa4e0b8490f8983a5ae0eceee5bdf9c`
> - `lib/vault.dart`: `abfdba93528814f812c86fbd78b1a15b6eddc40bfab9f55834825cb2adde215d`
> Run `Get-FileHash <paths> -Algorithm SHA256` in PowerShell. If plans 001/002
> are already DONE, expected differences exist only at the documented lines in
> `preambles.dart`, `reading.dart`, `settings.dart`, and `book_transfer.dart`;
> verify the excerpts' surrounding code still matches and STOP on any
> unexpected drift.

## Status

- **Priority**: P2
- **Effort**: M
- **Risk**: LOW
- **Depends on**: `plans/002-enforce-unlock-after-pickers.md` (same picker call sites and `afterUnlock()` waits; apply after 002 and preserve the waits)
- **Category**: security
- **Planned at**: commit `5401370`, 2026-12-27

## Why this matters

Every importer reads the entire picked file into memory with
`PlatformFile.readAsBytes()` before the existing size checks run. A user (or a
malicious file passed to the app through a picker) can select a very large
EPUB, DOCX, ODT, or backup, causing the app to allocate hundreds of megabytes
or more and be killed by the OS before a friendly size error appears. Backups
currently have no size limit at all and are decoded into a string before
validation. The fix is one shared helper that uses the picker's declared length
when available and enforces the limit while streaming chunks, so oversized
files are rejected with a clear Russian message before unbounded memory use.

## Current state

In-scope files:
- `lib/main.dart` — imports standalone modules; part files inherit those
  imports.
- `lib/book.dart` — standalone EPUB parser and its 12 MB check.
- `lib/preambles.dart` — part of `main.dart`; DOCX/ODT preamble parser and its
  5 MB check.
- `lib/reading.dart` — part of `main.dart`; single-EPUB replace flow.
- `lib/settings.dart` — part of `main.dart`; backup restore flow.
- `lib/book_transfer.dart` — part of `main.dart`; batch EPUB import flow.
- `lib/vault.dart` — standalone backup read/restore; also has a 64 MB stream
  read limit for LAN transfers.
- `test/file_limits_test.dart` — new focused unit test file.

Current flow facts:

```dart
// lib/book.dart:27-30
Data parseBook(Uint8List bytes) {
  if (bytes.length > 12000000) {
    throw FormatException('EPUB больше 12 МБ');
  }
```

```dart
// lib/reading.dart:50-61 (after plan 002 the first await is directly after the null check)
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
```

```dart
// lib/book_transfer.dart:522-535
    for (final file in files) {
      if (!file.name.toLowerCase().endsWith('.epub')) {
        errors.add('${file.name}: нужен файл EPUB');
        continue;
      }
      try {
        final bytes = await file.readAsBytes();
        final b = await compute(parseBook, bytes);
        candidates.add(EpubCandidate(file.name, b));
      } catch (_) {
        errors.add(
          '${file.name}: не удалось прочитать EPUB (нужен файл без DRM до 12 МБ)',
        );
      }
    }
```

```dart
// lib/preambles.dart:456-470 (after plan 002 an await afterUnlock() follows the null check)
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

```dart
// lib/preambles.dart:505-508
List<String> parsePreambleDocument(String ext, Uint8List bytes) {
  if (bytes.length > 5000000) {
    throw const FormatException('Файл больше 5 МБ');
  }
```

```dart
// lib/settings.dart:111-126 (after plan 002 one more await afterUnlock() precedes v.restore)
                final p = await ask(
                  code ? 'Резервный ключ' : 'Фраза копии',
                  secret: true,
                );
                if (p == null ||
                    !await confirm('Объединить записи с этой копией?')) {
                  return;
                }
                await afterUnlock();
                await v.restore(utf8.decode(await f.readAsBytes()), p, code);
                await v.queue;
                say(
                  v.failed ? 'Не удалось записать на диск' : 'Копия прочитана',
                );
              } catch (_) {
                say('Не удалось открыть копию. Проверьте файл и ключ.');
              }
```

```dart
// lib/vault.dart:279-288 (LAN stream limit for comparison)
  Future<String> read(Stream<List<int>> stream) async {
    final out = BytesBuilder();
    await for (final part in stream.timeout(const Duration(seconds: 30))) {
      if (out.length + part.length > 64000000) {
        throw const TooLarge();
      }
      out.add(part);
    }
    return utf8.decode(out.takeBytes());
  }
```

Picker API facts for `file_picker ^13.6.3` /
`file_picker_platform_interface 4.5.0` (verified from installed package
sources):
- `PlatformFile` is an `abstract base class` (tests must `extends`, not
  `implements`).
- Members: `String get name`, `String? get extension` (default), `Uri get uri`,
  `String? get path` (default), `XFile get xFile`, `int? lengthSync()` (size
  only if known without I/O), `Future<int?> length()` (may read the whole file
  to determine size), `Future<Uint8List> readAsBytes()`,
  `Stream<Uint8List> readAsByteStream()`.
- Do NOT use `await file.length()` for the guard: the API docs say it may read
  the whole file. Use `lengthSync()` for an early reject and enforce the limit
  while consuming `readAsByteStream()`.

Relevant conventions:
- `main.dart` imports `vault.dart`, `book.dart`, and other standalone modules;
  part files such as `reading.dart`, `settings.dart`, `preambles.dart`, and
  `book_transfer.dart` see those imports. Add new standalone helper imports in
  `main.dart` and import explicitly in tests.
- User-visible strings are Russian; code and comments are English.
- Existing widget tests for DOCX/ODT import are in `test/preambles_test.dart`;
  pure logic tests use `package:flutter_test/flutter_test.dart` and
  `package:vda_app/main.dart` (see `test/book_transfer_test.dart:1-12`).

## Commands you will need

| Purpose | Command | Expected on success |
|---|---|---|
| Install deps | `flutter pub get` | exit 0 |
| Analyze | `flutter analyze` | exit 0, `No issues found!` |
| New helper tests | `flutter test test/file_limits_test.dart` | exit 0, 6 tests passed |
| Preamble tests | `flutter test test/preambles_test.dart` | exit 0 |
| Book tests | `flutter test test/book_transfer_test.dart` | exit 0 |
| Vault tests | `flutter test test/vault_extra_test.dart` | exit 0 |
| Full tests | `flutter test` | exit 0; with plans 001-004 applied expect 94 passed / 7 skipped (86 baseline + 2 lock-gate + 6 new); no failures |

## Suggested executor toolkit

- Read `PlatformFile` and `FilePickerPlatform` from the installed package under
  `%LOCALAPPDATA%\Pub\Cache\hosted\pub.dev\file_picker_platform_interface-4.5.0\lib\src\`
  if analyzer complains about an override signature.
- Use `math`/hand-computed byte lists in tests; files only need a few bytes,
  limits are passed as small integers to `readPickedFile` in unit tests.

## Scope

**In scope** (the only files you may modify):
- `lib/file_limits.dart` (create)
- `lib/main.dart` (add one import only)
- `lib/book.dart`
- `lib/preambles.dart`
- `lib/reading.dart`
- `lib/settings.dart`
- `lib/book_transfer.dart`
- `lib/vault.dart`
- `test/file_limits_test.dart` (create)

**Out of scope**:
- Changing the existing per-format size limits (12 MB EPUB, 5 MB preamble,
  128 MB backup choice below) or archive entry/count limits.
- Parsing DOCX/ODT on an isolate (finding not selected); do not move parsers to
  `compute` in this plan.
- Moving EPUB parse work, altering EPUB import dialogs/planning, or changing
  `afterUnlock()` logic from plan 002.
- Adding new dependencies. Use `package:file_picker/file_picker.dart` which is
  already a direct dependency and exports `PlatformFile`. Do not import
  `cross_file` directly in tests (it is transitive; use `Never get xFile`).
- Reading encrypted/DRM books; rejection messages stay as before.

## Git workflow

- Apply after plan 002. Branch: create
  `advisor/004-bounded-picked-file-reads` only if the operator requested
  isolation; otherwise edit in place.
- Do NOT commit unrelated working-tree changes. Do not push or open a PR.
- Keep changes minimal; preserve every `afterUnlock()` wait added by plan 002.

## Steps

### Step 1: Confirm baseline and picker API

1. Read the current excerpts above and confirm all four call sites still call
   `readAsBytes()` before validation.
2. Confirm `flutter test` passes at the current baseline before editing.

**Verify**: `flutter test` → exit 0, no failures.

### Step 2: Create the shared bounded reader

Create `lib/file_limits.dart`:

```dart
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

class FileTooLargeException implements Exception {
  const FileTooLargeException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Reads a picked file while enforcing [maxBytes] before retaining more bytes.
///
/// Uses [PlatformFile.lengthSync] only as an early reject: it reports a size
/// only when the platform already knows it without I/O. Do not call the async
/// [PlatformFile.length], because the package documents that it may read the
/// entire file to determine its size.
Future<Uint8List> readPickedFile(
  PlatformFile file, {
  required int maxBytes,
  required String tooLargeMessage,
}) async {
  if (maxBytes <= 0) {
    throw ArgumentError.value(maxBytes, 'maxBytes', 'must be positive');
  }
  final declared = file.lengthSync();
  if (declared != null && declared > maxBytes) {
    throw FileTooLargeException(tooLargeMessage);
  }
  final builder = BytesBuilder(copy: false);
  await for (final chunk in file.readAsByteStream()) {
    if (builder.length + chunk.length > maxBytes) {
      throw FileTooLargeException(tooLargeMessage);
    }
    builder.add(chunk);
  }
  return builder.takeBytes();
}
```

Rules:
- Check the total before adding each chunk; never accumulate past `maxBytes`.
- Do not call `await file.length()` and do not call `file.readAsBytes()`.
- Throw `FileTooLargeException` with the caller's message; callers handle it
  explicitly before their generic read-error handlers.
- `BytesBuilder` is in `dart:typed_data`; if the installed Dart SDK requires a
  different import for `BytesBuilder`, use the SDK-correct import and note it.

**Verify**: run `flutter analyze` later after wiring; if you want an early
check, `dart analyze lib/file_limits.dart` → no issues.

### Step 3: Wire the helper into the four import/restore flows

1. `lib/main.dart`: add `import 'file_limits.dart';` alongside
   `import 'vault.dart';` and `import 'book.dart';` (`lib/main.dart:25-27`).
   Do not add new `part` directives.

2. `lib/book.dart`: add top-level constant near the top (before `parseBook`)
   `const maxEpubBytes = 12000000;` and change line 28 to
   `if (bytes.length > maxEpubBytes) {`. Keep the existing message.

3. `lib/preambles.dart`: add top-level constant
   `const maxPreambleDocumentBytes = 5000000;` near the parser or other
   preamble constants, and change line 506 to
   `if (bytes.length > maxPreambleDocumentBytes) {`.

4. `lib/reading.dart` `load(int slot)`: keep plan 002's immediate
   `await afterUnlock();` after the null check. After extension validation,
   replace line 60 with:
   ```dart
    final bytes = await readPickedFile(
      file,
      maxBytes: maxEpubBytes,
      tooLargeMessage: 'EPUB больше 12 МБ',
    );
    final b = await compute(parseBook, bytes);
    await afterUnlock();
   ```
   In the outer `try`, add before `catch (_)`:
   ```dart
    on FileTooLargeException catch (e) {
      say(e.message);
    }
   ```
   Keep the second `await afterUnlock();` before saving/reading and the
   existing generic EPUB error message.

5. `lib/book_transfer.dart` `importEpubFiles`: keep all plan 002 waits and
   replace `final bytes = await file.readAsBytes();` with:
   ```dart
        final bytes = await readPickedFile(
          file,
          maxBytes: maxEpubBytes,
          tooLargeMessage: 'файл больше 12 МБ',
        );
   ```
   Inside the same per-file `try`, add before the generic `catch (_)`:
   ```dart
      } on FileTooLargeException catch (e) {
        errors.add('${file.name}: ${e.message}');
      } catch (_) {
   ```
   Do not lose the existing generic error text for parse failures.

6. `lib/preambles.dart` `pickPreambleFile`: keep plan 002's
   `await afterUnlock();` after the picker null check. Replace line 470 with:
   ```dart
   final bytes = await readPickedFile(
     f,
     maxBytes: maxPreambleDocumentBytes,
     tooLargeMessage: 'Файл больше 5 МБ',
   );
   final lines = parsePreambleDocument(ext, bytes);
   ```
   In `addPreamble()`'s `start()` helper (`lib/preambles.dart:388-416`), add
   before the existing `on FormatException` handler:
   ```dart
        } on FileTooLargeException catch (e) {
          say(e.message);
          return;
        }
   ```
   If plan 002 is applied, keep the `await afterUnlock();` and `if (c.mounted)`
   logic between the `draft == null` check and `editPreamble` unchanged.

7. `lib/vault.dart`: add top-level constant
   `const maxBackupBytes = 128 * 1024 * 1024;` near `TooLarge`/other vault
   constants. Rationale: vault LAN reads cap streams at 64 MB
   (`lib/vault.dart:282`); a JSON backup has base64/JSON overhead, so 128 MB
   allows legitimate large backups while preventing unbounded allocation.
   (No need to change vault's `read` 64 MB limit.)

8. `lib/settings.dart` restore flow: keep plan 002's waits. Replace line 119
   with:
   ```dart
                final data = await readPickedFile(
                  f,
                  maxBytes: maxBackupBytes,
                  tooLargeMessage: 'Копия больше 128 МБ',
                );
                await v.restore(utf8.decode(data), p, code);
   ```
   In the restore callback's `try`, add before `catch (_)`:
   ```dart
              } on FileTooLargeException catch (e) {
                say(e.message);
              } catch (_) {
   ```
   Do not remove `await afterUnlock();` before reading/restoring or the generic
   restore error message.

**Verify**: `flutter analyze` → exit 0, no issues; existing
`flutter test test/preambles_test.dart` and
`flutter test test/book_transfer_test.dart` → exit 0.

### Step 4: Add focused unit tests for the bounded reader

Create `test/file_limits_test.dart`:

```dart
import 'dart:async';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vda_app/file_limits.dart';

class _FakePlatformFile extends PlatformFile {
  _FakePlatformFile(
    this.name, {
    required this.chunks,
    this.declaredLength,
    this.onChunkRead,
  });

  @override
  final String name;

  final List<Uint8List> chunks;
  final int? declaredLength;
  final void Function(int index)? onChunkRead;

  int streamRequests = 0;
  bool lengthCalled = false;
  bool readBytesCalled = false;

  @override
  Uri get uri => Uri.file(name);

  @override
  Never get xFile => throw UnimplementedError('xFile is not used');

  @override
  int? lengthSync() => declaredLength;

  @override
  Future<int?> length() async {
    lengthCalled = true;
    throw StateError('readPickedFile must not call length()');
  }

  @override
  Future<Uint8List> readAsBytes() async {
    readBytesCalled = true;
    throw StateError('readPickedFile must not call readAsBytes()');
  }

  @override
  Stream<Uint8List> readAsByteStream() async* {
    streamRequests++;
    for (var i = 0; i < chunks.length; i++) {
      onChunkRead?.call(i);
      yield chunks[i];
    }
  }
}
```

Test cases (6 `test(...)` cases):
1. `'reads chunks within the limit and accepts the exact boundary'`:
   chunks `[1,2,3]` = 6 bytes with `maxBytes: 6` returns those bytes, and
   `lengthCalled`/`readBytesCalled` remain false.
2. `'rejects declared length over limit without opening the stream'`:
   declared length 9, max 8, chunks list non-empty; expect
   `FileTooLargeException` with the supplied message and `streamRequests == 0`.
3. `'rejects streamed content over limit and stops consuming'`: declared
   length `null`, chunks `[4,4,4]`, max 8; expect `FileTooLargeException` after
   the first two chunks; track `onChunkRead` calls and assert only chunk 0 and 1
   were read (not chunk 2).
4. `'bounds unknown-length files and returns their bytes'`: declared length
   `null`, chunks `[1,2,3]`, max 10; returns all 6 bytes.
5. `'rejects a stream one byte over the limit'`: declared length `null`,
   chunks `[5,5]`, max 9; throws `FileTooLargeException`.
6. `'rejects non-positive maxBytes before reading'`: `maxBytes: 0`; expect
   `ArgumentError` and `streamRequests == 0`.

Use `expectLater(..., throwsA(isA<FileTooLargeException>().having(...)))` or
try/catch to assert the message. Do not import `cross_file`; `Never get xFile`
is a valid override and avoids the transitive dependency lint.

**Verify**: `flutter test test/file_limits_test.dart` → exit 0, 6 tests passed.

### Step 5: Run full verification

Run:
- `flutter analyze`
- `flutter test`
- `flutter test test/file_limits_test.dart`
- `flutter test test/preambles_test.dart`
- `flutter test test/book_transfer_test.dart`

**Verify**:
- analyze exits 0, no issues;
- `test/file_limits_test.dart` reports 6 passed;
- full `flutter test` exits 0 with no failures; with plans 001-004 applied
  expect 94 passed / 7 skipped.

## Test plan

- New `test/file_limits_test.dart` with the 6 cases listed above, using an
  `extends PlatformFile` fake whose `length()` and `readAsBytes()` throw to
  prove the helper never relies on them.
- Regression coverage for existing flows remains in
  `test/preambles_test.dart` (DOCX/ODT/clipboard import) and
  `test/book_transfer_test.dart` (import planning); run both unchanged.
- No widget test is required for oversized picker files because the shared
  helper is unit-tested directly and all four callers catch its exception;
  executor should avoid adding a new picker-platform fake here to keep this
  plan independent from plan 002's test infrastructure.

## Done criteria

ALL must hold:
- [ ] `lib/file_limits.dart` defines `FileTooLargeException` and
      `readPickedFile` using `lengthSync()` for early reject and streaming
      chunks with a hard `maxBytes` cap; it never calls `length()` or
      `readAsBytes()`.
- [ ] `reading.dart`, `book_transfer.dart`, `preambles.dart`, and
      `settings.dart` use `readPickedFile` with constants `maxEpubBytes`,
      `maxPreambleDocumentBytes`, and `maxBackupBytes` as specified.
- [ ] Each caller catches `FileTooLargeException` and shows/records its message;
      existing generic error messages and plan 002 `afterUnlock()` waits are
      preserved.
- [ ] `lib/book.dart`, `lib/preambles.dart`, and `lib/vault.dart` expose the
      constants and parser checks use them; no dependency added to `pubspec.yaml`.
- [ ] `flutter analyze` exits 0; `flutter test test/file_limits_test.dart`
      exits 0 with 6 tests; full `flutter test` exits 0.
- [ ] Only in-scope files are modified (`git status --short`), no unrelated
      dirty changes are staged/reverted.
- [ ] `plans/README.md` status row for `004` is updated.

## STOP conditions

Stop and report back (do not improvise) if:
- Plan 002 is not applied and the picker call sites lack its
  `afterUnlock()` waits; do not absorb plan 002's changes here.
- The installed `file_picker` API differs from the verified facts above
  (`readAsByteStream` missing or `PlatformFile` not extensible); report the
  version instead of adding workarounds/dependencies.
- `BytesBuilder` is not available from `dart:typed_data` in this SDK or the
  proposed import fails; report the exact analyzer error before changing SDK
  constraints.
- A valid existing file (DOCX/ODT/EPUB/backup) is rejected by the helper under
  the existing limits, or existing import tests fail after wiring.
- The `settings` restore ordering loses an `afterUnlock()` wait or moves the
  confirm prompt after reading; do not weaken the lock gate.
- A verification command fails twice after a reasonable fix attempt.
- The fix appears to require modifying files outside the in-scope list.

## Maintenance notes

- If any file format's size limit changes, update the constant and its
  parser/helper callers together, and keep messages consistent. The helper
  cap is a pre-allocation guard; parsers still enforce their own structural
  limits (archive entry count/uncompressed size) as defense in depth.
- `maxBackupBytes` is set to 128 MiB because LAN reads cap at 64 MB and JSON
  backup has base64 overhead. Revisit it if backup format/export content grows;
  do not remove the cap.
- Any new file-picker consumer must use `readPickedFile` rather than raw
  `readAsBytes()`/`length()`; review new imports for this invariant.
- Preserve `afterUnlock()` ordering from plan 002 whenever touching these
  callers; file size errors must not surface private content while locked.

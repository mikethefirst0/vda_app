# Design: DOCX/ODT preamble import off the UI isolate

Status: implemented in `lib/preambles.dart` (`addPreamble`, `pickPreambleFile`,
`parsePreambleDocumentInBackground`).

## Problem

Custom preambles can be imported from DOCX/ODT files up to 5 MB
(`maxPreambleDocumentBytes`). `parsePreambleDocument` decoded the ZIP archive and parsed
XML synchronously on the UI isolate. On large documents this froze the interface: no
progress feedback, taps queued, and frames were dropped while the archive and XML were
parsed. Plan 004 bounded input memory but deliberately left parsing synchronous.

## Decision

- `parsePreambleDocument` stays a pure synchronous parser (used by tests and reused by
  the isolate task).
- `parsePreambleDocumentInBackground(ext, bytes)` runs the parser through `compute` on a
  background isolate. The worker returns either `[null, lines]` or `[message, null]`, so
  every user-facing `FormatException` message survives the isolate boundary unchanged.
- `pickPreambleFile` awaits the background parser; extension checks, the 5 MB limit, the
  empty-text check, the lock gate (`afterUnlock`) and saved metadata stay unchanged.
- `preambleDocumentParser` is a `@visibleForTesting` hook used by widget tests to control
  parse timing and failures; the app always uses the background parser.

## UI states (`addPreamble` source page)

- Loading: a linear progress indicator with a live-region label («Читаю документ…»,
  «Читаю буфер обмена…», «Готовлю текст…»). All three source tiles are disabled
  (`ListTile.enabled == false`) while work is in flight, so a double tap cannot launch
  two pickers or two parses. Cancelling the picker clears the busy state without an
  error.
- Error: an inline card (`errorContainer` / `onErrorContainer`, WCAG AA contrast) shows
  the exact user-facing message and a «Повторить» button (minimum 48×48 dp) that
  re-runs the failed source. The source tiles are enabled again, so another source is
  one tap away.
- Success: the source page pops and the preamble editor opens prefilled with the title,
  paragraphs and source (`docx` / `odt`).
- The UI isolate is not blocked: the progress indicator animates while the archive is
  decoded and parsed in the background.

## Verification

- `flutter analyze`
- `flutter test` (background parser round-trip and error messages; widget test for
  cancel, loading, error with retry, success, and tap-target/label guidelines)
- `flutter build apk --debug --target-platform android-arm64` (release requires the
  local `android/key.properties`, see `docs/android-release-signing.md`)

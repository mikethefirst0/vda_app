# Plan 011: One search box finds journal entries, notes, quotes, preambles and book text

> **Executor instructions**: Follow step by step; run every verification;
> stop on STOP conditions; update `plans/README.md` when done.
>
> **Drift check (run first)**: `git diff --stat 765e246..HEAD -- lib/main.dart lib/practice.dart lib/insights.dart lib/reading.dart lib/preambles.dart lib/quotes.dart`

## Status

- **Priority**: P2
- **Effort**: M
- **Risk**: LOW (read-only feature)
- **Depends on**: none
- **Category**: direction (UX)
- **Planned at**: commit `765e246`, 2026-12-27

## Why this matters

Data is spread across tabs: crisis entries and meeting notes in Практики, highlights in «Мои цитаты и закладки», custom preambles in Группы, imported books in Книги. Each place has its own search (`lib/practice.dart:233` «Поиск по записям», `lib/notebook.dart:206` «Поиск по заметкам и тегам»), or none. «Where did I write about my father?» needs a single entry point.

## Current state

Sources and how to open each (all functions already exist):

| Source | Ids | Text | Open |
|---|---|---|---|
| Journal entries (crisis, meeting notes, practices) | `journalIds()` (`lib/insights.dart:86`) | `'${entryTitle(id)} ${(v.get(id) as Map).values.join(" ")}'` (same as `lib/practice.dart:225`) | `reopenEntry(id)` (`lib/practice.dart:288`) |
| Bookmarks/notes/markers | `v.ids('bookmark:')`, `v.ids('note:')`, `v.ids('mark:')` (key = `<kind>:<scope>:...`, see `lib/annotations.dart:40-49`) | the row map's `preview`/`Комментарий` | `quoteShelf()` (`lib/quotes.dart:32`) |
| Favorite quotes | `v.ids('favorite:')` | `preview`, `title` | `quoteShelf()` |
| Custom preambles | `v.ids('preamble:')` | `title`, `text` | `openPreamble(id.substring('preamble:'.length))` (`lib/preambles.dart`) |
| Books | `book:<n>` rows; `v.get('book:$n')['chapters']` = list of `{'title', 'lines'}` | lines | `readBook(slot, chapterIndex, lineIndex, query)` (`lib/reading.dart:194`) |

- App bar actions are built in `lib/main.dart:681-699` (notebook icon on tab 3, lock, settings); the search icon goes there, before settings, hidden when `locked`.
- Style: `page(title, builder)`, `list([...])`, `head()`, `Card(ListTile(...))` like `lib/practice.dart:269-290`.

## Commands you will need

| Purpose | Command | Expected |
|---|---|---|
| Analyze | `flutter analyze` | `No issues found!` |
| Tests | `flutter test` | `All tests passed!` |

## Scope

**In scope**: `lib/search.dart` (create, `part of 'main.dart'`), `lib/main.dart` (`part` line + app bar icon), `test/search_test.dart` (create).

**Out of scope**: indexing/caching, fuzzy matching, searching built-in group texts or the Telegram feed, changing per-section searches.

## Git workflow

Branch `advisor/011-global-search`; commit `Add global search`. Do not push.

## Steps

### Step 1: Pure search function

In `lib/search.dart` define `class SearchHit { final String group, title, snippet; final VoidCallback open; }` and `List<SearchHit> searchAll(String query, {int bookLimit = 30})`:
- Normalize: lower case, `ё`→`е`, trim; return `[]` for queries shorter than 2 chars.
- Groups in this order: «Записи», «Цитаты и заметки», «Преамбулы», «Книги».
- Snippet: ~80 chars around the first match.
- Books: scan chapters line by line, stop after `bookLimit` hits in total for books (big EPUBs have 500+ chapters).

**Verify**: `flutter analyze` → `No issues found!`

### Step 2: Search page

`void globalSearch()` opens `page('Поиск', ...)` with a `StatefulWidget`: autofocus `TextField` (hint «Поиск по записям, цитатам и книгам»), 250 ms debounce, results grouped with `head(group)`, empty state «Ничего не найдено». Tapping a hit calls `open`.

### Step 3: Entry point

In `lib/main.dart` app bar actions (unlocked only), add `IconButton(tooltip: 'Поиск', onPressed: globalSearch, icon: const Icon(Icons.search))` before the settings button; add `part 'search.dart';` next to the other `part` lines.

**Verify**: `flutter analyze` → `No issues found!`; `flutter test` → all pass.

## Test plan

- Unit (`test/search_test.dart`, setup as `test/notebook_test.dart:8-11`): a `meeting:` note containing «Отец» is found by «отец»; «ё/е» match; a `preamble:` row is found by its text; a fake `book:4` with 2 chapters returns a hit with the right chapter index; queries of 1 char return empty; `bookLimit` caps book hits.
- Widget: tap the «Поиск» tooltip button, type text, see the grouped header «Записи».

## Done criteria

- [ ] analyze clean; all tests pass, ≥6 new
- [ ] `rg -n "tooltip: 'Поиск'" lib/main.dart` → 1 match
- [ ] README row updated

## STOP conditions

- `readBook` cannot open at a chapter/line (signature differs) — report rather than add a new reader API.
- Search over a 538-chapter book takes >300 ms in a unit test with the real guide EPUB (then add a `compute()` isolate step and report).

## Maintenance notes

- New record types should be added to `searchAll` in the right group.
- Private `_` keys must never be searched.

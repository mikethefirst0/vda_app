# Design: step of the day («Шаг дня»)

Status: implemented in `lib/step_day.dart` (Dart) and the fourth daily reminder slot
(`DailyReminder.kt` on Android).

## Problem

The 12-step workbook is the daily core of the app, but the home screen only showed a
progress line (`Текущая работа по шагу`) and required the user to remember where they
stopped. «Шаг дня» turns the home block into the next concrete action: the first
unanswered question of the current step week, with one-tap answering in the existing
answer editor.

## Data and selection

`stepFocus()` is a pure read of the current scope (`scope()` → current round, step or
parent-track unit):

- `weeksOf(s)` gives started weeks first, then untouched questions in groups of
  `weekSize(s)` (default 3).
- Starting at `weekIndex(s, weeks)`, the first question whose answer record
  `a:<weekId>:<index>` is not `answered()` is selected. An empty or whitespace-only
  answer is not answered.
- Search continues forward through later weeks and wraps around to earlier weeks, so a
  skipped question is never hidden behind a finished later week.
- An untouched week has `record == null` and is not written to the vault until the user
  taps «Ответить» (`materialize` creates the week on demand).
- When a step has no questions, the card falls back to the author's reflection prompt
  (`prompt()`, record `reflection:<scope>`). When every question is answered, the card
  shows the finished state and opens the «Шаги» tab.
- The returned `StepFocus` record carries `scope`, `week`, `question`, `text`, `record`,
  `done`, `total`, `reflection`, `finished`. No new keys, formats or migrations are
  introduced.

## UI

- Home block id `step` (label «Шаг дня», same position in `_home`) renders
  `StepTodayCard` as a standalone card instead of a grouped list row.
- Header: «Шаг дня», current-week progress `N из M`, a title row «Текущая работа по шагу»
  that opens the «Шаги» tab. The whole row is one button (at least 48 dp high) with a
  decorative chevron, so the same action is not offered twice to screen readers.
- Body: context line (`Шаг N • неделя M` or the parent-track unit), linear progress,
  the question text at the user's reading size, and the single primary CTA «Ответить».
- Answering calls the existing `edit('a:<weekId>:<index>', 'Шаг N • вопрос M',
  ['Ответ', ...crisis], intro: question, answer: true, focusFirst: true)`. Saving
  notifies the vault listener; the home card immediately shows the next question and
  updated progress.
- States: no loading (local synchronous data); empty → reflection prompt with «Записать
  размышление»; finished → «Все вопросы шага отвечены» with «Открыть шаг»; success is
  the updated progress and next question; network errors do not apply.
- Spacing uses the 4/8 dp scale, buttons and the title row are at least 48 dp high,
  colours come from `ColorScheme`, long questions wrap. Checked at 360×820 with
  semantics guidelines and at 320×640 with 200% text scale.

## Reminder

- Daily reminder slot 3 is «Шаг дня», default time 10:00; it is off until the user
  enables it on the «Напоминания» page, like the other slots.
- Android `DailyReminder.SLOT_COUNT` is 4; slot 3 uses notification id `323` and the
  same private, content-free notification copy as slots 0–2.
- Tapping a due prompt marks it seen for today and calls `openStepFocus()`, which opens
  the next question editor (or the «Шаги» tab when everything is answered).

## Privacy and non-goals

- Questions and answers stay in the encrypted local vault; the home card and editor
  make no network requests. Reminder prefs store only the minute in app-private storage.
- No changes to the week algorithm, question selection, plan order, answer storage,
  backup/LAN format, or existing users' `_home` settings.
- No new navigation screens, widgets or background jobs beyond the fourth reminder slot.

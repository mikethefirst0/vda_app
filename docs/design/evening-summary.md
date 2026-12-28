# Design: gentle evening summary («Итог дня»)

Status: implemented in `lib/evening.dart` (see «Decisions» below). Prototype: branch `spike/evening-summary`, commit `c84f9b9` (not for merge).

## Problem

The app already computes weekly insights (`lib/insights.dart`) and a week review (`weekReview()`), but users see them only if they go looking. A short, optional card in the evening can help close the day: what I felt, what I noticed, one supportive quote. It must not create pressure, guilt, or a habit-tracker feeling.

## Data sources (no new fields)

| Shown | Source |
|---|---|
| Number of entries today | `journalIds()` filtered by `entryDay(id) == today` (`lib/insights.dart`) |
| Feelings | `moods(id)` — the «Мои чувства» field, split by `,`/`;`/newline, de-duplicated case-insensitively |
| Tags | `topics(id)` — the `_topics` list on each entry |
| Quote of the day | `v.ids('favorite:')`, picked deterministically by date so it does not change during the day |

Spike settings (private prefs, never exported):
- `_evening_hour` — hour after which the card appears (default 19).
- `_evening_seen` — `dayNumber(today)` after «Скрыть до завтра».

## When it appears

- Only if the user adds the home block «Итог дня» in «Настроить главный экран» (block id `evening`, not in `homeDefault`). Opt-in by design.
- Only after `_evening_hour`, and not after it was hidden today.
- A daily reminder slot «Итог дня» (slot 2 in `lib/reminders.dart`, off by default) can
  bring the user to a focused summary page; it is independent of the home card's hour and
  hide state (see «Reminder slot» below).

## Tone rules

1. No scores, ratings, streaks, badges, or «N дней подряд».
2. Never point out what is missing: no «вы пропустили», «вы не заполнили».
3. An empty day is fine and is said so: «Сегодня без записей — это тоже нормально.»
4. Feelings are repeated in the user's own words, without interpretation or judgement (no «хороший/плохой день»).
5. Hiding is always one tap and lasts until tomorrow.
6. The only call to action is optional and gentle: «Что сегодня помогло?» opens the existing gratitude exercise (`startExercise('thanks')`).

## Copy variants (choose one)

| | Title | With entries | Without entries |
|---|---|---|---|
| A (prototype) | Итог дня | «Вы отметили: тревога, усталость.» | «Сегодня без записей — это тоже нормально.» |
| B | Вечер | «Сегодня в вас было: тревога, усталость.» | «День позади. Можно просто отдохнуть.» |
| C | Перед сном | «Чувства дня: тревога, усталость. Вы их заметили — это важно.» | «Если хочется, можно записать одну мысль о дне. Или просто отдохнуть.» |

## Prototype behaviour (`lib/evening.dart` on the spike branch)

- Home block `evening` → `eveningCard()`: title, feelings line, tags line, quote in quotes, buttons «Что сегодня помогло?» and «Скрыть до завтра».
- Tests in `test/evening_test.dart`: day filtering, empty day + quote, time window + hide until tomorrow, card text and hide button.

## Privacy and lock

- The card reads only local data and is rendered only on the unlocked home screen (the home tab is not built while locked).
- Prefs start with `_`, so they are excluded from export and LAN sync.

## Open questions for the maintainer

1. Which copy variant (A, B or C)?
2. Should the evening hour be configurable in settings, or is a fixed 19:00 enough?
3. Should the card appear automatically for «Я новичок» users from the welcome screen, or stay strictly opt-in?
4. Is the gratitude exercise the right follow-up, or should «Что сегодня помогло?» open a one-line note instead?
5. Should the quote come only from favorites, or also from the daily reader of the day?

## Decisions (implemented)

1. Copy variant A: title «Итог дня», «Вы отметили: …», empty day «Сегодня без записей — это тоже нормально.».
2. The hour is configurable: `_evening_hour` (default 19), presets 16:00–23:00 on the
   «Итог дня» page, opened from the block row in «Настроить главный экран».
   Invalid values fall back to 19.
3. Opt-in for existing users: `evening` is not in `homeDefault`, so nothing changes for them.
   The «Я новичок» preset from the welcome (`newcomerHome`) includes `evening`; the card still
   appears only from `eveningHour()` and can be hidden until tomorrow or switched off. Visibility
   is controlled by one switch, «Показывать на главной», on the «Итог дня» settings page (see
   «Home visibility» below); the home builder keeps its own switch and order controls.
4. «Что сегодня помогло?» opens the gratitude exercise (`startExercise('thanks')`).
5. Quote only from favorites (`favorite:`), sorted ids, picked by day index so it is
   stable during the day. Broken or empty favorites are skipped.
6. Reminder slot: «Итог дня» is the third daily reminder (`_slots` index 2 in
   `lib/reminders.dart`), off by default like the other two. When switched on, the time
   picker starts at `eveningHour()`:00 (the card's hour at that moment); later changes of
   `_evening_hour` do not move an already configured reminder. Android `DailyReminder`
   supports slots 0..2 (alarm request code = slot, notification id = 320 + slot) with
   the same neutral private notification text.

## Reminder slot (implemented)

- `lib/reminders.dart`: `_slots = ['Чтение дня', 'Вечерняя инвентаризация', 'Итог дня']`,
  `reminderDefaultMinute(slot)` (540 / 1260 / `eveningHour() * 60`), `isDue` and
  `setReminder` work unchanged on `_reminder:2` / `_seen:2` (private, not exported).
- Tapping the «Итог дня» prompt in `TodayPrompts` marks `_seen:2` and opens `eveningPage()`.
  The prompt appears only on the unlocked Today tab, like the other reminders.
- `eveningPage()` (AppBar «Итог дня»): the same `EveningCard` without heading and without
  «Скрыть до завтра», a «Что сегодня помогло?» action and a link «Когда показывать на
  главной» to `eveningSettings()`. Works regardless of `_evening_hour` or `_evening_seen`,
  so a reminder set earlier in the day still opens the summary.
- `eveningSettings()` has a «Настроить напоминание» link to the reminders list.
- Android: `DailyReminder.SLOT_COUNT = 3`; `configure` rejects slots outside 0..2,
  `restore` reschedules all three slots, `onReceive` ignores unknown slots.

## Implementation notes (`lib/evening.dart`)

- `DaySummary` / `daySummary(day)`: entries of the day in chronological order, feelings
  de-duplicated case-insensitively, tags sorted; empty or corrupted records are skipped.
- `EveningCard`: stateless presentation shared by the home block and `eveningPage()`;
  `onHide` adds «Скрыть до завтра», `showHeader` the «Итог дня» heading.
- `EveningSummary`: stateful home card. Hidden state renders `SizedBox.shrink()`; refresh
  on resume and every 30 s so the card appears when the hour arrives; «Скрыть до завтра»
  writes `_evening_seen` and removes the card immediately.
- States: empty day, entries without feelings («Вы сегодня нашли время для себя.»),
  entries with feelings/tags, quote present/absent. Data is local and synchronous, so
  there is no loading state; unreadable records degrade gracefully instead of an error.
- UI/UX: one gentle CTA (text button), 48×48 tap targets, theme colors (WCAG AA),
  4/8 spacing scale, buttons wrap on narrow screens and large font scales.
- Tests: `test/evening_test.dart` (day filtering, empty/corrupted data, quote stability,
  time window and hide, card states, gratitude flow, a11y guidelines, large text,
  settings page and home builder opt-in) and `test/reminders_test.dart` (slot 2 defaults
  and privacy, prompt → summary page, empty evening, a11y of the page, reminders settings
  toggle, link from the evening settings). Native Android tests in
  `DailyReminderTest.kt` cover slot 2 scheduling, restore, notification and rejection of
  unknown slots.

## History (`Прошлые итоги`, implemented)

A small look back at previous days: open «Итог дня» settings (or the reminder summary page)
and tap «Прошлые итоги».

1. No new storage: every card is rebuilt from the encrypted journal with `daySummary(day)`,
   so the page works offline, is included in nothing new (nothing to export or sync) and
   never drifts from the journal. The quote of the day is picked by date from the current
   favorites, like on the card.
2. Only previous days with content: `eveningHistory(today, {days})` returns past calendar
   days within `eveningHistoryDays` (14) days before today, newest first. Today, future
   dates, days without entries and empty or corrupted entries are skipped; repeated days
   collapse to one card.
3. Copy: page title «Прошлые итоги», intro «Итоги собираются из ваших записей за день. Их
   можно перечитать в любой момент.», empty state «Пока пусто» / «Здесь появятся итоги
   прошлых дней, когда в них будут записи.». Day heading is `dateLabel(day)` (with the
   year added when it differs from today's year).
4. `EveningCard(past: true)` is used for previous days: a record without feelings reads
   «В этот день вы нашли время для себя.» instead of «сегодня», and the gratitude action
   («Что сегодня помогло?») and «Скрыть до завтра» are hidden, because they are about today.
   «Вы отметили: …», tags and the quote render the same way.
5. Entry points: `eveningSettings()` and `eveningPage()` both have a «Прошлые итоги» link
   (48 dp minimum height) in a wrapping row next to their existing link, so large fonts do
   not overflow on 320 dp screens. Day headings carry `Semantics(header: true)`.
6. Tests (`test/evening_test.dart`): history selection (past only, newest first, empty and
   corrupted entries skipped, tag-only day counts), 14-day window boundaries, custom
   `days`, future dates, cross-year heading, newcomer preset includes `evening` while
   `homeDefault` does not, empty state, past card wording and hidden today actions,
   navigation from settings, a11y guidelines and large text.

## Home visibility (`Показывать на главной`, implemented)

A «Я в программе» user keeps the default home without the evening block, so the block stays
opt-in. To make that choice explicit instead of hidden in the home builder:

1. `eveningOnHome()` is `homeOrder().contains('evening')` — the single source of truth that
   respects the saved `_home` order and both presets (`homeDefault`, `newcomerHome`).
2. `eveningSettings()` starts with a `SwitchListTile` «Показывать на главной»
   (`ValueKey('evening-home')`) wired to `setHomeBlock('evening', on)`, the same path as the
   home builder: turning it on appends the block to the end of `_home`, turning it off removes
   it. The hour chips and links stay available in both states.
3. The copy under the switch depends on the state: on — «Карточка появляется на главной после
   выбранного часа, пока вы её не скроете. Днём её не видно.»; off — «Сейчас карточка на
   главной выключена. Включите переключатель выше — и она будет появляться после выбранного
   часа.».
4. «Данные и доступ» has a tile «Итог дня» (`Icons.nights_stay_outlined`, next to «Напоминания»)
   that opens `eveningSettings()`; its subtitle shows the state: «На главной после 19:00» or
   «На главной выключен».
5. No behaviour change for existing users: `homeDefault`, `EveningSummary`, `_evening_hour` and
   `_evening_seen` stay as they were.
6. Tests (`test/evening_test.dart`): `eveningOnHome()` unit checks (default off, `newcomerHome`
   on, `setHomeBlock` on/off), the settings switch off → on → off with the `_home` record and
   both copy states, the tile entry from «Данные и доступ» and its subtitle, accessibility
   guidelines and a large font on a narrow screen.

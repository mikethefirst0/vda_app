# Design: gentle evening summary («Итог дня»)

Status: design spike (plan 015). Prototype: branch `spike/evening-summary`, commit `c84f9b9` (not for merge).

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
- An optional reminder slot (`lib/reminders.dart`) can be added later; not in the spike.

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

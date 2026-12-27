# Plan 015 (design spike): A gentle optional evening summary

> **Executor instructions**: DESIGN plan — produce a design document and a
> throwaway prototype; do not merge production code. Update
> `plans/README.md` when done.
>
> **Drift check (run first)**: `git diff --stat 765e246..HEAD -- lib/week_review.dart lib/insights.dart lib/reminders.dart lib/home_blocks.dart`

## Status

- **Priority**: P3
- **Effort**: S (spike), M (build)
- **Risk**: MED (wording; must not feel judgmental)
- **Depends on**: none
- **Category**: direction
- **Planned at**: commit `765e246`, 2026-12-27

## Why this matters

The app already computes weekly insights (`lib/insights.dart`) and a week review (`weekReview()` in `lib/week_review.dart:61`, reading `a:` and `weeknote:` rows), but users only see them by going there. A short daily card in the evening («Сегодня вы отметили: ...; цитата дня; что помогло?») can close the day without adding pressure. Reminders already exist (`lib/reminders.dart`, `_seen:<slot>` prefs, Android channel `opora/reminders`).

## Deliverables

1. `docs/design/evening-summary.md`: what data the card shows (feelings from journal entries of the day, topics/tags, one favorite quote), when it appears (home block after a chosen hour; optional reminder slot), how to dismiss it, and the tone rules (no scores, no streaks, no «вы пропустили»). Include 3 copy variants for the maintainer to choose from.
2. Prototype branch `spike/evening-summary` with a home block `evening` (see block ids in `lib/home_blocks.dart:4-13`), not merged.

## Scope

**In scope**: `docs/design/`, spike branch.
**Out of scope**: streaks, gamification, any network use, merging to `main`.

## STOP conditions

- The design needs data that is not stored today (e.g. mood scores) — list it as an open question; do not add new fields.

## Done criteria

- [ ] design doc with data sources, triggers, tone rules and copy variants
- [ ] spike branch: `flutter analyze` clean
- [ ] README row updated

# Plan 014 (design spike): «Режим ведущего» — one guided meeting flow

> **Executor instructions**: This is a DESIGN plan. Produce a design document
> and a throwaway prototype branch; do not merge production code. Stop on
> STOP conditions; update `plans/README.md` when done.
>
> **Drift check (run first)**: `git diff --stat 765e246..HEAD -- lib/group_reader.dart lib/reading.dart lib/preambles.dart lib/meeting_tools.dart lib/timer.dart`

## Status

- **Priority**: P3
- **Effort**: M (spike), L (full build)
- **Risk**: LOW (spike)
- **Depends on**: none
- **Category**: direction
- **Planned at**: commit `765e246`, 2026-12-27

## Why this matters

A group host currently jumps between the official preamble, readings, the timer and the notebook. All the parts exist: the text sequence in the group reader (`groupTextSequence` in `lib/group_reader.dart`, with «Предыдущий текст» / «Следующий текст»), the shared `MeetingTimer` (`lib/timer.dart`) with a floating bubble, preambles (`lib/preambles.dart`), and «Личный блокнот». A single «Провести собрание» flow could make hosting calmer, especially for new hosts.

## Current state

- Groups tab list: `resources()` in `lib/reading.dart:614+` — sections «В начале собрания», «В конце собрания», «Раздел для участников», «Преамбулы».
- `groupTextSequence` order: aca-serenity-prayer, the_problem, pairs, laundry_list, flip-side-luandry-list, other-list, flip-side-other-list, the_solution, 12steps, 12traditions, promises, sample-meeting-format.
- Official preamble = `sample-meeting-format` (`groupTitles`, `lib/group_reader.dart:14`).

## Deliverables

1. `docs/design/host-mode.md`: user flow (steps list), what is configurable per group (which readings, speaker vs regular meeting, sharing time), how it reuses `GroupReader` and `MeetingTimer`, where the entry point goes (Группы tab, first item), what happens on lock/background, and open questions for the maintainer.
2. A prototype on branch `spike/host-mode` (not merged): a page with a step list (Preamble → Readings → Sharing with timer → Closing) that opens existing screens.
3. 3–5 annotated screenshots from a 360×780 emulator or phone in `docs/design/host-mode/`.

## Scope

**In scope**: `docs/design/` (create), the spike branch.
**Out of scope**: merging to `main`; changing built-in texts; new storage formats on `main`.

## STOP conditions

- The flow requires changes to texts marked as official (texts from adultchildren.ru) — report.
- The maintainer has not confirmed the step order: the design doc must list it as an open question rather than invent one.

## Done criteria

- [ ] `docs/design/host-mode.md` exists with flow, reuse map and open questions
- [ ] spike branch builds: `flutter analyze` clean on that branch
- [ ] README row updated

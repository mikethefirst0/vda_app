# Design: «Провести собрание» (host mode)

Status: design spike (plan 014). Prototype: branch `spike/host-mode`, commits `a117cdf` and `893cae7` (not for merge).

## Problem

A group host juggles several screens during a meeting: the official meeting format (now called «Официальная преамбула»), readings in the Groups tab, the timer, and sometimes the notebook. A new host does not know the order and loses their place. Every building block already exists; what is missing is one guided flow.

## Goals and non-goals

- Goal: one screen that lists the meeting stages in the official order and opens the right text or tool for each stage in one tap.
- Goal: no new storage on `main` until the maintainer confirms the flow.
- Non-goal: editing or rewriting official texts from adultchildren.ru.
- Non-goal: sharing state between devices (for example, a second host).

## Stage list (derived from the official format)

The stages follow `sample-meeting-format` in `lib/group_texts.dart`. Each stage opens the host text at its first item (`openGroup('sample-meeting-format', start: n)`; the reader then opens in one-item focus mode).

| # | Stage | Format items | Extra buttons |
|---|---|---|---|
| 1 | Открытие | 0 (welcome, phones, purpose, minute of silence) | Молитва о душевном покое |
| 2 | Чтения | 4 (who reads what) | Проблема, 14 характерных особенностей, Решение, 12 Шагов |
| 3 | Новичкам и правила | 5 (resonance, newcomers, six meetings, sharing rules, anonymity, no cross-talk) | — |
| 4 | Высказывания | 11 (today's topic, order of sharing, start/end) | Таймер, Личный блокнот (hidden in public mode) |
| 5 | Седьмая Традиция | 15 (basket, 12 Traditions) | 12 Традиций |
| 6 | Объявления | 17 (secretary, treasurer, intergroup) | — |
| 7 | Завершение | 22 (closing, Promises, circle, closing prayer) | 12 Обещаний, Заключительная молитва |

The prototype test `test/host_mode_test.dart` checks that the item indices exist and are in increasing order, and that stages 4 and 7 point at the expected lines.

## Reuse map

| Need | Existing code |
|---|---|
| Host text at a given item | `openGroup(id, start:)` → `GroupReader` (`lib/group_reader.dart`), focus mode when `start != 0` |
| Readings | `openGroup('the_problem' / 'the_solution' / '12steps' / '12traditions' / 'promises' / 'aca-serenity-prayer')`, `traitHub()` |
| Sharing time | shared `MeetingTimer` + `openTimer()` (`lib/timer.dart`, `lib/meeting_tools.dart`); the floating bubble keeps the countdown visible while the host reads |
| Notes during the meeting | `meetingNotes()` (`lib/notebook.dart`) |
| Preamble choice | `openSpeakerPreamble()`, `openPreamble(uid)`, `preambleIds(speaker:)` (`lib/preambles.dart`) |
| Locked app | `resources(public: true)` already exists; host mode takes the same `public` flag and hides the notebook |

## Prototype behaviour (`lib/host_mode.dart` on the spike branch)

- Entry: first tile of the «Преамбулы» section on the Groups tab, «Провести собрание • Черновик • этапы собрания с выбранной преамбулой».
- Preamble choice at the top («Преамбула собрания»): «Официальная», «Спикерская», or any custom preamble of the group by its title. The choice is saved in the private pref `_host_preamble` and restored next time; custom preambles are hidden in public (locked) mode, and a saved custom choice falls back to «Официальная» there.
- One card per stage: number and title, short hint, a host-text button plus the stage's extra buttons. With «Официальная» the button is «Текст ведущего» and opens the official format at the stage's first item. With «Спикерская» or a custom preamble the button is «Преамбула» and opens the chosen text in full, because those texts are not split into stages.
- A check icon marks a stage done and highlights the next one. Progress lives in widget state only and is lost on leaving the screen.
- After all 7 stages: «Возвращайтесь! Программа работает!».

## Options for the full build

1. Keep progress for the current meeting only (in memory, as now). Simplest, nothing to leak.
2. Save it under a private `_host` pref so that it survives an app restart during the meeting. Clear it after 6 hours.
3. Per-group templates: which readings, speaker vs regular meeting, and sharing time per group (for example, `hostTemplate:<uid>`, backed up like preambles).

Recommendation: start with option 1 plus an optional sharing-time preset per meeting (sets `meetingTimer.reset(seconds)` when stage 4 opens). Templates (option 3) only if hosts ask for them.

## Lock and background

- In public (locked) mode only built-in texts and the timer are offered; the notebook and custom preambles are hidden.
- When the app locks (`lock()` pops to the first route), host progress is lost in option 1. With option 2 it is restored after unlock.

## Open questions for the maintainer

1. Is the stage order right for your groups, or should «Новичкам и правила» come before the readings?
2. Should stage 2 let the host choose between «Проблема» and «14 характерных особенностей» (the format says «или»), and remember the choice?
3. ~~Speaker meetings: switch to the speaker preamble automatically?~~ Answered: no automatic switch. The host chooses the preamble explicitly: official, speaker, or one of the group's custom preambles; the entry point lives in the «Преамбулы» section.
4. Should the sharing timer start automatically when stage 4 is opened?
5. Is «Провести собрание» the right name? (Placement answered: first tile in the «Преамбулы» section.)

## Screenshots

Spike build `893cae7` (`spike/host-mode`) on a phone, 1280×2800, scaled to 540 px wide.

| Entry under «Преамбулы» | Official preamble | Speaker preamble, stage checked | Speaker preamble text |
|---|---|---|---|
| ![Groups tab with «Провести собрание» under «Преамбулы»](host-mode/entry.png) | ![Host mode with the official preamble selected](host-mode/official.png) | ![Speaker preamble selected, stage 1 checked](host-mode/speaker-checked.png) | ![Speaker preamble opened from stage 1](host-mode/speaker-text.png) |

1. Entry point: the tile sits first in the «Преамбулы» section of the Groups tab.
2. Official preamble: «Текст ведущего» on each stage opens the official format at the matching item.
3. Speaker preamble: the stage button becomes «Преамбула»; checked stages are kept only until the screen is closed.
4. The speaker preamble opens as a full text in the reader.

Custom group preambles also appear in the chooser when the user has saved any; this phone had none, so that state is not shown.
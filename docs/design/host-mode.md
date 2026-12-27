# Design: «Провести собрание» (host mode)

Status: implemented in `lib/host_mode.dart` (see «Decisions (implemented)» below). Prototype: branch `spike/host-mode`, commit `a117cdf` (not for merge).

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
| Speaker meetings | `openSpeakerPreamble()` and custom preambles (`lib/preambles.dart`) |
| Locked app | `resources(public: true)` already exists; host mode takes the same `public` flag and hides the notebook |

## Prototype behaviour (`lib/host_mode.dart` on the spike branch)

- Entry: first tile on the Groups tab, «Провести собрание • Черновик • этапы по официальному формату».
- One card per stage: number and title, short hint, «Текст ведущего» button plus the stage's extra buttons.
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
3. Speaker meetings: should host mode switch to the speaker preamble automatically when the meeting type is «спикерское»?
4. Should the sharing timer start automatically when stage 4 is opened?
5. Is «Провести собрание» the right name, and should it be the first tile on the Groups tab?

## Screenshots

Not taken: both test devices were behind a system screen lock during the spike. Install the spike build (`git switch spike/host-mode && flutter build apk --release --split-per-abi`) and take 3–5 screenshots on a 360×780 screen for `docs/design/host-mode/`.

## Decisions (implemented)

1. Stage order, extra buttons, preamble choice (`_host_preamble`), sharing-time presets and the
   final card are implemented as in feature 1; «Провести собрание» is the first tile of the
   Groups tab.
2. Checklist progress is saved under the device-only `_host` pref (option 2):
   `{ts, done: [stage indexes], current}`. The `_` prefix keeps it out of export, backup and
   LAN sync.
3. TTL is six hours from the last change: a record older than six hours or stamped in the
   future is ignored, so an old meeting never leaks into the next one.
4. Loading validates the record: broken types give an empty checklist, unknown or non-integer
   stage indexes are dropped, duplicates collapse, `current` is clamped to `0..6`.
5. Saving happens on every change (mark/unmark a stage, tap a stage to make it current);
   «Сбросить отметки» deletes `_host`.
6. Public (locked) mode neither reads nor writes `_host`: there the marks stay session-only,
   so the lock screen never reveals that a private meeting was in progress.

## Implementation notes (`lib/host_mode.dart`)

- `hostProgressTtl`, `HostProgress`, `loadHostProgress([now])`, `saveHostProgress(done, current, [now])`,
  `clearHostProgress()`.
- `_HostModeState` restores the saved marks and current stage in `initState` (regular mode only),
  persists them in `toggleDone`/`selectCurrent`, and clears them in `resetProgress`.
- The hint under the progress row differs: «Отметки хранятся 6 часов.» in the regular mode,
  «Отметки живут до выхода с экрана.» in public mode. Both stay on one line on a 360 dp
  screen so the first stage card keeps its place above the fold.
- Tests: `test/host_mode_test.dart` — TTL boundary, corrupt records, export exclusion,
  restoration after leaving the screen, expired record, reset, and public-mode isolation.

## Templates (implemented, option 3)

A group template is a named pair of preamble choice and sharing-time preset. It is stored per
device in the encrypted vault under `hostTemplate:<random id>` and, unlike `_` prefs, is included
in export/backup like custom preambles.

1. Fields: `name` (required, trimmed), `preamble` (normalized host choice, official or the id of
   a custom preamble), `share` (one of `hostSharePresets`, otherwise the 180 s fallback).
2. Ids come from `randomKey()` so two templates saved within the same clock tick never collide.
3. The last applied template is remembered as the device-only `_host_template` pref so the screen
   entry icon can show its name; a deleted or missing template clears it.
4. Applying a template sets the preamble choice (and remembers `_host_preamble`) and resets the
   sharing timer with `applyHostSharePreset(t.share)`. A running timer is never reset; the snag
   says the preamble changed and the timer keeps going.
5. Public (locked) mode hides the templates entry, ignores `_host_template` and never writes
   template prefs; templates still apply preamble only through `hostChoices(public)`.
6. Entry is an icon button (`Icons.groups_outlined`) in the «Преамбула собрания» header so the
   first stage card stays above the fold on a 360×780 screen.

- Implementation: `HostTemplate`, `hostTemplates()`, `saveHostTemplate(...)`,
  `deleteHostTemplate(id)`, `selectedHostTemplate()`, `hostTemplatesPage()`, `editHostTemplate()`,
  `hostShareFallback`, `hostTemplatePrefix`; `_HostModeState.template`, `openTemplates()`,
  `applyTemplate(t)`.
- Tests: `test/host_mode_test.dart` — normalization/corrupt records, empty name rejection,
  update keeps id, delete clears the selected template, apply/restore, running timer untouched,
  create/edit/delete through the screen, public-mode hiding, accessibility guidelines.

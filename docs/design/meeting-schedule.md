# Design: personal meeting schedule («Мои собрания»)

Status: implemented in `lib/meeting_schedule.dart` (Dart) and
`android/app/src/main/kotlin/org/vdacompanion/vda_app/MeetingReminder.kt` (Android).

## Problem

Meetings are the core tool of the program. The app already helps to run a meeting
(«Провести собрание», timer, preambles, meeting notes) and to find groups (RKO links),
but it does not remember the user's own weekly meetings: weekday, time, place or link.
People keep that in notes and chats, miss meetings, and search for the link again every
week. A personal schedule closes the loop: the next meeting is visible on the «Группы»
tab, its link opens in one tap, and Android reminds before the start.

## Data model

One encrypted vault record per meeting, id `meetingplan:<microseconds>`:

| Field | Type | Meaning |
|---|---|---|
| `title` | string, trimmed, required | Meeting name, e.g. «Вечерняя группа» |
| `day` | int 1..7 | ISO weekday, matches `DateTime.weekday` (1 = Monday) |
| `minute` | int 0..1439 | Minutes since local midnight |
| `place` | string | Address or `http(s)` link; may be empty |
| `note` | string | Free-form note (entry code, phone, what to bring) |
| `lead` | int | `-1` reminders off, otherwise one of 15 / 30 / 60 minutes |

- `MeetingPlan.fromRecord` validates every field; invalid records are skipped instead of
  breaking the schedule. An unknown `lead` value falls back to `-1`.
- The `meetingplan:` prefix is not part of `practiceNames`, so journal, insights, search
  and removed-entry lists ignore schedule records. Records are included in backups and
  export because they are ordinary non-`_` entries.
- No changes to the `.vda` format, encryption, backup or LAN protocol.

## Next meeting

`nextMeetingAt(plan, now)` returns the nearest occurrence at or after
`now - 90 minutes`:

- the next upcoming weekday/time strictly after `now`;
- if the meeting started less than 90 minutes ago it is still current («сейчас идёт»);
- otherwise the occurrence rolls over by 7 calendar days.

`nextMeeting()` picks the earliest occurrence among all plans (ties keep the stable
sort order: weekday, time, lowercase title, id). Labels: «сейчас идёт»,
«сегодня в 19:00», «завтра в 19:00», «в среду в 19:00», «04.01 в 19:00».
The «Группы» tile subtitle is `meetingPlanSummary()`:
«Ближайшее: сегодня в 19:00 • Вечерняя группа» or
«Добавьте день, время и ссылку своей группы».

## UI

- «Группы» tab: tile «Мои собрания» right after «Провести собрание»; hidden in the
  host's public mode (`resources(public: true)`), like the personal notebook.
- List page «Мои собрания»: privacy note, highlighted next-meeting card (title, when,
  weekday/time, place, note; main CTA «Открыть ссылку» when the place is an `http(s)`
  URL), «Все собрания» cards with a bell marker for plans with reminders, and
  «Добавить собрание» at the bottom (filled button in the empty state).
- Editor: title (required, up to 60 chars), weekday chips Пн–Вс, 24-hour time picker
  (default 19:00 on the current weekday), place or link, note, reminder switch with
  15 / 30 / 60 minute chips (default 30 when switched on). «Сохранить собрание»
  shows «Сохраняю…» while busy; existing plans also get «Удалить собрание» with a
  confirmation dialog and the snackbar «Собрание удалено».
- Empty title shows «Укажите название собрания» and keeps the editor open.
- Spacing follows the 4/8 dp scale, buttons and tappable rows are at least 48 dp high,
  colours come from `ColorScheme`, long text is ellipsized in cards and wraps in the
  editor. Checked at 360×780 with semantics guidelines and at 320×640 with 2× text scale.

## Reminders (Android only)

- Flutter channel `opora/meetings`: `available`, `allow`, `set`, `cancel`, `cancelAll`.
  Availability is detected through the channel itself (`MissingPluginException` → false),
  so the reminder section is hidden on other platforms and new plans default to `lead = -1`.
- `saveMeetingPlan` stores the record first, then mirrors the reminder:
  - `lead < 0` → `cancel {id}`;
  - `lead >= 0` → `allow`; a `false` answer means notifications are blocked:
    the saved record is rewritten with `lead = -1` and the snackbar explains
    «Разрешите уведомления в настройках Android. Собрание сохранено без напоминания.»;
  - channel errors → the record is rewritten with `lead = -1` and the snackbar says
    «Собрание сохранено, но напоминание не включилось. Попробуйте ещё раз.».
  - both snackbars carry a «Повторить» action (`meetingReminderNotice` /
    `retryMeetingReminder`): it re-arms the reminder for the same saved record and confirms
    with «Напоминание включено». The record id is fixed before the first save, so a retry
    updates the same meeting instead of adding a duplicate; if the retry fails again, the
    snackbar returns with the same action.
- Native `MeetingReminder` (mirrors `DailyReminder`):
  - stores `{day, minute, lead, title}` JSON per record id in app-private prefs
    `opora_meetings` (not backed up: `allowBackup="false"`; the vault stays the source
    of truth);
  - schedules `AlarmManager.setAndAllowWhileIdle(RTC_WAKEUP, …, requestCode = id.hashCode())`
    at `(weekday, minute − lead)` using the pure helper `nextMeetingReminderMillis`;
  - after firing it reschedules the next week first, then posts a notification on
    channel «Собрания» (`meeting_reminders`, importance default) with title
    «Скоро собрание» and text «<title> • HH:MM», `VISIBILITY_PRIVATE`, tag
    `meeting:<id>`, id 500; tapping opens `MainActivity` (`singleTop | clearTop`);
  - `restore` re-arms every stored entry on boot, package replace, time or time zone
    change via the manifest receiver (exported=false);
  - `cancel(id)` removes the alarm, the notification and the stored entry;
    `cancelAll()` iterates all stored ids.
- `POST_NOTIFICATIONS` is requested on Android 13+ from `MainActivity` (request code 705,
  same flow as daily reminders); no new permissions are added.
- «Стереть все данные» calls `cancelAll` on `opora/meetings` next to the daily slots.

## Privacy

- Schedule is stored only in the encrypted local vault and travels in encrypted backups.
- Reminder copy in plain SharedPreferences is limited to weekday, time, lead and the
  title the user typed, stays in the app sandbox, is excluded from Android backup and
  is removed by `cancel`/`cancelAll` (including the full wipe).
- Notification content is hidden on a secure lock screen (`VISIBILITY_PRIVATE`).
- No network, analytics or cloud use.

## Non-goals

- Online group catalog, cross-device sync, LAN sharing of the schedule.
- Home screen widget, reminders on Windows/iOS/Linux/macOS, maps or geolocation.
- Attendance tracking, streaks or statistics; attachments and photos.
- Changes to the `.vda` format, encryption, backup or LAN protocol.

## Verification

- `dart format` on changed Dart files; `flutter analyze`.
- `flutter test test/meeting_schedule_test.dart` and the full `flutter test`.
- `android\gradlew.bat :app:testDebugUnitTest --console=plain --no-daemon` from `android/`
  (`MeetingReminderNextTest` pure logic, `MeetingReminderTest` Robolectric).
- `flutter build apk --debug --target-platform android-arm64`
  (release needs `android/key.properties`, which is not part of the repo).
- Dart tests cover model validation and sorting, link detection, next-meeting maths
  (today, week rollover, 90-minute window, exact boundary), labels, tile summary,
  export/privacy boundary, channel flows (allowed, blocked, platform error, unavailable,
  cancel on delete), list/editor/delete widgets, public-mode hiding, guidelines and
  large-font layout.

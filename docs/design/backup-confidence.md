# Design: backup confidence («Резервная копия под контролем»)

Status: implemented in `lib/settings.dart` (see «Decisions (implemented)» below).

## Problem

A backup is the only way to keep local journal entries and books when the device is lost or
reset. Today the app shows the backup key only once after the file is saved, gives no reminder
of when the last backup file was saved, and leaves copying the long key to manual text
selection. A user can believe a backup is recent when it is old, or can save the file but lose
the key while moving text between apps.

## Decisions (implemented)

1. `_backup_at` is a device-only preference stored in the encrypted vault. Its underscore
   prefix excludes it from export, backup files and LAN sync. The value is the local timestamp
   in microseconds of the last saved backup file. `backupSavedKey` is the single constant,
   `markBackupSaved()` the single writer (it also clears the «Позже» snooze `_backup_later`),
   and `lastBackupAt()` the single reader for both the backup status in settings and the
   reminder in `lib/backup_reminder.dart`. `migrateBackupPrefs()` runs once after the vault
   opens: it drops stored values that can never be a time and a stale snooze pressed before
   the last saved backup.
2. `markBackupSaved()` runs only after `FilePicker.saveFile` returns a non-null path. Cancelling
   the picker or failing to build the backup leaves the previous status untouched.
3. `lastBackupAt([now])` accepts only a positive integer that is not in the future and fits the
   `DateTime` range. Missing, corrupted or out-of-range values read as «no backup».
4. `backupSavedLabel(at, [now])` formats the date as «сегодня», «вчера», a day and month in
   the current year, or a day, month and year in another year, followed by zero-padded
   `HH:MM`. `backupStatusLabel()` returns «Копия ещё не создавалась» or
   «Последняя копия: …».
5. The «Создать защищённый файл» tile in «Данные и доступ» uses `backupStatusLabel()` as its
   subtitle. The settings route listens to the vault, so the subtitle updates as soon as the
   file is saved.
6. The key screen has a 48 dp «Скопировать ключ» button. Clipboard access happens only on
   tap, and the snackbar says «Ключ скопирован. Буфер обмена виден другим приложениям.». If
   the clipboard call fails, the snackbar asks the user to select the key manually. The key
   remains selectable in a three-line `SelectableText` area whose tap target is at least
   48 dp.
7. The status describes the saved file only. It does not claim that the phrase or key was saved
   separately; the key screen reminds the user to keep them apart from the file.
8. While a backup is being created the tile is disabled and shows «Сохраняю копию…» with an
   hourglass icon, so a second tap cannot start a duplicate flow. If saving fails, the snackbar
   «Копия не сохранена» offers a «Повторить» action that restarts the flow with the phrase
   dialogs; cancelling the phrase dialogs resets the tile without changing the last-saved status.

## Privacy and lock

- The timestamp lives in the encrypted vault and never leaves the device.
- Settings and the key screen are only reachable after unlock. The existing lock flow pops
  pushed routes, so the key screen closes when the app locks.
- Copying the key is explicit and warns that the clipboard is visible to other apps.

## Non-goals

- Automatic, scheduled or cloud backups; backup reminders; checking that the file still exists.
- Storing the recovery key or passphrase; clearing the clipboard automatically.
- Changing the `.vda` format, encryption, restore/merge or LAN exchange.

## Tests

- `test/backup_test.dart`: date boundaries and time padding, cross-year output, corrupted,
  out-of-range and future values, exclusion from export, live settings subtitle, explicit
  clipboard copy with warning, clipboard failure fallback, busy state and retry action on save
  failure, tap-target guidelines and large text on a narrow screen.

## Verification

- `dart format`
- `flutter analyze`
- `flutter test test/backup_test.dart`
- `flutter test`
- `flutter build apk --debug --target-platform android-arm64`

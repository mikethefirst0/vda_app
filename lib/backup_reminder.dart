part of 'main.dart';

/// Days after the oldest record before a vault without any backup reminds
/// about it.
const backupFirstDays = 3;

/// Days after a saved backup before the reminder appears again.
const backupEveryDays = 30;

/// Days the reminder stays hidden after «Позже».
const backupLaterDays = 7;

/// Key of the reminder card on the Today tab (also used by tests).
const backupReminderKey = Key('backup-reminder');

/// Device-only preference with the end of the «Позже» pause (microseconds since
/// epoch); private and never exported.
const backupLaterKey = '_backup_later';

/// Whether the Today tab should suggest creating a backup.
///
/// A vault without records never reminds. Without any backup the reminder
/// appears once the oldest record is [backupFirstDays] days old; after a
/// backup it comes back after [backupEveryDays] days. A pause set by
/// «Позже» hides it until [snoozedUntil].
bool backupReminderDue({
  required DateTime now,
  required DateTime? firstRecord,
  required DateTime? lastBackup,
  required DateTime? snoozedUntil,
}) {
  if (firstRecord == null) {
    return false;
  }
  if (snoozedUntil != null && now.isBefore(snoozedUntil)) {
    return false;
  }
  final since = lastBackup == null
      ? firstRecord.add(const Duration(days: backupFirstDays))
      : lastBackup.add(const Duration(days: backupEveryDays));
  return !now.isBefore(since);
}

/// End of the «Позже» pause, or null when the reminder is not snoozed or the
/// stored value is corrupted.
DateTime? _snoozedUntil() {
  final raw = v.get(backupLaterKey);
  if (!_isPrefTime(raw)) {
    return null;
  }
  return DateTime.fromMicrosecondsSinceEpoch(raw as int);
}

/// Time of the oldest record kept on this device, or null when there is none.
DateTime? oldestRecordTime() {
  int? oldest;
  for (final e in v.rows.entries) {
    if (e.key.startsWith('_') || e.value['v'] == null) {
      continue;
    }
    final t = e.value['t'];
    if (t is int && (oldest == null || t < oldest)) {
      oldest = t;
    }
  }
  return oldest == null ? null : DateTime.fromMicrosecondsSinceEpoch(oldest);
}

/// Whether the reminder is due right now. Reads the unified backup timestamp
/// through [lastBackupAt], so a corrupted or future `_backup_at` counts as no
/// backup, exactly like the backup status in settings.
bool backupReminderDueNow([DateTime? now]) {
  final current = now ?? DateTime.now();
  return backupReminderDue(
    now: current,
    firstRecord: oldestRecordTime(),
    lastBackup: lastBackupAt(current),
    snoozedUntil: _snoozedUntil(),
  );
}

/// Hides the reminder for [backupLaterDays].
void snoozeBackupReminder([DateTime? now]) => pref(
  backupLaterKey,
  (now ?? DateTime.now())
      .add(const Duration(days: backupLaterDays))
      .microsecondsSinceEpoch,
);

/// Migration to the unified backup timestamp ([markBackupSaved] writes,
/// [lastBackupAt] reads, [backupSavedKey] stores).
///
/// Older builds wrote [backupSavedKey] from two functions: `recordBackup`
/// (which also cleared the snooze) and `markBackupSaved` (which did not). Both
/// already stored microseconds since epoch under the same key, so no key is
/// moved. This pass fixes what the split left behind:
/// - values that can never be a time (not a positive int, outside the DateTime
///   range) are dropped from [backupSavedKey] and [backupLaterKey];
/// - a «Позже» pause pressed before the last saved backup is stale (the old
///   `markBackupSaved` left it behind) and is dropped too.
///
/// Safe to run on every start: a clean vault is left untouched.
void migrateBackupPrefs() {
  var saved = v.get(backupSavedKey);
  if (saved != null && !_isPrefTime(saved)) {
    pref(backupSavedKey, null);
    saved = null;
  }
  final later = v.get(backupLaterKey);
  if (later != null && !_isPrefTime(later)) {
    pref(backupLaterKey, null);
    return;
  }
  if (saved is int && later is int) {
    final pressed = later - backupLaterDays * Duration.microsecondsPerDay;
    if (saved > pressed) {
      pref(backupLaterKey, null);
    }
  }
}

/// Compact reminder on the Today tab: explains why a backup matters, offers
/// to create one right away and to postpone for a week.
class BackupReminderCard extends StatelessWidget {
  const BackupReminderCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final last = lastBackupAt();
    return Card(
      key: backupReminderKey,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.backup_outlined, color: c.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        L.backupReminderTitle,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        last == null
                            ? L.backupReminderNever
                            : L.backupReminderLast(dateText(last)),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: c.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 4,
              children: [
                TextButton(
                  onPressed: snoozeBackupReminder,
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  child: Text(L.backupReminderLater),
                ),
                FilledButton.tonalIcon(
                  onPressed: () => createBackup(),
                  icon: const Icon(Icons.save_alt),
                  label: Text(L.backupReminderAction),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

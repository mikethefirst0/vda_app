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

DateTime? _timePref(String id) {
  final x = v.get(id);
  return x is int ? DateTime.fromMicrosecondsSinceEpoch(x) : null;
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

/// Whether the reminder is due right now.
bool backupReminderDueNow([DateTime? now]) => backupReminderDue(
  now: now ?? DateTime.now(),
  firstRecord: oldestRecordTime(),
  lastBackup: _timePref('_backup_at'),
  snoozedUntil: _timePref('_backup_later'),
);

/// Remembers that a backup file was saved, so the reminder pauses until the
/// backup is [backupEveryDays] days old.
void recordBackup([DateTime? at]) {
  pref('_backup_at', (at ?? DateTime.now()).microsecondsSinceEpoch);
  if (v.get('_backup_later') != null) {
    pref('_backup_later', null);
  }
}

/// Hides the reminder for [backupLaterDays].
void snoozeBackupReminder([DateTime? now]) => pref(
  '_backup_later',
  (now ?? DateTime.now())
      .add(const Duration(days: backupLaterDays))
      .microsecondsSinceEpoch,
);

/// Compact reminder on the Today tab: explains why a backup matters, offers
/// to create one right away and to postpone for a week.
class BackupReminderCard extends StatelessWidget {
  const BackupReminderCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final last = _timePref('_backup_at');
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

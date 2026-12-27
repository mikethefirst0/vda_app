part of 'main.dart';

/// The word a person types to confirm the irreversible local wipe.
const wipeConfirmWord = 'СТЕРЕТЬ';

/// Case-insensitive check that ignores surrounding whitespace.
bool wipeConfirmMatches(String input) =>
    input.trim().toUpperCase() == wipeConfirmWord;

Future<bool> _confirmWipeIntro() async =>
    await showDialog<bool>(
      context: nav.currentContext!,
      builder: (c) {
        final scheme = Theme.of(c).colorScheme;
        return AlertDialog(
          scrollable: true,
          title: const Text('Стереть все данные?'),
          content: const Text(
            'На этом устройстве будут удалены все записи, книги, история, '
            'пароль, напоминания и настройки.\n\n'
            'Сохранённые вами файлы резервных копий останутся. '
            'Восстановить данные после стирания нельзя.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Отмена'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
              ),
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Продолжить'),
            ),
          ],
        );
      },
    ) ??
    false;

Future<bool> _confirmWipeTyping() async =>
    await showDialog<bool>(
      context: nav.currentContext!,
      builder: (c) {
        var value = '';
        final scheme = Theme.of(c).colorScheme;
        return StatefulBuilder(
          builder: (c, set) {
            final ok = wipeConfirmMatches(value);
            return AlertDialog(
              scrollable: true,
              title: const Text('Подтвердите стирание'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Напишите слово СТЕРЕТЬ, чтобы подтвердить. '
                    'Это действие нельзя отменить.',
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const ValueKey('wipe-confirm-field'),
                    autofocus: true,
                    onChanged: (s) => set(() => value = s),
                    decoration: const InputDecoration(labelText: 'СТЕРЕТЬ'),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(c, false),
                  child: const Text('Отмена'),
                ),
                FilledButton(
                  key: const ValueKey('wipe-confirm-button'),
                  style: FilledButton.styleFrom(
                    backgroundColor: scheme.error,
                    foregroundColor: scheme.onError,
                  ),
                  onPressed: ok ? () => Navigator.pop(c, true) : null,
                  child: const Text('Стереть навсегда'),
                ),
              ],
            );
          },
        );
      },
    ) ??
    false;

/// Cancels the Android reminder alarms and notifications for every slot.
/// Other platforms only have in-app prompts stored in the vault preferences,
/// which disappear with the wipe.
Future<void> _cancelScheduledReminders() async {
  if (!Platform.isAndroid) {
    return;
  }
  for (var slot = 0; slot < _slots.length; slot++) {
    try {
      await _reminderChannel.invokeMethod<bool>('set', {
        'slot': slot,
        'minute': -1,
      });
    } catch (_) {
      // A missed alarm carries no personal data; the wipe still succeeded.
    }
  }
  try {
    await meetingReminderChannel.invokeMethod<bool>('cancelAll');
  } catch (_) {
    // Same reasoning: the vault is already empty, stale alarms stay harmless.
  }
}

/// Wipes the vault and stops runtime helpers tied to the old data. Returns
/// false when the vault could not be replaced; old records stay intact then.
Future<bool> wipeAllData() async {
  if (meetingTimer.active) {
    meetingTimer.reset(180);
  }
  try {
    await v.wipe();
  } catch (_) {
    return false;
  }
  await _cancelScheduledReminders();
  return true;
}

/// Destructive settings tile with its busy state.
Widget _wipeTile(BuildContext context, bool wiping, VoidCallback startWipe) {
  final error = Theme.of(context).colorScheme.error;
  return Card(
    child: ListTile(
      key: const ValueKey('wipe-data'),
      enabled: !wiping,
      leading: Icon(Icons.delete_forever_outlined, color: error),
      title: Text('Стереть все данные', style: TextStyle(color: error)),
      subtitle: wiping
          ? Semantics(
              key: const ValueKey('wipe-busy'),
              liveRegion: true,
              child: const Text('Стираю данные…'),
            )
          : const Text(
              'Удалить записи, книги, пароль и настройки на этом устройстве',
            ),
      trailing: wiping
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : null,
      onTap: wiping ? null : startWipe,
    ),
  );
}

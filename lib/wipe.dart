part of 'main.dart';

/// The word a person types to confirm the irreversible local wipe.
const wipeConfirmWord = 'СТЕРЕТЬ';

/// Case-insensitive check that ignores surrounding whitespace. Accepts both
/// the canonical word and the word shown in the current UI language, so the
/// English UI (`ERASE`) and the Russian one keep working.
bool wipeConfirmMatches(String input) {
  final typed = input.trim().toUpperCase();
  return typed == wipeConfirmWord || typed == L.wipeConfirmWord.toUpperCase();
}

Future<bool> _confirmWipeIntro() async =>
    await showDialog<bool>(
      context: nav.currentContext!,
      builder: (c) {
        final scheme = Theme.of(c).colorScheme;
        return AlertDialog(
          scrollable: true,
          title: Text(L.wipeTitleQuestion),
          content: Text(L.wipeIntroBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: Text(L.cancel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
              ),
              onPressed: () => Navigator.pop(c, true),
              child: Text(L.wipeContinue),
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
              title: Text(L.wipeConfirmTitle),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(L.wipeConfirmBody(L.wipeConfirmWord)),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const ValueKey('wipe-confirm-field'),
                    autofocus: true,
                    onChanged: (s) => set(() => value = s),
                    decoration: InputDecoration(labelText: L.wipeConfirmWord),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(c, false),
                  child: Text(L.cancel),
                ),
                FilledButton(
                  key: const ValueKey('wipe-confirm-button'),
                  style: FilledButton.styleFrom(
                    backgroundColor: scheme.error,
                    foregroundColor: scheme.onError,
                  ),
                  onPressed: ok ? () => Navigator.pop(c, true) : null,
                  child: Text(L.wipeConfirmButton),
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
  final scheme = Theme.of(context).colorScheme;
  final error = scheme.error;
  // Outlined in the error colour: the only irreversible action on the page.
  return Card(
    shape: RoundedRectangleBorder(
      borderRadius: Radii.cardR,
      side: BorderSide(color: error),
    ),
    clipBehavior: Clip.antiAlias,
    child: ListTile(
      key: const ValueKey('wipe-data'),
      enabled: !wiping,
      leading: blockBadge(
        Icons.delete_forever_outlined,
        color: scheme.errorContainer,
        onColor: scheme.onErrorContainer,
      ),
      title: Text(L.wipeTitle, style: TextStyle(color: error)),
      subtitle: StateSwitch(
        alignment: Alignment.topLeft,
        child: wiping
            ? Semantics(
                key: const ValueKey('wipe-busy'),
                liveRegion: true,
                child: Text(L.wipeBusy),
              )
            : Text(L.wipeTileSub),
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

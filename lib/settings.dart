part of 'main.dart';

/// Device-only preference holding the timestamp (microseconds since epoch) of
/// the last backup file saved on this device. The underscore prefix keeps it
/// out of exports, backup files and LAN exchange.
const backupSavedKey = '_backup_at';

/// Whether [raw] can be a stored preference time: a positive integer that fits
/// the DateTime range. Future values pass; readers decide whether to trust them.
bool _isPrefTime(dynamic raw) {
  if (raw is! int || raw <= 0) {
    return false;
  }
  try {
    DateTime.fromMicrosecondsSinceEpoch(raw);
    return true;
  } on ArgumentError {
    return false;
  }
}

/// Last time a backup file was saved on this device; private and never exported.
/// The single reader for [backupSavedKey]: missing, corrupted, out-of-range or
/// future values read as «no backup».
DateTime? lastBackupAt([DateTime? now]) {
  final raw = v.get(backupSavedKey);
  if (!_isPrefTime(raw)) {
    return null;
  }
  final at = DateTime.fromMicrosecondsSinceEpoch(raw as int);
  return at.isAfter(now ?? DateTime.now()) ? null : at;
}

/// The single writer for [backupSavedKey]: remembers that a backup file was
/// saved and clears a pending reminder snooze, because a fresh backup makes it
/// obsolete.
void markBackupSaved([DateTime? now]) {
  pref(backupSavedKey, (now ?? DateTime.now()).microsecondsSinceEpoch);
  if (v.get(backupLaterKey) != null) {
    pref(backupLaterKey, null);
  }
}

String backupSavedLabel(DateTime at, [DateTime? now]) {
  final current = now ?? DateTime.now();
  final days = DateTime.utc(
    current.year,
    current.month,
    current.day,
  ).difference(DateTime.utc(at.year, at.month, at.day)).inDays;
  final day = days == 0
      ? L.backupToday
      : days == 1
      ? L.backupYesterday
      : '${dateText(at)}${at.year == current.year ? '' : ' ${at.year}'}';
  String two(int n) => n.toString().padLeft(2, '0');
  return '$day, ${two(at.hour)}:${two(at.minute)}';
}

String backupStatusLabel([DateTime? now]) {
  final at = lastBackupAt(now);
  return at == null
      ? L.backupStatusNever
      : L.backupStatusLast(backupSavedLabel(at, now));
}

void backupKeyPage(String code) => page(
  L.backupKeyTitle,
  () => list([
    Text(L.backupKeyNote),
    const SizedBox(height: 8),
    SelectableText(
      code,
      key: const ValueKey('backup-key'),
      minLines: 3,
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontFamily: 'monospace',
        fontSize: 16,
        height: 1.5,
      ),
    ),
    const SizedBox(height: 12),
    OutlinedButton.icon(
      key: const ValueKey('copy-backup-key'),
      style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
      onPressed: () async {
        try {
          await Clipboard.setData(ClipboardData(text: code));
          say('Ключ скопирован. Буфер обмена виден другим приложениям.');
        } catch (_) {
          say('Не удалось скопировать. Выделите ключ вручную.');
        }
      },
      icon: const Icon(Icons.copy_outlined),
      label: const Text('Скопировать ключ'),
    ),
  ]),
);

/// Asks for a new app password (twice) and saves it. Returns true on success.
Future<bool> setupLock({String? first}) async {
  final p = first ?? await ask(L.askNewPassword, secret: true);
  if (p == null) {
    return false;
  }
  if (p.length < 8 || await ask(L.askRepeatPassword, secret: true) != p) {
    say(L.passwordShortOrMismatch);
    return false;
  }
  final salt = randomKey();
  v.put('_lock', {
    'salt': salt,
    'hash': await password(p, salt),
  }, history: false);
  return true;
}

/// Asks for a backup phrase, saves the encrypted backup file where the user
/// chooses, remembers the date and shows the one-time recovery key.
/// Returns true when the file was saved.
Future<bool> createBackup({VoidCallback? onRetry}) async {
  try {
    final p = await ask(L.askBackupPhrase, secret: true);
    if (p == null) {
      return false;
    }
    if (p.length < 12 || await ask(L.askRepeatPhrase, secret: true) != p) {
      say(L.errorBackupPhrase);
      return false;
    }
    final code = randomKey();
    final raw = await v.backup(p, code);
    await afterUnlock();
    final uri = await FilePicker.saveFile(
      fileName: 'opora-${uid()}.vda',
      bytes: utf8.encode(raw),
    );
    if (uri == null) {
      return false;
    }
    await afterUnlock();
    markBackupSaved();
    backupKeyPage(code);
    return true;
  } catch (_) {
    if (onRetry == null) {
      say(L.backupNotSaved);
    } else {
      msg.currentState
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(L.backupNotSaved),
            action: SnackBarAction(label: L.retryAction, onPressed: onRetry),
          ),
        );
    }
    return false;
  }
}

void settings({VoidCallback? onWiped}) {
  bool booksToo = false;
  String token = randomKey(), host = '';
  bool savingBackup = false, wiping = false;
  page(
    () => L.settingsTitle,
    () => StatefulBuilder(
      builder: (c, set) {
        Future<void> saveBackup() async {
          if (savingBackup) {
            return;
          }
          set(() => savingBackup = true);
          try {
            await createBackup(onRetry: saveBackup);
          } finally {
            if (c.mounted) {
              set(() => savingBackup = false);
            }
          }
        }

        Future<void> startWipe() async {
          if (wiping) {
            return;
          }
          if (!await _confirmWipeIntro()) {
            return;
          }
          if (!await _confirmWipeTyping()) {
            return;
          }
          if (!c.mounted) {
            return;
          }
          set(() => wiping = true);
          var ok = false;
          try {
            ok = await wipeAllData();
          } catch (_) {
            ok = false;
          }
          if (ok) {
            onWiped?.call();
          }
          if (!c.mounted) {
            return;
          }
          set(() => wiping = false);
          if (!ok) {
            msg.currentState
              ?..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(L.wipeFailed),
                  action: SnackBarAction(
                    label: L.retryAction,
                    onPressed: startWipe,
                  ),
                ),
              );
            return;
          }
          nav.currentState?.popUntil((r) => r.isFirst);
          say(L.wipeDone);
        }

        return list([
          head(L.settingsLookHead),
          settingsSection([
            settingsRow(
              Icons.palette_outlined,
              L.settingsAppearanceTile,
              appearance,
              sub: L.settingsAppearanceSub,
            ),
            settingsRow(
              Icons.dashboard_customize_outlined,
              L.settingsHomeTile,
              homeBuilder,
              sub: L.settingsHomeSub,
            ),
            settingsRow(
              Icons.tune,
              L.settingsFeedsTile,
              manageFeeds,
              sub: L.settingsFeedsSub,
            ),
          ]),
          head(L.settingsRhythmHead),
          settingsSection([
            settingsRow(
              Icons.notifications_none,
              L.settingsRemindersTile,
              reminders,
              sub: L.settingsRemindersSub,
            ),
            settingsRow(
              Icons.nights_stay_outlined,
              L.eveningTitle,
              eveningSettings,
              sub: eveningOnHome()
                  ? L.eveningTileOn(eveningHourLabel(eveningHour()))
                  : L.eveningTileOff,
            ),
          ]),
          head(L.settingsPrivacyHead),
          settingsSection([
            settingsRow(
              Icons.lock_outline,
              v.get('_lock') == null
                  ? L.settingsSetPassword
                  : L.settingsDisablePassword,
              () async {
                final l = v.get('_lock');
                final p = await ask(
                  l == null ? L.askNewPassword : L.settingsCurrentPassword,
                  secret: true,
                );
                if (p == null) {
                  return;
                }
                if (l != null) {
                  if (await password(p, l['salt']) == l['hash']) {
                    v.put('_lock', null, history: false);
                    pref(biometricKey, null);
                  } else {
                    say(L.wrongPassword);
                  }
                  return;
                }
                await setupLock(first: p);
              },
              sub: L.settingsPasswordSub,
            ),
            const BiometricTile(),
            for (final (key, title, icon) in [
              ('_public', L.settingsGroupsBeforeUnlock, Icons.groups_outlined),
              ('_quick', L.settingsCrisisBeforeUnlock, Icons.favorite_border),
            ])
              SwitchListTile(
                secondary: blockBadge(icon),
                title: Text(title),
                value: v.get(key) == true,
                onChanged: (x) {
                  Haptic.select();
                  v.put(key, x);
                },
              ),
            if (previewSupported)
              SwitchListTile(
                secondary: blockBadge(Icons.visibility_off_outlined),
                title: Text(L.settingsHidePreview),
                subtitle: Text(
                  defaultTargetPlatform == TargetPlatform.android
                      ? L.settingsHidePreviewSubAndroid
                      : L.settingsHidePreviewSub,
                ),
                value: hidePreview,
                onChanged: (x) => hapticPref('_hide_preview', x),
              ),
          ]),
          head(L.settingsBackupHead),
          settingsNote(L.settingsBackupSummary),
          settingsSection([
            settingsRow(
              Icons.save_alt,
              L.settingsCreateBackup,
              saveBackup,
              enabled: !savingBackup,
              trailing: savingBackup
                  ? Icons.hourglass_top
                  : Icons.chevron_right,
              sub: savingBackup ? L.backupSaving : backupStatusLabel(),
            ),
            for (final code in [false, true])
              settingsRow(
                code ? Icons.key_outlined : Icons.settings_backup_restore,
                code ? L.settingsRestoreByKey : L.settingsRestoreByPhrase,
                () async {
                  try {
                    final f = await FilePicker.pickFile();
                    if (f == null) {
                      return;
                    }
                    await afterUnlock();
                    final p = await ask(
                      code ? L.askBackupKey : L.askBackupPhraseShort,
                      secret: true,
                    );
                    if (p == null || !await confirm(L.confirmMergeBackup)) {
                      return;
                    }
                    await afterUnlock();
                    final data = await readPickedFile(
                      f,
                      maxBytes: maxBackupBytes,
                      tooLargeMessage: L.backupTooLarge,
                    );
                    await v.restore(utf8.decode(data), p, code);
                    await v.queue;
                    say(v.failed ? L.backupWriteFailed : L.backupRead);
                  } on FileTooLargeException catch (e) {
                    say(e.message);
                  } catch (_) {
                    say(L.backupOpenFailed);
                  }
                },
              ),
            _helpTile(settingsBackupHelpKey, [
              (L.helpBackupWhatTitle, L.helpBackupWhatText),
              (L.helpBackupWhereTitle, L.helpBackupWhereText),
              (L.helpBackupKeyTitle, L.helpBackupKeyText),
              (L.helpBackupMergeTitle, L.helpBackupMergeText),
            ]),
          ]),
          head(L.qrHead),
          settingsNote(L.qrSummary),
          settingsSection([
            settingsRow(
              Icons.qr_code_2,
              L.qrSendTitle,
              qrSendPage,
              sub: L.qrSendSub,
            ),
            settingsRow(
              Icons.qr_code_scanner,
              L.qrReceiveTitle,
              qrReceivePage,
              sub: qrCanScan ? L.qrReceiveSub : L.qrNoCamera,
            ),
            _helpTile(settingsQrHelpKey, [
              (L.helpQrHowTitle, L.helpQrHowText),
              (L.helpQrPinTitle, L.helpQrPinText),
              (L.helpQrBooksTitle, L.helpQrBooksText),
            ]),
            ExpansionTile(
              key: settingsAdvancedKey,
              shape: const Border(),
              leading: blockBadge(Icons.lan_outlined),
              title: Text(L.settingsAdvancedTitle),
              subtitle: Text(L.settingsLanHead),
              childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(L.settingsLanSummary),
                _helpTile(settingsLanHelpKey, [
                  (L.helpLanWhyTitle, L.helpLanWhyText),
                  (L.helpLanKeyTitle, L.helpLanKeyText),
                  (L.helpLanHostTitle, L.helpLanHostText),
                  (L.helpLanBooksTitle, L.helpLanBooksText),
                  (L.helpLanFreqTitle, L.helpLanFreqText),
                ]),
                const SizedBox(height: 8),
                Text(lanStatusLabel(v.status)),
                const SizedBox(height: 8),
                if (v.pairing == null) ...[
                  TextFormField(
                    initialValue: token,
                    onChanged: (s) => token = s.trim(),
                    decoration: InputDecoration(
                      labelText: L.settingsLanKeyLabel,
                      helperText: L.settingsLanKeyHelper,
                      helperMaxLines: 2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    initialValue: host,
                    onChanged: (s) => host = s.trim(),
                    decoration: InputDecoration(
                      labelText: L.settingsLanHostLabel,
                      helperText: L.settingsLanHostHelper,
                      helperMaxLines: 2,
                    ),
                  ),
                  SwitchListTile(
                    title: Text(L.settingsLanBooksTitle),
                    subtitle: Text(L.settingsLanBooksSub),
                    value: booksToo,
                    onChanged: (x) => set(() => booksToo = x),
                  ),
                  FilledButton(
                    onPressed: () async {
                      try {
                        await v.start(token, host, booksToo);
                      } catch (_) {
                        await v.stop();
                        say(L.errorLanStart);
                      }
                    },
                    child: Text(L.settingsLanStart),
                  ),
                ] else ...[
                  SelectableText(v.pairing!),
                  FilledButton(
                    onPressed: v.stop,
                    child: Text(L.settingsLanStop),
                  ),
                ],
              ],
            ),
          ]),
          head(L.settingsAppHead),
          settingsSection([
            settingsRow(
              Icons.system_update_outlined,
              L.updateTitle,
              updatesPage,
              sub: pendingUpdate() == null
                  ? L.updateTileSub(appVersion)
                  : L.updateAvailable(pendingUpdate()!.version),
            ),
          ]),
          head(L.settingsDangerHead),
          _wipeTile(c, wiping, startWipe),
          const SizedBox(height: Space.lg),
          Text(
            L.aboutLine(appVersion),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5),
          ),
        ]);
      },
    ),
  );
}

/// One tonal card per settings group; rows share it instead of floating apart.
Widget settingsSection(List<Widget> rows) => Card(
  clipBehavior: Clip.antiAlias,
  child: Padding(
    padding: const EdgeInsets.symmetric(vertical: Space.xxs),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    ),
  ),
);

/// Settings row: badge, title, short subtitle, chevron.
Widget settingsRow(
  IconData icon,
  String title,
  VoidCallback onTap, {
  String? sub,
  IconData trailing = Icons.chevron_right,
  bool enabled = true,
}) => Pressable(
  enabled: enabled,
  child: ListTile(
    enabled: enabled,
    leading: blockBadge(icon),
    title: Text(title),
    subtitle: sub == null ? null : Text(sub),
    trailing: Icon(trailing),
    onTap: enabled ? withTap(onTap) : null,
  ),
);

/// Plain-language explanation above a settings group.
Widget settingsNote(String text) => Builder(
  builder: (context) => Padding(
    padding: const EdgeInsets.fromLTRB(Space.xxs, 0, Space.xxs, Space.xs),
    child: Text(
      text,
      style: Theme.of(context).textTheme.bodyMedium
          ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
    ),
  ),
);

/// Keys of the expandable help blocks in Settings (also used by tests).
const settingsBackupHelpKey = Key('settings-help-backup');
const settingsLanHelpKey = Key('settings-help-lan');
const settingsQrHelpKey = Key('settings-help-qr');
const settingsAdvancedKey = Key('settings-advanced');

/// One numbered help step: a short heading and a plain-language paragraph.
typedef _HelpStep = (String title, String text);

/// Compact expandable explanation for inexperienced users.
///
/// Collapsed by default so the settings section stays short; the title row is
/// a full-width 48dp+ tap target provided by [ExpansionTile].
Widget _helpTile(Key key, List<_HelpStep> steps) => ExpansionTile(
  key: key,
  shape: const Border(),
  leading: blockBadge(Icons.help_outline),
  title: Text(L.helpTitle),
  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
  expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    for (final (i, step) in steps.indexed)
      Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${i + 1}. ${step.$1}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(step.$2),
          ],
        ),
      ),
  ],
);

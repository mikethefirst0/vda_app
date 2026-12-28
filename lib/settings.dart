part of 'main.dart';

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
Future<bool> createBackup() async {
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
    recordBackup();
    page(
      L.backupKeyTitle,
      () => list([Text(L.backupKeyNote), SelectableText(code)]),
    );
    return true;
  } catch (_) {
    say(L.backupNotSaved);
    return false;
  }
}

void settings() {
  bool booksToo = false;
  String token = randomKey(), host = '';
  page(
    () => L.settingsTitle,
    () => StatefulBuilder(
      builder: (c, set) => list([
        tile(
          L.settingsAppearanceTile,
          appearance,
          icon: Icons.palette_outlined,
        ),
        tile(
          L.settingsHomeTile,
          homeBuilder,
          icon: Icons.dashboard_customize_outlined,
        ),
        tile(L.settingsFeedsTile, manageFeeds, icon: Icons.tune),
        tile(
          L.settingsRemindersTile,
          reminders,
          icon: Icons.notifications_none,
        ),
        tile(
          L.updateTitle,
          updatesPage,
          sub: pendingUpdate() == null
              ? L.updateTileSub(appVersion)
              : L.updateAvailable(pendingUpdate()!.version),
          icon: Icons.system_update_outlined,
        ),
        head(L.settingsPrivacyHead),
        tile(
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
              } else {
                say(L.wrongPassword);
              }
              return;
            }
            await setupLock(first: p);
          },

          sub: L.settingsPasswordSub,
        ),
        for (final e in {
          '_public': L.settingsGroupsBeforeUnlock,
          '_quick': L.settingsCrisisBeforeUnlock,
        }.entries)
          SwitchListTile(
            title: Text(e.value),
            value: v.get(e.key) == true,
            onChanged: (x) => v.put(e.key, x),
          ),
        if (previewSupported)
          SwitchListTile(
            title: Text(L.settingsHidePreview),
            subtitle: Text(
              defaultTargetPlatform == TargetPlatform.android
                  ? L.settingsHidePreviewSubAndroid
                  : L.settingsHidePreviewSub,
            ),
            value: hidePreview,
            onChanged: (x) => v.put('_hide_preview', x, history: false),
          ),
        head(L.settingsBackupHead),
        Text(L.settingsBackupSummary),
        _helpTile(settingsBackupHelpKey, [
          (L.helpBackupWhatTitle, L.helpBackupWhatText),
          (L.helpBackupWhereTitle, L.helpBackupWhereText),
          (L.helpBackupKeyTitle, L.helpBackupKeyText),
          (L.helpBackupMergeTitle, L.helpBackupMergeText),
        ]),
        tile(L.settingsCreateBackup, createBackup),
        for (final code in [false, true])
          tile(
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
        head(L.qrHead),
        Text(L.qrSummary),
        _helpTile(settingsQrHelpKey, [
          (L.helpQrHowTitle, L.helpQrHowText),
          (L.helpQrPinTitle, L.helpQrPinText),
          (L.helpQrBooksTitle, L.helpQrBooksText),
        ]),
        tile(
          L.qrSendTitle,
          qrSendPage,
          sub: L.qrSendSub,
          icon: Icons.qr_code_2,
        ),
        tile(
          L.qrReceiveTitle,
          qrReceivePage,
          sub: qrCanScan ? L.qrReceiveSub : L.qrNoCamera,
          icon: Icons.qr_code_scanner,
        ),
        const SizedBox(height: 8),
        Card(
          child: ExpansionTile(
            key: settingsAdvancedKey,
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
                FilledButton(onPressed: v.stop, child: Text(L.settingsLanStop)),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          L.aboutLine(appVersion),
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12.5),
        ),
      ]),
    ),
  );
}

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
Widget _helpTile(Key key, List<_HelpStep> steps) => Card(
  clipBehavior: Clip.antiAlias,
  child: ExpansionTile(
    key: key,
    leading: const Icon(Icons.help_outline),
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
  ),
);

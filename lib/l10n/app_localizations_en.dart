// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'My Support';

  @override
  String get cancel => 'Cancel';

  @override
  String get done => 'Done';

  @override
  String get yes => 'Yes';

  @override
  String get undo => 'Undo';

  @override
  String get wrongPassword => 'Wrong password';

  @override
  String get diskWriteError =>
      'Could not write to disk. Please do not close the app.';

  @override
  String get storageOpenError =>
      'The storage could not be opened. Check the system keychain. Your data was not overwritten.';

  @override
  String aboutLine(String version) {
    return 'My Support $version • an independent app, not official ACA (ВДА) material';
  }

  @override
  String get titleHome => 'My Support';

  @override
  String get titleLibrary => 'Library';

  @override
  String get titleSteps => 'Steps';

  @override
  String get titleGroups => 'Groups';

  @override
  String get titlePractices => 'Practices';

  @override
  String get navToday => 'Today';

  @override
  String get navBooks => 'Books';

  @override
  String get navSteps => 'Steps';

  @override
  String get navGroups => 'Groups';

  @override
  String get navPractices => 'Practices';

  @override
  String get tooltipQuiet => 'Quiet pause';

  @override
  String get tooltipNotebook => 'Personal notebook';

  @override
  String get tooltipSearch => 'Search';

  @override
  String get tooltipLock => 'Lock';

  @override
  String get tooltipSettings => 'Settings';

  @override
  String get tooltipBookmarks => 'Bookmarks and notes';

  @override
  String get lockSpaceTitle => 'Private space';

  @override
  String get lockPasswordPrompt => 'App password';

  @override
  String get lockUnlock => 'Unlock';

  @override
  String get lockCrisisTile => 'New crisis entry';

  @override
  String get crisisTitle => 'Crisis entry';

  @override
  String get welcomeSkip => 'Skip';

  @override
  String get welcomeSpaceTitle => 'Your private space';

  @override
  String get welcomeSpaceLocal =>
      'Entries are stored only on this device and are encrypted.';

  @override
  String get welcomeSpaceNoAccount =>
      'No accounts and no ads. You can move your data to another device over your own Wi‑Fi network, without the internet.';

  @override
  String get welcomeSpaceIndependent =>
      'An independent app, not official ACA (ВДА) material.';

  @override
  String get welcomeLockTitle => 'Protect your entry?';

  @override
  String get welcomeLockBody =>
      'The password is asked on launch and when you return to the app. Remember it: there is no way to recover it. You can set or turn it off in Settings.';

  @override
  String get welcomeSetPassword => 'Set password';

  @override
  String get welcomeLater => 'Later';

  @override
  String get welcomePasswordSet => 'Password is set';

  @override
  String get welcomeHomeTitle => 'What to show on the home screen?';

  @override
  String get welcomeHomeBody => 'You can change this choice at any time.';

  @override
  String get welcomeNewcomer => 'I\'m new';

  @override
  String get welcomeProgram => 'I\'m in the program';

  @override
  String get welcomeNewcomerDesc =>
      'Only the essentials: the reading of the day, a crisis entry, a quiet pause and calming cards.';

  @override
  String get welcomeProgramDesc =>
      'All blocks: steps, practices, the week review and the tree of supports.';

  @override
  String get welcomeTune => 'Customize in detail';

  @override
  String get welcomeNext => 'Next';

  @override
  String get welcomeStart => 'Start';

  @override
  String get askNewPassword => 'New password • at least 8 characters';

  @override
  String get askRepeatPassword => 'Repeat the password';

  @override
  String get passwordShortOrMismatch =>
      'The password is too short or does not match';

  @override
  String get settingsTitle => 'Data and access';

  @override
  String get settingsAppearanceTile => 'Appearance and font';

  @override
  String get settingsHomeTile => 'Home screen';

  @override
  String get settingsFeedsTile => 'My daily readers';

  @override
  String get settingsRemindersTile => 'Reminders';

  @override
  String get settingsPrivacyHead => 'Privacy';

  @override
  String get settingsSetPassword => 'Set a password';

  @override
  String get settingsDisablePassword => 'Turn off the password';

  @override
  String get settingsCurrentPassword => 'Current password';

  @override
  String get settingsPasswordSub =>
      'Locks the app on launch and when paused. On a computer, lock it manually.';

  @override
  String get settingsGroupsBeforeUnlock => 'Groups before unlock';

  @override
  String get settingsCrisisBeforeUnlock => 'New crisis entry before unlock';

  @override
  String get settingsHidePreview => 'Hide the screen in recent apps';

  @override
  String get settingsHidePreviewSubAndroid =>
      'Entries are hidden in the list of recent apps. On Android 12 and earlier this also blocks screenshots.';

  @override
  String get settingsHidePreviewSub =>
      'Entries are hidden in the list of recent apps.';

  @override
  String get settingsBackupHead => 'Backup';

  @override
  String get settingsBackupSummary =>
      'A spare copy of your entries, books and history. Settings are not included.';

  @override
  String get helpTitle => 'How does it work?';

  @override
  String get helpBackupWhatTitle => 'What the backup file is';

  @override
  String get helpBackupWhatText =>
      'It is an encrypted file that holds your books, entries and history. App settings are not included. The file cannot be opened without the phrase or the key.';

  @override
  String get helpBackupWhereTitle => 'Where to keep the file';

  @override
  String get helpBackupWhereText =>
      'Do not keep the only copy on your phone. Save it somewhere else, for example on a computer or a USB drive.';

  @override
  String get helpBackupKeyTitle => 'Phrase and key';

  @override
  String get helpBackupKeyText =>
      'You choose the phrase yourself — at least 12 characters. The app generates the key and shows it once after the file is saved. Either one opens the copy: the phrase or the key. Keep them apart from the file.';

  @override
  String get helpBackupMergeTitle => '“Restore” and “merge”';

  @override
  String get helpBackupMergeText =>
      'On restore, entries from the copy are added to yours: nothing is deleted. If the same entry exists both on the phone and in the copy, the newer version wins.';

  @override
  String get settingsCreateBackup => 'Create a protected file';

  @override
  String get askBackupPhrase => 'Backup phrase • at least 12 characters';

  @override
  String get askRepeatPhrase => 'Repeat the phrase';

  @override
  String get errorBackupPhrase =>
      'Check the length and that both entries match';

  @override
  String get backupKeyTitle => 'Key for this backup';

  @override
  String get backupKeyNote =>
      'Keep it separately. Either this key or the phrase will open the copy.';

  @override
  String get backupNotSaved => 'Backup was not saved';

  @override
  String get settingsRestoreByKey => 'Restore with a key';

  @override
  String get settingsRestoreByPhrase => 'Restore with a phrase';

  @override
  String get askBackupKey => 'Backup key';

  @override
  String get askBackupPhraseShort => 'Backup phrase';

  @override
  String get confirmMergeBackup => 'Merge entries from this backup?';

  @override
  String get backupTooLarge => 'The backup is larger than 128 MB';

  @override
  String get backupWriteFailed => 'Could not write to disk';

  @override
  String get backupRead => 'Backup read';

  @override
  String get backupOpenFailed =>
      'Could not open the backup. Check the file and the key.';

  @override
  String get settingsLanHead => 'Local network • experimental';

  @override
  String get settingsLanSummary =>
      'Exchange entries between your own devices on the same Wi‑Fi network, without the internet.';

  @override
  String get helpLanWhyTitle => 'Why network access is needed';

  @override
  String get helpLanWhyText =>
      'The app uses the local network only to pass entries between your two devices on the same Wi‑Fi network. Nothing is sent to the internet or to the developer. Access is needed only while exchange is on. If Android asks for permission to find devices on the local network, this is what it is for.';

  @override
  String get helpLanKeyTitle => 'Shared secret key';

  @override
  String get helpLanKeyText =>
      'Both devices must have the same key: copy the key from the first device to the second one. The key protects the exchange, so do not share it with strangers.';

  @override
  String get helpLanHostTitle => 'IPv4 of the first device';

  @override
  String get helpLanHostText =>
      'On the first device leave this field empty. On the second device enter the IPv4 of the first one — its address on the Wi‑Fi network. The first device shows its address in the status line while exchange is on, for example 192.168.1.5.';

  @override
  String get helpLanBooksTitle => 'Allow EPUB exchange';

  @override
  String get helpLanBooksText =>
      'Turn this switch on on both devices if you want to pass not only entries but also EPUB books.';

  @override
  String get helpLanFreqTitle => 'How often the exchange runs';

  @override
  String get helpLanFreqText =>
      'The devices exchange data every 45 seconds over port 47631 while both apps are open. After restarting the app, press “Start exchange” again.';

  @override
  String get settingsLanKeyLabel => 'Shared secret key';

  @override
  String get settingsLanKeyHelper => 'The same key on both devices';

  @override
  String get settingsLanHostLabel => 'IPv4 of the first device';

  @override
  String get settingsLanHostHelper =>
      'Leave empty on the first device: it will show its address once exchange is on.';

  @override
  String get settingsLanBooksTitle => 'Allow EPUB exchange';

  @override
  String get settingsLanBooksSub => 'Turn on on both devices';

  @override
  String get errorLanStart => 'Check the IP, the key and port 47631';

  @override
  String get settingsLanStart => 'Start exchange';

  @override
  String get settingsLanStop => 'Stop';

  @override
  String get appearanceTitle => 'Appearance';

  @override
  String get appearanceThemeHead => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get appearancePaletteHead => 'Palette';

  @override
  String get paletteCherry => 'Cherry';

  @override
  String get paletteForest => 'Forest';

  @override
  String get paletteLavender => 'Lavender';

  @override
  String get paletteSea => 'Sea';

  @override
  String get paletteTerracotta => 'Terracotta';

  @override
  String get appearancePaperTitle => 'Warm paper background';

  @override
  String get appearancePaperSub => 'In light mode';

  @override
  String get appearanceMotionTitle => 'Smooth transitions';

  @override
  String get appearanceMotionSub => 'Cards, themes and the tree';

  @override
  String get appearanceSwipeHead => 'Swipe in a book';

  @override
  String get swipeScreen => 'Screen';

  @override
  String get swipeSection => 'Section';

  @override
  String get appearanceFontHead => 'Font';

  @override
  String get fontSystem => 'System';

  @override
  String get fontBook => 'Book';

  @override
  String get fontMono => 'Mono';

  @override
  String get appearanceScaleHead => 'Interface scale';

  @override
  String appearanceReadingHead(int size) {
    return 'Reading • $size pt';
  }

  @override
  String appearanceLeading(String value) {
    return 'Line spacing  $value';
  }

  @override
  String get appearancePreview =>
      'I can move at my own pace. Even a small step matters.';

  @override
  String get appearanceLanguageHead => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get languageRussian => 'Русский';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageNote =>
      'The English version is being translated step by step: Settings, the welcome tour and navigation are already in English, the other sections will follow.';
}

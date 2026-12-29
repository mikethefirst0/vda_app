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
  String get storageRetry => 'Try again';

  @override
  String get storageOpenRetryHint =>
      'Your data on this device is unchanged. Try again or restart the app.';

  @override
  String get storageOpenRetryFailed =>
      'The storage still could not be opened. Please try again.';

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
      'Only the essentials: the reading of the day, a crisis entry, a quiet pause, calming cards and the evening day summary.';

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
  String get settingsLookHead => 'Look and sections';

  @override
  String get settingsAppearanceSub => 'Theme, palette and font';

  @override
  String get settingsHomeSub => 'Blocks on the Today screen';

  @override
  String get settingsFeedsSub => 'Order and visibility';

  @override
  String get settingsRhythmHead => 'Daily rhythm';

  @override
  String get settingsRemindersSub => 'When to nudge you gently';

  @override
  String get settingsAppHead => 'App';

  @override
  String get settingsDangerHead => 'Erasing data';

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
  String get backupReminderTitle => 'Back up your records';

  @override
  String get backupReminderNever =>
      'So far your records are stored only on this device. Save an encrypted copy to a computer or USB drive.';

  @override
  String backupReminderLast(String date) {
    return 'Last backup: $date. Save a new copy to a computer or USB drive.';
  }

  @override
  String get backupReminderLater => 'Later';

  @override
  String get backupReminderAction => 'Create backup';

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
  String get appearanceHapticsTitle => 'Haptic feedback';

  @override
  String get appearanceHapticsSub =>
      'Gentle vibration on taps and completed steps';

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
      'The English version is being translated step by step: navigation, the welcome tour, Settings, Appearance, all tabs, the journal, group tools (feelings, notebook, preambles, timer, readings), forms, the workbook and support are in English; the rest will follow.';

  @override
  String get homeBuilderTitle => 'Home screen';

  @override
  String get homeBuilderIntro =>
      'Turn on the blocks you need. Drag the handle on the right to change their order. This applies to this device only.';

  @override
  String get homeBuilderReset => 'Reset to default';

  @override
  String get homeBlockDay => 'Daily reader';

  @override
  String get homeBlockCrisis => 'Crisis and support';

  @override
  String get homeBlockQuick => 'Quick actions';

  @override
  String get homeBlockStep => 'Current step work';

  @override
  String get homeBlockRitual => 'Practice by time of day';

  @override
  String get homeBlockQuiet => 'Quiet pause';

  @override
  String get homeBlockCalm => 'Calming cards';

  @override
  String get homeBlockWeek => 'Week in review';

  @override
  String get homeBlockParts => 'Map of inner parts';

  @override
  String get homeBlockTree => 'Tree of supports';

  @override
  String get homeCrisisFill => 'Fill in a crisis entry';

  @override
  String get homeNeedSupport => 'I need support';

  @override
  String get homeCustomize => 'Customize home screen';

  @override
  String get feedsTitle => 'My daily readers';

  @override
  String get feedsOrderHead => 'Reading order';

  @override
  String get feedsAutoTitle => 'Load when the app opens';

  @override
  String get feedsAutoSub =>
      'Ask t.me for readings once a day. The service sees your IP address and the date, not your personal entries.';

  @override
  String get feedsDragHint =>
      'Drag by the handle. The first enabled source with an available reading appears on the home screen. Hiding a source does not delete any entries.';

  @override
  String get feedNotLoaded => 'Book not loaded';

  @override
  String get feedPrimary => 'Primary';

  @override
  String get feedHidden => 'Hidden';

  @override
  String get feedEnabled => 'On';

  @override
  String get feedsTapHint => 'Tap a name to make that source first.';

  @override
  String get feedsLoadOwn => 'Load your own EPUB';

  @override
  String get feedVda => 'ВДА readings (Russian)';

  @override
  String get feedInnerChild => 'Inner child (Russian)';

  @override
  String get feedMyEpub => 'My EPUB';

  @override
  String get dayCardSetup => 'Set up daily readers';

  @override
  String dayCardToday(String date, String name) {
    return 'Today, $date  ·  $name';
  }

  @override
  String get dayCardReadFull => 'Read in full →';

  @override
  String get dayCardOpenBook => 'Open the book →';

  @override
  String get dayCardLoadFeed => 'Load the reading from t.me →';

  @override
  String get quickHowAmI => 'How am I?';

  @override
  String get quickCalendar => 'Calendar';

  @override
  String get quickQuotes => 'Quotes';

  @override
  String get quickCritic => 'Critic';

  @override
  String get checkTitle => 'How am I right now?';

  @override
  String stepContextLine(String unit, int week) {
    return '$unit • week $week';
  }

  @override
  String unitStep(int n) {
    return 'Step $n';
  }

  @override
  String unitChapter(int n) {
    return 'Chapter $n';
  }

  @override
  String unitTopic(int n) {
    return 'Topic $n';
  }

  @override
  String get firstRound => 'First round';

  @override
  String get ritualMorning => 'Morning intention';

  @override
  String get ritualThanks => 'Gratitude list';

  @override
  String get ritualReview => 'Evening inventory';

  @override
  String get ritualDone => 'Saved for today • you can add more';

  @override
  String get ritualShort => 'A short entry';

  @override
  String get remindersTitle => 'Reminders';

  @override
  String get remindersAndroidNote =>
      'Local time. Android may delay a notification to save battery. It will not contain entries, names or practice titles.';

  @override
  String get remindersOtherNote =>
      'Reminders appear on the Today tab while the app is open. There are no system notifications on this platform.';

  @override
  String get reminderSlot0 => 'Daily reading';

  @override
  String get reminderSlot1 => 'Evening inventory';

  @override
  String get reminderSlot2 => 'Day summary';

  @override
  String get reminderSlot3 => 'Step of the day';

  @override
  String get statusOff => 'Off';

  @override
  String reminderDailyAt(String time) {
    return 'Every day at $time • change';
  }

  @override
  String get reminderHide => 'Hide until tomorrow';

  @override
  String get reminderNeedPermission =>
      'Allow notifications in Android settings. The time was not changed.';

  @override
  String get reminderFailed => 'Could not set the reminder. Please try again.';

  @override
  String get treeHint =>
      'A green leaf is a support. Tap it to show the trait in red. Long press opens the full text.';

  @override
  String get treeShowTraits => 'Show all traits';

  @override
  String get treeShowSupports => 'Show all supports';

  @override
  String treeSupportLabel(int n) {
    return 'Support $n';
  }

  @override
  String treeTraitLabel(int n) {
    return 'Trait $n';
  }

  @override
  String get lanStatusConnecting => 'Connecting';

  @override
  String lanStatusWaiting(String addresses) {
    return 'Waiting • $addresses';
  }

  @override
  String lanStatusUpdated(String time) {
    return 'Updated $time';
  }

  @override
  String get lanStatusNoLink => 'No connection • retry in 45 s';

  @override
  String get lanStatusTooLarge =>
      'Data is larger than 64 MB • turn off EPUB exchange on both devices';

  @override
  String get groupsEnNote =>
      'English ACA literature is not included in the app. The buttons below open the official adultchildren.org pages in your browser.';

  @override
  String get groupsEnReadingsHead => 'ACA readings in English';

  @override
  String get acaProblemTitle => 'The Problem';

  @override
  String get acaProblemSub => 'A description of the family disease';

  @override
  String get acaSolutionTitle => 'The Solution';

  @override
  String get acaSolutionSub => 'What recovery offers';

  @override
  String get acaLaundryTitle => 'The Laundry List';

  @override
  String get acaLaundrySub => '14 traits of an adult child';

  @override
  String get acaStepsTitle => 'The Twelve Steps';

  @override
  String get acaStepsSub => 'The program of recovery';

  @override
  String get acaTraditionsTitle => 'The Twelve Traditions';

  @override
  String get acaTraditionsSub => 'How groups and the fellowship work together';

  @override
  String get acaPromisesTitle => 'The Promises';

  @override
  String get acaPromisesSub => 'What the program promises';

  @override
  String get acaSerenityTitle => 'The Serenity Prayer';

  @override
  String get acaSerenitySub => 'A prayer often read at meetings';

  @override
  String get acaReadingsTitle => 'ACA Readings';

  @override
  String get acaReadingsSub => 'All meeting readings in one place';

  @override
  String get groupsEnMeetingsHead => 'Find a meeting';

  @override
  String get groupsMeetingSearch => 'Meeting search';

  @override
  String get groupsMeetingSearchSub =>
      'In-person and online meetings worldwide';

  @override
  String get groupsDailyMeditation => 'Daily Meditations';

  @override
  String get groupsDailyMeditationSub =>
      'The official daily reader on adultchildren.org';

  @override
  String get groupsFreeLiterature => 'Free literature';

  @override
  String get groupsFreeLiteratureSub =>
      'Official pamphlets and readings in several languages';

  @override
  String get groupsEnToolsHead => 'For participants';

  @override
  String get groupsTimer => 'Timer';

  @override
  String get groupsTimerSub => 'Minute of silence and sharing';

  @override
  String get groupsFeelings => 'Feelings list';

  @override
  String get groupsNotebook => 'Personal notebook';

  @override
  String get groupsNotebookSub =>
      'Meeting notes, tags and thoughts saved as quotes';

  @override
  String get groupsEnToolsNote =>
      'Other sections of the app are still in Russian for now.';

  @override
  String get quietBody =>
      'Feel the ground under your feet.\nBreathe at your own pace.';

  @override
  String get quietStopMotion => 'Stop the motion';

  @override
  String get quietResumeMotion => 'Resume the motion';

  @override
  String get quietFinish => 'Finish';

  @override
  String get linkError => 'Could not open the link';

  @override
  String get ok => 'OK';

  @override
  String get replaceAction => 'Replace';

  @override
  String get loadAction => 'Load';

  @override
  String get bookSlot0 => 'Big Red Book';

  @override
  String get bookSlot1 => 'Yellow Workbook';

  @override
  String get bookSlot2 => 'Daily reader';

  @override
  String get bookSlot3 => 'Loving Parent Guide';

  @override
  String get bookGeneric => 'Book';

  @override
  String bookNumbered(int n) {
    return 'Book $n';
  }

  @override
  String get transferTitle => 'Transfer books';

  @override
  String get transferTileSub => 'How-to, your own EPUB files and batch import';

  @override
  String get libraryQuotesTile => 'My quotes and bookmarks';

  @override
  String get libraryDailyTile => 'Daily readers • read by date';

  @override
  String libraryContinue(int section, int total) {
    return 'Continue • section $section of $total';
  }

  @override
  String get libraryBookActions => 'Book actions';

  @override
  String get libraryReplaceEpub => 'Replace EPUB';

  @override
  String get libraryOtherBooks => 'Other books';

  @override
  String get libraryDeleteBook => 'Delete book';

  @override
  String get libraryParentMaterials => 'Loving parent materials';

  @override
  String get libraryNote =>
      'Originals are not modified. Marks are kept for a specific file. The translation edition is not verified automatically.';

  @override
  String get dailyTitle => 'Daily reader';

  @override
  String get dailyManageSub => 'Change the order and visibility';

  @override
  String dailyReadToday(String date) {
    return 'Read today • $date';
  }

  @override
  String get dailyReadTodaySub =>
      'Two texts from the Vesna group • loaded from t.me on tap';

  @override
  String get dailyPickDate => 'Choose a date';

  @override
  String get dailyNote =>
      'Group reposts; the translation edition is not verified. Search by day and month; posts from earlier years may appear.';

  @override
  String get dailyLoadEpub => 'Load your own EPUB edition';

  @override
  String get dailyRkoTitle => 'RKO literature (Russian)';

  @override
  String get dailyRkoSub =>
      'Catalogue; the edition is not checked automatically';

  @override
  String get dailyEnglishTitle => 'ACA daily reading • English';

  @override
  String get epubChoose => 'Choose an EPUB file';

  @override
  String get epubTooLarge => 'The EPUB is larger than 12 MB';

  @override
  String get epubReplaceConfirm =>
      'Replace the book? Notes stay linked to the previous file.';

  @override
  String get epubReadFailed =>
      'Could not read the EPUB. A text-based file without DRM up to 12 MB is required.';

  @override
  String get readerEndOfSection => 'end of section';

  @override
  String readerMinutesLeft(int n) {
    return '$n min left';
  }

  @override
  String readerHoursLeft(int n) {
    return '$n h left';
  }

  @override
  String get readerContents => 'Contents';

  @override
  String get readerSearchTitle => 'Search in the book';

  @override
  String readerSearchFound(int n) {
    return 'Found: $n';
  }

  @override
  String get readerSearchEmpty => 'No such phrase in the book';

  @override
  String get readerIllustration => 'Illustration';

  @override
  String get readerEndOfBook => 'End of the book';

  @override
  String get readerAppearance => 'Appearance';

  @override
  String get readerMarks => 'Bookmarks';

  @override
  String get readerFullscreen => 'Full screen';

  @override
  String get readerPrevSection => 'Previous section';

  @override
  String get readerNextSection => 'Next section';

  @override
  String readerSectionOf(int n, int total, String remaining) {
    return 'Section $n of $total · $remaining';
  }

  @override
  String get readerShowBars => 'Show controls';

  @override
  String get readerFontSmaller => 'Decrease font size';

  @override
  String get readerFontLarger => 'Increase font size';

  @override
  String get readerPageTone => 'Page tone';

  @override
  String get readerToneAuto => 'Auto';

  @override
  String get readerToneWhite => 'White';

  @override
  String get readerTonePaper => 'Paper';

  @override
  String get readerToneGray => 'Gray';

  @override
  String get readerToneNight => 'Night';

  @override
  String readerToneLabel(String name) {
    return 'Page tone: $name';
  }

  @override
  String get readerLineHeight => 'Line spacing';

  @override
  String get readerSpacingTight => 'Tight';

  @override
  String get readerSpacingNormal => 'Normal';

  @override
  String get readerSpacingLoose => 'Loose';

  @override
  String get readerMarginsHead => 'Margins';

  @override
  String get readerMarginNarrow => 'Narrow';

  @override
  String get readerMarginNormal => 'Normal';

  @override
  String get readerMarginWide => 'Wide';

  @override
  String get readerJustifyTitle => 'Justify text';

  @override
  String get readerSwipeSectionTitle => 'Swipe turns by section';

  @override
  String get readerSwipeScreenSub => 'Otherwise by screen';

  @override
  String get transferIntro =>
      'The app contains no books and does not download them from the internet. You can transfer your own EPUB files bought in official stores, for example LitRes.';

  @override
  String get transferImporting => 'Importing…';

  @override
  String get transferImportOne => 'Import EPUB';

  @override
  String get transferImportMany => 'Import several EPUBs';

  @override
  String get transferHowHead => 'How to transfer a book';

  @override
  String get transferStep1 =>
      '1. Buy the book in an official store, for example LitRes.';

  @override
  String get transferStep2 =>
      '2. Download your own EPUB file without DRM to the device.';

  @override
  String get transferStep3 =>
      '3. Tap “Import EPUB” or “Import several EPUBs” and choose one or more files.';

  @override
  String get transferStep4 =>
      '4. The app suggests a section for each recognised book; if several match the same place, the extras can go to “Other books”. Unknown books go to “Other books” straight away.';

  @override
  String get transferNote =>
      'EPUB files up to 12 MB without DRM are supported. Files are read locally and are not sent over the network. Notes belong to a specific file; when a book is replaced they stay with the previous file.';

  @override
  String get transferBuyHead => 'Buy books';

  @override
  String get transferLitresCatalog => 'LitRes • catalogue';

  @override
  String get transferLitresCatalogSub => 'Official e-book store';

  @override
  String get transferLitresSearch => 'LitRes • ACA book search';

  @override
  String get transferLitresSearchSub => 'Search by title or author';

  @override
  String get transferNoneLoaded => 'No books loaded';

  @override
  String get transferDone => 'Import finished';

  @override
  String transferLoaded(int n) {
    return 'Loaded: $n';
  }

  @override
  String transferNotLoaded(int n) {
    return 'Not loaded: $n';
  }

  @override
  String get transferBusy => 'An import is already running';

  @override
  String get transferPickerFailed => 'Could not open the file picker';

  @override
  String transferNeedEpub(String file) {
    return '$file: an EPUB file is required';
  }

  @override
  String get transferFileTooLarge => 'file is larger than 12 MB';

  @override
  String transferFileUnreadable(String file) {
    return '$file: could not read the EPUB (a file without DRM up to 12 MB is required)';
  }

  @override
  String get transferCancelled => 'Import cancelled';

  @override
  String get transferBookLoaded => 'Book loaded';

  @override
  String transferBooksLoaded(int n) {
    return 'Books loaded: $n';
  }

  @override
  String transferAlreadyInLibrary(String file) {
    return '$file: the book is already in the library';
  }

  @override
  String transferDuplicateFile(String file) {
    return '$file: this file was selected twice';
  }

  @override
  String transferSlotTaken(String file, String slot) {
    return '$file: another file is already chosen for “$slot”';
  }

  @override
  String get transferDeleteConfirm =>
      'Delete the book from the library? Notes and quotes will be kept.';

  @override
  String get transferBookDeleted => 'Book deleted';

  @override
  String get transferReplaceTitle => 'Replace books?';

  @override
  String get transferReplaceBody =>
      'The new files will take the places of books that are already loaded. Notes and quotes will stay linked to the previous files.';

  @override
  String get transferWhereTitle => 'Where should the books go?';

  @override
  String get transferWhereBody =>
      'Choose a section for each book. If several books claim one place, the extras can go to “Other books”.';

  @override
  String get quotesTitle => 'My quotes';

  @override
  String get quotesFavorites => 'Favorites';

  @override
  String get quotesBookmarks => 'Bookmarks';

  @override
  String get quotesSearchHint => 'Text or source';

  @override
  String get quotesNoMatches => 'No matches';

  @override
  String get quotesEmptyFavorites =>
      'Select words in a book, the daily reader or a group text. In the selection menu choose “Add to favorites”. Or star a note in the “Personal notebook”.';

  @override
  String get quotesEmptyBookmarks =>
      'No bookmarks yet. You can add them by selecting text.';

  @override
  String get quotesStar => 'Add to favorites';

  @override
  String get quotesUnstar => 'Remove from favorites';

  @override
  String get quotesOpenInBook => 'Open in book';

  @override
  String get quotesOpenInGroup => 'Open in group';

  @override
  String get quotesOpenNote => 'Open note';

  @override
  String get quotesOpenPreamble => 'Open preamble';

  @override
  String get quotesSaved => 'Saved to “My quotes”';

  @override
  String get quotesUnstarred => 'Removed from favorites';

  @override
  String get sourceGroups => 'Groups';

  @override
  String get sourceMeetingNotes => 'Meeting notes';

  @override
  String get sourcePreambles => 'Preambles';

  @override
  String get sourceDaily => 'Daily reader';

  @override
  String get sourceBook => 'Book';

  @override
  String get annTitle => 'Bookmarks and notes';

  @override
  String get annEmpty =>
      'Select a phrase in the text and choose “Bookmark”, “Note” or “Highlight”.';

  @override
  String get annBookmarks => 'Bookmarks';

  @override
  String get annNotes => 'Notes';

  @override
  String get annMarks => 'Highlight';

  @override
  String get annFragment => 'Excerpt';

  @override
  String get annNote => 'Note';

  @override
  String get annToText => 'Go to text';

  @override
  String get annRemove => 'Remove';

  @override
  String get annRemoved => 'Mark removed';

  @override
  String get annAddBookmark => 'Bookmark';

  @override
  String get annRemoveBookmark => 'Remove bookmark';

  @override
  String get annRemoveMark => 'Remove highlight';

  @override
  String get annBookmarkAdded => 'Bookmark added';

  @override
  String get annBookmarkRemoved => 'Bookmark removed';

  @override
  String get annToTopicQuestions => 'To topic questions';

  @override
  String annToStep(int n) {
    return 'To step $n';
  }

  @override
  String get fieldComment => 'Comment';

  @override
  String get searchTitle => 'Search';

  @override
  String get searchHint => 'Search entries, quotes and books';

  @override
  String get searchEmpty => 'Nothing found';

  @override
  String get searchPrompt =>
      'Type at least two letters. Search runs only on this device.';

  @override
  String get searchGroupEntries => 'Entries';

  @override
  String get searchGroupQuotes => 'Quotes and notes';

  @override
  String get searchGroupPreambles => 'Preambles';

  @override
  String get searchGroupBooks => 'Books';

  @override
  String get searchFragment => 'Fragment';

  @override
  String get searchPreamble => 'Preamble';

  @override
  String get calmTitle => 'Calming cards';

  @override
  String get calmOwnCard => 'My card';

  @override
  String get calmRemoveConfirm => 'Remove this card?';

  @override
  String get calmRemove => 'Remove';

  @override
  String get calmPrev => 'Previous card';

  @override
  String get calmNext => 'Next card';

  @override
  String calmCounter(int n, int total) {
    return '$n of $total';
  }

  @override
  String get calmChipPeers => 'Fellows';

  @override
  String get calmChipOwn => 'My own card';

  @override
  String get calmOwnPrompt => 'What helps me personally';

  @override
  String get calmFooter => 'Short tips, not medical help.';

  @override
  String get calmBreathTitle => 'Exhale longer than inhale';

  @override
  String get calmBreathBody =>
      'Breathe in through your nose for four counts. Breathe out through your mouth for six. Repeat five times. You can let your shoulders drop.';

  @override
  String get calmFiveTitle => 'Five anchors around you';

  @override
  String get calmFiveBody =>
      'Silently name five things you can see. Four sounds. Three sensations in your body. Two smells. One taste.';

  @override
  String get calmFeetTitle => 'Feet on the floor';

  @override
  String get calmFeetBody =>
      'Put both feet on the floor. Feel the floor holding you. Press lightly with your heels and release.';

  @override
  String get calmHereTitle => 'Where I am and how old I am';

  @override
  String get calmHereBody =>
      'Say today\'s date, where you are and how old you are. What came up may have happened long ago. Now you are an adult and you can choose.';

  @override
  String get calmParentTitle => 'Words of a loving parent';

  @override
  String get calmParentBody =>
      'I am with you. You do not have to cope alone. This feeling is strong, and it will pass. Feeling this is not shameful.';

  @override
  String get calmWaterTitle => 'Cool water';

  @override
  String get calmWaterBody =>
      'Wash your face with cool water or hold your hands under the tap for half a minute. Notice the temperature and the feeling on your skin.';

  @override
  String get calmWaitTitle => 'Do not decide right now';

  @override
  String get calmWaitBody =>
      'An important decision can wait twenty minutes. Drink some water, take a walk, breathe. Then come back to the question.';

  @override
  String get calmHelpTitle => 'Ask for help';

  @override
  String get calmHelpBody =>
      'Text or call someone you trust. You can start with one sentence: “I am having a hard time right now, can you stay in touch?”';

  @override
  String get reviewTitle => 'Week in review';

  @override
  String get reviewPrev => 'Previous week';

  @override
  String get reviewNext => 'Next week';

  @override
  String get reviewEmpty =>
      'No entries this week. This is not a judgement: the review simply gathers what is already written.';

  @override
  String reviewSummary(int entries, int days, int answers) {
    return 'Entries: $entries • days with entries: $days of 7 • step answers: $answers';
  }

  @override
  String get reviewFeelings => 'Feelings';

  @override
  String get reviewThemes => 'Situation tags';

  @override
  String get reviewNotes => 'Weekly step summaries';

  @override
  String get reviewTile => 'What I notice';

  @override
  String get reviewCalendar => 'Feelings calendar';

  @override
  String get reviewFooter =>
      'Counting happens on this device. No causes or diagnoses are assumed.';

  @override
  String get weekdayMon => 'Mon';

  @override
  String get weekdayTue => 'Tue';

  @override
  String get weekdayWed => 'Wed';

  @override
  String get weekdayThu => 'Thu';

  @override
  String get weekdayFri => 'Fri';

  @override
  String get weekdaySat => 'Sat';

  @override
  String get weekdaySun => 'Sun';

  @override
  String get fieldAnswer => 'Answer';

  @override
  String get fieldEntry => 'Entry';

  @override
  String get fieldSituation => 'Situation';

  @override
  String get fieldMyFeelings => 'My feelings';

  @override
  String get fieldThoughts => 'Thoughts';

  @override
  String get fieldInnerCritic => 'Inner Critic';

  @override
  String get fieldLovingParent => 'Loving parent';

  @override
  String get fieldWhatCanIDo => 'What I can do';

  @override
  String get fieldReviewRepeated => 'What kept coming up';

  @override
  String get fieldReviewHelped => 'What helped';

  @override
  String get fieldReviewNext => 'What I will take into next week';

  @override
  String get fieldWeekNoteLearned => 'What I learned this week';

  @override
  String get fieldWeekNoteNext => 'What I take with me';

  @override
  String get fieldPartWhen => 'When it shows up';

  @override
  String get fieldPartFeels => 'What it feels';

  @override
  String get fieldPartProtects => 'What it protects from';

  @override
  String get fieldPartNeeds => 'What it needs from me';

  @override
  String get partsTitle => 'Inner parts';

  @override
  String get partsIntro =>
      'Tap a part to talk with it as a loving parent. This is an original practice, not ACA literature.';

  @override
  String get partsAdd => 'Add a part';

  @override
  String get partsAddSub => 'For example: Controller, Rescuer';

  @override
  String get partsNamePrompt => 'Name of the part';

  @override
  String get partsExists => 'This part already exists';

  @override
  String get partsKid => 'Inner child';

  @override
  String get partsTeen => 'Inner teen';

  @override
  String get partsCritic => 'Inner Critic';

  @override
  String get partsParent => 'Loving parent';

  @override
  String get partsOpener1 => 'I am here. What are you feeling right now?';

  @override
  String get partsOpener2 => 'What are you afraid of?';

  @override
  String get partsOpener3 => 'What do you need right now?';

  @override
  String get partsOpener4 => 'Thank you for looking after me.';

  @override
  String get partsAbout => 'About this part';

  @override
  String get partsAboutSub =>
      'When it shows up, what it feels, what it protects from';

  @override
  String get partsQuestions => 'Questions to write on';

  @override
  String partsPast(int n) {
    return 'Past dialogues • $n';
  }

  @override
  String get partsRemoveConfirm =>
      'Remove this part from the map? Dialogues stay in the journal.';

  @override
  String get partsRemove => 'Remove from map';

  @override
  String partsSpeaks(String name) {
    return 'Speaking: $name';
  }

  @override
  String get partsSend => 'Add a line';

  @override
  String get stepAlreadyAdded => 'Already added';

  @override
  String stepAdded(String unit) {
    return 'Added • $unit';
  }

  @override
  String get stepLoadGuideFirst =>
      'First load the guide in the Books tab or add questions manually';

  @override
  String get stepLoadWorkbookFirst =>
      'First load the Yellow Workbook or add questions manually';

  @override
  String stepItemsTitle(String unit) {
    return 'Items • $unit';
  }

  @override
  String get stepItemsIntro =>
      'Check how the text was recognised. Tick the items of your step in book order. A single paragraph can be added from the reader.';

  @override
  String stepAddCount(int n) {
    return 'Add: $n';
  }

  @override
  String meetingSmallGroup(String unit) {
    return 'Small group • $unit';
  }

  @override
  String get meetingReadyToRead => 'What I am ready to read';

  @override
  String get meetingNoteSub =>
      'Write down a thought from the group • tags and quotes';

  @override
  String get meetingAllSheet => 'Shared sheet';

  @override
  String get meetingHideAnswers => 'Hide answers';

  @override
  String stepItemN(int n) {
    return 'Item $n';
  }

  @override
  String get meetingAnswerOrAdd => 'Answer or add';

  @override
  String get meetingAfterTitle => 'Note after the meeting';

  @override
  String get meetingAfterPage => 'After the meeting';

  @override
  String get meetingAfterResonated => 'What resonated';

  @override
  String get meetingAfterTry => 'What I want to try';

  @override
  String get stepItemTextPrompt => 'Text of the item';

  @override
  String get stepPickGuideQuestions => 'Pick questions from the guide';

  @override
  String get stepPickWorkbook => 'Split the Yellow Workbook items';

  @override
  String get stepAddQuestionManual => 'Add a question manually';

  @override
  String get stepAddOwnTopic => 'Add my own topic';

  @override
  String get stepTopicName => 'Topic name';

  @override
  String stepCheckQueue(int n) {
    return 'Check the queue • $n';
  }

  @override
  String get stepQueueTitle => 'Queue';

  @override
  String get stepEditOrClear => 'Edit, or clear the field to delete';

  @override
  String get stepPrompt1 => 'What can I no longer control?';

  @override
  String get stepPrompt2 => 'Where do I find support?';

  @override
  String get stepPrompt3 => 'What choice can I make today?';

  @override
  String get stepPrompt4 => 'What do I notice in my family history?';

  @override
  String get stepPrompt5 => 'Who is it safe to share with?';

  @override
  String get stepPrompt6 => 'What protection do I no longer need?';

  @override
  String get stepPrompt7 => 'What help do I want to ask for?';

  @override
  String get stepPrompt8 => 'What harm have I caused, and what am I ready for?';

  @override
  String get stepPrompt9 =>
      'How can I repair the consequences without causing new harm?';

  @override
  String get stepPrompt10 => 'What needs attention today?';

  @override
  String get stepPrompt11 => 'What helps me pause and listen?';

  @override
  String get stepPrompt12 => 'What can I share while respecting boundaries?';

  @override
  String get stepRoundsTitle => 'Continue or start over';

  @override
  String get stepNewRound => 'New round';

  @override
  String get stepRoundName => 'Round name';

  @override
  String stepWeekOf(int n, int total) {
    return 'Week $n of $total';
  }

  @override
  String get stepPlanButton => 'Plan';

  @override
  String stepAnswersLine(int done, int total) {
    return 'Answers: $done of $total';
  }

  @override
  String stepAnswersOverall(int filled, int total) {
    return ' • $filled of $total overall';
  }

  @override
  String get meetingReadAtMeeting => 'Read at the meeting';

  @override
  String stepWeekDoneNext(int n) {
    return 'Week complete • on to week $n';
  }

  @override
  String stepGoToWeek(int n) {
    return 'Go to week $n';
  }

  @override
  String get stepAddOwnQuestion => 'Add my own question';

  @override
  String get stepParentPractices => 'Loving parent practices';

  @override
  String stepToolsTitle(int n) {
    return 'Step $n tools';
  }

  @override
  String get stepFamilyEx1 => 'Exercise 1 • family tree';

  @override
  String get stepWorkbookForms => 'Exercises and tables from the workbook';

  @override
  String get stepFamilyTree => 'Family tree';

  @override
  String get stepResentments => 'Resentment inventory';

  @override
  String get stepAmends => 'Harm and amends';

  @override
  String get stepEveningReview => 'Evening review';

  @override
  String get stepEveningQ1 => 'What am I grateful to myself for?';

  @override
  String get stepEveningQ2 => 'Where was it hard for me?';

  @override
  String get stepEveningQ3 => 'What can I put right tomorrow?';

  @override
  String stepMyAnswers(String unit) {
    return 'My answers • $unit';
  }

  @override
  String get stepMyAnswersSub => 'Everything week by week, read only';

  @override
  String get stepSetupQuestions => 'Set up questions';

  @override
  String get stepMaterials => 'Step materials';

  @override
  String get stepMaterialsShort => 'Materials';

  @override
  String get stepParentMaterials => 'Loving parent materials';

  @override
  String get stepReflections => 'My reflections';

  @override
  String get stepAuthorPrompt => 'Original prompt';

  @override
  String get stepReflectionHint => 'For reflection • original prompt';

  @override
  String get stepMyAnswerHint => 'My answer';

  @override
  String get stepExpandAnswer => 'Expand answer';

  @override
  String get stepGuidedAnswer => 'Guided answer';

  @override
  String get stepUntitled => 'Untitled';

  @override
  String get kitLimitsTitle => 'What is within my power';

  @override
  String get kitLimitsQ1 => 'What happened';

  @override
  String get kitLimitsQ2 => 'What I cannot influence';

  @override
  String get kitLimitsQ3 => 'What I can do today';

  @override
  String get kitLimitsQ4 => 'Who I can turn to';

  @override
  String get kitSupportTitle => 'List of supports';

  @override
  String get kitSupportQ1 => 'Who or what helps me return to clarity';

  @override
  String get kitSupportQ2 => 'What help is hard for me to accept';

  @override
  String get kitSupportQ3 => 'How I will ask for support';

  @override
  String get kitChoiceTitle => 'Letting go of control';

  @override
  String get kitChoiceQ1 => 'What I am trying to control';

  @override
  String get kitChoiceQ2 =>
      'What I am ready to entrust to a Higher Power as I understand it';

  @override
  String get kitChoiceQ3 => 'What step stays with me';

  @override
  String get kitFearTitle => 'Fear inventory';

  @override
  String get kitFearQ1 => 'What I am afraid of';

  @override
  String get kitFearQ2 => 'What I know for sure';

  @override
  String get kitFearQ3 => 'What I am assuming';

  @override
  String get kitFearQ4 => 'What will help me take care of myself';

  @override
  String get kitShareTitle => 'Preparing for a conversation';

  @override
  String get kitShareQ1 => 'Who it is safe to talk to';

  @override
  String get kitShareQ2 => 'What I want to share';

  @override
  String get kitShareQ3 => 'What I am not ready to talk about yet';

  @override
  String get kitShareQ4 =>
      'How I will take care of myself after the conversation';

  @override
  String get kitPatternsTitle => 'Survival trait and its cost';

  @override
  String get kitPatternsQ1 => 'Which trait showed up';

  @override
  String get kitPatternsQ2 => 'How it protected me before';

  @override
  String get kitPatternsQ3 => 'How it gets in the way now';

  @override
  String get kitPatternsQ4 => 'What I want to try instead';

  @override
  String get kitRequestTitle => 'My request for help';

  @override
  String get kitRequestQ1 => 'What is hard for me to handle';

  @override
  String get kitRequestQ2 => 'What I want to ask for';

  @override
  String get kitRequestQ3 => 'How I will notice even a small change';

  @override
  String get kitReadyTitle => 'Readiness list';

  @override
  String get kitReadyQ1 => 'Alias or initials';

  @override
  String get kitReadyQ2 => 'What harm I caused';

  @override
  String get kitReadyQ3 => 'What I am ready for now';

  @override
  String get kitReadyQ4 => 'What to discuss before acting';

  @override
  String get kitSafeTitle => 'Check before making amends';

  @override
  String get kitSafeQ1 => 'What I want to put right';

  @override
  String get kitSafeQ2 => 'Who the contact could harm';

  @override
  String get kitSafeQ3 => 'What safe alternative there is';

  @override
  String get kitSafeQ4 => 'What I will discuss with a fellow first';

  @override
  String get kitPauseTitle => 'Checking in on the spot';

  @override
  String get kitPauseQ1 => 'What is happening with me right now';

  @override
  String get kitPauseQ3 => 'How I reacted';

  @override
  String get kitPauseQ4 => 'Where my responsibility lies';

  @override
  String get kitPauseQ5 => 'What can be put right right now';

  @override
  String get kitReviewTitle => 'Daily inventory';

  @override
  String get kitReviewQ1 => 'What went well today';

  @override
  String get kitReviewQ3 => 'Where I acted out of habit';

  @override
  String get kitReviewQ4 => 'Where I was wrong and what I can admit';

  @override
  String get kitReviewQ5 => 'What should be put right without new harm';

  @override
  String get kitReviewQ6 => 'What I will praise myself for';

  @override
  String get kitReviewQ7 => 'What I will try tomorrow';

  @override
  String get kitThanksTitle => 'Gratitude list';

  @override
  String get kitThanksQ1 => 'What good I noticed';

  @override
  String get kitThanksQ2 => 'Who I am grateful to';

  @override
  String get kitThanksQ3 => 'What I am grateful to myself for';

  @override
  String get kitMorningTitle => 'Morning intention';

  @override
  String get kitMorningQ1 => 'What I feel on waking';

  @override
  String get kitMorningQ2 => 'What I want to pray or reflect on';

  @override
  String get kitMorningQ3 => 'Which principle I will apply today';

  @override
  String get kitCardTitle => 'Support card';

  @override
  String get kitCardQ1 => 'What is important to remember';

  @override
  String get kitCardQ2 => 'My words of support';

  @override
  String get kitCardQ3 => 'Who I can call';

  @override
  String get kitStoryTitle => 'Sharing experience';

  @override
  String get kitStoryQ1 => 'What was hard before';

  @override
  String get kitStoryQ2 => 'What helped me in ACA';

  @override
  String get kitStoryQ3 => 'What changed, with a concrete example';

  @override
  String get kitStoryQ4 => 'What I want to share in the first person';

  @override
  String get kitStoryQ5 => 'What I will keep private';

  @override
  String get kitServiceTitle => 'My service';

  @override
  String get kitServiceQ1 => 'What the group needs';

  @override
  String get kitServiceQ2 => 'What concrete task I can take on';

  @override
  String get kitServiceQ3 => 'How much time and energy I have';

  @override
  String get kitServiceQ4 => 'When I will review the commitment';

  @override
  String get kitServiceQ5 => 'How I will keep my boundaries';

  @override
  String get kitPrincipleTitle => 'Principles in daily life';

  @override
  String get kitPrincipleQ1 => 'Which principle I chose';

  @override
  String get kitPrincipleQ2 => 'Where I applied it today';

  @override
  String get kitPrincipleQ3 => 'What changed';

  @override
  String get kitPrincipleQ4 => 'What I want to repeat';

  @override
  String get prayersTitle => 'Prayers and meditations';

  @override
  String get prayersSerenity => 'Serenity prayer';

  @override
  String get prayersSerenitySub => 'Basic ACA text';

  @override
  String get prayersStepsHead => 'Prayers by step';

  @override
  String get prayersLoadNote =>
      'Load your Big Red Book or Yellow Workbook to open the prayers for steps 3, 5 and 7.';

  @override
  String get prayersSilenceHead => 'Silence and reflection';

  @override
  String get inventoryTitle => 'Inventory • step 10';

  @override
  String get kit12ShareHead => 'How to pass on experience';

  @override
  String get kit12ShareText =>
      'Talk about what helped you personally. You can start with one situation: what happened, which tool you tried and what changed. You do not have to tell your whole family story.';

  @override
  String get kit12GroupHead => 'What you can do for the group';

  @override
  String get kit12GroupText =>
      'Welcome a newcomer, share the schedule, read a text aloud or help set up the room. First ask whether help is wanted. You can pick a small task and agree on a deadline.';

  @override
  String get kit12BoundsHead => 'Where the boundary lies';

  @override
  String get kit12BoundsText =>
      'Ask whether the person wants to hear your experience. Respect a refusal and anonymity, and do not retell other people\'s stories. Service does not mean being available all the time.';

  @override
  String get kit9Note =>
      'If there is a risk of harm, you can postpone the contact. Being on the list does not oblige you to reach out to anyone.';

  @override
  String get kitPracticesHead => 'Original practices';

  @override
  String get kitWorkbookTables => 'Tables from the workbook';

  @override
  String get kitTraits => '14 characteristics';

  @override
  String get kitAmendsList => 'Amends list';

  @override
  String get kitWorkbookQuestions => 'Yellow Workbook questions';

  @override
  String get kitMeetingFormat => 'Sample meeting format';

  @override
  String get kitReadingHead => 'Reading';

  @override
  String kitBookStep(String book, int n) {
    return '$book • step $n';
  }

  @override
  String get kitTwelveSteps => '12 Steps';

  @override
  String get kitsTitle => '12 step tools';

  @override
  String weeksPlanTitle(String label) {
    return 'Week plan • $label';
  }

  @override
  String get weeksShuffle => 'Shuffle';

  @override
  String get weeksShuffledMsg => 'Unanswered questions shuffled';

  @override
  String get weeksInOrder => 'In order';

  @override
  String get weeksQuestionChip => 'Question';

  @override
  String get weeksQuestionText => 'Question text';

  @override
  String get weeksPerWeekTooltip => 'Questions per week';

  @override
  String weeksPerWeekN(int n) {
    return '$n per week';
  }

  @override
  String get weeksPlanHint =>
      'Hold a question to drag it to any week. The arrows move it one position. Its answer moves with the question.';

  @override
  String get weeksPlanEmpty =>
      'No questions yet. Add your own or pick some from the book.';

  @override
  String weeksWeekHeading(int n) {
    return 'Week $n';
  }

  @override
  String get weeksWeekCurrent => ' • current';

  @override
  String get weeksOpen => 'Open';

  @override
  String get weeksHasAnswer => 'Answered';

  @override
  String get weeksNoAnswer => 'No answer';

  @override
  String get weeksUp => 'Up';

  @override
  String get weeksDown => 'Down';

  @override
  String get weeksQuestionMenu => 'Question actions';

  @override
  String get weeksRemoveConfirm =>
      'Remove the question together with its answer?';

  @override
  String weeksToWeek(int n) {
    return 'To week $n';
  }

  @override
  String get weeksToNewWeek => 'To a new week';

  @override
  String get weeksEditText => 'Edit text';

  @override
  String get weeksDropNewWeek => 'Drag a question here to start a new week';

  @override
  String get weeksWeekNote => 'Week summary';

  @override
  String weeksWeekNoteN(int n) {
    return 'Week summary $n';
  }

  @override
  String get weeksCopiedMsg =>
      'Answers copied. Other apps can see the clipboard.';

  @override
  String get weeksCopyAnswers => 'Copy answers';

  @override
  String get weeksParentPrompt =>
      'What does my inner child need right now, and how can I take care of it?';

  @override
  String get parentQ1 =>
      'Where and with whom do I feel safe? What exactly gives me that feeling?';

  @override
  String get parentQ2 => 'What signals in my body tell me that I am not safe?';

  @override
  String get parentQ3 =>
      'What helps me calm down when I am anxious without harming me?';

  @override
  String get parentQ4 =>
      'What place, real or imagined, can I make my refuge? What does it look like?';

  @override
  String get parentQ5 =>
      'What circumstances or people are taking away my sense of safety right now?';

  @override
  String get parentQ6 => 'What one step can I take this week to feel calmer?';

  @override
  String get parentQ7 =>
      'Which inner voices or parts do I notice in myself most often?';

  @override
  String get parentQ8 =>
      'In what situations does the child, the teen or the critic switch on in me?';

  @override
  String get parentQ9 => 'Which part usually makes decisions when I am scared?';

  @override
  String get parentQ10 => 'What is each of these parts trying to do for me?';

  @override
  String get parentQ11 => 'Which part is hardest for me to treat warmly? Why?';

  @override
  String get parentQ12 =>
      'How can I let my parts know that I am ready to listen to them?';

  @override
  String get parentQ13 =>
      'What do I remember about myself as a child: what did I love, what was I afraid of?';

  @override
  String get parentQ14 => 'What did I miss most in childhood?';

  @override
  String get parentQ15 =>
      'In what situations today do I feel small and helpless?';

  @override
  String get parentQ16 =>
      'What would my inner child like to hear from an adult?';

  @override
  String get parentQ17 =>
      'What brings my inner child joy, and how long has it been since I did that?';

  @override
  String get parentQ18 => 'What promise can I make to it and keep this week?';

  @override
  String get parentQ19 => 'What caused protest or anger in me as a teenager?';

  @override
  String get parentQ20 =>
      'How does my inner teen protect me today: with sarcasm, rebellion, withdrawal?';

  @override
  String get parentQ21 => 'What is it trying to keep me safe from?';

  @override
  String get parentQ22 =>
      'Where do I lack the right to choose for myself right now?';

  @override
  String get parentQ23 =>
      'How can I acknowledge its anger without letting it run my actions?';

  @override
  String get parentQ24 =>
      'What do I want to come to an agreement with it about?';

  @override
  String get parentQ25 =>
      'Which phrases of the inner critic do I hear most often?';

  @override
  String get parentQ26 => 'Whose voice or whose words do they remind me of?';

  @override
  String get parentQ27 => 'When does the critic get louder?';

  @override
  String get parentQ28 => 'What is the critic trying to protect me from?';

  @override
  String get parentQ29 => 'What do I feel in my body when I believe its words?';

  @override
  String get parentQ30 =>
      'How can I say the same thing to myself, with respect?';

  @override
  String get parentQ31 =>
      'How do I picture a loving parent: how does it speak, look and act?';

  @override
  String get parentQ32 =>
      'Who in my life treated me that way, and what do I remember of it?';

  @override
  String get parentQ33 =>
      'How do I already care for myself in a parental way today?';

  @override
  String get parentQ34 => 'What stops me from speaking to myself gently?';

  @override
  String get parentQ35 => 'What words of support do I need to hear every day?';

  @override
  String get parentQ36 => 'What action will confirm those words this week?';

  @override
  String get parentQ37 =>
      'In what situations do I say yes when I want to say no?';

  @override
  String get parentQ38 => 'What do I feel when my boundaries are crossed?';

  @override
  String get parentQ39 => 'What am I afraid of when I say no?';

  @override
  String get parentQ40 => 'Which boundary do I need first right now?';

  @override
  String get parentQ41 => 'What words can I use to state it calmly?';

  @override
  String get parentQ42 =>
      'How will I take care of myself if my boundary is not accepted?';

  @override
  String get parentQ43 =>
      'How do I care for sleep, food, rest and movement right now?';

  @override
  String get parentQ44 => 'Which of my needs are most often overlooked?';

  @override
  String get parentQ45 => 'What helps me come back to myself during the day?';

  @override
  String get parentQ46 => 'How do I mark my successes, even small ones?';

  @override
  String get parentQ47 => 'Who can I share what is going on with me?';

  @override
  String get parentQ48 => 'What one habit of care do I want to establish?';

  @override
  String get weeksPlan => 'Week plan';

  @override
  String kitPageTitle(int n) {
    return 'Step $n • tools';
  }

  @override
  String get entryMeetingNote => 'Meeting note';

  @override
  String get practiceRequestTitle => 'From feeling to request';

  @override
  String get practiceParentPathTitle => 'Loving parent journey';

  @override
  String get practiceAmendsTitle => 'Making amends';

  @override
  String get practiceStep4ExTitle => 'Step 4 exercises';

  @override
  String get practiceStep4TablesTitle => 'Step 4 tables';

  @override
  String get practiceReflectionTitle => 'Step reflections';

  @override
  String get practiceReadingThoughtsTitle => 'Thoughts on the reading';

  @override
  String get practiceStepToolsTitle => 'Step tools';

  @override
  String get practicePartTalkTitle => 'Dialogue with a part';

  @override
  String get practiceFullInventoryTitle => 'Workbook inventory';

  @override
  String get parentStageTitle1 => 'A safe place';

  @override
  String get parentStageTitle2 => 'Meeting the inner family';

  @override
  String get parentStageTitle3 => 'Comforting the inner child';

  @override
  String get parentStageTitle4 => 'Supporting the inner teen';

  @override
  String get parentStageTitle5 => 'The Critic\'s voice';

  @override
  String get parentStageTitle6 => 'A parent\'s words and actions';

  @override
  String get parentStageTitle7 => 'My boundaries';

  @override
  String get parentStageTitle8 => 'Daily care';

  @override
  String get practiceTabOverview => 'Overview';

  @override
  String get practiceTabJournal => 'Journal';

  @override
  String get practiceTabCounters => 'Counters';

  @override
  String get practiceCalendarSub => 'Days, feelings and recurring situations';

  @override
  String get practiceSecState => 'How I am';

  @override
  String get practiceSecFamily => 'Inner family';

  @override
  String get practiceSecSupport => 'Support';

  @override
  String get practiceSecParent => 'Loving parent journey';

  @override
  String get practiceSecTools => 'Step tools';

  @override
  String get practiceFeelingsCircle => 'Feelings circle and list';

  @override
  String get practicePartsHint => 'Dialogue from the loving parent';

  @override
  String get practiceSupportPlan => 'My support plan';

  @override
  String get practicePeers => 'Companions';

  @override
  String get practiceNotebookHint =>
      'Meeting notes, tags and thoughts saved as quotes';

  @override
  String get practiceAllSteps => 'All 12 steps';

  @override
  String get practiceAllStepsHint => 'Exercises and texts for every step';

  @override
  String get practiceDailyInventory => 'Daily inventory';

  @override
  String get practiceDailyInventoryHint => 'Step 10 • a short self-check';

  @override
  String get practiceFullInventoryHint => 'Step 10 • questions from your EPUB';

  @override
  String get practiceStep12Service => 'Step 12 • experience and service';

  @override
  String get practiceStep12ServiceHint =>
      'How to share experience and keep boundaries';

  @override
  String get practiceSteps89 => 'Steps 8 and 9';

  @override
  String get parentStageQ1 => 'Where can I breathe out?';

  @override
  String get parentStageQ2 => 'What can I change around me right now?';

  @override
  String get parentStageQ3 => 'Which part of me is speaking right now?';

  @override
  String get parentStageQ4 => 'What is it trying to protect?';

  @override
  String get parentStageQ5 => 'What upset or scared me?';

  @override
  String get parentStageQ6 => 'What did I long to hear from an adult?';

  @override
  String get parentStageQ7 => 'What choice am I missing?';

  @override
  String get parentStageQ8 =>
      'How can I stand up for my decision without attacking?';

  @override
  String get parentStageQ9 => 'Which phrase is sounding inside me?';

  @override
  String get parentStageQ10 =>
      'How can I say the same thing with respect for myself?';

  @override
  String get parentStageQ11 => 'What do I want to say to myself right now?';

  @override
  String get parentStageQ12 => 'What action can confirm these words?';

  @override
  String get parentStageQ13 => 'What am I not willing to agree to?';

  @override
  String get parentStageQ14 => 'My short phrase for saying no';

  @override
  String get parentStageQ15 => 'What helped today?';

  @override
  String get parentStageQ16 => 'What will I repeat tomorrow?';

  @override
  String get historySearchHint => 'Search entries';

  @override
  String get historyChipAll => 'All';

  @override
  String get historyChipCrisis => 'Crisis';

  @override
  String get historyEmpty => 'Your entries will appear here';

  @override
  String get historyNoMatch => 'No matching entries';

  @override
  String get historyRemoved => 'Recently removed';

  @override
  String get historyRemovedSub => 'Bring back an entry removed from the list';

  @override
  String get removedEmpty =>
      'Entries you remove from the list will appear here.';

  @override
  String get removedNoText => 'No text';

  @override
  String get removedRestore => 'Restore';

  @override
  String get removedRestoredMsg => 'Entry restored';

  @override
  String get counterNew => 'New counter';

  @override
  String get counterEdit => 'Edit counter';

  @override
  String get counterNameLabel => 'Label';

  @override
  String get counterNameHint => 'For example, sobriety';

  @override
  String get counterNameError => 'Say what to track';

  @override
  String get counterDateError => 'Enter a date no later than today';

  @override
  String get counterDateLabel => 'Start date';

  @override
  String get counterDateHelper => 'DD.MM.YYYY';

  @override
  String get counterDelete => 'Delete counter';

  @override
  String get counterDeleteConfirm => 'Delete this counter?';

  @override
  String get save => 'Save';

  @override
  String get counterAdd => 'Add a counter';

  @override
  String get counterNote =>
      'Calendar days are counted. On the start date the counter shows 0.';

  @override
  String counterSince(String date) {
    return 'Since $date';
  }

  @override
  String get editOneActionHint => 'One concrete action';

  @override
  String get editAllFeelings => 'All feelings';

  @override
  String get editTags => 'Tags';

  @override
  String get editSituationTags => 'Situation tags';

  @override
  String get editTagsSubNotebook => 'Optional • for searching the notebook';

  @override
  String get editTagsSubReview => 'Optional • for your personal review';

  @override
  String get editOwnTag => 'My own tag';

  @override
  String get editOwnLabel => 'My own tag';

  @override
  String get editTagPrompt => 'Short tag';

  @override
  String get editMyWording => 'My wording';

  @override
  String get editRequestEmpty => 'Pick words or write your own.';

  @override
  String get editRequestNote =>
      'The text stays in the journal. Nothing is sent automatically.';

  @override
  String get editSaveClose => 'Save and close';

  @override
  String get editAppendPast => 'Add to a previous entry';

  @override
  String get editHistoryTitle => 'History';

  @override
  String get editRestoreVersion => 'Restore this version?';

  @override
  String get editVersionHistory => 'Version history';

  @override
  String get editRemoveConfirm =>
      'Remove the entry from the list? Its history is kept.';

  @override
  String get editRemove => 'Remove from list';

  @override
  String get crisisHint1 => 'Briefly: what happened.';

  @override
  String get crisisHint2 => 'Fear, resentment, helplessness, shame, emptiness.';

  @override
  String get crisisHint3 =>
      'What exactly flashed through your mind at that moment.';

  @override
  String get crisisHint4 => 'How self-criticism shows up in this situation.';

  @override
  String get crisisHint5 => 'What support or resource could help right now.';

  @override
  String get crisisHint6 =>
      'A concrete step, phrase or thought to ease the tension.';

  @override
  String get feeling1 => 'Fear';

  @override
  String get feeling2 => 'Resentment';

  @override
  String get feeling3 => 'Helplessness';

  @override
  String get feeling4 => 'Shame';

  @override
  String get feeling5 => 'Emptiness';

  @override
  String get feeling6 => 'Anger';

  @override
  String get feeling7 => 'Anxiety';

  @override
  String get feeling8 => 'Sadness';

  @override
  String get feeling9 => 'Loneliness';

  @override
  String get feeling10 => 'Guilt';

  @override
  String get feeling11 => 'Confusion';

  @override
  String get feeling12 => 'Pain';

  @override
  String get feeling13 => 'Fatigue';

  @override
  String get feeling14 => 'Distrust';

  @override
  String get feeling15 => 'Envy';

  @override
  String get feeling16 => 'Disappointment';

  @override
  String get feeling17 => 'Calm';

  @override
  String get feeling18 => 'Relief';

  @override
  String get feeling19 => 'Joy';

  @override
  String get feeling20 => 'Tenderness';

  @override
  String get feeling21 => 'Pride';

  @override
  String get feeling22 => 'Interest';

  @override
  String get feeling23 => 'Hope';

  @override
  String get feeling24 => 'Gratitude';

  @override
  String get topic1 => 'Criticism';

  @override
  String get topic2 => 'Conflict';

  @override
  String get topic3 => 'Refusal';

  @override
  String get topic4 => 'Loneliness';

  @override
  String get topic5 => 'Haste';

  @override
  String get topic6 => 'Fatigue';

  @override
  String get topic7 => 'Boundaries';

  @override
  String get topic8 => 'Uncertainty';

  @override
  String get topic9 => 'Work';

  @override
  String get topic10 => 'Family';

  @override
  String get topic11 => 'Relationships';

  @override
  String get topic12 => 'Money';

  @override
  String get need1 => 'Safety';

  @override
  String get need2 => 'Rest';

  @override
  String get need3 => 'Acceptance';

  @override
  String get need4 => 'Clarity';

  @override
  String get need5 => 'Closeness';

  @override
  String get need6 => 'Space';

  @override
  String get need7 => 'Respect';

  @override
  String get need8 => 'Support';

  @override
  String get need9 => 'Choice';

  @override
  String get need10 => 'Silence';

  @override
  String get need11 => 'Care';

  @override
  String get need12 => 'Movement';

  @override
  String get requestPhrase1 =>
      'Can you listen to me for five minutes without advice?';

  @override
  String get requestPhrase2 => 'Can we agree on a time to talk?';

  @override
  String get requestPhrase3 =>
      'I need a pause. Let\'s come back to this later.';

  @override
  String get requestPhrase4 => 'Can you just stay with me?';

  @override
  String requestTextFeel(String v) {
    return 'Right now I feel: $v.';
  }

  @override
  String requestTextNeed(String v) {
    return 'What matters to me: $v.';
  }

  @override
  String get calendarTitle => 'My observations';

  @override
  String get month1 => 'January';

  @override
  String get month2 => 'February';

  @override
  String get month3 => 'March';

  @override
  String get month4 => 'April';

  @override
  String get month5 => 'May';

  @override
  String get month6 => 'June';

  @override
  String get month7 => 'July';

  @override
  String get month8 => 'August';

  @override
  String get month9 => 'September';

  @override
  String get month10 => 'October';

  @override
  String get month11 => 'November';

  @override
  String get month12 => 'December';

  @override
  String get calendarPrevMonth => 'Previous month';

  @override
  String get calendarNextMonth => 'Next month';

  @override
  String get calendarReport => 'For the month';

  @override
  String calendarDaySemantics(String date, int n) {
    return '$date, entries: $n';
  }

  @override
  String get calendarDotsTitle => 'What the dots mean';

  @override
  String get calendarDotsNote =>
      'Up to three feeling groups per day. A plain dot means an entry without a recognised group.';

  @override
  String get calendarToday => 'To today';

  @override
  String get calendarDayEmpty => 'No entries for this day.';

  @override
  String get calendarMarkFeelings => 'Mark feelings';

  @override
  String calendarStats(int entries, int days) {
    return 'Entries: $entries • days: $days';
  }

  @override
  String get calendarReportNote =>
      'Only the words and tags you entered are counted, once per entry. This is not a judgement or a conclusion about causes. Tap a row to see examples.';

  @override
  String get calendarSituations => 'Situations and triggers';

  @override
  String get calendarSituationsEmpty =>
      'Add tags in a crisis entry, the self-check or the Critic journal.';

  @override
  String get calendarFeelingsEmpty => 'Fill in “My feelings” to see a summary.';

  @override
  String calendarCountOf(int n, int total) {
    return '$n of $total';
  }

  @override
  String get fieldWhatINeed => 'What I need';

  @override
  String get fieldWhatICanAskFor => 'What I can ask for';

  @override
  String get fieldKidAfraid => 'What am I afraid of?';

  @override
  String get fieldKidHear => 'What do I want to hear?';

  @override
  String get fieldKidCare => 'How will I take care of myself?';

  @override
  String get fieldTeenFreedom => 'Where do I need freedom?';

  @override
  String get fieldTeenBoundary => 'Which boundary do I need to set?';

  @override
  String get fieldTeenAlly => 'Who is on my side?';

  @override
  String get fieldLoveWords => 'Kind words to myself';

  @override
  String get fieldLoveAction => 'One action for today';

  @override
  String get fieldCriticWhat => 'What happened';

  @override
  String get fieldCriticSaid => 'What the Inner Critic said';

  @override
  String get fieldCriticFacts => 'What I know for sure, without judgements';

  @override
  String get fieldCriticParent => 'How the Loving Parent would answer';

  @override
  String get fieldCriticNext => 'My next step';

  @override
  String get fieldNeedNow => 'What I need right now';

  @override
  String get fieldAskFor => 'What I want to ask for';

  @override
  String get fieldHurtWho => 'Who';

  @override
  String get fieldHurtConsequences => 'Consequences';

  @override
  String get fieldHurtNeeded => 'What I needed';

  @override
  String get fieldHurtBounds => 'My boundaries';

  @override
  String get fieldAmendsTo => 'To whom';

  @override
  String get fieldAmendsHarm => 'What harm I caused';

  @override
  String get fieldAmendsReady => 'Willingness';

  @override
  String get fieldAmendsRisks => 'Risks to me and others';

  @override
  String get fieldAmendsSafe => 'A safe way, or no contact';

  @override
  String get fieldAmendsDone => 'What was done';

  @override
  String get fieldAmendsResult => 'Result';

  @override
  String get fieldPersonAlias => 'Alias';

  @override
  String get fieldPersonGen => 'Generation';

  @override
  String get fieldPersonRole => 'Role';

  @override
  String get fieldPersonPatterns => 'Repeating patterns';

  @override
  String get fieldPersonStrengths => 'Strengths';

  @override
  String get fieldPersonNotes => 'Observations';

  @override
  String get fieldEdgeKin => 'Relationship';

  @override
  String get fieldEdgeContact => 'Closeness, conflict, contact';

  @override
  String get fieldGroup => 'Group';

  @override
  String get fieldSupportNotice => 'How I notice things are hard';

  @override
  String get fieldSupportGround => 'What helps me come back to the present';

  @override
  String get fieldSupportSafe => 'Where I can go to be safe';

  @override
  String get fieldSupportWords => 'What words I need to hear';

  @override
  String get fieldSupportStep => 'My next small step';

  @override
  String get fieldPeerName => 'Name or alias';

  @override
  String get fieldPeerPhone => 'Phone';

  @override
  String get fieldPeerWhen => 'When to reach out';

  @override
  String get fieldPeerAsk => 'What I can ask for';

  @override
  String get editAction => 'Edit';

  @override
  String get exportAction => 'Export';

  @override
  String get deleteAction => 'Delete';

  @override
  String get backAction => 'Back';

  @override
  String get nextAction => 'Next';

  @override
  String get feelSelectHint =>
      'Tick feelings — they will appear in large letters at the top and be saved.';

  @override
  String get feelOwn => 'My own feeling';

  @override
  String feelDetails(String name) {
    return '$name: details';
  }

  @override
  String get feelChosen => 'Selected feelings';

  @override
  String get feelClear => 'Clear selected';

  @override
  String get feelTabWheel => 'Wheel';

  @override
  String get feelTabBranches => 'Branches';

  @override
  String get feelTabSearch => 'Search';

  @override
  String get feelWheelHint => 'Tap a petal to open its feelings.';

  @override
  String get feelSearchHint => 'Find a feeling';

  @override
  String get feelNoMatches => 'No matches';

  @override
  String get feelTip =>
      'These are hints, not a rating. You can feel several things at once.';

  @override
  String get feelCompose => 'Find a need and a request';

  @override
  String feelAddToEntry(int n) {
    return 'Add to entry • $n';
  }

  @override
  String get feelFamilyDislike => 'Dislike';

  @override
  String get feelFamilyCalm => 'Peace';

  @override
  String get feelFamilyWarmth => 'Warmth';

  @override
  String get feelW1 => 'Wariness';

  @override
  String get feelW2 => 'Worry';

  @override
  String get feelW3 => 'Fright';

  @override
  String get feelW4 => 'Terror';

  @override
  String get feelW5 => 'Panic';

  @override
  String get feelW6 => 'Dissatisfaction';

  @override
  String get feelW7 => 'Annoyance';

  @override
  String get feelW8 => 'Irritation';

  @override
  String get feelW9 => 'Indignation';

  @override
  String get feelW10 => 'Fury';

  @override
  String get feelW11 => 'Rage';

  @override
  String get feelW12 => 'Regret';

  @override
  String get feelW13 => 'Sorrow';

  @override
  String get feelW14 => 'Longing';

  @override
  String get feelW15 => 'Grief';

  @override
  String get feelW16 => 'Awkwardness';

  @override
  String get feelW17 => 'Embarrassment';

  @override
  String get feelW18 => 'Bewilderment';

  @override
  String get feelW19 => 'Vulnerability';

  @override
  String get feelW20 => 'Remorse';

  @override
  String get feelW21 => 'Humiliation';

  @override
  String get feelW22 => 'Shame at myself';

  @override
  String get feelW23 => 'Tension';

  @override
  String get feelW24 => 'Doubt';

  @override
  String get feelW25 => 'Detachment';

  @override
  String get feelW26 => 'Exasperation';

  @override
  String get feelW27 => 'Rejection';

  @override
  String get feelW28 => 'Distaste';

  @override
  String get feelW29 => 'Disgust';

  @override
  String get feelW30 => 'Serenity';

  @override
  String get feelW31 => 'Relaxation';

  @override
  String get feelW32 => 'Safety';

  @override
  String get feelW33 => 'Confidence';

  @override
  String get feelW34 => 'Acceptance';

  @override
  String get feelW35 => 'Tranquillity';

  @override
  String get feelW36 => 'Fondness';

  @override
  String get feelW37 => 'Trust';

  @override
  String get feelW38 => 'Compassion';

  @override
  String get feelW39 => 'Closeness';

  @override
  String get feelW40 => 'Appreciation';

  @override
  String get feelW41 => 'Love';

  @override
  String get feelW42 => 'Pleasure';

  @override
  String get feelW43 => 'Uplift';

  @override
  String get feelW44 => 'Inspiration';

  @override
  String get feelW45 => 'Delight';

  @override
  String get feelW46 => 'Elation';

  @override
  String get feelX1 => 'Numbness';

  @override
  String get feelX2 => 'Hollowed out';

  @override
  String get feelX3 => 'I don\'t know what I feel';

  @override
  String get noteWriteFirst => 'Write the thought first';

  @override
  String get noteQuoteRemoved => 'Removed from “My quotes”';

  @override
  String notePlace(String date) {
    return 'Groups • $date';
  }

  @override
  String get noteQuoteAdd => 'Add to quotes';

  @override
  String get noteQuoteAddedBtn => 'In quotes';

  @override
  String get noteNew => 'New note';

  @override
  String get noteSearchHint => 'Search notes and tags';

  @override
  String get noteEmpty =>
      'Meeting notes will appear here. Tap “New note” to write down a thought.';

  @override
  String get noteFooter =>
      'Notes are stored only on this device. You can add to them or remove them. The star moves a thought to “My quotes”.';

  @override
  String get tagStep => 'Step';

  @override
  String get tagTradition => 'Tradition';

  @override
  String get tagExperience => 'Experience';

  @override
  String get tagFeelings => 'Feelings';

  @override
  String get tagQuestion => 'Question';

  @override
  String get tagGratitude => 'Gratitude';

  @override
  String get tagService => 'Service';

  @override
  String get tagSponsor => 'Sponsor';

  @override
  String get traitsTitle => '14 traits';

  @override
  String get traitsIntro =>
      'App-authored prompts for reflection, not an official translation. The full list is available on the official ACA website.';

  @override
  String traitsFlip(String v) {
    return 'Flip side: $v';
  }

  @override
  String traitsOther(String v) {
    return 'The other list: $v';
  }

  @override
  String get famOpenMap => 'Open the map and links';

  @override
  String get famPersonTitle => 'Person';

  @override
  String get famIntro =>
      'Use aliases. Generation: 0 for yourself, 1 for parents, 2 for grandparents, −1 for children.';

  @override
  String get famNoName => 'No name';

  @override
  String get famAdd => 'Add a person';

  @override
  String get famFilter => 'Filter by family pattern';

  @override
  String famGeneration(int n) {
    return 'Generation $n';
  }

  @override
  String get famLinkTwo => 'Link two people';

  @override
  String get famWho => 'Who?';

  @override
  String get famWithWhom => 'With whom?';

  @override
  String get famEdgeTitle => 'Link';

  @override
  String get invAll => 'All situations and the table';

  @override
  String get invNew => 'New situation';

  @override
  String get invTable => 'Table';

  @override
  String get invAddColumn => 'Add a column';

  @override
  String get invColumnName => 'Name';

  @override
  String get invRowTitle => 'Inventory';

  @override
  String get invPageTitle => 'Step 4 • resentments';

  @override
  String get amendQuickIntro =>
      'If there is a risk of harm, you can postpone the contact.';

  @override
  String get amendList => 'The list and picking a name';

  @override
  String get amendIntro =>
      'This is not a demand to contact the person. If there is a risk of harm, you can postpone the action and discuss alternatives.';

  @override
  String get amendFresh => 'From a clean slate';

  @override
  String get amendOnlyName => 'Pick just a name';

  @override
  String get amendNoBlame => 'Without carrying the resentment over';

  @override
  String get wbTitle => 'Step 4 • exercises';

  @override
  String get wbOpenInBook => 'Open in the workbook';

  @override
  String wbFillTable(int n) {
    return 'Fill in table $n';
  }

  @override
  String get wbMyEntries => 'My notes';

  @override
  String get fieldWhatINoticed => 'What I noticed';

  @override
  String get fieldTryToday => 'What I will try today';

  @override
  String get pathIntro =>
      'An app-authored route for your own work, not the text or a translation of an ACA book. You can pick any practice, pause or come back later.';

  @override
  String get pathOpenGuide => 'Open my guide';

  @override
  String get pathImportGuide => 'Import the guide • EPUB';

  @override
  String get pathGuideQuestions => 'Questions from the guide chapters';

  @override
  String get pathGuideQuestionsSub =>
      'Off — app-authored topics. Answers for both options are kept separately and survive switching.';

  @override
  String get pathWorksheets => 'ACA worksheets and audio';

  @override
  String get pathWorksheetsSub => 'Official extra materials in English';

  @override
  String dayTitle(String date) {
    return 'Reading • $date';
  }

  @override
  String get dayLoadError =>
      'Could not load the reading for this date. Check your connection or open the channel.';

  @override
  String dayChannelPost(String published) {
    return '“Vesna” group • $published';
  }

  @override
  String get dayMyThoughts => 'My thoughts';

  @override
  String get dayRefresh => 'Refresh from t.me';

  @override
  String get dayOpenChannel => 'View posts in the channel';

  @override
  String get dayOfficial => 'Official ACA daily reading • English';

  @override
  String get supCall112 => 'Call 112';

  @override
  String get supBadNumber => 'Check the number in the contact card';

  @override
  String get supNoApp =>
      'No suitable app found. You can copy the number from the card.';

  @override
  String get supPeerTitle => 'Support contact';

  @override
  String get supPeerIntro =>
      'Add only contacts who agreed. The data stays on this device and is not included in backups.';

  @override
  String get supDraftTitle => 'SMS draft • check the text';

  @override
  String get supFallbackContact => 'Contact';

  @override
  String get supEditContact => 'Edit contact';

  @override
  String get supDial => 'Call';

  @override
  String get supSms => 'SMS draft';

  @override
  String get supAddContact => 'Add contact';

  @override
  String get supPeersIntro =>
      'Only on this device. Calling and sending a message require your action in a calling or messaging app.';

  @override
  String get supEmptyHint =>
      'If it feels right, notice the ground under your feet. Name three things you can see. What might help right now?';

  @override
  String get supPlanCreate => 'Create a support plan';

  @override
  String get supPlanEdit => 'Edit the support plan';

  @override
  String get supFooter =>
      'If life or health is at risk, call 112. The button opens the phone app; the app itself does not call for help.';

  @override
  String get tmrSilentVibrate => 'Silent • vibration when time is up.';

  @override
  String get tmrSilent => 'Silent, no vibration.';

  @override
  String tmrSeconds(int n) {
    return '$n s';
  }

  @override
  String tmrMinutes(int n) {
    return '$n min';
  }

  @override
  String get tmrTimeUp => 'Time\'s up';

  @override
  String tmrRemaining(int n) {
    return 'No more than $n seconds left';
  }

  @override
  String get tmrMinuteSilence => 'Minute of silence';

  @override
  String tmrSharing(int n) {
    return 'Sharing $n';
  }

  @override
  String get tmrTimeToShare => 'Time to share';

  @override
  String get tmrPause => 'Pause';

  @override
  String get tmrAgain => 'Again';

  @override
  String get tmrResume => 'Resume';

  @override
  String get tmrStart => 'Start';

  @override
  String get tmrNextSpeaker => 'Next speaker';

  @override
  String get tmrReset => 'Reset';

  @override
  String get tmrBubble => 'Floating bubble';

  @override
  String get tmrBubbleBoth => 'In the app and over other apps';

  @override
  String get tmrBubbleAllow => 'In the app • allow display over other apps';

  @override
  String get tmrBubbleInApp =>
      'In the app • stays after leaving the timer screen';

  @override
  String get tmrVibrate => 'Vibrate at the end';

  @override
  String get tmrVibrateSub => 'Only on this device, no sound';

  @override
  String get tmrBubbleControls => 'Bubble controls';

  @override
  String get tmrBubbleControlsSub =>
      'One tap pauses the timer, another resumes it. A double tap resets the time and moves to the next speaker. A long press opens the timer.';

  @override
  String get tmrOverlay => 'Allow display over other apps';

  @override
  String get tmrOverlaySub => 'Needed so the bubble is visible outside the app';

  @override
  String get tmrNotify => 'Notifications';

  @override
  String get tmrNotifySub =>
      'Countdown and a “Time\'s up” signal in the notification shade, silent';

  @override
  String get tmrDesktopNote =>
      'System notifications and the floating bubble are available on Android. The in-app bubble works everywhere.';

  @override
  String get prepIntro =>
      'Tick only the paragraphs you need. Nothing is sent. The selection lasts until you close this screen.';

  @override
  String get prepEmpty => 'There are no answers to choose from yet.';

  @override
  String get prepReadingTitle => 'For reading';

  @override
  String prepReadChosen(int n) {
    return 'Read selected • $n';
  }

  @override
  String get tmrNotifyDenied => 'Allow notifications in Android settings';

  @override
  String get tmrSemPause => 'Tap to pause.';

  @override
  String get tmrSemResume => 'Tap to resume.';

  @override
  String tmrSemantics(String label, int speaker, String state) {
    return 'Timer $label, speaker $speaker. $state A double tap resets the time and moves to the next speaker. A long press opens the timer.';
  }

  @override
  String get preSpeakerTitle => 'Speaker meeting preamble';

  @override
  String get preHintSpeaker =>
      'A template for the host of a speaker meeting, not an official fellowship text. You can add your own version in the Preambles section.';

  @override
  String get preSpeakerBadge => 'Speaker meeting';

  @override
  String get preFallback => 'Preamble';

  @override
  String get preSourceDocx => 'from DOCX';

  @override
  String get preSourceOdt => 'from ODT';

  @override
  String get preSourceClipboard => 'from the clipboard';

  @override
  String get preSourceOwn => 'own';

  @override
  String get preTileSpeaker => 'My speaker preamble';

  @override
  String get preTileOwn => 'My own';

  @override
  String get preExportNotFound => 'Preamble not found';

  @override
  String get preExportSaved => 'Preamble saved';

  @override
  String get preExportFailed => 'Preamble not saved';

  @override
  String get preNoneYet => 'You have no preambles of your own yet';

  @override
  String get preChooseExport => 'Which preamble should be exported?';

  @override
  String get preDeleteConfirm => 'Delete the preamble?';

  @override
  String get preDeleted => 'Preamble deleted';

  @override
  String get preEmptyReader => 'The preamble text is empty so far. Tap “Edit”.';

  @override
  String get preNewSpeakerTitle => 'New speaker preamble';

  @override
  String get preNewOwnTitle => 'New preamble';

  @override
  String get preEditTitle => 'Edit preamble';

  @override
  String get preNeedText => 'Add the preamble text';

  @override
  String get preDefaultSpeakerTitle => 'My speaker preamble';

  @override
  String get preDefaultOwnTitle => 'My preamble';

  @override
  String get preSpeakerEditorNote => 'Speaker preamble • for a speaker meeting';

  @override
  String get preTitleLabel => 'Title';

  @override
  String get preTitleHint => 'For example, our group preamble';

  @override
  String get preTextLabel => 'Preamble text';

  @override
  String get preTextHint => 'One paragraph per line';

  @override
  String get preDeleteBtn => 'Delete preamble';

  @override
  String get preAddSpeakerTitle => 'My own speaker preamble';

  @override
  String get preAddOwnTitle => 'My own preamble';

  @override
  String get preErrReadDoc => 'Could not read the document';

  @override
  String get preWhereFrom => 'Where to take the text from';

  @override
  String get preFromFile => 'From a DOCX or ODT file';

  @override
  String get preFromFileSub =>
      'The document text becomes the preamble paragraphs';

  @override
  String get preFromClipboard => 'From the clipboard';

  @override
  String get preFromClipboardSub => 'Paste the copied text';

  @override
  String get preWrite => 'Write the text';

  @override
  String get preWriteSub => 'An empty preamble from scratch';

  @override
  String get preStorageNote =>
      'Files are read on the device. The preamble is stored only in the encrypted journal and is included in backups.';

  @override
  String get preErrType => 'Only DOCX and ODT files are supported';

  @override
  String get preErrTooLarge => 'The file is larger than 5 MB';

  @override
  String get preErrNoText => 'No text found in the document';

  @override
  String get preErrClipboardEmpty => 'There is no text on the clipboard';

  @override
  String get preErrOpenFile => 'Could not open the file';

  @override
  String get preErrArchiveBig => 'The archive is too large';

  @override
  String get preErrOpenDoc => 'Could not open the document';

  @override
  String get preErrTextBig => 'The document text is too long';

  @override
  String get grTraditions => '12 Traditions';

  @override
  String get grPromises => '12 Promises';

  @override
  String get grSolution => 'The Solution • loving parent';

  @override
  String get grFlipLaundry => 'The flip side';

  @override
  String get grOtherList => 'The other list';

  @override
  String get grFlipOther => 'Flip side of the other list';

  @override
  String get grFormat => 'Official preamble';

  @override
  String get grPairs => '14 traits in pairs';

  @override
  String get grPairsSub =>
      'A trait and its flip side. You can open the second pair.';

  @override
  String get grBuilder => 'Reading builder';

  @override
  String get grBuilderSub => 'Choose the versions for each number';

  @override
  String get grMyList => 'My list';

  @override
  String get grReadChosen => 'Read the selection';

  @override
  String get grTraitHints => 'App-authored prompts';

  @override
  String get grSummaryTable => 'Comparison table on the RKO site';

  @override
  String get grReadingNow => 'Reading now';

  @override
  String get grHidePair => 'Hide the second pair';

  @override
  String get grShowPair => 'Show the second pair';

  @override
  String get grWholeList => 'Whole list';

  @override
  String get grOneByOne => 'One by one';

  @override
  String get grToStart => 'To the start';

  @override
  String get grNoPrev => 'No previous text';

  @override
  String get grNoNext => 'No next text';

  @override
  String get grPrevText => 'Previous text';

  @override
  String get grNextText => 'Next text';

  @override
  String get grPrevItem => 'Previous item';

  @override
  String get grNextItem => 'Next item';

  @override
  String grSource(String title) {
    return 'RKO (RU) • $title';
  }

  @override
  String get qrHead => 'Move to another device';

  @override
  String get qrSummary =>
      'The simplest way: one device shows a changing QR code, the other films it with the camera. No internet or Wi‑Fi needed.';

  @override
  String get helpQrHowTitle => 'How it works';

  @override
  String get helpQrHowText =>
      'On the device you are moving entries from, tap “Send by QR code” and “Show code”. On the other, tap “Receive by QR code” and point the camera at the first screen. The code changes several times a second — hold the camera still until the bar fills up. To have the same data on both devices, repeat in the other direction.';

  @override
  String get helpQrPinTitle => 'Why a PIN';

  @override
  String get helpQrPinText =>
      'The data in the QR code is encrypted. It can only be opened with the 6-digit PIN shown on the sender’s screen. Type it on the second device. If someone photographs the code, they cannot read it without the PIN.';

  @override
  String get helpQrBooksTitle => 'EPUB books';

  @override
  String get helpQrBooksText =>
      'By default only your entries are moved — that is quick, usually a few seconds. You can add books with the switch and pick which ones. Books are large: each megabyte takes about a minute of showing the code.';

  @override
  String get qrSendTitle => 'Send by QR code';

  @override
  String get qrSendSub => 'Show the code on this device';

  @override
  String get qrReceiveTitle => 'Receive by QR code';

  @override
  String get qrReceiveSub => 'Film the code with this device’s camera';

  @override
  String get qrNoCamera =>
      'This device has no scanner. Receive data on a phone or tablet.';

  @override
  String get settingsAdvancedTitle => 'For advanced users';

  @override
  String get qrSendIntro =>
      'Your entries will be encrypted. On the second device open “Receive by QR code”.';

  @override
  String get qrBooksTitle => 'Add EPUB books';

  @override
  String get qrBooksSub => 'Pick books below. The transfer will take longer.';

  @override
  String get qrBooksNone => 'No loaded books';

  @override
  String get qrBooksSlow =>
      'That is a lot: the transfer will take several minutes. Keep both screens on.';

  @override
  String get qrShowCode => 'Show code';

  @override
  String get qrPreparing => 'Encrypting…';

  @override
  String get qrPrepareFailed => 'Could not prepare the data.';

  @override
  String get qrSendShowHint =>
      'Point the second device’s camera at this code and hold until its bar fills up.';

  @override
  String get qrPinLabel => 'PIN for the second device';

  @override
  String get qrStop => 'Stop';

  @override
  String get qrReceiveIntro =>
      'Point the camera at the code on the other device. Frames can be caught in any order.';

  @override
  String get qrWaiting => 'Looking for the code…';

  @override
  String get qrEnterPin => 'Enter PIN';

  @override
  String get qrAskPin => 'PIN from the sender’s screen';

  @override
  String get qrWrongPin =>
      'The PIN did not match. Check the digits and try again.';

  @override
  String get qrDone =>
      'Done. The entries were merged with the ones already on this device.';

  @override
  String qrFrameInfo(int i, int n, int s) {
    return 'Frame $i of $n • full loop ≈ $s s';
  }

  @override
  String qrProgress(int got, int n) {
    return 'Received $got of $n';
  }

  @override
  String qrReceived(int n) {
    return 'Entries received: $n';
  }

  @override
  String qrSizeKb(int n) {
    return '$n KB';
  }

  @override
  String qrSizeMb(String n) {
    return '$n MB';
  }

  @override
  String get updateTitle => 'Updates';

  @override
  String updateTileSub(String version) {
    return 'Installed version $version';
  }

  @override
  String updateAvailable(String version) {
    return 'Version $version is available';
  }

  @override
  String updateUpToDate(String version) {
    return 'You have the latest version $version';
  }

  @override
  String updateLastChecked(String date) {
    return 'Checked: $date';
  }

  @override
  String get updateNeverChecked => 'Not checked yet';

  @override
  String updateDownloading(int percent) {
    return 'Downloading: $percent%';
  }

  @override
  String updateInstall(String version) {
    return 'Download and install $version';
  }

  @override
  String get updateWhatsNew => 'What\'s new';

  @override
  String get updateOpenPage => 'Open the release page on GitHub';

  @override
  String get updateNoneFound => 'No new versions.';

  @override
  String get updateCheckFailed =>
      'Could not check: GitHub is unreachable. Try again later.';

  @override
  String get updateChecking => 'Checking…';

  @override
  String get updateCheckNow => 'Check now';

  @override
  String get updateAutoTitle => 'Check for updates automatically';

  @override
  String get updateAutoSub => 'Once a day when the app opens';

  @override
  String get updateHelp =>
      'The app only asks GitHub for the latest version number; your entries are never sent anywhere. The file is downloaded from the official releases page and checked by size and checksum, then Android asks you to confirm the install. Your entries are kept: the new version installs over the old one.';

  @override
  String updateCardText(String version) {
    return 'Version $version is installed now. Updating keeps all your entries.';
  }

  @override
  String get updateLater => 'Skip';

  @override
  String get updateAction => 'Update';

  @override
  String get updateNoApk =>
      'This release has no Android file. Opening the release page.';

  @override
  String get updateAllowInstall =>
      'Allow installs from this app, then come back and tap again.';

  @override
  String get updateBadFile =>
      'The file is damaged or replaced: the checksum did not match. Install cancelled.';

  @override
  String get updateDownloadFailed =>
      'Could not download the update. Check your connection and try again.';

  @override
  String get updateConflict =>
      'Android cannot update: the installed version is signed with a different key (for example, a test build). Download the file from the release page and install it manually.';

  @override
  String get updateAborted => 'Install cancelled.';

  @override
  String updateInstallFailed(String message) {
    return 'Install failed. $message';
  }

  @override
  String get hostStageOpenTitle => 'Opening';

  @override
  String get hostStageOpenHint =>
      'Welcome, phones, the meeting purpose, a minute of silence';

  @override
  String get hostStageReadingsTitle => 'Readings';

  @override
  String get hostStageReadingsHint => 'Who to ask to read';

  @override
  String get hostStageRulesTitle => 'Newcomers and ground rules';

  @override
  String get hostStageRulesHint =>
      'Welcoming newcomers, anonymity, no cross talk';

  @override
  String get hostStageSharingTitle => 'Sharing';

  @override
  String get hostStageSharingHint => 'The meeting topic and the sharing order';

  @override
  String get hostStageTraditionTitle => 'The Seventh Tradition';

  @override
  String get hostStageTraditionHint =>
      'The basket and reading the 12 Traditions';

  @override
  String get hostStageAnnouncementsTitle => 'Announcements';

  @override
  String get hostStageAnnouncementsHint => 'Secretary, treasurer, intergroup';

  @override
  String get hostStageClosingTitle => 'Closing';

  @override
  String get hostStageClosingHint => 'The Promises and the closing prayer';

  @override
  String get hostClosingPrayer => 'Closing prayer';

  @override
  String get hostPreambleOfficial => 'Official';

  @override
  String get hostPreambleSpeaker => 'Speaker';

  @override
  String get hostPreambleCustom => 'Custom preamble';

  @override
  String get hostModeTitle => 'Run a meeting';

  @override
  String get hostModeSub =>
      'The stages of the official format: host scripts and a timer';

  @override
  String get hostPreambleCardTitle => 'Meeting preamble';

  @override
  String get hostOfficialHint =>
      'The host script on each stage opens at the right place in the official format.';

  @override
  String get hostPreambleHint =>
      'The “Preamble” button on each stage opens the selected text in full.';

  @override
  String get hostShareTimeTitle => 'Sharing time';

  @override
  String get hostTimerRunningNote =>
      'The timer is running. You can pick another time when it stops.';

  @override
  String get hostTimerStartNote =>
      'The “Timer” button on the sharing stage starts the countdown from this time.';

  @override
  String hostProgress(int done, int total) {
    return 'Completed $done of $total';
  }

  @override
  String get hostResetMarks => 'Reset marks';

  @override
  String get hostMarksPublicNote => 'Marks last until you leave this screen.';

  @override
  String get hostMarksSavedNote => 'Marks are kept for 6 hours.';

  @override
  String get hostMarkDone => 'Mark as done';

  @override
  String get hostMarkUndone => 'Mark as not done';

  @override
  String get hostHostText => 'Host script';

  @override
  String get hostAllDone => 'All stages completed.';

  @override
  String get hostAllDoneNote => 'Keep coming back! It works!';

  @override
  String get hostTemplatesTitle => 'Group templates';

  @override
  String get hostTemplatesIntro =>
      'A template keeps the preamble and the sharing time for one group. Apply it before the meeting and the choices fill in at once.';

  @override
  String get hostTemplateNew => 'New template';

  @override
  String get hostTemplateEdit => 'Edit template';

  @override
  String get hostTemplatesEmpty =>
      'No templates yet. Create the first one, for example for a Tuesday meeting.';

  @override
  String get hostTemplateApply => 'Apply';

  @override
  String hostTemplateDeleteConfirm(String name) {
    return 'Delete the template “$name”?';
  }

  @override
  String get hostTemplatesNote =>
      'Templates are stored encrypted on the device and are included in backups. They are hidden while the app is locked.';

  @override
  String get hostTemplateNameRequired => 'Enter a group name';

  @override
  String get hostTemplateNameLabel => 'Group name';

  @override
  String get hostTemplateNameHint => 'For example, “Tuesday” or “Speaker”';

  @override
  String get hostTemplateEditorNote =>
      'The template fills in the selected preamble and timer time when you apply it in host mode.';

  @override
  String hostTemplateTooltip(String name) {
    return 'Template: $name';
  }

  @override
  String hostTemplateApplied(String name) {
    return 'Template “$name” applied';
  }

  @override
  String hostTemplateAppliedRunning(String name) {
    return 'Template “$name”: the preamble is selected, the timer is already running';
  }

  @override
  String get meetingNoPermission =>
      'Allow notifications in Android settings. The meeting was saved without a reminder.';

  @override
  String get meetingReminderFailed =>
      'The meeting was saved, but the reminder could not be turned on. Try again.';

  @override
  String get meetingWhenNow => 'happening now';

  @override
  String meetingTodayAt(String time) {
    return 'today at $time';
  }

  @override
  String meetingTomorrowAt(String time) {
    return 'tomorrow at $time';
  }

  @override
  String meetingWeekdayAt(String day, String time) {
    return '$day at $time';
  }

  @override
  String meetingDateAt(String date, String time) {
    return '$date at $time';
  }

  @override
  String get meetingSummaryEmpty => 'Add your group\'s day, time and link';

  @override
  String meetingSummaryNext(String when, String title) {
    return 'Nearest: $when • $title';
  }

  @override
  String get meetingReminderOn => 'Reminder is on';

  @override
  String get meetingLead1h => '1 hour';

  @override
  String meetingLeadMinutes(int n) {
    return '$n minutes';
  }

  @override
  String get meetingPlanTitle => 'My meetings';

  @override
  String get meetingNewTitle => 'New meeting';

  @override
  String get meetingEditTitle => 'Meeting';

  @override
  String get meetingNextTitle => 'Next meeting';

  @override
  String get meetingHappening => 'Happening now';

  @override
  String get meetingOpenLink => 'Open link';

  @override
  String get meetingInfoReminders =>
      'The schedule is stored only on this device and is included in backups. Meeting reminders arrive on Android.';

  @override
  String get meetingInfoNoReminders =>
      'The schedule is stored only on this device and is included in backups. This platform has no system reminders.';

  @override
  String get meetingInfo =>
      'The schedule is stored only on this device and is included in backups.';

  @override
  String get meetingAdd => 'Add a meeting';

  @override
  String get meetingEmptyTitle => 'No meetings yet';

  @override
  String get meetingEmptyBody =>
      'Add your group: the day of the week, the time and a place or link. The next meeting will show up here, and on Android a reminder arrives before it starts.';

  @override
  String get meetingAll => 'All meetings';

  @override
  String meetingReminderSem(String lead) {
    return 'Reminder $lead before';
  }

  @override
  String get meetingStartTime => 'Start time';

  @override
  String get meetingTitleRequired => 'Enter a meeting name';

  @override
  String get meetingDeleteConfirm => 'Delete the meeting from the schedule?';

  @override
  String get meetingDeleted => 'Meeting deleted';

  @override
  String get meetingEditorNoReminders =>
      'The schedule is stored only on this device. System meeting reminders are available on Android.';

  @override
  String get meetingTitleLabel => 'Name';

  @override
  String get meetingTitleHint => 'For example, “Evening group”';

  @override
  String get meetingWeekdayHead => 'Day of the week';

  @override
  String get meetingPlaceLabel => 'Place or link';

  @override
  String get meetingPlaceHint => 'Address or https://…';

  @override
  String get meetingNoteHint => 'Passcode, phone, what to bring';

  @override
  String get meetingRemind => 'Remind me about the meeting';

  @override
  String meetingLeadBefore(String lead) {
    return '$lead before start';
  }

  @override
  String meetingLeadChip(String lead) {
    return '$lead before';
  }

  @override
  String get meetingRemindAndroidOnly =>
      'The reminder for this meeting is set on Android; it will not fire on this device.';

  @override
  String get meetingSaving => 'Saving…';

  @override
  String get meetingSave => 'Save meeting';

  @override
  String get meetingDelete => 'Delete meeting';

  @override
  String get eveningTitle => 'Day summary';

  @override
  String get eveningWhenHead => 'When to show';

  @override
  String get eveningShowOnHome => 'Show on home';

  @override
  String get eveningShowOnHomeYes =>
      'The card appears on home after the chosen hour until you hide it. It is not shown during the day.';

  @override
  String get eveningShowOnHomeNo =>
      'The card is currently turned off on home. Turn on the switch above and it will appear after the chosen hour.';

  @override
  String eveningNowAfter(String time) {
    return 'Now: after $time. This setting applies to this device only.';
  }

  @override
  String get eveningPastSummaries => 'Past summaries';

  @override
  String get eveningSetReminder => 'Set a reminder';

  @override
  String get eveningWhenOnHome => 'When to show on home';

  @override
  String get eveningPastEmptyHead => 'Nothing here yet';

  @override
  String get eveningPastEmptyBody =>
      'Summaries of past days will appear here once those days have entries.';

  @override
  String get eveningPastIntro =>
      'Summaries are built from your entries for the day. You can reread them at any time.';

  @override
  String get eveningEmptyToday => 'No entries today — that\'s okay too.';

  @override
  String eveningMarked(String feelings) {
    return 'You noted: $feelings';
  }

  @override
  String get eveningFoundTimeToday => 'You made time for yourself today.';

  @override
  String get eveningFoundTimePast => 'You made time for yourself that day.';

  @override
  String eveningTags(String topics) {
    return 'Tags: $topics';
  }

  @override
  String eveningQuote(String quote) {
    return '“$quote”';
  }

  @override
  String get eveningWhatHelped => 'What helped today?';

  @override
  String get eveningHide => 'Hide until tomorrow';

  @override
  String get homeBlockEvening => 'Day summary';

  @override
  String homeBlockEveningSub(String time) {
    return 'After $time • change time';
  }

  @override
  String get homeBlockStepSub => 'The next step question with a one-tap answer';

  @override
  String get stepDayTitle => 'Step of the day';

  @override
  String stepDayProgress(int done, int total) {
    return '$done of $total';
  }

  @override
  String get stepDayAllAnswered => 'All step questions are answered';

  @override
  String get stepDayForReflection => 'For reflection';

  @override
  String get stepDayOpenStep => 'Open step';

  @override
  String get stepDayWriteReflection => 'Write a reflection';

  @override
  String get stepDayAnswer => 'Answer';

  @override
  String get wipeConfirmWord => 'ERASE';

  @override
  String get wipeTitleQuestion => 'Erase all data?';

  @override
  String get wipeIntroBody =>
      'This device will lose all entries, books, history, password, reminders and settings.\n\nBackup files you saved yourself will remain. Data cannot be restored after erasing.';

  @override
  String get wipeContinue => 'Continue';

  @override
  String get wipeConfirmTitle => 'Confirm erasing';

  @override
  String wipeConfirmBody(String word) {
    return 'Type $word to confirm. This action cannot be undone.';
  }

  @override
  String get wipeConfirmButton => 'Erase forever';

  @override
  String get wipeTitle => 'Erase all data';

  @override
  String get wipeBusy => 'Erasing data…';

  @override
  String get wipeTileSub =>
      'Delete entries, books, password and settings on this device';

  @override
  String get wipeFailed =>
      'Could not erase the data. Your entries are unchanged.';

  @override
  String get wipeDone => 'All data on this device has been erased';

  @override
  String get retryAction => 'Try again';

  @override
  String get biometricOn => 'Fingerprint unlock is on';

  @override
  String get biometricOff => 'Fingerprint unlock was not turned on';

  @override
  String get biometricNotConfirmed =>
      'Fingerprint not confirmed. Password unlock works as before.';

  @override
  String get biometricTitle => 'Fingerprint unlock';

  @override
  String get biometricSubReady =>
      'Quick unlock on this device. Your password still works as a fallback.';

  @override
  String get biometricSubUnavailable =>
      'Fingerprint is unavailable right now. Password unlock works as before.';

  @override
  String get biometricConfirming => 'Confirm your fingerprint…';

  @override
  String get biometricOpen => 'Unlock with fingerprint';

  @override
  String get biometricFailedPassword =>
      'Could not confirm. Enter your password.';

  @override
  String get backupToday => 'today';

  @override
  String get backupYesterday => 'yesterday';

  @override
  String get backupStatusNever => 'No backup has been saved yet';

  @override
  String backupStatusLast(String date) {
    return 'Last backup: $date';
  }

  @override
  String get backupSaving => 'Saving a backup…';

  @override
  String eveningTileOn(String time) {
    return 'On home after $time';
  }

  @override
  String get eveningTileOff => 'Turned off on home';

  @override
  String get preBusyPreparing => 'Preparing the text…';

  @override
  String get preBusyReadingDoc => 'Reading the document…';

  @override
  String get preBusyReadingClipboard => 'Reading the clipboard…';

  @override
  String get preBusyPreparingText => 'Getting the text ready…';

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingDay => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String get greetingNight => 'Good night';

  @override
  String get homeQuietSub => 'Breathing and a few quiet minutes';

  @override
  String get homeCalmSub => 'Supportive phrases at hand';

  @override
  String get homeWeekSub => 'Entries and feelings over seven days';

  @override
  String get homeTreeSub => 'Leaves of support and survival traits';

  @override
  String get homeReminderSub => 'Reminder for today';
}

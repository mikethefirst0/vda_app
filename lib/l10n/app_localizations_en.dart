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
      'The English version is being translated step by step: navigation, the welcome tour, Settings, Appearance, the Today tab and the Books tab (library, book transfer and reader) are already in English; the other sections will follow.';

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
  String stepSummaryLine(String unit, int week, int done, int total) {
    return '$unit • week $week • $done of $total';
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
}

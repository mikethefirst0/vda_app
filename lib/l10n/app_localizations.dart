import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In ru, this message translates to:
  /// **'Моя опора'**
  String get appTitle;

  /// No description provided for @cancel.
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get cancel;

  /// No description provided for @done.
  ///
  /// In ru, this message translates to:
  /// **'Готово'**
  String get done;

  /// No description provided for @yes.
  ///
  /// In ru, this message translates to:
  /// **'Да'**
  String get yes;

  /// No description provided for @undo.
  ///
  /// In ru, this message translates to:
  /// **'Отменить'**
  String get undo;

  /// No description provided for @wrongPassword.
  ///
  /// In ru, this message translates to:
  /// **'Неверный пароль'**
  String get wrongPassword;

  /// No description provided for @diskWriteError.
  ///
  /// In ru, this message translates to:
  /// **'Ошибка записи на диск. Не закрывайте приложение.'**
  String get diskWriteError;

  /// No description provided for @storageOpenError.
  ///
  /// In ru, this message translates to:
  /// **'Хранилище не открыто. Проверьте системную связку ключей. Данные не перезаписаны.'**
  String get storageOpenError;

  /// No description provided for @aboutLine.
  ///
  /// In ru, this message translates to:
  /// **'Моя опора {version} • независимое приложение, не официальный материал ВДА (ACA)'**
  String aboutLine(String version);

  /// No description provided for @titleHome.
  ///
  /// In ru, this message translates to:
  /// **'Моя опора'**
  String get titleHome;

  /// No description provided for @titleLibrary.
  ///
  /// In ru, this message translates to:
  /// **'Библиотека'**
  String get titleLibrary;

  /// No description provided for @titleSteps.
  ///
  /// In ru, this message translates to:
  /// **'Шаги'**
  String get titleSteps;

  /// No description provided for @titleGroups.
  ///
  /// In ru, this message translates to:
  /// **'Группы'**
  String get titleGroups;

  /// No description provided for @titlePractices.
  ///
  /// In ru, this message translates to:
  /// **'Практики'**
  String get titlePractices;

  /// No description provided for @navToday.
  ///
  /// In ru, this message translates to:
  /// **'Сегодня'**
  String get navToday;

  /// No description provided for @navBooks.
  ///
  /// In ru, this message translates to:
  /// **'Книги'**
  String get navBooks;

  /// No description provided for @navSteps.
  ///
  /// In ru, this message translates to:
  /// **'Шаги'**
  String get navSteps;

  /// No description provided for @navGroups.
  ///
  /// In ru, this message translates to:
  /// **'Группы'**
  String get navGroups;

  /// No description provided for @navPractices.
  ///
  /// In ru, this message translates to:
  /// **'Практики'**
  String get navPractices;

  /// No description provided for @tooltipQuiet.
  ///
  /// In ru, this message translates to:
  /// **'Тихая пауза'**
  String get tooltipQuiet;

  /// No description provided for @tooltipNotebook.
  ///
  /// In ru, this message translates to:
  /// **'Личный блокнот'**
  String get tooltipNotebook;

  /// No description provided for @tooltipSearch.
  ///
  /// In ru, this message translates to:
  /// **'Поиск'**
  String get tooltipSearch;

  /// No description provided for @tooltipLock.
  ///
  /// In ru, this message translates to:
  /// **'Заблокировать'**
  String get tooltipLock;

  /// No description provided for @tooltipSettings.
  ///
  /// In ru, this message translates to:
  /// **'Настройки'**
  String get tooltipSettings;

  /// No description provided for @tooltipBookmarks.
  ///
  /// In ru, this message translates to:
  /// **'Закладки и заметки'**
  String get tooltipBookmarks;

  /// No description provided for @lockSpaceTitle.
  ///
  /// In ru, this message translates to:
  /// **'Личное пространство'**
  String get lockSpaceTitle;

  /// No description provided for @lockPasswordPrompt.
  ///
  /// In ru, this message translates to:
  /// **'Пароль приложения'**
  String get lockPasswordPrompt;

  /// No description provided for @lockUnlock.
  ///
  /// In ru, this message translates to:
  /// **'Открыть'**
  String get lockUnlock;

  /// No description provided for @lockCrisisTile.
  ///
  /// In ru, this message translates to:
  /// **'Новая кризисная'**
  String get lockCrisisTile;

  /// No description provided for @crisisTitle.
  ///
  /// In ru, this message translates to:
  /// **'Кризисная'**
  String get crisisTitle;

  /// No description provided for @welcomeSkip.
  ///
  /// In ru, this message translates to:
  /// **'Пропустить'**
  String get welcomeSkip;

  /// No description provided for @welcomeSpaceTitle.
  ///
  /// In ru, this message translates to:
  /// **'Ваше личное пространство'**
  String get welcomeSpaceTitle;

  /// No description provided for @welcomeSpaceLocal.
  ///
  /// In ru, this message translates to:
  /// **'Записи хранятся только на этом устройстве и зашифрованы.'**
  String get welcomeSpaceLocal;

  /// No description provided for @welcomeSpaceNoAccount.
  ///
  /// In ru, this message translates to:
  /// **'Без аккаунтов и рекламы. Перенести данные на другое устройство можно через вашу сеть Wi‑Fi, без интернета.'**
  String get welcomeSpaceNoAccount;

  /// No description provided for @welcomeSpaceIndependent.
  ///
  /// In ru, this message translates to:
  /// **'Независимое приложение, не официальный материал ВДА (ACA).'**
  String get welcomeSpaceIndependent;

  /// No description provided for @welcomeLockTitle.
  ///
  /// In ru, this message translates to:
  /// **'Защитить вход?'**
  String get welcomeLockTitle;

  /// No description provided for @welcomeLockBody.
  ///
  /// In ru, this message translates to:
  /// **'Пароль на вход спрашивается при запуске и при возвращении в приложение. Запомните его: восстановить пароль нельзя. Поставить или выключить его можно в настройках.'**
  String get welcomeLockBody;

  /// No description provided for @welcomeSetPassword.
  ///
  /// In ru, this message translates to:
  /// **'Задать пароль'**
  String get welcomeSetPassword;

  /// No description provided for @welcomeLater.
  ///
  /// In ru, this message translates to:
  /// **'Позже'**
  String get welcomeLater;

  /// No description provided for @welcomePasswordSet.
  ///
  /// In ru, this message translates to:
  /// **'Пароль задан'**
  String get welcomePasswordSet;

  /// No description provided for @welcomeHomeTitle.
  ///
  /// In ru, this message translates to:
  /// **'Что показывать на главной?'**
  String get welcomeHomeTitle;

  /// No description provided for @welcomeHomeBody.
  ///
  /// In ru, this message translates to:
  /// **'Выбор можно поменять в любой момент.'**
  String get welcomeHomeBody;

  /// No description provided for @welcomeNewcomer.
  ///
  /// In ru, this message translates to:
  /// **'Я новичок'**
  String get welcomeNewcomer;

  /// No description provided for @welcomeProgram.
  ///
  /// In ru, this message translates to:
  /// **'Я в программе'**
  String get welcomeProgram;

  /// No description provided for @welcomeNewcomerDesc.
  ///
  /// In ru, this message translates to:
  /// **'Только главное: чтение дня, кризисная, тихая пауза и карточки самоуспокоения.'**
  String get welcomeNewcomerDesc;

  /// No description provided for @welcomeProgramDesc.
  ///
  /// In ru, this message translates to:
  /// **'Все блоки: шаги, практики, обзор недели и дерево опор.'**
  String get welcomeProgramDesc;

  /// No description provided for @welcomeTune.
  ///
  /// In ru, this message translates to:
  /// **'Настроить подробно'**
  String get welcomeTune;

  /// No description provided for @welcomeNext.
  ///
  /// In ru, this message translates to:
  /// **'Далее'**
  String get welcomeNext;

  /// No description provided for @welcomeStart.
  ///
  /// In ru, this message translates to:
  /// **'Начать'**
  String get welcomeStart;

  /// No description provided for @askNewPassword.
  ///
  /// In ru, this message translates to:
  /// **'Новый пароль • от 8 символов'**
  String get askNewPassword;

  /// No description provided for @askRepeatPassword.
  ///
  /// In ru, this message translates to:
  /// **'Повторите пароль'**
  String get askRepeatPassword;

  /// No description provided for @passwordShortOrMismatch.
  ///
  /// In ru, this message translates to:
  /// **'Пароль слишком короткий или не совпал'**
  String get passwordShortOrMismatch;

  /// No description provided for @settingsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Данные и доступ'**
  String get settingsTitle;

  /// No description provided for @settingsAppearanceTile.
  ///
  /// In ru, this message translates to:
  /// **'Внешний вид и шрифт'**
  String get settingsAppearanceTile;

  /// No description provided for @settingsHomeTile.
  ///
  /// In ru, this message translates to:
  /// **'Главный экран'**
  String get settingsHomeTile;

  /// No description provided for @settingsFeedsTile.
  ///
  /// In ru, this message translates to:
  /// **'Мои ежедневники'**
  String get settingsFeedsTile;

  /// No description provided for @settingsRemindersTile.
  ///
  /// In ru, this message translates to:
  /// **'Напоминания'**
  String get settingsRemindersTile;

  /// No description provided for @settingsPrivacyHead.
  ///
  /// In ru, this message translates to:
  /// **'Приватность'**
  String get settingsPrivacyHead;

  /// No description provided for @settingsSetPassword.
  ///
  /// In ru, this message translates to:
  /// **'Установить пароль'**
  String get settingsSetPassword;

  /// No description provided for @settingsDisablePassword.
  ///
  /// In ru, this message translates to:
  /// **'Выключить пароль'**
  String get settingsDisablePassword;

  /// No description provided for @settingsCurrentPassword.
  ///
  /// In ru, this message translates to:
  /// **'Текущий пароль'**
  String get settingsCurrentPassword;

  /// No description provided for @settingsPasswordSub.
  ///
  /// In ru, this message translates to:
  /// **'Блокировка интерфейса при запуске и паузе. На компьютере блокируйте вручную.'**
  String get settingsPasswordSub;

  /// No description provided for @settingsGroupsBeforeUnlock.
  ///
  /// In ru, this message translates to:
  /// **'Группы до входа'**
  String get settingsGroupsBeforeUnlock;

  /// No description provided for @settingsCrisisBeforeUnlock.
  ///
  /// In ru, this message translates to:
  /// **'Новая кризисная до входа'**
  String get settingsCrisisBeforeUnlock;

  /// No description provided for @settingsHidePreview.
  ///
  /// In ru, this message translates to:
  /// **'Скрывать экран в недавних'**
  String get settingsHidePreview;

  /// No description provided for @settingsHidePreviewSubAndroid.
  ///
  /// In ru, this message translates to:
  /// **'В списке открытых приложений не видно записей. На Android 12 и более ранних версиях также запрещает снимки экрана.'**
  String get settingsHidePreviewSubAndroid;

  /// No description provided for @settingsHidePreviewSub.
  ///
  /// In ru, this message translates to:
  /// **'В списке открытых приложений не видно записей.'**
  String get settingsHidePreviewSub;

  /// No description provided for @settingsBackupHead.
  ///
  /// In ru, this message translates to:
  /// **'Резервная копия'**
  String get settingsBackupHead;

  /// No description provided for @settingsBackupSummary.
  ///
  /// In ru, this message translates to:
  /// **'Запасная копия записей, книг и истории. Настройки в неё не входят.'**
  String get settingsBackupSummary;

  /// No description provided for @helpTitle.
  ///
  /// In ru, this message translates to:
  /// **'Как это работает?'**
  String get helpTitle;

  /// No description provided for @helpBackupWhatTitle.
  ///
  /// In ru, this message translates to:
  /// **'Что такое файл копии'**
  String get helpBackupWhatTitle;

  /// No description provided for @helpBackupWhatText.
  ///
  /// In ru, this message translates to:
  /// **'Это зашифрованный файл, в котором лежат ваши книги, записи и история. Настройки приложения в него не входят. Без фразы или ключа файл не открыть.'**
  String get helpBackupWhatText;

  /// No description provided for @helpBackupWhereTitle.
  ///
  /// In ru, this message translates to:
  /// **'Где хранить файл'**
  String get helpBackupWhereTitle;

  /// No description provided for @helpBackupWhereText.
  ///
  /// In ru, this message translates to:
  /// **'Не держите копию только в телефоне. Сохраните её в другое место: например, на компьютер или на флешку.'**
  String get helpBackupWhereText;

  /// No description provided for @helpBackupKeyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Фраза и ключ'**
  String get helpBackupKeyTitle;

  /// No description provided for @helpBackupKeyText.
  ///
  /// In ru, this message translates to:
  /// **'Фразу придумываете вы сами — не короче 12 символов. Ключ программа создаёт сама и показывает один раз после сохранения файла. Копию открывает любой из них: и фраза, и ключ. Храните их отдельно от файла.'**
  String get helpBackupKeyText;

  /// No description provided for @helpBackupMergeTitle.
  ///
  /// In ru, this message translates to:
  /// **'«Восстановить» и «объединить»'**
  String get helpBackupMergeTitle;

  /// No description provided for @helpBackupMergeText.
  ///
  /// In ru, this message translates to:
  /// **'При восстановлении записи из копии добавляются к вашим: ничего не удаляется. Если одна и та же запись есть и в телефоне, и в копии, остаётся более новая версия.'**
  String get helpBackupMergeText;

  /// No description provided for @settingsCreateBackup.
  ///
  /// In ru, this message translates to:
  /// **'Создать защищённый файл'**
  String get settingsCreateBackup;

  /// No description provided for @askBackupPhrase.
  ///
  /// In ru, this message translates to:
  /// **'Фраза для копии • от 12 символов'**
  String get askBackupPhrase;

  /// No description provided for @askRepeatPhrase.
  ///
  /// In ru, this message translates to:
  /// **'Повторите фразу'**
  String get askRepeatPhrase;

  /// No description provided for @errorBackupPhrase.
  ///
  /// In ru, this message translates to:
  /// **'Проверьте длину и совпадение'**
  String get errorBackupPhrase;

  /// No description provided for @backupKeyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Ключ для этой копии'**
  String get backupKeyTitle;

  /// No description provided for @backupKeyNote.
  ///
  /// In ru, this message translates to:
  /// **'Сохраните отдельно. Подойдёт или этот ключ, или фраза.'**
  String get backupKeyNote;

  /// No description provided for @backupNotSaved.
  ///
  /// In ru, this message translates to:
  /// **'Копия не сохранена'**
  String get backupNotSaved;

  /// No description provided for @settingsRestoreByKey.
  ///
  /// In ru, this message translates to:
  /// **'Восстановить по ключу'**
  String get settingsRestoreByKey;

  /// No description provided for @settingsRestoreByPhrase.
  ///
  /// In ru, this message translates to:
  /// **'Восстановить по фразе'**
  String get settingsRestoreByPhrase;

  /// No description provided for @askBackupKey.
  ///
  /// In ru, this message translates to:
  /// **'Резервный ключ'**
  String get askBackupKey;

  /// No description provided for @askBackupPhraseShort.
  ///
  /// In ru, this message translates to:
  /// **'Фраза копии'**
  String get askBackupPhraseShort;

  /// No description provided for @confirmMergeBackup.
  ///
  /// In ru, this message translates to:
  /// **'Объединить записи с этой копией?'**
  String get confirmMergeBackup;

  /// No description provided for @backupTooLarge.
  ///
  /// In ru, this message translates to:
  /// **'Копия больше 128 МБ'**
  String get backupTooLarge;

  /// No description provided for @backupWriteFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось записать на диск'**
  String get backupWriteFailed;

  /// No description provided for @backupRead.
  ///
  /// In ru, this message translates to:
  /// **'Копия прочитана'**
  String get backupRead;

  /// No description provided for @backupOpenFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось открыть копию. Проверьте файл и ключ.'**
  String get backupOpenFailed;

  /// No description provided for @settingsLanHead.
  ///
  /// In ru, this message translates to:
  /// **'Локальная сеть • экспериментально'**
  String get settingsLanHead;

  /// No description provided for @settingsLanSummary.
  ///
  /// In ru, this message translates to:
  /// **'Обмен записями между вашими устройствами в одной сети Wi‑Fi, без интернета.'**
  String get settingsLanSummary;

  /// No description provided for @helpLanWhyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Зачем доступ к сети'**
  String get helpLanWhyTitle;

  /// No description provided for @helpLanWhyText.
  ///
  /// In ru, this message translates to:
  /// **'Приложение использует локальную сеть только для того, чтобы передавать записи между двумя вашими устройствами в одной сети Wi‑Fi. В интернет и разработчику ничего не отправляется. Доступ нужен, только пока включён обмен. Если Android попросит разрешение на поиск устройств в локальной сети — это именно для этого.'**
  String get helpLanWhyText;

  /// No description provided for @helpLanKeyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Общий секретный ключ'**
  String get helpLanKeyTitle;

  /// No description provided for @helpLanKeyText.
  ///
  /// In ru, this message translates to:
  /// **'На обоих устройствах должен быть один и тот же ключ: скопируйте ключ с первого устройства на второе. Ключ защищает обмен, поэтому не отправляйте его посторонним.'**
  String get helpLanKeyText;

  /// No description provided for @helpLanHostTitle.
  ///
  /// In ru, this message translates to:
  /// **'IPv4 первого устройства'**
  String get helpLanHostTitle;

  /// No description provided for @helpLanHostText.
  ///
  /// In ru, this message translates to:
  /// **'На первом устройстве оставьте поле пустым. На втором укажите IPv4 первого устройства — его адрес в сети Wi‑Fi. Первое устройство показывает свой адрес в строке состояния, когда обмен включён, например 192.168.1.5.'**
  String get helpLanHostText;

  /// No description provided for @helpLanBooksTitle.
  ///
  /// In ru, this message translates to:
  /// **'Разрешаю обмен EPUB'**
  String get helpLanBooksTitle;

  /// No description provided for @helpLanBooksText.
  ///
  /// In ru, this message translates to:
  /// **'Включите этот переключатель на обоих устройствах, если хотите передавать не только записи, но и книги EPUB.'**
  String get helpLanBooksText;

  /// No description provided for @helpLanFreqTitle.
  ///
  /// In ru, this message translates to:
  /// **'Как часто идёт обмен'**
  String get helpLanFreqTitle;

  /// No description provided for @helpLanFreqText.
  ///
  /// In ru, this message translates to:
  /// **'Устройства обмениваются данными каждые 45 секунд через порт 47631, пока обе программы открыты. После перезапуска программы нажмите «Включить обмен» заново.'**
  String get helpLanFreqText;

  /// No description provided for @settingsLanKeyLabel.
  ///
  /// In ru, this message translates to:
  /// **'Общий секретный ключ'**
  String get settingsLanKeyLabel;

  /// No description provided for @settingsLanKeyHelper.
  ///
  /// In ru, this message translates to:
  /// **'Один и тот же ключ на обоих устройствах'**
  String get settingsLanKeyHelper;

  /// No description provided for @settingsLanHostLabel.
  ///
  /// In ru, this message translates to:
  /// **'IPv4 первого устройства'**
  String get settingsLanHostLabel;

  /// No description provided for @settingsLanHostHelper.
  ///
  /// In ru, this message translates to:
  /// **'На первом устройстве оставьте пустым: оно покажет свой адрес после включения обмена.'**
  String get settingsLanHostHelper;

  /// No description provided for @settingsLanBooksTitle.
  ///
  /// In ru, this message translates to:
  /// **'Разрешаю обмен EPUB'**
  String get settingsLanBooksTitle;

  /// No description provided for @settingsLanBooksSub.
  ///
  /// In ru, this message translates to:
  /// **'Включить на обоих устройствах'**
  String get settingsLanBooksSub;

  /// No description provided for @errorLanStart.
  ///
  /// In ru, this message translates to:
  /// **'Проверьте IP, ключ и порт 47631'**
  String get errorLanStart;

  /// No description provided for @settingsLanStart.
  ///
  /// In ru, this message translates to:
  /// **'Включить обмен'**
  String get settingsLanStart;

  /// No description provided for @settingsLanStop.
  ///
  /// In ru, this message translates to:
  /// **'Остановить'**
  String get settingsLanStop;

  /// No description provided for @appearanceTitle.
  ///
  /// In ru, this message translates to:
  /// **'Внешний вид'**
  String get appearanceTitle;

  /// No description provided for @appearanceThemeHead.
  ///
  /// In ru, this message translates to:
  /// **'Тема'**
  String get appearanceThemeHead;

  /// No description provided for @themeSystem.
  ///
  /// In ru, this message translates to:
  /// **'Системная'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In ru, this message translates to:
  /// **'Светлая'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In ru, this message translates to:
  /// **'Тёмная'**
  String get themeDark;

  /// No description provided for @appearancePaletteHead.
  ///
  /// In ru, this message translates to:
  /// **'Палитра'**
  String get appearancePaletteHead;

  /// No description provided for @paletteCherry.
  ///
  /// In ru, this message translates to:
  /// **'Вишня'**
  String get paletteCherry;

  /// No description provided for @paletteForest.
  ///
  /// In ru, this message translates to:
  /// **'Лес'**
  String get paletteForest;

  /// No description provided for @paletteLavender.
  ///
  /// In ru, this message translates to:
  /// **'Лаванда'**
  String get paletteLavender;

  /// No description provided for @paletteSea.
  ///
  /// In ru, this message translates to:
  /// **'Море'**
  String get paletteSea;

  /// No description provided for @paletteTerracotta.
  ///
  /// In ru, this message translates to:
  /// **'Терракота'**
  String get paletteTerracotta;

  /// No description provided for @appearancePaperTitle.
  ///
  /// In ru, this message translates to:
  /// **'Тёплый фон бумаги'**
  String get appearancePaperTitle;

  /// No description provided for @appearancePaperSub.
  ///
  /// In ru, this message translates to:
  /// **'В светлом режиме'**
  String get appearancePaperSub;

  /// No description provided for @appearanceMotionTitle.
  ///
  /// In ru, this message translates to:
  /// **'Плавные переходы'**
  String get appearanceMotionTitle;

  /// No description provided for @appearanceMotionSub.
  ///
  /// In ru, this message translates to:
  /// **'Карточки, темы и дерево'**
  String get appearanceMotionSub;

  /// No description provided for @appearanceSwipeHead.
  ///
  /// In ru, this message translates to:
  /// **'Свайп в книге'**
  String get appearanceSwipeHead;

  /// No description provided for @swipeScreen.
  ///
  /// In ru, this message translates to:
  /// **'Экран'**
  String get swipeScreen;

  /// No description provided for @swipeSection.
  ///
  /// In ru, this message translates to:
  /// **'Раздел'**
  String get swipeSection;

  /// No description provided for @appearanceFontHead.
  ///
  /// In ru, this message translates to:
  /// **'Шрифт'**
  String get appearanceFontHead;

  /// No description provided for @fontSystem.
  ///
  /// In ru, this message translates to:
  /// **'Системный'**
  String get fontSystem;

  /// No description provided for @fontBook.
  ///
  /// In ru, this message translates to:
  /// **'Книжный'**
  String get fontBook;

  /// No description provided for @fontMono.
  ///
  /// In ru, this message translates to:
  /// **'Моно'**
  String get fontMono;

  /// No description provided for @appearanceScaleHead.
  ///
  /// In ru, this message translates to:
  /// **'Масштаб интерфейса'**
  String get appearanceScaleHead;

  /// No description provided for @appearanceReadingHead.
  ///
  /// In ru, this message translates to:
  /// **'Чтение • {size} пт'**
  String appearanceReadingHead(int size);

  /// No description provided for @appearanceLeading.
  ///
  /// In ru, this message translates to:
  /// **'Межстрочный интервал  {value}'**
  String appearanceLeading(String value);

  /// No description provided for @appearancePreview.
  ///
  /// In ru, this message translates to:
  /// **'Мне можно двигаться в своём темпе. Даже маленький шаг имеет значение.'**
  String get appearancePreview;

  /// No description provided for @appearanceLanguageHead.
  ///
  /// In ru, this message translates to:
  /// **'Язык'**
  String get appearanceLanguageHead;

  /// No description provided for @languageSystem.
  ///
  /// In ru, this message translates to:
  /// **'Система'**
  String get languageSystem;

  /// No description provided for @languageRussian.
  ///
  /// In ru, this message translates to:
  /// **'Русский'**
  String get languageRussian;

  /// No description provided for @languageEnglish.
  ///
  /// In ru, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageNote.
  ///
  /// In ru, this message translates to:
  /// **'Английская версия переводится постепенно: навигация, знакомство, настройки, внешний вид и вкладка «Сегодня» уже на английском, остальные разделы — следом.'**
  String get languageNote;

  /// No description provided for @homeBuilderTitle.
  ///
  /// In ru, this message translates to:
  /// **'Главный экран'**
  String get homeBuilderTitle;

  /// No description provided for @homeBuilderIntro.
  ///
  /// In ru, this message translates to:
  /// **'Включите нужные блоки. Порядок меняется перетаскиванием за значок справа. Настройка действует только на этом устройстве.'**
  String get homeBuilderIntro;

  /// No description provided for @homeBuilderReset.
  ///
  /// In ru, this message translates to:
  /// **'Вернуть как было'**
  String get homeBuilderReset;

  /// No description provided for @homeBlockDay.
  ///
  /// In ru, this message translates to:
  /// **'Ежедневник'**
  String get homeBlockDay;

  /// No description provided for @homeBlockCrisis.
  ///
  /// In ru, this message translates to:
  /// **'Кризисная и поддержка'**
  String get homeBlockCrisis;

  /// No description provided for @homeBlockQuick.
  ///
  /// In ru, this message translates to:
  /// **'Быстрые действия'**
  String get homeBlockQuick;

  /// No description provided for @homeBlockStep.
  ///
  /// In ru, this message translates to:
  /// **'Текущая работа по шагу'**
  String get homeBlockStep;

  /// No description provided for @homeBlockRitual.
  ///
  /// In ru, this message translates to:
  /// **'Практика по времени суток'**
  String get homeBlockRitual;

  /// No description provided for @homeBlockQuiet.
  ///
  /// In ru, this message translates to:
  /// **'Тихая пауза'**
  String get homeBlockQuiet;

  /// No description provided for @homeBlockCalm.
  ///
  /// In ru, this message translates to:
  /// **'Карточки самоуспокоения'**
  String get homeBlockCalm;

  /// No description provided for @homeBlockWeek.
  ///
  /// In ru, this message translates to:
  /// **'Обзор недели'**
  String get homeBlockWeek;

  /// No description provided for @homeBlockParts.
  ///
  /// In ru, this message translates to:
  /// **'Карта внутренних частей'**
  String get homeBlockParts;

  /// No description provided for @homeBlockTree.
  ///
  /// In ru, this message translates to:
  /// **'Дерево опор'**
  String get homeBlockTree;

  /// No description provided for @homeCrisisFill.
  ///
  /// In ru, this message translates to:
  /// **'Заполнить кризисную'**
  String get homeCrisisFill;

  /// No description provided for @homeNeedSupport.
  ///
  /// In ru, this message translates to:
  /// **'Мне нужна поддержка'**
  String get homeNeedSupport;

  /// No description provided for @homeCustomize.
  ///
  /// In ru, this message translates to:
  /// **'Настроить главный экран'**
  String get homeCustomize;

  /// No description provided for @feedsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Мои ежедневники'**
  String get feedsTitle;

  /// No description provided for @feedsOrderHead.
  ///
  /// In ru, this message translates to:
  /// **'Порядок чтения'**
  String get feedsOrderHead;

  /// No description provided for @feedsAutoTitle.
  ///
  /// In ru, this message translates to:
  /// **'Загружать при открытии приложения'**
  String get feedsAutoTitle;

  /// No description provided for @feedsAutoSub.
  ///
  /// In ru, this message translates to:
  /// **'Раз в день запрашивать чтения у t.me. Сервис увидит IP и дату, но не личные записи.'**
  String get feedsAutoSub;

  /// No description provided for @feedsDragHint.
  ///
  /// In ru, this message translates to:
  /// **'Перетащите за ручку. Первый включённый источник с доступным изданием будет на главной. Скрытие не удаляет записи.'**
  String get feedsDragHint;

  /// No description provided for @feedNotLoaded.
  ///
  /// In ru, this message translates to:
  /// **'Книга не загружена'**
  String get feedNotLoaded;

  /// No description provided for @feedPrimary.
  ///
  /// In ru, this message translates to:
  /// **'Основной'**
  String get feedPrimary;

  /// No description provided for @feedHidden.
  ///
  /// In ru, this message translates to:
  /// **'Скрыт'**
  String get feedHidden;

  /// No description provided for @feedEnabled.
  ///
  /// In ru, this message translates to:
  /// **'Включён'**
  String get feedEnabled;

  /// No description provided for @feedsTapHint.
  ///
  /// In ru, this message translates to:
  /// **'Нажмите на название, чтобы поставить источник первым.'**
  String get feedsTapHint;

  /// No description provided for @feedsLoadOwn.
  ///
  /// In ru, this message translates to:
  /// **'Загрузить свой EPUB'**
  String get feedsLoadOwn;

  /// No description provided for @feedVda.
  ///
  /// In ru, this message translates to:
  /// **'ВДА'**
  String get feedVda;

  /// No description provided for @feedInnerChild.
  ///
  /// In ru, this message translates to:
  /// **'Внутренний ребёнок'**
  String get feedInnerChild;

  /// No description provided for @feedMyEpub.
  ///
  /// In ru, this message translates to:
  /// **'Мой EPUB'**
  String get feedMyEpub;

  /// No description provided for @dayCardSetup.
  ///
  /// In ru, this message translates to:
  /// **'Настроить ежедневники'**
  String get dayCardSetup;

  /// No description provided for @dayCardToday.
  ///
  /// In ru, this message translates to:
  /// **'Сегодня, {date}  ·  {name}'**
  String dayCardToday(String date, String name);

  /// No description provided for @dayCardReadFull.
  ///
  /// In ru, this message translates to:
  /// **'Читать полностью →'**
  String get dayCardReadFull;

  /// No description provided for @dayCardOpenBook.
  ///
  /// In ru, this message translates to:
  /// **'Открыть книгу →'**
  String get dayCardOpenBook;

  /// No description provided for @dayCardLoadFeed.
  ///
  /// In ru, this message translates to:
  /// **'Загрузить чтение с t.me →'**
  String get dayCardLoadFeed;

  /// No description provided for @quickHowAmI.
  ///
  /// In ru, this message translates to:
  /// **'Как я?'**
  String get quickHowAmI;

  /// No description provided for @quickCalendar.
  ///
  /// In ru, this message translates to:
  /// **'Календарь'**
  String get quickCalendar;

  /// No description provided for @quickQuotes.
  ///
  /// In ru, this message translates to:
  /// **'Цитаты'**
  String get quickQuotes;

  /// No description provided for @quickCritic.
  ///
  /// In ru, this message translates to:
  /// **'Критик'**
  String get quickCritic;

  /// No description provided for @checkTitle.
  ///
  /// In ru, this message translates to:
  /// **'Как я сейчас?'**
  String get checkTitle;

  /// No description provided for @stepSummaryLine.
  ///
  /// In ru, this message translates to:
  /// **'{unit} • неделя {week} • {done} из {total}'**
  String stepSummaryLine(String unit, int week, int done, int total);

  /// No description provided for @unitStep.
  ///
  /// In ru, this message translates to:
  /// **'Шаг {n}'**
  String unitStep(int n);

  /// No description provided for @unitChapter.
  ///
  /// In ru, this message translates to:
  /// **'Глава {n}'**
  String unitChapter(int n);

  /// No description provided for @unitTopic.
  ///
  /// In ru, this message translates to:
  /// **'Тема {n}'**
  String unitTopic(int n);

  /// No description provided for @firstRound.
  ///
  /// In ru, this message translates to:
  /// **'Первый круг'**
  String get firstRound;

  /// No description provided for @ritualMorning.
  ///
  /// In ru, this message translates to:
  /// **'Утреннее намерение'**
  String get ritualMorning;

  /// No description provided for @ritualThanks.
  ///
  /// In ru, this message translates to:
  /// **'Список благодарностей'**
  String get ritualThanks;

  /// No description provided for @ritualReview.
  ///
  /// In ru, this message translates to:
  /// **'Вечерняя инвентаризация'**
  String get ritualReview;

  /// No description provided for @ritualDone.
  ///
  /// In ru, this message translates to:
  /// **'Сегодня записано • можно дополнить'**
  String get ritualDone;

  /// No description provided for @ritualShort.
  ///
  /// In ru, this message translates to:
  /// **'Короткая запись'**
  String get ritualShort;

  /// No description provided for @remindersTitle.
  ///
  /// In ru, this message translates to:
  /// **'Напоминания'**
  String get remindersTitle;

  /// No description provided for @remindersAndroidNote.
  ///
  /// In ru, this message translates to:
  /// **'Местное время. Android может задержать уведомление для экономии заряда. В нём не будет записей, имён или названий практик.'**
  String get remindersAndroidNote;

  /// No description provided for @remindersOtherNote.
  ///
  /// In ru, this message translates to:
  /// **'Напоминания появятся на вкладке «Сегодня» при открытом приложении. Системных уведомлений на этой платформе нет.'**
  String get remindersOtherNote;

  /// No description provided for @reminderSlot0.
  ///
  /// In ru, this message translates to:
  /// **'Чтение дня'**
  String get reminderSlot0;

  /// No description provided for @reminderSlot1.
  ///
  /// In ru, this message translates to:
  /// **'Вечерняя инвентаризация'**
  String get reminderSlot1;

  /// No description provided for @statusOff.
  ///
  /// In ru, this message translates to:
  /// **'Выключено'**
  String get statusOff;

  /// No description provided for @reminderDailyAt.
  ///
  /// In ru, this message translates to:
  /// **'Ежедневно в {time} • изменить'**
  String reminderDailyAt(String time);

  /// No description provided for @reminderHide.
  ///
  /// In ru, this message translates to:
  /// **'Скрыть до завтра'**
  String get reminderHide;

  /// No description provided for @reminderNeedPermission.
  ///
  /// In ru, this message translates to:
  /// **'Разрешите уведомления в настройках Android. Время не изменено.'**
  String get reminderNeedPermission;

  /// No description provided for @reminderFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось настроить напоминание. Попробуйте ещё раз.'**
  String get reminderFailed;

  /// No description provided for @treeHint.
  ///
  /// In ru, this message translates to:
  /// **'Зелёный лист — опора. Нажатие покажет черту красным. Удержание открывает полный текст.'**
  String get treeHint;

  /// No description provided for @treeShowTraits.
  ///
  /// In ru, this message translates to:
  /// **'Показать все черты'**
  String get treeShowTraits;

  /// No description provided for @treeShowSupports.
  ///
  /// In ru, this message translates to:
  /// **'Показать все опоры'**
  String get treeShowSupports;

  /// No description provided for @treeSupportLabel.
  ///
  /// In ru, this message translates to:
  /// **'Опора {n}'**
  String treeSupportLabel(int n);

  /// No description provided for @treeTraitLabel.
  ///
  /// In ru, this message translates to:
  /// **'Черта {n}'**
  String treeTraitLabel(int n);

  /// No description provided for @lanStatusConnecting.
  ///
  /// In ru, this message translates to:
  /// **'Соединение'**
  String get lanStatusConnecting;

  /// No description provided for @lanStatusWaiting.
  ///
  /// In ru, this message translates to:
  /// **'Ожидание • {addresses}'**
  String lanStatusWaiting(String addresses);

  /// No description provided for @lanStatusUpdated.
  ///
  /// In ru, this message translates to:
  /// **'Обновлено {time}'**
  String lanStatusUpdated(String time);

  /// No description provided for @lanStatusNoLink.
  ///
  /// In ru, this message translates to:
  /// **'Нет связи • повтор через 45 с'**
  String get lanStatusNoLink;

  /// No description provided for @lanStatusTooLarge.
  ///
  /// In ru, this message translates to:
  /// **'Данные больше 64 МБ • выключите обмен EPUB на обоих устройствах'**
  String get lanStatusTooLarge;

  /// No description provided for @groupsEnNote.
  ///
  /// In ru, this message translates to:
  /// **'Тексты ACA на английском не входят в приложение: кнопки ниже открывают официальные страницы adultchildren.org во внешнем браузере.'**
  String get groupsEnNote;

  /// No description provided for @groupsEnReadingsHead.
  ///
  /// In ru, this message translates to:
  /// **'Тексты ACA на английском'**
  String get groupsEnReadingsHead;

  /// No description provided for @acaProblemTitle.
  ///
  /// In ru, this message translates to:
  /// **'Проблема'**
  String get acaProblemTitle;

  /// No description provided for @acaProblemSub.
  ///
  /// In ru, this message translates to:
  /// **'Описание семейной болезни'**
  String get acaProblemSub;

  /// No description provided for @acaSolutionTitle.
  ///
  /// In ru, this message translates to:
  /// **'Решение'**
  String get acaSolutionTitle;

  /// No description provided for @acaSolutionSub.
  ///
  /// In ru, this message translates to:
  /// **'Что даёт выздоровление'**
  String get acaSolutionSub;

  /// No description provided for @acaLaundryTitle.
  ///
  /// In ru, this message translates to:
  /// **'Список характерных черт'**
  String get acaLaundryTitle;

  /// No description provided for @acaLaundrySub.
  ///
  /// In ru, this message translates to:
  /// **'14 черт взрослого ребёнка'**
  String get acaLaundrySub;

  /// No description provided for @acaStepsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Двенадцать шагов'**
  String get acaStepsTitle;

  /// No description provided for @acaStepsSub.
  ///
  /// In ru, this message translates to:
  /// **'Программа выздоровления'**
  String get acaStepsSub;

  /// No description provided for @acaTraditionsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Двенадцать традиций'**
  String get acaTraditionsTitle;

  /// No description provided for @acaTraditionsSub.
  ///
  /// In ru, this message translates to:
  /// **'Как работают группы и сообщество'**
  String get acaTraditionsSub;

  /// No description provided for @acaPromisesTitle.
  ///
  /// In ru, this message translates to:
  /// **'Обещания'**
  String get acaPromisesTitle;

  /// No description provided for @acaPromisesSub.
  ///
  /// In ru, this message translates to:
  /// **'Что обещает программа'**
  String get acaPromisesSub;

  /// No description provided for @acaSerenityTitle.
  ///
  /// In ru, this message translates to:
  /// **'Молитва о душевном покое'**
  String get acaSerenityTitle;

  /// No description provided for @acaSerenitySub.
  ///
  /// In ru, this message translates to:
  /// **'Молитва, которую часто читают на собраниях'**
  String get acaSerenitySub;

  /// No description provided for @acaReadingsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Тексты для собраний'**
  String get acaReadingsTitle;

  /// No description provided for @acaReadingsSub.
  ///
  /// In ru, this message translates to:
  /// **'Все тексты собраний на одной странице'**
  String get acaReadingsSub;

  /// No description provided for @groupsEnMeetingsHead.
  ///
  /// In ru, this message translates to:
  /// **'Найти группу'**
  String get groupsEnMeetingsHead;

  /// No description provided for @groupsMeetingSearch.
  ///
  /// In ru, this message translates to:
  /// **'Поиск собраний'**
  String get groupsMeetingSearch;

  /// No description provided for @groupsMeetingSearchSub.
  ///
  /// In ru, this message translates to:
  /// **'Очные и онлайн-группы по всему миру'**
  String get groupsMeetingSearchSub;

  /// No description provided for @groupsDailyMeditation.
  ///
  /// In ru, this message translates to:
  /// **'Ежедневное чтение ACA'**
  String get groupsDailyMeditation;

  /// No description provided for @groupsDailyMeditationSub.
  ///
  /// In ru, this message translates to:
  /// **'Официальный ежедневник на английском'**
  String get groupsDailyMeditationSub;

  /// No description provided for @groupsFreeLiterature.
  ///
  /// In ru, this message translates to:
  /// **'Бесплатные материалы'**
  String get groupsFreeLiterature;

  /// No description provided for @groupsFreeLiteratureSub.
  ///
  /// In ru, this message translates to:
  /// **'Официальные брошюры и тексты'**
  String get groupsFreeLiteratureSub;

  /// No description provided for @groupsEnToolsHead.
  ///
  /// In ru, this message translates to:
  /// **'Раздел для участников'**
  String get groupsEnToolsHead;

  /// No description provided for @groupsTimer.
  ///
  /// In ru, this message translates to:
  /// **'Таймер'**
  String get groupsTimer;

  /// No description provided for @groupsTimerSub.
  ///
  /// In ru, this message translates to:
  /// **'Минута молчания и высказывания'**
  String get groupsTimerSub;

  /// No description provided for @groupsFeelings.
  ///
  /// In ru, this message translates to:
  /// **'Список чувств'**
  String get groupsFeelings;

  /// No description provided for @groupsNotebook.
  ///
  /// In ru, this message translates to:
  /// **'Личный блокнот'**
  String get groupsNotebook;

  /// No description provided for @groupsNotebookSub.
  ///
  /// In ru, this message translates to:
  /// **'Заметки с групп, теги и мысли в цитаты'**
  String get groupsNotebookSub;

  /// No description provided for @groupsEnToolsNote.
  ///
  /// In ru, this message translates to:
  /// **'Остальные разделы приложения пока на русском.'**
  String get groupsEnToolsNote;

  /// No description provided for @quietBody.
  ///
  /// In ru, this message translates to:
  /// **'Почувствуйте опору под ногами.\nДышите в своём темпе.'**
  String get quietBody;

  /// No description provided for @quietStopMotion.
  ///
  /// In ru, this message translates to:
  /// **'Остановить движение'**
  String get quietStopMotion;

  /// No description provided for @quietResumeMotion.
  ///
  /// In ru, this message translates to:
  /// **'Продолжить движение'**
  String get quietResumeMotion;

  /// No description provided for @quietFinish.
  ///
  /// In ru, this message translates to:
  /// **'Завершить'**
  String get quietFinish;

  /// No description provided for @linkError.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось открыть ссылку'**
  String get linkError;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

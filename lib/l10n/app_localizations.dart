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

  /// No description provided for @storageRetry.
  ///
  /// In ru, this message translates to:
  /// **'Повторить'**
  String get storageRetry;

  /// No description provided for @storageOpenRetryHint.
  ///
  /// In ru, this message translates to:
  /// **'Данные на устройстве не изменены. Повторите попытку или перезапустите приложение.'**
  String get storageOpenRetryHint;

  /// No description provided for @storageOpenRetryFailed.
  ///
  /// In ru, this message translates to:
  /// **'Хранилище всё ещё не открывается. Попробуйте ещё раз.'**
  String get storageOpenRetryFailed;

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
  /// **'Только главное: чтение дня, кризисная, тихая пауза, карточки самоуспокоения и вечерний «Итог дня».'**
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

  /// No description provided for @settingsLookHead.
  ///
  /// In ru, this message translates to:
  /// **'Внешний вид и разделы'**
  String get settingsLookHead;

  /// No description provided for @settingsAppearanceSub.
  ///
  /// In ru, this message translates to:
  /// **'Тема, палитра и шрифт'**
  String get settingsAppearanceSub;

  /// No description provided for @settingsHomeSub.
  ///
  /// In ru, this message translates to:
  /// **'Блоки экрана «Сегодня»'**
  String get settingsHomeSub;

  /// No description provided for @settingsFeedsSub.
  ///
  /// In ru, this message translates to:
  /// **'Порядок и видимость'**
  String get settingsFeedsSub;

  /// No description provided for @settingsRhythmHead.
  ///
  /// In ru, this message translates to:
  /// **'Ритм дня'**
  String get settingsRhythmHead;

  /// No description provided for @settingsRemindersSub.
  ///
  /// In ru, this message translates to:
  /// **'Время мягких напоминаний'**
  String get settingsRemindersSub;

  /// No description provided for @settingsAppHead.
  ///
  /// In ru, this message translates to:
  /// **'Приложение'**
  String get settingsAppHead;

  /// No description provided for @settingsDangerHead.
  ///
  /// In ru, this message translates to:
  /// **'Удаление данных'**
  String get settingsDangerHead;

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

  /// No description provided for @backupReminderTitle.
  ///
  /// In ru, this message translates to:
  /// **'Сделайте резервную копию'**
  String get backupReminderTitle;

  /// No description provided for @backupReminderNever.
  ///
  /// In ru, this message translates to:
  /// **'Записи пока хранятся только на этом устройстве. Сохраните зашифрованную копию на компьютер или флешку.'**
  String get backupReminderNever;

  /// No description provided for @backupReminderLast.
  ///
  /// In ru, this message translates to:
  /// **'Последняя копия: {date}. Сохраните новую копию на компьютер или флешку.'**
  String backupReminderLast(String date);

  /// No description provided for @backupReminderLater.
  ///
  /// In ru, this message translates to:
  /// **'Позже'**
  String get backupReminderLater;

  /// No description provided for @backupReminderAction.
  ///
  /// In ru, this message translates to:
  /// **'Создать копию'**
  String get backupReminderAction;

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

  /// No description provided for @appearanceHapticsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Тактильный отклик'**
  String get appearanceHapticsTitle;

  /// No description provided for @appearanceHapticsSub.
  ///
  /// In ru, this message translates to:
  /// **'Лёгкая вибрация на касания и завершённые шаги'**
  String get appearanceHapticsSub;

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
  /// **'Английская версия переводится постепенно: навигация, знакомство, настройки, внешний вид, все вкладки, журнал, инструменты групп (чувства, блокнот, преамбулы, таймер, тексты), формы, путеводитель и поддержка уже на английском, остальное — следом.'**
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

  /// No description provided for @stepContextLine.
  ///
  /// In ru, this message translates to:
  /// **'{unit} • неделя {week}'**
  String stepContextLine(String unit, int week);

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

  /// No description provided for @reminderSlot2.
  ///
  /// In ru, this message translates to:
  /// **'Итог дня'**
  String get reminderSlot2;

  /// No description provided for @reminderSlot3.
  ///
  /// In ru, this message translates to:
  /// **'Шаг дня'**
  String get reminderSlot3;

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

  /// No description provided for @ok.
  ///
  /// In ru, this message translates to:
  /// **'Понятно'**
  String get ok;

  /// No description provided for @replaceAction.
  ///
  /// In ru, this message translates to:
  /// **'Заменить'**
  String get replaceAction;

  /// No description provided for @loadAction.
  ///
  /// In ru, this message translates to:
  /// **'Загрузить'**
  String get loadAction;

  /// No description provided for @bookSlot0.
  ///
  /// In ru, this message translates to:
  /// **'Большая красная книга'**
  String get bookSlot0;

  /// No description provided for @bookSlot1.
  ///
  /// In ru, this message translates to:
  /// **'Жёлтая тетрадь'**
  String get bookSlot1;

  /// No description provided for @bookSlot2.
  ///
  /// In ru, this message translates to:
  /// **'Ежедневник'**
  String get bookSlot2;

  /// No description provided for @bookSlot3.
  ///
  /// In ru, this message translates to:
  /// **'Путеводитель по любящему родителю'**
  String get bookSlot3;

  /// No description provided for @bookGeneric.
  ///
  /// In ru, this message translates to:
  /// **'Книга'**
  String get bookGeneric;

  /// No description provided for @bookNumbered.
  ///
  /// In ru, this message translates to:
  /// **'Книга {n}'**
  String bookNumbered(int n);

  /// No description provided for @transferTitle.
  ///
  /// In ru, this message translates to:
  /// **'Перенос книг'**
  String get transferTitle;

  /// No description provided for @transferTileSub.
  ///
  /// In ru, this message translates to:
  /// **'Инструкция, свои EPUB и пакетный импорт'**
  String get transferTileSub;

  /// No description provided for @libraryQuotesTile.
  ///
  /// In ru, this message translates to:
  /// **'Мои цитаты и закладки'**
  String get libraryQuotesTile;

  /// No description provided for @libraryDailyTile.
  ///
  /// In ru, this message translates to:
  /// **'Ежедневники • читать по дате'**
  String get libraryDailyTile;

  /// No description provided for @libraryContinue.
  ///
  /// In ru, this message translates to:
  /// **'Продолжить • раздел {section} из {total}'**
  String libraryContinue(int section, int total);

  /// No description provided for @libraryBookActions.
  ///
  /// In ru, this message translates to:
  /// **'Действия с книгой'**
  String get libraryBookActions;

  /// No description provided for @libraryReplaceEpub.
  ///
  /// In ru, this message translates to:
  /// **'Заменить EPUB'**
  String get libraryReplaceEpub;

  /// No description provided for @libraryOtherBooks.
  ///
  /// In ru, this message translates to:
  /// **'Другие книги'**
  String get libraryOtherBooks;

  /// No description provided for @libraryDeleteBook.
  ///
  /// In ru, this message translates to:
  /// **'Удалить книгу'**
  String get libraryDeleteBook;

  /// No description provided for @libraryParentMaterials.
  ///
  /// In ru, this message translates to:
  /// **'Материалы любящего родителя'**
  String get libraryParentMaterials;

  /// No description provided for @libraryNote.
  ///
  /// In ru, this message translates to:
  /// **'Оригиналы не изменяются. Отметки сохраняются для конкретного файла. Редакция перевода не проверяется автоматически.'**
  String get libraryNote;

  /// No description provided for @dailyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Ежедневник'**
  String get dailyTitle;

  /// No description provided for @dailyManageSub.
  ///
  /// In ru, this message translates to:
  /// **'Настроить порядок и видимость'**
  String get dailyManageSub;

  /// No description provided for @dailyReadToday.
  ///
  /// In ru, this message translates to:
  /// **'Читать сегодня • {date}'**
  String dailyReadToday(String date);

  /// No description provided for @dailyReadTodaySub.
  ///
  /// In ru, this message translates to:
  /// **'Два текста группы «Весна» • загрузка с t.me по нажатию'**
  String get dailyReadTodaySub;

  /// No description provided for @dailyPickDate.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать день'**
  String get dailyPickDate;

  /// No description provided for @dailyNote.
  ///
  /// In ru, this message translates to:
  /// **'Групповые публикации, редакция перевода не подтверждена. Поиск по дню и месяцу, возможны публикации предыдущих лет.'**
  String get dailyNote;

  /// No description provided for @dailyLoadEpub.
  ///
  /// In ru, this message translates to:
  /// **'Загрузить своё издание EPUB'**
  String get dailyLoadEpub;

  /// No description provided for @dailyRkoTitle.
  ///
  /// In ru, this message translates to:
  /// **'Литература РКО'**
  String get dailyRkoTitle;

  /// No description provided for @dailyRkoSub.
  ///
  /// In ru, this message translates to:
  /// **'Каталог, не автоматическая проверка редакции'**
  String get dailyRkoSub;

  /// No description provided for @dailyEnglishTitle.
  ///
  /// In ru, this message translates to:
  /// **'Ежедневное чтение ACA • английский'**
  String get dailyEnglishTitle;

  /// No description provided for @epubChoose.
  ///
  /// In ru, this message translates to:
  /// **'Выберите EPUB'**
  String get epubChoose;

  /// No description provided for @epubTooLarge.
  ///
  /// In ru, this message translates to:
  /// **'EPUB больше 12 МБ'**
  String get epubTooLarge;

  /// No description provided for @epubReplaceConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Заменить книгу? Заметки привязаны к прежнему файлу.'**
  String get epubReplaceConfirm;

  /// No description provided for @epubReadFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось прочитать EPUB. Нужен текстовый файл без DRM до 12 МБ.'**
  String get epubReadFailed;

  /// No description provided for @readerEndOfSection.
  ///
  /// In ru, this message translates to:
  /// **'конец раздела'**
  String get readerEndOfSection;

  /// No description provided for @readerMinutesLeft.
  ///
  /// In ru, this message translates to:
  /// **'ещё {n} мин'**
  String readerMinutesLeft(int n);

  /// No description provided for @readerHoursLeft.
  ///
  /// In ru, this message translates to:
  /// **'ещё {n} ч'**
  String readerHoursLeft(int n);

  /// No description provided for @readerContents.
  ///
  /// In ru, this message translates to:
  /// **'Оглавление'**
  String get readerContents;

  /// No description provided for @readerSearchTitle.
  ///
  /// In ru, this message translates to:
  /// **'Найти в книге'**
  String get readerSearchTitle;

  /// No description provided for @readerSearchFound.
  ///
  /// In ru, this message translates to:
  /// **'Найдено: {n}'**
  String readerSearchFound(int n);

  /// No description provided for @readerSearchEmpty.
  ///
  /// In ru, this message translates to:
  /// **'В книге нет такой фразы'**
  String get readerSearchEmpty;

  /// No description provided for @readerIllustration.
  ///
  /// In ru, this message translates to:
  /// **'Иллюстрация'**
  String get readerIllustration;

  /// No description provided for @readerEndOfBook.
  ///
  /// In ru, this message translates to:
  /// **'Конец книги'**
  String get readerEndOfBook;

  /// No description provided for @readerAppearance.
  ///
  /// In ru, this message translates to:
  /// **'Оформление'**
  String get readerAppearance;

  /// No description provided for @readerMarks.
  ///
  /// In ru, this message translates to:
  /// **'Закладки'**
  String get readerMarks;

  /// No description provided for @readerFullscreen.
  ///
  /// In ru, this message translates to:
  /// **'Во весь экран'**
  String get readerFullscreen;

  /// No description provided for @readerPrevSection.
  ///
  /// In ru, this message translates to:
  /// **'Предыдущий раздел'**
  String get readerPrevSection;

  /// No description provided for @readerNextSection.
  ///
  /// In ru, this message translates to:
  /// **'Следующий раздел'**
  String get readerNextSection;

  /// No description provided for @readerSectionOf.
  ///
  /// In ru, this message translates to:
  /// **'Раздел {n} из {total} · {remaining}'**
  String readerSectionOf(int n, int total, String remaining);

  /// No description provided for @readerShowBars.
  ///
  /// In ru, this message translates to:
  /// **'Показать панель'**
  String get readerShowBars;

  /// No description provided for @readerFontSmaller.
  ///
  /// In ru, this message translates to:
  /// **'Уменьшить шрифт'**
  String get readerFontSmaller;

  /// No description provided for @readerFontLarger.
  ///
  /// In ru, this message translates to:
  /// **'Увеличить шрифт'**
  String get readerFontLarger;

  /// No description provided for @readerPageTone.
  ///
  /// In ru, this message translates to:
  /// **'Тема страницы'**
  String get readerPageTone;

  /// No description provided for @readerToneAuto.
  ///
  /// In ru, this message translates to:
  /// **'Авто'**
  String get readerToneAuto;

  /// No description provided for @readerToneWhite.
  ///
  /// In ru, this message translates to:
  /// **'Белая'**
  String get readerToneWhite;

  /// No description provided for @readerTonePaper.
  ///
  /// In ru, this message translates to:
  /// **'Бумага'**
  String get readerTonePaper;

  /// No description provided for @readerToneGray.
  ///
  /// In ru, this message translates to:
  /// **'Серая'**
  String get readerToneGray;

  /// No description provided for @readerToneNight.
  ///
  /// In ru, this message translates to:
  /// **'Ночь'**
  String get readerToneNight;

  /// No description provided for @readerToneLabel.
  ///
  /// In ru, this message translates to:
  /// **'Тема страницы: {name}'**
  String readerToneLabel(String name);

  /// No description provided for @readerLineHeight.
  ///
  /// In ru, this message translates to:
  /// **'Межстрочный интервал'**
  String get readerLineHeight;

  /// No description provided for @readerSpacingTight.
  ///
  /// In ru, this message translates to:
  /// **'Плотно'**
  String get readerSpacingTight;

  /// No description provided for @readerSpacingNormal.
  ///
  /// In ru, this message translates to:
  /// **'Обычно'**
  String get readerSpacingNormal;

  /// No description provided for @readerSpacingLoose.
  ///
  /// In ru, this message translates to:
  /// **'Свободно'**
  String get readerSpacingLoose;

  /// No description provided for @readerMarginsHead.
  ///
  /// In ru, this message translates to:
  /// **'Поля'**
  String get readerMarginsHead;

  /// No description provided for @readerMarginNarrow.
  ///
  /// In ru, this message translates to:
  /// **'Узкие'**
  String get readerMarginNarrow;

  /// No description provided for @readerMarginNormal.
  ///
  /// In ru, this message translates to:
  /// **'Обычные'**
  String get readerMarginNormal;

  /// No description provided for @readerMarginWide.
  ///
  /// In ru, this message translates to:
  /// **'Широкие'**
  String get readerMarginWide;

  /// No description provided for @readerJustifyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Выравнивание по ширине'**
  String get readerJustifyTitle;

  /// No description provided for @readerSwipeSectionTitle.
  ///
  /// In ru, this message translates to:
  /// **'Свайп листает раздел'**
  String get readerSwipeSectionTitle;

  /// No description provided for @readerSwipeScreenSub.
  ///
  /// In ru, this message translates to:
  /// **'Иначе — экран'**
  String get readerSwipeScreenSub;

  /// No description provided for @transferIntro.
  ///
  /// In ru, this message translates to:
  /// **'Приложение не содержит книг и не скачивает их из сети. Сюда можно перенести свои файлы EPUB, купленные в официальных магазинах, например на ЛитРес.'**
  String get transferIntro;

  /// No description provided for @transferImporting.
  ///
  /// In ru, this message translates to:
  /// **'Импорт…'**
  String get transferImporting;

  /// No description provided for @transferImportOne.
  ///
  /// In ru, this message translates to:
  /// **'Импортировать EPUB'**
  String get transferImportOne;

  /// No description provided for @transferImportMany.
  ///
  /// In ru, this message translates to:
  /// **'Импортировать несколько EPUB'**
  String get transferImportMany;

  /// No description provided for @transferHowHead.
  ///
  /// In ru, this message translates to:
  /// **'Как перенести книгу'**
  String get transferHowHead;

  /// No description provided for @transferStep1.
  ///
  /// In ru, this message translates to:
  /// **'1. Купите книгу в официальном магазине, например на ЛитРес.'**
  String get transferStep1;

  /// No description provided for @transferStep2.
  ///
  /// In ru, this message translates to:
  /// **'2. Скачайте свой файл EPUB без защиты DRM на устройство.'**
  String get transferStep2;

  /// No description provided for @transferStep3.
  ///
  /// In ru, this message translates to:
  /// **'3. Нажмите «Импортировать EPUB» или «Импортировать несколько EPUB» и выберите один или несколько файлов.'**
  String get transferStep3;

  /// No description provided for @transferStep4.
  ///
  /// In ru, this message translates to:
  /// **'4. Приложение предложит раздел для каждой знакомой книги; при совпадении лишние можно положить в «Другие книги». Незнакомые книги добавляются в «Другие книги» сразу.'**
  String get transferStep4;

  /// No description provided for @transferNote.
  ///
  /// In ru, this message translates to:
  /// **'Поддерживаются файлы EPUB до 12 МБ без DRM. Файлы читаются локально и не отправляются в сеть. Заметки привязаны к конкретному файлу; при замене книги они остаются у прежнего файла.'**
  String get transferNote;

  /// No description provided for @transferBuyHead.
  ///
  /// In ru, this message translates to:
  /// **'Купить книги'**
  String get transferBuyHead;

  /// No description provided for @transferLitresCatalog.
  ///
  /// In ru, this message translates to:
  /// **'ЛитРес • каталог'**
  String get transferLitresCatalog;

  /// No description provided for @transferLitresCatalogSub.
  ///
  /// In ru, this message translates to:
  /// **'Официальный магазин электронных книг'**
  String get transferLitresCatalogSub;

  /// No description provided for @transferLitresSearch.
  ///
  /// In ru, this message translates to:
  /// **'ЛитРес • поиск книг ВДА'**
  String get transferLitresSearch;

  /// No description provided for @transferLitresSearchSub.
  ///
  /// In ru, this message translates to:
  /// **'Поиск по названию или автору'**
  String get transferLitresSearchSub;

  /// No description provided for @transferNoneLoaded.
  ///
  /// In ru, this message translates to:
  /// **'Книги не загружены'**
  String get transferNoneLoaded;

  /// No description provided for @transferDone.
  ///
  /// In ru, this message translates to:
  /// **'Импорт завершён'**
  String get transferDone;

  /// No description provided for @transferLoaded.
  ///
  /// In ru, this message translates to:
  /// **'Загружено: {n}'**
  String transferLoaded(int n);

  /// No description provided for @transferNotLoaded.
  ///
  /// In ru, this message translates to:
  /// **'Не загружено: {n}'**
  String transferNotLoaded(int n);

  /// No description provided for @transferBusy.
  ///
  /// In ru, this message translates to:
  /// **'Импорт уже выполняется'**
  String get transferBusy;

  /// No description provided for @transferPickerFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось открыть выбор файлов'**
  String get transferPickerFailed;

  /// No description provided for @transferNeedEpub.
  ///
  /// In ru, this message translates to:
  /// **'{file}: нужен файл EPUB'**
  String transferNeedEpub(String file);

  /// No description provided for @transferFileTooLarge.
  ///
  /// In ru, this message translates to:
  /// **'файл больше 12 МБ'**
  String get transferFileTooLarge;

  /// No description provided for @transferFileUnreadable.
  ///
  /// In ru, this message translates to:
  /// **'{file}: не удалось прочитать EPUB (нужен файл без DRM до 12 МБ)'**
  String transferFileUnreadable(String file);

  /// No description provided for @transferCancelled.
  ///
  /// In ru, this message translates to:
  /// **'Импорт отменён'**
  String get transferCancelled;

  /// No description provided for @transferBookLoaded.
  ///
  /// In ru, this message translates to:
  /// **'Книга загружена'**
  String get transferBookLoaded;

  /// No description provided for @transferBooksLoaded.
  ///
  /// In ru, this message translates to:
  /// **'Загружено книг: {n}'**
  String transferBooksLoaded(int n);

  /// No description provided for @transferAlreadyInLibrary.
  ///
  /// In ru, this message translates to:
  /// **'{file}: книга уже в библиотеке'**
  String transferAlreadyInLibrary(String file);

  /// No description provided for @transferDuplicateFile.
  ///
  /// In ru, this message translates to:
  /// **'{file}: этот файл выбран дважды'**
  String transferDuplicateFile(String file);

  /// No description provided for @transferSlotTaken.
  ///
  /// In ru, this message translates to:
  /// **'{file}: для «{slot}» уже выбран другой файл'**
  String transferSlotTaken(String file, String slot);

  /// No description provided for @transferDeleteConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Удалить книгу из библиотеки? Заметки и цитаты сохранятся.'**
  String get transferDeleteConfirm;

  /// No description provided for @transferBookDeleted.
  ///
  /// In ru, this message translates to:
  /// **'Книга удалена'**
  String get transferBookDeleted;

  /// No description provided for @transferReplaceTitle.
  ///
  /// In ru, this message translates to:
  /// **'Заменить книги?'**
  String get transferReplaceTitle;

  /// No description provided for @transferReplaceBody.
  ///
  /// In ru, this message translates to:
  /// **'Новые файлы займут места уже загруженных книг. Заметки и цитаты останутся привязаны к прежним файлам.'**
  String get transferReplaceBody;

  /// No description provided for @transferWhereTitle.
  ///
  /// In ru, this message translates to:
  /// **'Куда добавить книги?'**
  String get transferWhereTitle;

  /// No description provided for @transferWhereBody.
  ///
  /// In ru, this message translates to:
  /// **'Выберите раздел для каждой книги. Если несколько книг претендуют на одно место, лишние можно положить в «Другие книги».'**
  String get transferWhereBody;

  /// No description provided for @quotesTitle.
  ///
  /// In ru, this message translates to:
  /// **'Мои цитаты'**
  String get quotesTitle;

  /// No description provided for @quotesFavorites.
  ///
  /// In ru, this message translates to:
  /// **'Избранное'**
  String get quotesFavorites;

  /// No description provided for @quotesBookmarks.
  ///
  /// In ru, this message translates to:
  /// **'Закладки'**
  String get quotesBookmarks;

  /// No description provided for @quotesSearchHint.
  ///
  /// In ru, this message translates to:
  /// **'Текст или источник'**
  String get quotesSearchHint;

  /// No description provided for @quotesNoMatches.
  ///
  /// In ru, this message translates to:
  /// **'Совпадений нет'**
  String get quotesNoMatches;

  /// No description provided for @quotesEmptyFavorites.
  ///
  /// In ru, this message translates to:
  /// **'Выделите слова в книге, ежедневнике или тексте группы. В меню выделения выберите «В избранное». Или отметьте заметку звёздочкой в «Личном блокноте».'**
  String get quotesEmptyFavorites;

  /// No description provided for @quotesEmptyBookmarks.
  ///
  /// In ru, this message translates to:
  /// **'Пока нет закладок. Их можно добавить через выделение текста.'**
  String get quotesEmptyBookmarks;

  /// No description provided for @quotesStar.
  ///
  /// In ru, this message translates to:
  /// **'В избранное'**
  String get quotesStar;

  /// No description provided for @quotesUnstar.
  ///
  /// In ru, this message translates to:
  /// **'Убрать из избранного'**
  String get quotesUnstar;

  /// No description provided for @quotesOpenInBook.
  ///
  /// In ru, this message translates to:
  /// **'Открыть в книге'**
  String get quotesOpenInBook;

  /// No description provided for @quotesOpenInGroup.
  ///
  /// In ru, this message translates to:
  /// **'Открыть на группе'**
  String get quotesOpenInGroup;

  /// No description provided for @quotesOpenNote.
  ///
  /// In ru, this message translates to:
  /// **'Открыть заметку'**
  String get quotesOpenNote;

  /// No description provided for @quotesOpenPreamble.
  ///
  /// In ru, this message translates to:
  /// **'Открыть преамбулу'**
  String get quotesOpenPreamble;

  /// No description provided for @quotesSaved.
  ///
  /// In ru, this message translates to:
  /// **'Сохранено в «Мои цитаты»'**
  String get quotesSaved;

  /// No description provided for @quotesUnstarred.
  ///
  /// In ru, this message translates to:
  /// **'Убрано из избранного'**
  String get quotesUnstarred;

  /// No description provided for @sourceGroups.
  ///
  /// In ru, this message translates to:
  /// **'Группы'**
  String get sourceGroups;

  /// No description provided for @sourceMeetingNotes.
  ///
  /// In ru, this message translates to:
  /// **'Заметки с группы'**
  String get sourceMeetingNotes;

  /// No description provided for @sourcePreambles.
  ///
  /// In ru, this message translates to:
  /// **'Преамбулы'**
  String get sourcePreambles;

  /// No description provided for @sourceDaily.
  ///
  /// In ru, this message translates to:
  /// **'Ежедневник'**
  String get sourceDaily;

  /// No description provided for @sourceBook.
  ///
  /// In ru, this message translates to:
  /// **'Книга'**
  String get sourceBook;

  /// No description provided for @annTitle.
  ///
  /// In ru, this message translates to:
  /// **'Закладки и заметки'**
  String get annTitle;

  /// No description provided for @annEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Выделите фразу в тексте и выберите «Закладка», «Заметка» или «Маркер».'**
  String get annEmpty;

  /// No description provided for @annBookmarks.
  ///
  /// In ru, this message translates to:
  /// **'Закладки'**
  String get annBookmarks;

  /// No description provided for @annNotes.
  ///
  /// In ru, this message translates to:
  /// **'Заметки'**
  String get annNotes;

  /// No description provided for @annMarks.
  ///
  /// In ru, this message translates to:
  /// **'Маркер'**
  String get annMarks;

  /// No description provided for @annFragment.
  ///
  /// In ru, this message translates to:
  /// **'Фрагмент'**
  String get annFragment;

  /// No description provided for @annNote.
  ///
  /// In ru, this message translates to:
  /// **'Заметка'**
  String get annNote;

  /// No description provided for @annToText.
  ///
  /// In ru, this message translates to:
  /// **'К тексту'**
  String get annToText;

  /// No description provided for @annRemove.
  ///
  /// In ru, this message translates to:
  /// **'Убрать'**
  String get annRemove;

  /// No description provided for @annRemoved.
  ///
  /// In ru, this message translates to:
  /// **'Отметка убрана'**
  String get annRemoved;

  /// No description provided for @annAddBookmark.
  ///
  /// In ru, this message translates to:
  /// **'Закладка'**
  String get annAddBookmark;

  /// No description provided for @annRemoveBookmark.
  ///
  /// In ru, this message translates to:
  /// **'Убрать закладку'**
  String get annRemoveBookmark;

  /// No description provided for @annRemoveMark.
  ///
  /// In ru, this message translates to:
  /// **'Снять маркер'**
  String get annRemoveMark;

  /// No description provided for @annBookmarkAdded.
  ///
  /// In ru, this message translates to:
  /// **'Закладка добавлена'**
  String get annBookmarkAdded;

  /// No description provided for @annBookmarkRemoved.
  ///
  /// In ru, this message translates to:
  /// **'Закладка убрана'**
  String get annBookmarkRemoved;

  /// No description provided for @annToTopicQuestions.
  ///
  /// In ru, this message translates to:
  /// **'В вопросы темы'**
  String get annToTopicQuestions;

  /// No description provided for @annToStep.
  ///
  /// In ru, this message translates to:
  /// **'В шаг {n}'**
  String annToStep(int n);

  /// No description provided for @fieldComment.
  ///
  /// In ru, this message translates to:
  /// **'Комментарий'**
  String get fieldComment;

  /// No description provided for @searchTitle.
  ///
  /// In ru, this message translates to:
  /// **'Поиск'**
  String get searchTitle;

  /// No description provided for @searchHint.
  ///
  /// In ru, this message translates to:
  /// **'Поиск по записям, цитатам и книгам'**
  String get searchHint;

  /// No description provided for @searchEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Ничего не найдено'**
  String get searchEmpty;

  /// No description provided for @searchPrompt.
  ///
  /// In ru, this message translates to:
  /// **'Введите хотя бы две буквы. Поиск идёт только на устройстве.'**
  String get searchPrompt;

  /// No description provided for @searchGroupEntries.
  ///
  /// In ru, this message translates to:
  /// **'Записи'**
  String get searchGroupEntries;

  /// No description provided for @searchGroupQuotes.
  ///
  /// In ru, this message translates to:
  /// **'Цитаты и заметки'**
  String get searchGroupQuotes;

  /// No description provided for @searchGroupPreambles.
  ///
  /// In ru, this message translates to:
  /// **'Преамбулы'**
  String get searchGroupPreambles;

  /// No description provided for @searchGroupBooks.
  ///
  /// In ru, this message translates to:
  /// **'Книги'**
  String get searchGroupBooks;

  /// No description provided for @searchFragment.
  ///
  /// In ru, this message translates to:
  /// **'Фрагмент'**
  String get searchFragment;

  /// No description provided for @searchPreamble.
  ///
  /// In ru, this message translates to:
  /// **'Преамбула'**
  String get searchPreamble;

  /// No description provided for @calmTitle.
  ///
  /// In ru, this message translates to:
  /// **'Самоуспокоение'**
  String get calmTitle;

  /// No description provided for @calmOwnCard.
  ///
  /// In ru, this message translates to:
  /// **'Моя карточка'**
  String get calmOwnCard;

  /// No description provided for @calmRemoveConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Убрать эту карточку?'**
  String get calmRemoveConfirm;

  /// No description provided for @calmRemove.
  ///
  /// In ru, this message translates to:
  /// **'Убрать'**
  String get calmRemove;

  /// No description provided for @calmPrev.
  ///
  /// In ru, this message translates to:
  /// **'Предыдущая карточка'**
  String get calmPrev;

  /// No description provided for @calmNext.
  ///
  /// In ru, this message translates to:
  /// **'Следующая карточка'**
  String get calmNext;

  /// No description provided for @calmCounter.
  ///
  /// In ru, this message translates to:
  /// **'{n} из {total}'**
  String calmCounter(int n, int total);

  /// No description provided for @calmChipPeers.
  ///
  /// In ru, this message translates to:
  /// **'Попутчики'**
  String get calmChipPeers;

  /// No description provided for @calmChipOwn.
  ///
  /// In ru, this message translates to:
  /// **'Своя карточка'**
  String get calmChipOwn;

  /// No description provided for @calmOwnPrompt.
  ///
  /// In ru, this message translates to:
  /// **'Что помогает именно мне'**
  String get calmOwnPrompt;

  /// No description provided for @calmFooter.
  ///
  /// In ru, this message translates to:
  /// **'Короткие подсказки, не медицинская помощь.'**
  String get calmFooter;

  /// No description provided for @calmBreathTitle.
  ///
  /// In ru, this message translates to:
  /// **'Выдох длиннее вдоха'**
  String get calmBreathTitle;

  /// No description provided for @calmBreathBody.
  ///
  /// In ru, this message translates to:
  /// **'Вдохни носом на четыре счёта. Выдохни ртом на шесть. Повтори пять раз. Плечи можно опустить.'**
  String get calmBreathBody;

  /// No description provided for @calmFiveTitle.
  ///
  /// In ru, this message translates to:
  /// **'Пять опор вокруг'**
  String get calmFiveTitle;

  /// No description provided for @calmFiveBody.
  ///
  /// In ru, this message translates to:
  /// **'Назови про себя пять предметов, которые видишь. Четыре звука. Три ощущения в теле. Два запаха. Один вкус.'**
  String get calmFiveBody;

  /// No description provided for @calmFeetTitle.
  ///
  /// In ru, this message translates to:
  /// **'Стопы на полу'**
  String get calmFeetTitle;

  /// No description provided for @calmFeetBody.
  ///
  /// In ru, this message translates to:
  /// **'Поставь обе стопы на пол. Почувствуй, как пол держит тебя. Слегка надави пятками и отпусти.'**
  String get calmFeetBody;

  /// No description provided for @calmHereTitle.
  ///
  /// In ru, this message translates to:
  /// **'Где я и сколько мне лет'**
  String get calmHereTitle;

  /// No description provided for @calmHereBody.
  ///
  /// In ru, this message translates to:
  /// **'Назови сегодняшнюю дату, место, где находишься, и свой возраст. То, что всплыло, могло случиться давно. Сейчас ты взрослый и можешь выбирать.'**
  String get calmHereBody;

  /// No description provided for @calmParentTitle.
  ///
  /// In ru, this message translates to:
  /// **'Слова любящего родителя'**
  String get calmParentTitle;

  /// No description provided for @calmParentBody.
  ///
  /// In ru, this message translates to:
  /// **'Я с тобой. Тебе не нужно справляться в одиночку. Это чувство сильное, и оно пройдёт. Чувствовать это не стыдно.'**
  String get calmParentBody;

  /// No description provided for @calmWaterTitle.
  ///
  /// In ru, this message translates to:
  /// **'Прохладная вода'**
  String get calmWaterTitle;

  /// No description provided for @calmWaterBody.
  ///
  /// In ru, this message translates to:
  /// **'Умойся прохладной водой или подержи руки под струёй полминуты. Заметь температуру и ощущение на коже.'**
  String get calmWaterBody;

  /// No description provided for @calmWaitTitle.
  ///
  /// In ru, this message translates to:
  /// **'Не решать сейчас'**
  String get calmWaitTitle;

  /// No description provided for @calmWaitBody.
  ///
  /// In ru, this message translates to:
  /// **'Важное решение может подождать двадцать минут. Выпей воды, пройдись, подыши. Потом вернись к вопросу.'**
  String get calmWaitBody;

  /// No description provided for @calmHelpTitle.
  ///
  /// In ru, this message translates to:
  /// **'Позвать на помощь'**
  String get calmHelpTitle;

  /// No description provided for @calmHelpBody.
  ///
  /// In ru, this message translates to:
  /// **'Напиши или позвони тому, кому доверяешь. Можно начать с одной фразы: «Мне сейчас трудно, можешь побыть на связи?»'**
  String get calmHelpBody;

  /// No description provided for @reviewTitle.
  ///
  /// In ru, this message translates to:
  /// **'Обзор недели'**
  String get reviewTitle;

  /// No description provided for @reviewPrev.
  ///
  /// In ru, this message translates to:
  /// **'Предыдущая неделя'**
  String get reviewPrev;

  /// No description provided for @reviewNext.
  ///
  /// In ru, this message translates to:
  /// **'Следующая неделя'**
  String get reviewNext;

  /// No description provided for @reviewEmpty.
  ///
  /// In ru, this message translates to:
  /// **'За эту неделю записей нет. Это не оценка: обзор просто собирает то, что уже записано.'**
  String get reviewEmpty;

  /// No description provided for @reviewSummary.
  ///
  /// In ru, this message translates to:
  /// **'Записей: {entries} • дней с записями: {days} из 7 • ответов по шагам: {answers}'**
  String reviewSummary(int entries, int days, int answers);

  /// No description provided for @reviewFeelings.
  ///
  /// In ru, this message translates to:
  /// **'Чувства'**
  String get reviewFeelings;

  /// No description provided for @reviewThemes.
  ///
  /// In ru, this message translates to:
  /// **'Метки ситуаций'**
  String get reviewThemes;

  /// No description provided for @reviewNotes.
  ///
  /// In ru, this message translates to:
  /// **'Итоги недель по шагам'**
  String get reviewNotes;

  /// No description provided for @reviewTile.
  ///
  /// In ru, this message translates to:
  /// **'Что я замечаю'**
  String get reviewTile;

  /// No description provided for @reviewCalendar.
  ///
  /// In ru, this message translates to:
  /// **'Календарь чувств'**
  String get reviewCalendar;

  /// No description provided for @reviewFooter.
  ///
  /// In ru, this message translates to:
  /// **'Подсчёт выполняется на устройстве. Причины и диагнозы не определяются.'**
  String get reviewFooter;

  /// No description provided for @weekdayMon.
  ///
  /// In ru, this message translates to:
  /// **'Пн'**
  String get weekdayMon;

  /// No description provided for @weekdayTue.
  ///
  /// In ru, this message translates to:
  /// **'Вт'**
  String get weekdayTue;

  /// No description provided for @weekdayWed.
  ///
  /// In ru, this message translates to:
  /// **'Ср'**
  String get weekdayWed;

  /// No description provided for @weekdayThu.
  ///
  /// In ru, this message translates to:
  /// **'Чт'**
  String get weekdayThu;

  /// No description provided for @weekdayFri.
  ///
  /// In ru, this message translates to:
  /// **'Пт'**
  String get weekdayFri;

  /// No description provided for @weekdaySat.
  ///
  /// In ru, this message translates to:
  /// **'Сб'**
  String get weekdaySat;

  /// No description provided for @weekdaySun.
  ///
  /// In ru, this message translates to:
  /// **'Вс'**
  String get weekdaySun;

  /// No description provided for @fieldAnswer.
  ///
  /// In ru, this message translates to:
  /// **'Ответ'**
  String get fieldAnswer;

  /// No description provided for @fieldEntry.
  ///
  /// In ru, this message translates to:
  /// **'Запись'**
  String get fieldEntry;

  /// No description provided for @fieldSituation.
  ///
  /// In ru, this message translates to:
  /// **'Ситуация'**
  String get fieldSituation;

  /// No description provided for @fieldMyFeelings.
  ///
  /// In ru, this message translates to:
  /// **'Мои чувства'**
  String get fieldMyFeelings;

  /// No description provided for @fieldThoughts.
  ///
  /// In ru, this message translates to:
  /// **'Мысли'**
  String get fieldThoughts;

  /// No description provided for @fieldInnerCritic.
  ///
  /// In ru, this message translates to:
  /// **'Внутренний Критик'**
  String get fieldInnerCritic;

  /// No description provided for @fieldLovingParent.
  ///
  /// In ru, this message translates to:
  /// **'Любящий родитель'**
  String get fieldLovingParent;

  /// No description provided for @fieldWhatCanIDo.
  ///
  /// In ru, this message translates to:
  /// **'Что можно сделать'**
  String get fieldWhatCanIDo;

  /// No description provided for @fieldReviewRepeated.
  ///
  /// In ru, this message translates to:
  /// **'Что повторялось'**
  String get fieldReviewRepeated;

  /// No description provided for @fieldReviewHelped.
  ///
  /// In ru, this message translates to:
  /// **'Что помогало'**
  String get fieldReviewHelped;

  /// No description provided for @fieldReviewNext.
  ///
  /// In ru, this message translates to:
  /// **'Что возьму в следующую неделю'**
  String get fieldReviewNext;

  /// No description provided for @fieldWeekNoteLearned.
  ///
  /// In ru, this message translates to:
  /// **'Что я понял за эту неделю'**
  String get fieldWeekNoteLearned;

  /// No description provided for @fieldWeekNoteNext.
  ///
  /// In ru, this message translates to:
  /// **'Что беру в следующую'**
  String get fieldWeekNoteNext;

  /// No description provided for @fieldPartWhen.
  ///
  /// In ru, this message translates to:
  /// **'Когда появляется'**
  String get fieldPartWhen;

  /// No description provided for @fieldPartFeels.
  ///
  /// In ru, this message translates to:
  /// **'Что чувствует'**
  String get fieldPartFeels;

  /// No description provided for @fieldPartProtects.
  ///
  /// In ru, this message translates to:
  /// **'От чего защищает'**
  String get fieldPartProtects;

  /// No description provided for @fieldPartNeeds.
  ///
  /// In ru, this message translates to:
  /// **'Что ей нужно от меня'**
  String get fieldPartNeeds;

  /// No description provided for @partsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Внутренние части'**
  String get partsTitle;

  /// No description provided for @partsIntro.
  ///
  /// In ru, this message translates to:
  /// **'Нажмите на часть, чтобы поговорить с ней от лица любящего родителя. Авторская практика, не текст литературы ВДА.'**
  String get partsIntro;

  /// No description provided for @partsAdd.
  ///
  /// In ru, this message translates to:
  /// **'Добавить часть'**
  String get partsAdd;

  /// No description provided for @partsAddSub.
  ///
  /// In ru, this message translates to:
  /// **'Например: Контролёр, Спасатель'**
  String get partsAddSub;

  /// No description provided for @partsNamePrompt.
  ///
  /// In ru, this message translates to:
  /// **'Название части'**
  String get partsNamePrompt;

  /// No description provided for @partsExists.
  ///
  /// In ru, this message translates to:
  /// **'Такая часть уже есть'**
  String get partsExists;

  /// No description provided for @partsKid.
  ///
  /// In ru, this message translates to:
  /// **'Внутренний ребёнок'**
  String get partsKid;

  /// No description provided for @partsTeen.
  ///
  /// In ru, this message translates to:
  /// **'Внутренний подросток'**
  String get partsTeen;

  /// No description provided for @partsCritic.
  ///
  /// In ru, this message translates to:
  /// **'Внутренний Критик'**
  String get partsCritic;

  /// No description provided for @partsParent.
  ///
  /// In ru, this message translates to:
  /// **'Любящий родитель'**
  String get partsParent;

  /// No description provided for @partsOpener1.
  ///
  /// In ru, this message translates to:
  /// **'Я рядом. Что ты сейчас чувствуешь?'**
  String get partsOpener1;

  /// No description provided for @partsOpener2.
  ///
  /// In ru, this message translates to:
  /// **'Чего ты боишься?'**
  String get partsOpener2;

  /// No description provided for @partsOpener3.
  ///
  /// In ru, this message translates to:
  /// **'Что тебе сейчас нужно?'**
  String get partsOpener3;

  /// No description provided for @partsOpener4.
  ///
  /// In ru, this message translates to:
  /// **'Спасибо, что бережёшь меня.'**
  String get partsOpener4;

  /// No description provided for @partsAbout.
  ///
  /// In ru, this message translates to:
  /// **'О части'**
  String get partsAbout;

  /// No description provided for @partsAboutSub.
  ///
  /// In ru, this message translates to:
  /// **'Когда появляется, что чувствует, от чего защищает'**
  String get partsAboutSub;

  /// No description provided for @partsQuestions.
  ///
  /// In ru, this message translates to:
  /// **'Запись по вопросам'**
  String get partsQuestions;

  /// No description provided for @partsPast.
  ///
  /// In ru, this message translates to:
  /// **'Прошлые диалоги • {n}'**
  String partsPast(int n);

  /// No description provided for @partsRemoveConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Убрать часть с карты? Диалоги останутся в журнале.'**
  String get partsRemoveConfirm;

  /// No description provided for @partsRemove.
  ///
  /// In ru, this message translates to:
  /// **'Убрать с карты'**
  String get partsRemove;

  /// No description provided for @partsSpeaks.
  ///
  /// In ru, this message translates to:
  /// **'Говорит: {name}'**
  String partsSpeaks(String name);

  /// No description provided for @partsSend.
  ///
  /// In ru, this message translates to:
  /// **'Добавить реплику'**
  String get partsSend;

  /// No description provided for @stepAlreadyAdded.
  ///
  /// In ru, this message translates to:
  /// **'Уже добавлено'**
  String get stepAlreadyAdded;

  /// No description provided for @stepAdded.
  ///
  /// In ru, this message translates to:
  /// **'Добавлено • {unit}'**
  String stepAdded(String unit);

  /// No description provided for @stepLoadGuideFirst.
  ///
  /// In ru, this message translates to:
  /// **'Сначала загрузите путеводитель в разделе «Книги» или добавьте вопросы вручную'**
  String get stepLoadGuideFirst;

  /// No description provided for @stepLoadWorkbookFirst.
  ///
  /// In ru, this message translates to:
  /// **'Сначала загрузите Жёлтую тетрадь или добавьте вопросы вручную'**
  String get stepLoadWorkbookFirst;

  /// No description provided for @stepItemsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Пункты • {unit}'**
  String stepItemsTitle(String unit);

  /// No description provided for @stepItemsIntro.
  ///
  /// In ru, this message translates to:
  /// **'Проверьте распознавание. Отметьте пункты своего шага по порядку книги. Отдельный абзац можно добавить из читалки.'**
  String get stepItemsIntro;

  /// No description provided for @stepAddCount.
  ///
  /// In ru, this message translates to:
  /// **'Добавить: {n}'**
  String stepAddCount(int n);

  /// No description provided for @meetingSmallGroup.
  ///
  /// In ru, this message translates to:
  /// **'Малая группа • {unit}'**
  String meetingSmallGroup(String unit);

  /// No description provided for @meetingReadyToRead.
  ///
  /// In ru, this message translates to:
  /// **'Что я готов прочитать'**
  String get meetingReadyToRead;

  /// No description provided for @meetingNoteSub.
  ///
  /// In ru, this message translates to:
  /// **'Записать мысль с группы • теги и цитаты'**
  String get meetingNoteSub;

  /// No description provided for @meetingAllSheet.
  ///
  /// In ru, this message translates to:
  /// **'Общий лист'**
  String get meetingAllSheet;

  /// No description provided for @meetingHideAnswers.
  ///
  /// In ru, this message translates to:
  /// **'Скрыть ответы'**
  String get meetingHideAnswers;

  /// No description provided for @stepItemN.
  ///
  /// In ru, this message translates to:
  /// **'Пункт {n}'**
  String stepItemN(int n);

  /// No description provided for @meetingAnswerOrAdd.
  ///
  /// In ru, this message translates to:
  /// **'Ответить или дополнить'**
  String get meetingAnswerOrAdd;

  /// No description provided for @meetingAfterTitle.
  ///
  /// In ru, this message translates to:
  /// **'Заметка после встречи'**
  String get meetingAfterTitle;

  /// No description provided for @meetingAfterPage.
  ///
  /// In ru, this message translates to:
  /// **'После встречи'**
  String get meetingAfterPage;

  /// No description provided for @meetingAfterResonated.
  ///
  /// In ru, this message translates to:
  /// **'Что откликнулось'**
  String get meetingAfterResonated;

  /// No description provided for @meetingAfterTry.
  ///
  /// In ru, this message translates to:
  /// **'Что хочу попробовать'**
  String get meetingAfterTry;

  /// No description provided for @stepItemTextPrompt.
  ///
  /// In ru, this message translates to:
  /// **'Текст пункта'**
  String get stepItemTextPrompt;

  /// No description provided for @stepPickGuideQuestions.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать вопросы из путеводителя'**
  String get stepPickGuideQuestions;

  /// No description provided for @stepPickWorkbook.
  ///
  /// In ru, this message translates to:
  /// **'Разобрать пункты Жёлтой тетради'**
  String get stepPickWorkbook;

  /// No description provided for @stepAddQuestionManual.
  ///
  /// In ru, this message translates to:
  /// **'Добавить вопрос вручную'**
  String get stepAddQuestionManual;

  /// No description provided for @stepAddOwnTopic.
  ///
  /// In ru, this message translates to:
  /// **'Добавить свою тему'**
  String get stepAddOwnTopic;

  /// No description provided for @stepTopicName.
  ///
  /// In ru, this message translates to:
  /// **'Название темы'**
  String get stepTopicName;

  /// No description provided for @stepCheckQueue.
  ///
  /// In ru, this message translates to:
  /// **'Проверить очередь • {n}'**
  String stepCheckQueue(int n);

  /// No description provided for @stepQueueTitle.
  ///
  /// In ru, this message translates to:
  /// **'Очередь'**
  String get stepQueueTitle;

  /// No description provided for @stepEditOrClear.
  ///
  /// In ru, this message translates to:
  /// **'Изменить или очистить для удаления'**
  String get stepEditOrClear;

  /// No description provided for @stepPrompt1.
  ///
  /// In ru, this message translates to:
  /// **'Что я больше не могу контролировать?'**
  String get stepPrompt1;

  /// No description provided for @stepPrompt2.
  ///
  /// In ru, this message translates to:
  /// **'Где я нахожу поддержку?'**
  String get stepPrompt2;

  /// No description provided for @stepPrompt3.
  ///
  /// In ru, this message translates to:
  /// **'Какой выбор я могу сделать сегодня?'**
  String get stepPrompt3;

  /// No description provided for @stepPrompt4.
  ///
  /// In ru, this message translates to:
  /// **'Что я замечаю в истории семьи?'**
  String get stepPrompt4;

  /// No description provided for @stepPrompt5.
  ///
  /// In ru, this message translates to:
  /// **'С кем мне безопасно поделиться?'**
  String get stepPrompt5;

  /// No description provided for @stepPrompt6.
  ///
  /// In ru, this message translates to:
  /// **'Какая защита мне больше не нужна?'**
  String get stepPrompt6;

  /// No description provided for @stepPrompt7.
  ///
  /// In ru, this message translates to:
  /// **'О какой помощи я хочу попросить?'**
  String get stepPrompt7;

  /// No description provided for @stepPrompt8.
  ///
  /// In ru, this message translates to:
  /// **'Какой ущерб я причинил и к чему готов?'**
  String get stepPrompt8;

  /// No description provided for @stepPrompt9.
  ///
  /// In ru, this message translates to:
  /// **'Как исправить последствия, не причиняя нового вреда?'**
  String get stepPrompt9;

  /// No description provided for @stepPrompt10.
  ///
  /// In ru, this message translates to:
  /// **'Что сегодня требует внимания?'**
  String get stepPrompt10;

  /// No description provided for @stepPrompt11.
  ///
  /// In ru, this message translates to:
  /// **'Что помогает мне остановиться и прислушаться?'**
  String get stepPrompt11;

  /// No description provided for @stepPrompt12.
  ///
  /// In ru, this message translates to:
  /// **'Чем я могу поделиться, уважая границы?'**
  String get stepPrompt12;

  /// No description provided for @stepRoundsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Продолжить или начать заново'**
  String get stepRoundsTitle;

  /// No description provided for @stepNewRound.
  ///
  /// In ru, this message translates to:
  /// **'Новый круг'**
  String get stepNewRound;

  /// No description provided for @stepRoundName.
  ///
  /// In ru, this message translates to:
  /// **'Название круга'**
  String get stepRoundName;

  /// No description provided for @stepWeekOf.
  ///
  /// In ru, this message translates to:
  /// **'Неделя {n} из {total}'**
  String stepWeekOf(int n, int total);

  /// No description provided for @stepPlanButton.
  ///
  /// In ru, this message translates to:
  /// **'План'**
  String get stepPlanButton;

  /// No description provided for @stepAnswersLine.
  ///
  /// In ru, this message translates to:
  /// **'Ответы: {done} из {total}'**
  String stepAnswersLine(int done, int total);

  /// No description provided for @stepAnswersOverall.
  ///
  /// In ru, this message translates to:
  /// **' • всего {filled} из {total}'**
  String stepAnswersOverall(int filled, int total);

  /// No description provided for @meetingReadAtMeeting.
  ///
  /// In ru, this message translates to:
  /// **'Читать на встрече'**
  String get meetingReadAtMeeting;

  /// No description provided for @stepWeekDoneNext.
  ///
  /// In ru, this message translates to:
  /// **'Неделя завершена • к неделе {n}'**
  String stepWeekDoneNext(int n);

  /// No description provided for @stepGoToWeek.
  ///
  /// In ru, this message translates to:
  /// **'Перейти к неделе {n}'**
  String stepGoToWeek(int n);

  /// No description provided for @stepAddOwnQuestion.
  ///
  /// In ru, this message translates to:
  /// **'Добавить свой вопрос'**
  String get stepAddOwnQuestion;

  /// No description provided for @stepParentPractices.
  ///
  /// In ru, this message translates to:
  /// **'Практики любящего родителя'**
  String get stepParentPractices;

  /// No description provided for @stepToolsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Инструменты шага {n}'**
  String stepToolsTitle(int n);

  /// No description provided for @stepFamilyEx1.
  ///
  /// In ru, this message translates to:
  /// **'Упражнение 1 • семейное дерево'**
  String get stepFamilyEx1;

  /// No description provided for @stepWorkbookForms.
  ///
  /// In ru, this message translates to:
  /// **'Упражнения и таблицы из тетради'**
  String get stepWorkbookForms;

  /// No description provided for @stepFamilyTree.
  ///
  /// In ru, this message translates to:
  /// **'Семейное дерево'**
  String get stepFamilyTree;

  /// No description provided for @stepResentments.
  ///
  /// In ru, this message translates to:
  /// **'Инвентаризация обид'**
  String get stepResentments;

  /// No description provided for @stepAmends.
  ///
  /// In ru, this message translates to:
  /// **'Ущерб и возмещение'**
  String get stepAmends;

  /// No description provided for @stepEveningReview.
  ///
  /// In ru, this message translates to:
  /// **'Вечерний обзор'**
  String get stepEveningReview;

  /// No description provided for @stepEveningQ1.
  ///
  /// In ru, this message translates to:
  /// **'За что я себе благодарен?'**
  String get stepEveningQ1;

  /// No description provided for @stepEveningQ2.
  ///
  /// In ru, this message translates to:
  /// **'Где мне было трудно?'**
  String get stepEveningQ2;

  /// No description provided for @stepEveningQ3.
  ///
  /// In ru, this message translates to:
  /// **'Что можно исправить завтра?'**
  String get stepEveningQ3;

  /// No description provided for @stepMyAnswers.
  ///
  /// In ru, this message translates to:
  /// **'Мои ответы • {unit}'**
  String stepMyAnswers(String unit);

  /// No description provided for @stepMyAnswersSub.
  ///
  /// In ru, this message translates to:
  /// **'Всё по порядку недель, только чтение'**
  String get stepMyAnswersSub;

  /// No description provided for @stepSetupQuestions.
  ///
  /// In ru, this message translates to:
  /// **'Настроить вопросы'**
  String get stepSetupQuestions;

  /// No description provided for @stepMaterials.
  ///
  /// In ru, this message translates to:
  /// **'Материалы по шагу'**
  String get stepMaterials;

  /// No description provided for @stepMaterialsShort.
  ///
  /// In ru, this message translates to:
  /// **'Материалы'**
  String get stepMaterialsShort;

  /// No description provided for @stepParentMaterials.
  ///
  /// In ru, this message translates to:
  /// **'Материалы любящего родителя'**
  String get stepParentMaterials;

  /// No description provided for @stepReflections.
  ///
  /// In ru, this message translates to:
  /// **'Мои размышления'**
  String get stepReflections;

  /// No description provided for @stepAuthorPrompt.
  ///
  /// In ru, this message translates to:
  /// **'Авторская подсказка'**
  String get stepAuthorPrompt;

  /// No description provided for @stepReflectionHint.
  ///
  /// In ru, this message translates to:
  /// **'Для размышления • авторская подсказка'**
  String get stepReflectionHint;

  /// No description provided for @stepMyAnswerHint.
  ///
  /// In ru, this message translates to:
  /// **'Мой ответ'**
  String get stepMyAnswerHint;

  /// No description provided for @stepExpandAnswer.
  ///
  /// In ru, this message translates to:
  /// **'Развернуть ответ'**
  String get stepExpandAnswer;

  /// No description provided for @stepGuidedAnswer.
  ///
  /// In ru, this message translates to:
  /// **'Ответ по схеме'**
  String get stepGuidedAnswer;

  /// No description provided for @stepUntitled.
  ///
  /// In ru, this message translates to:
  /// **'Без названия'**
  String get stepUntitled;

  /// No description provided for @kitLimitsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Что в моих силах'**
  String get kitLimitsTitle;

  /// No description provided for @kitLimitsQ1.
  ///
  /// In ru, this message translates to:
  /// **'Что произошло'**
  String get kitLimitsQ1;

  /// No description provided for @kitLimitsQ2.
  ///
  /// In ru, this message translates to:
  /// **'На что я не могу повлиять'**
  String get kitLimitsQ2;

  /// No description provided for @kitLimitsQ3.
  ///
  /// In ru, this message translates to:
  /// **'Что мне доступно сегодня'**
  String get kitLimitsQ3;

  /// No description provided for @kitLimitsQ4.
  ///
  /// In ru, this message translates to:
  /// **'К кому я могу обратиться'**
  String get kitLimitsQ4;

  /// No description provided for @kitSupportTitle.
  ///
  /// In ru, this message translates to:
  /// **'Список опор'**
  String get kitSupportTitle;

  /// No description provided for @kitSupportQ1.
  ///
  /// In ru, this message translates to:
  /// **'Кто или что помогает мне вернуться к ясности'**
  String get kitSupportQ1;

  /// No description provided for @kitSupportQ2.
  ///
  /// In ru, this message translates to:
  /// **'Какую помощь мне трудно принять'**
  String get kitSupportQ2;

  /// No description provided for @kitSupportQ3.
  ///
  /// In ru, this message translates to:
  /// **'Как я попрошу о поддержке'**
  String get kitSupportQ3;

  /// No description provided for @kitChoiceTitle.
  ///
  /// In ru, this message translates to:
  /// **'Отпустить контроль'**
  String get kitChoiceTitle;

  /// No description provided for @kitChoiceQ1.
  ///
  /// In ru, this message translates to:
  /// **'Что я пытаюсь контролировать'**
  String get kitChoiceQ1;

  /// No description provided for @kitChoiceQ2.
  ///
  /// In ru, this message translates to:
  /// **'Что я готов доверить Высшей Силе в моём понимании'**
  String get kitChoiceQ2;

  /// No description provided for @kitChoiceQ3.
  ///
  /// In ru, this message translates to:
  /// **'Какой шаг остаётся за мной'**
  String get kitChoiceQ3;

  /// No description provided for @kitFearTitle.
  ///
  /// In ru, this message translates to:
  /// **'Инвентаризация страхов'**
  String get kitFearTitle;

  /// No description provided for @kitFearQ1.
  ///
  /// In ru, this message translates to:
  /// **'Чего я боюсь'**
  String get kitFearQ1;

  /// No description provided for @kitFearQ2.
  ///
  /// In ru, this message translates to:
  /// **'Что я знаю точно'**
  String get kitFearQ2;

  /// No description provided for @kitFearQ3.
  ///
  /// In ru, this message translates to:
  /// **'Что я предполагаю'**
  String get kitFearQ3;

  /// No description provided for @kitFearQ4.
  ///
  /// In ru, this message translates to:
  /// **'Что поможет мне позаботиться о себе'**
  String get kitFearQ4;

  /// No description provided for @kitShareTitle.
  ///
  /// In ru, this message translates to:
  /// **'Подготовка к разговору'**
  String get kitShareTitle;

  /// No description provided for @kitShareQ1.
  ///
  /// In ru, this message translates to:
  /// **'С кем мне безопасно говорить'**
  String get kitShareQ1;

  /// No description provided for @kitShareQ2.
  ///
  /// In ru, this message translates to:
  /// **'Чем я хочу поделиться'**
  String get kitShareQ2;

  /// No description provided for @kitShareQ3.
  ///
  /// In ru, this message translates to:
  /// **'О чём пока не готов говорить'**
  String get kitShareQ3;

  /// No description provided for @kitShareQ4.
  ///
  /// In ru, this message translates to:
  /// **'Как я позабочусь о себе после разговора'**
  String get kitShareQ4;

  /// No description provided for @kitPatternsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Черта выживания и её цена'**
  String get kitPatternsTitle;

  /// No description provided for @kitPatternsQ1.
  ///
  /// In ru, this message translates to:
  /// **'Какая черта проявилась'**
  String get kitPatternsQ1;

  /// No description provided for @kitPatternsQ2.
  ///
  /// In ru, this message translates to:
  /// **'Как она защищала меня раньше'**
  String get kitPatternsQ2;

  /// No description provided for @kitPatternsQ3.
  ///
  /// In ru, this message translates to:
  /// **'Как она мешает сейчас'**
  String get kitPatternsQ3;

  /// No description provided for @kitPatternsQ4.
  ///
  /// In ru, this message translates to:
  /// **'Что я хочу попробовать вместо неё'**
  String get kitPatternsQ4;

  /// No description provided for @kitRequestTitle.
  ///
  /// In ru, this message translates to:
  /// **'Моя просьба о помощи'**
  String get kitRequestTitle;

  /// No description provided for @kitRequestQ1.
  ///
  /// In ru, this message translates to:
  /// **'С чем мне трудно справиться'**
  String get kitRequestQ1;

  /// No description provided for @kitRequestQ2.
  ///
  /// In ru, this message translates to:
  /// **'О чём я хочу попросить'**
  String get kitRequestQ2;

  /// No description provided for @kitRequestQ3.
  ///
  /// In ru, this message translates to:
  /// **'Как я замечу даже небольшую перемену'**
  String get kitRequestQ3;

  /// No description provided for @kitReadyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Список готовности'**
  String get kitReadyTitle;

  /// No description provided for @kitReadyQ1.
  ///
  /// In ru, this message translates to:
  /// **'Псевдоним или инициалы'**
  String get kitReadyQ1;

  /// No description provided for @kitReadyQ2.
  ///
  /// In ru, this message translates to:
  /// **'Какой вред причинил я'**
  String get kitReadyQ2;

  /// No description provided for @kitReadyQ3.
  ///
  /// In ru, this message translates to:
  /// **'К чему я готов сейчас'**
  String get kitReadyQ3;

  /// No description provided for @kitReadyQ4.
  ///
  /// In ru, this message translates to:
  /// **'Что нужно обсудить до действий'**
  String get kitReadyQ4;

  /// No description provided for @kitSafeTitle.
  ///
  /// In ru, this message translates to:
  /// **'Проверка перед возмещением'**
  String get kitSafeTitle;

  /// No description provided for @kitSafeQ1.
  ///
  /// In ru, this message translates to:
  /// **'Что я хочу исправить'**
  String get kitSafeQ1;

  /// No description provided for @kitSafeQ2.
  ///
  /// In ru, this message translates to:
  /// **'Кому контакт может навредить'**
  String get kitSafeQ2;

  /// No description provided for @kitSafeQ3.
  ///
  /// In ru, this message translates to:
  /// **'Какая есть безопасная альтернатива'**
  String get kitSafeQ3;

  /// No description provided for @kitSafeQ4.
  ///
  /// In ru, this message translates to:
  /// **'Что я сначала обсужу с попутчиком'**
  String get kitSafeQ4;

  /// No description provided for @kitPauseTitle.
  ///
  /// In ru, this message translates to:
  /// **'Самоанализ в моменте'**
  String get kitPauseTitle;

  /// No description provided for @kitPauseQ1.
  ///
  /// In ru, this message translates to:
  /// **'Что сейчас со мной'**
  String get kitPauseQ1;

  /// No description provided for @kitPauseQ3.
  ///
  /// In ru, this message translates to:
  /// **'Как я отреагировал'**
  String get kitPauseQ3;

  /// No description provided for @kitPauseQ4.
  ///
  /// In ru, this message translates to:
  /// **'Где моя ответственность'**
  String get kitPauseQ4;

  /// No description provided for @kitPauseQ5.
  ///
  /// In ru, this message translates to:
  /// **'Что можно исправить сейчас'**
  String get kitPauseQ5;

  /// No description provided for @kitReviewTitle.
  ///
  /// In ru, this message translates to:
  /// **'Ежедневная инвентаризация'**
  String get kitReviewTitle;

  /// No description provided for @kitReviewQ1.
  ///
  /// In ru, this message translates to:
  /// **'Что сегодня получилось'**
  String get kitReviewQ1;

  /// No description provided for @kitReviewQ3.
  ///
  /// In ru, this message translates to:
  /// **'Где я действовал по привычке'**
  String get kitReviewQ3;

  /// No description provided for @kitReviewQ4.
  ///
  /// In ru, this message translates to:
  /// **'Где я ошибся и что могу признать'**
  String get kitReviewQ4;

  /// No description provided for @kitReviewQ5.
  ///
  /// In ru, this message translates to:
  /// **'Что стоит исправить без нового вреда'**
  String get kitReviewQ5;

  /// No description provided for @kitReviewQ6.
  ///
  /// In ru, this message translates to:
  /// **'За что похвалю себя'**
  String get kitReviewQ6;

  /// No description provided for @kitReviewQ7.
  ///
  /// In ru, this message translates to:
  /// **'Что попробую завтра'**
  String get kitReviewQ7;

  /// No description provided for @kitThanksTitle.
  ///
  /// In ru, this message translates to:
  /// **'Список благодарностей'**
  String get kitThanksTitle;

  /// No description provided for @kitThanksQ1.
  ///
  /// In ru, this message translates to:
  /// **'Что хорошего я заметил'**
  String get kitThanksQ1;

  /// No description provided for @kitThanksQ2.
  ///
  /// In ru, this message translates to:
  /// **'Кому я благодарен'**
  String get kitThanksQ2;

  /// No description provided for @kitThanksQ3.
  ///
  /// In ru, this message translates to:
  /// **'За что я благодарен себе'**
  String get kitThanksQ3;

  /// No description provided for @kitMorningTitle.
  ///
  /// In ru, this message translates to:
  /// **'Утреннее намерение'**
  String get kitMorningTitle;

  /// No description provided for @kitMorningQ1.
  ///
  /// In ru, this message translates to:
  /// **'Что я чувствую после пробуждения'**
  String get kitMorningQ1;

  /// No description provided for @kitMorningQ2.
  ///
  /// In ru, this message translates to:
  /// **'О чём я хочу помолиться или поразмышлять'**
  String get kitMorningQ2;

  /// No description provided for @kitMorningQ3.
  ///
  /// In ru, this message translates to:
  /// **'Какой принцип я применю сегодня'**
  String get kitMorningQ3;

  /// No description provided for @kitCardTitle.
  ///
  /// In ru, this message translates to:
  /// **'Карточка поддержки'**
  String get kitCardTitle;

  /// No description provided for @kitCardQ1.
  ///
  /// In ru, this message translates to:
  /// **'Что важно помнить'**
  String get kitCardQ1;

  /// No description provided for @kitCardQ2.
  ///
  /// In ru, this message translates to:
  /// **'Мои слова поддержки'**
  String get kitCardQ2;

  /// No description provided for @kitCardQ3.
  ///
  /// In ru, this message translates to:
  /// **'Кому могу позвонить'**
  String get kitCardQ3;

  /// No description provided for @kitStoryTitle.
  ///
  /// In ru, this message translates to:
  /// **'Поделиться опытом'**
  String get kitStoryTitle;

  /// No description provided for @kitStoryQ1.
  ///
  /// In ru, this message translates to:
  /// **'Что было трудно раньше'**
  String get kitStoryQ1;

  /// No description provided for @kitStoryQ2.
  ///
  /// In ru, this message translates to:
  /// **'Что помогло мне в ВДА'**
  String get kitStoryQ2;

  /// No description provided for @kitStoryQ3.
  ///
  /// In ru, this message translates to:
  /// **'Что изменилось на конкретном примере'**
  String get kitStoryQ3;

  /// No description provided for @kitStoryQ4.
  ///
  /// In ru, this message translates to:
  /// **'Чем хочу поделиться от первого лица'**
  String get kitStoryQ4;

  /// No description provided for @kitStoryQ5.
  ///
  /// In ru, this message translates to:
  /// **'Что оставлю личным'**
  String get kitStoryQ5;

  /// No description provided for @kitServiceTitle.
  ///
  /// In ru, this message translates to:
  /// **'Моё служение'**
  String get kitServiceTitle;

  /// No description provided for @kitServiceQ1.
  ///
  /// In ru, this message translates to:
  /// **'Что нужно группе'**
  String get kitServiceQ1;

  /// No description provided for @kitServiceQ2.
  ///
  /// In ru, this message translates to:
  /// **'Какую конкретную задачу я могу взять'**
  String get kitServiceQ2;

  /// No description provided for @kitServiceQ3.
  ///
  /// In ru, this message translates to:
  /// **'Сколько времени и сил у меня есть'**
  String get kitServiceQ3;

  /// No description provided for @kitServiceQ4.
  ///
  /// In ru, this message translates to:
  /// **'Когда я пересмотрю обязательство'**
  String get kitServiceQ4;

  /// No description provided for @kitServiceQ5.
  ///
  /// In ru, this message translates to:
  /// **'Как я сохраню свои границы'**
  String get kitServiceQ5;

  /// No description provided for @kitPrincipleTitle.
  ///
  /// In ru, this message translates to:
  /// **'Принципы в повседневной жизни'**
  String get kitPrincipleTitle;

  /// No description provided for @kitPrincipleQ1.
  ///
  /// In ru, this message translates to:
  /// **'Какой принцип я выбрал'**
  String get kitPrincipleQ1;

  /// No description provided for @kitPrincipleQ2.
  ///
  /// In ru, this message translates to:
  /// **'Где сегодня я его применил'**
  String get kitPrincipleQ2;

  /// No description provided for @kitPrincipleQ3.
  ///
  /// In ru, this message translates to:
  /// **'Что изменилось'**
  String get kitPrincipleQ3;

  /// No description provided for @kitPrincipleQ4.
  ///
  /// In ru, this message translates to:
  /// **'Что хочу повторить'**
  String get kitPrincipleQ4;

  /// No description provided for @prayersTitle.
  ///
  /// In ru, this message translates to:
  /// **'Молитвы и медитации'**
  String get prayersTitle;

  /// No description provided for @prayersSerenity.
  ///
  /// In ru, this message translates to:
  /// **'Молитва о душевном покое'**
  String get prayersSerenity;

  /// No description provided for @prayersSerenitySub.
  ///
  /// In ru, this message translates to:
  /// **'Базовый текст ВДА'**
  String get prayersSerenitySub;

  /// No description provided for @prayersStepsHead.
  ///
  /// In ru, this message translates to:
  /// **'Молитвы по шагам'**
  String get prayersStepsHead;

  /// No description provided for @prayersLoadNote.
  ///
  /// In ru, this message translates to:
  /// **'Загрузите свою БКК или Жёлтую тетрадь, чтобы открыть молитвы шагов 3, 5 и 7.'**
  String get prayersLoadNote;

  /// No description provided for @prayersSilenceHead.
  ///
  /// In ru, this message translates to:
  /// **'Тишина и размышление'**
  String get prayersSilenceHead;

  /// No description provided for @inventoryTitle.
  ///
  /// In ru, this message translates to:
  /// **'Инвентаризация • шаг 10'**
  String get inventoryTitle;

  /// No description provided for @kit12ShareHead.
  ///
  /// In ru, this message translates to:
  /// **'Как передавать опыт'**
  String get kit12ShareHead;

  /// No description provided for @kit12ShareText.
  ///
  /// In ru, this message translates to:
  /// **'Говорите о том, что помогло именно вам. Можно начать с одной ситуации: что случилось, какой инструмент вы попробовали и что изменилось. Не обязательно рассказывать всю историю семьи.'**
  String get kit12ShareText;

  /// No description provided for @kit12GroupHead.
  ///
  /// In ru, this message translates to:
  /// **'Что можно сделать для группы'**
  String get kit12GroupHead;

  /// No description provided for @kit12GroupText.
  ///
  /// In ru, this message translates to:
  /// **'Встретить новичка, показать расписание, зачитать текст или помочь подготовить помещение. Сначала уточните, нужна ли помощь. Можно выбрать небольшую задачу и договориться о сроке.'**
  String get kit12GroupText;

  /// No description provided for @kit12BoundsHead.
  ///
  /// In ru, this message translates to:
  /// **'Где проходит граница'**
  String get kit12BoundsHead;

  /// No description provided for @kit12BoundsText.
  ///
  /// In ru, this message translates to:
  /// **'Спросите, хочет ли человек услышать ваш опыт. Уважайте отказ и анонимность, не пересказывайте чужие истории. Служение не требует быть доступным постоянно.'**
  String get kit12BoundsText;

  /// No description provided for @kit9Note.
  ///
  /// In ru, this message translates to:
  /// **'При риске вреда можно отложить контакт. Запись в списке не обязывает связываться с человеком.'**
  String get kit9Note;

  /// No description provided for @kitPracticesHead.
  ///
  /// In ru, this message translates to:
  /// **'Авторские практики'**
  String get kitPracticesHead;

  /// No description provided for @kitWorkbookTables.
  ///
  /// In ru, this message translates to:
  /// **'Таблицы из тетради'**
  String get kitWorkbookTables;

  /// No description provided for @kitTraits.
  ///
  /// In ru, this message translates to:
  /// **'14 характерных особенностей'**
  String get kitTraits;

  /// No description provided for @kitAmendsList.
  ///
  /// In ru, this message translates to:
  /// **'Список возмещения ущерба'**
  String get kitAmendsList;

  /// No description provided for @kitWorkbookQuestions.
  ///
  /// In ru, this message translates to:
  /// **'Вопросы Жёлтой тетради'**
  String get kitWorkbookQuestions;

  /// No description provided for @kitMeetingFormat.
  ///
  /// In ru, this message translates to:
  /// **'Пример ведения собрания'**
  String get kitMeetingFormat;

  /// No description provided for @kitReadingHead.
  ///
  /// In ru, this message translates to:
  /// **'Чтение'**
  String get kitReadingHead;

  /// No description provided for @kitBookStep.
  ///
  /// In ru, this message translates to:
  /// **'{book} • шаг {n}'**
  String kitBookStep(String book, int n);

  /// No description provided for @kitTwelveSteps.
  ///
  /// In ru, this message translates to:
  /// **'12 Шагов'**
  String get kitTwelveSteps;

  /// No description provided for @kitsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Инструменты 12 шагов'**
  String get kitsTitle;

  /// No description provided for @weeksPlanTitle.
  ///
  /// In ru, this message translates to:
  /// **'План недель • {label}'**
  String weeksPlanTitle(String label);

  /// No description provided for @weeksShuffle.
  ///
  /// In ru, this message translates to:
  /// **'Перемешать'**
  String get weeksShuffle;

  /// No description provided for @weeksShuffledMsg.
  ///
  /// In ru, this message translates to:
  /// **'Вопросы без ответа перемешаны'**
  String get weeksShuffledMsg;

  /// No description provided for @weeksInOrder.
  ///
  /// In ru, this message translates to:
  /// **'По порядку'**
  String get weeksInOrder;

  /// No description provided for @weeksQuestionChip.
  ///
  /// In ru, this message translates to:
  /// **'Вопрос'**
  String get weeksQuestionChip;

  /// No description provided for @weeksQuestionText.
  ///
  /// In ru, this message translates to:
  /// **'Текст вопроса'**
  String get weeksQuestionText;

  /// No description provided for @weeksPerWeekTooltip.
  ///
  /// In ru, this message translates to:
  /// **'Вопросов в неделе'**
  String get weeksPerWeekTooltip;

  /// No description provided for @weeksPerWeekN.
  ///
  /// In ru, this message translates to:
  /// **'По {n} в неделе'**
  String weeksPerWeekN(int n);

  /// No description provided for @weeksPlanHint.
  ///
  /// In ru, this message translates to:
  /// **'Удерживайте вопрос, чтобы перетащить его в любую неделю. Стрелки сдвигают на одну позицию. Ответ переезжает вместе с вопросом.'**
  String get weeksPlanHint;

  /// No description provided for @weeksPlanEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Вопросов пока нет. Добавьте свой или выберите из книги.'**
  String get weeksPlanEmpty;

  /// No description provided for @weeksWeekHeading.
  ///
  /// In ru, this message translates to:
  /// **'Неделя {n}'**
  String weeksWeekHeading(int n);

  /// No description provided for @weeksWeekCurrent.
  ///
  /// In ru, this message translates to:
  /// **' • текущая'**
  String get weeksWeekCurrent;

  /// No description provided for @weeksOpen.
  ///
  /// In ru, this message translates to:
  /// **'Открыть'**
  String get weeksOpen;

  /// No description provided for @weeksHasAnswer.
  ///
  /// In ru, this message translates to:
  /// **'Есть ответ'**
  String get weeksHasAnswer;

  /// No description provided for @weeksNoAnswer.
  ///
  /// In ru, this message translates to:
  /// **'Без ответа'**
  String get weeksNoAnswer;

  /// No description provided for @weeksUp.
  ///
  /// In ru, this message translates to:
  /// **'Выше'**
  String get weeksUp;

  /// No description provided for @weeksDown.
  ///
  /// In ru, this message translates to:
  /// **'Ниже'**
  String get weeksDown;

  /// No description provided for @weeksQuestionMenu.
  ///
  /// In ru, this message translates to:
  /// **'Действия с вопросом'**
  String get weeksQuestionMenu;

  /// No description provided for @weeksRemoveConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Убрать вопрос вместе с ответом?'**
  String get weeksRemoveConfirm;

  /// No description provided for @weeksToWeek.
  ///
  /// In ru, this message translates to:
  /// **'В неделю {n}'**
  String weeksToWeek(int n);

  /// No description provided for @weeksToNewWeek.
  ///
  /// In ru, this message translates to:
  /// **'В новую неделю'**
  String get weeksToNewWeek;

  /// No description provided for @weeksEditText.
  ///
  /// In ru, this message translates to:
  /// **'Изменить текст'**
  String get weeksEditText;

  /// No description provided for @weeksDropNewWeek.
  ///
  /// In ru, this message translates to:
  /// **'Перетащите вопрос сюда, чтобы начать новую неделю'**
  String get weeksDropNewWeek;

  /// No description provided for @weeksWeekNote.
  ///
  /// In ru, this message translates to:
  /// **'Итог недели'**
  String get weeksWeekNote;

  /// No description provided for @weeksWeekNoteN.
  ///
  /// In ru, this message translates to:
  /// **'Итог недели {n}'**
  String weeksWeekNoteN(int n);

  /// No description provided for @weeksCopiedMsg.
  ///
  /// In ru, this message translates to:
  /// **'Ответы скопированы. Буфер обмена виден другим приложениям.'**
  String get weeksCopiedMsg;

  /// No description provided for @weeksCopyAnswers.
  ///
  /// In ru, this message translates to:
  /// **'Скопировать ответы'**
  String get weeksCopyAnswers;

  /// No description provided for @weeksParentPrompt.
  ///
  /// In ru, this message translates to:
  /// **'Что сейчас нужно моему внутреннему ребёнку и как я могу о нём позаботиться?'**
  String get weeksParentPrompt;

  /// No description provided for @parentQ1.
  ///
  /// In ru, this message translates to:
  /// **'Где и рядом с кем я чувствую себя в безопасности? Что именно даёт мне это ощущение?'**
  String get parentQ1;

  /// No description provided for @parentQ2.
  ///
  /// In ru, this message translates to:
  /// **'По каким сигналам тела я замечаю, что мне небезопасно?'**
  String get parentQ2;

  /// No description provided for @parentQ3.
  ///
  /// In ru, this message translates to:
  /// **'Что помогает мне успокоиться, когда я встревожен, и при этом не вредит мне?'**
  String get parentQ3;

  /// No description provided for @parentQ4.
  ///
  /// In ru, this message translates to:
  /// **'Какое место, настоящее или воображаемое, я могу сделать своим убежищем? Как оно выглядит?'**
  String get parentQ4;

  /// No description provided for @parentQ5.
  ///
  /// In ru, this message translates to:
  /// **'Какие обстоятельства или люди сейчас отнимают у меня ощущение безопасности?'**
  String get parentQ5;

  /// No description provided for @parentQ6.
  ///
  /// In ru, this message translates to:
  /// **'Какой один шаг я могу сделать на этой неделе, чтобы мне стало спокойнее?'**
  String get parentQ6;

  /// No description provided for @parentQ7.
  ///
  /// In ru, this message translates to:
  /// **'Какие внутренние голоса или части я замечаю в себе чаще всего?'**
  String get parentQ7;

  /// No description provided for @parentQ8.
  ///
  /// In ru, this message translates to:
  /// **'В каких ситуациях во мне включается ребёнок, подросток, критик?'**
  String get parentQ8;

  /// No description provided for @parentQ9.
  ///
  /// In ru, this message translates to:
  /// **'Какая часть обычно принимает решения, когда мне страшно?'**
  String get parentQ9;

  /// No description provided for @parentQ10.
  ///
  /// In ru, this message translates to:
  /// **'Что каждая из этих частей пытается для меня сделать?'**
  String get parentQ10;

  /// No description provided for @parentQ11.
  ///
  /// In ru, this message translates to:
  /// **'К какой части мне труднее всего относиться с теплом? Почему?'**
  String get parentQ11;

  /// No description provided for @parentQ12.
  ///
  /// In ru, this message translates to:
  /// **'Как я могу дать понять своим частям, что готов их слушать?'**
  String get parentQ12;

  /// No description provided for @parentQ13.
  ///
  /// In ru, this message translates to:
  /// **'Что я помню о себе маленьком: что я любил, чего боялся?'**
  String get parentQ13;

  /// No description provided for @parentQ14.
  ///
  /// In ru, this message translates to:
  /// **'Чего мне больше всего не хватало в детстве?'**
  String get parentQ14;

  /// No description provided for @parentQ15.
  ///
  /// In ru, this message translates to:
  /// **'В каких сегодняшних ситуациях я чувствую себя маленьким и беспомощным?'**
  String get parentQ15;

  /// No description provided for @parentQ16.
  ///
  /// In ru, this message translates to:
  /// **'Что мой внутренний ребёнок хотел бы услышать от взрослого?'**
  String get parentQ16;

  /// No description provided for @parentQ17.
  ///
  /// In ru, this message translates to:
  /// **'Что приносит моему внутреннему ребёнку радость и как давно я это делал?'**
  String get parentQ17;

  /// No description provided for @parentQ18.
  ///
  /// In ru, this message translates to:
  /// **'Какое обещание я могу дать ему и выполнить на этой неделе?'**
  String get parentQ18;

  /// No description provided for @parentQ19.
  ///
  /// In ru, this message translates to:
  /// **'Что вызывало во мне протест или злость в подростковом возрасте?'**
  String get parentQ19;

  /// No description provided for @parentQ20.
  ///
  /// In ru, this message translates to:
  /// **'Как мой внутренний подросток защищает меня сегодня: сарказмом, бунтом, уходом?'**
  String get parentQ20;

  /// No description provided for @parentQ21.
  ///
  /// In ru, this message translates to:
  /// **'От чего он пытается меня уберечь?'**
  String get parentQ21;

  /// No description provided for @parentQ22.
  ///
  /// In ru, this message translates to:
  /// **'Где мне сейчас не хватает права на собственный выбор?'**
  String get parentQ22;

  /// No description provided for @parentQ23.
  ///
  /// In ru, this message translates to:
  /// **'Как я могу признать его злость, не позволяя ей управлять моими поступками?'**
  String get parentQ23;

  /// No description provided for @parentQ24.
  ///
  /// In ru, this message translates to:
  /// **'О чём я хочу с ним договориться?'**
  String get parentQ24;

  /// No description provided for @parentQ25.
  ///
  /// In ru, this message translates to:
  /// **'Какие фразы внутреннего критика я слышу чаще всего?'**
  String get parentQ25;

  /// No description provided for @parentQ26.
  ///
  /// In ru, this message translates to:
  /// **'Чей голос или чьи слова они мне напоминают?'**
  String get parentQ26;

  /// No description provided for @parentQ27.
  ///
  /// In ru, this message translates to:
  /// **'В какие моменты критик становится громче?'**
  String get parentQ27;

  /// No description provided for @parentQ28.
  ///
  /// In ru, this message translates to:
  /// **'От чего критик пытается меня защитить?'**
  String get parentQ28;

  /// No description provided for @parentQ29.
  ///
  /// In ru, this message translates to:
  /// **'Что я чувствую в теле, когда верю его словам?'**
  String get parentQ29;

  /// No description provided for @parentQ30.
  ///
  /// In ru, this message translates to:
  /// **'Как сказать себе то же самое по существу, но с уважением?'**
  String get parentQ30;

  /// No description provided for @parentQ31.
  ///
  /// In ru, this message translates to:
  /// **'Каким я представляю любящего родителя: как он говорит, смотрит, поступает?'**
  String get parentQ31;

  /// No description provided for @parentQ32.
  ///
  /// In ru, this message translates to:
  /// **'Кто в моей жизни относился ко мне так и что я из этого запомнил?'**
  String get parentQ32;

  /// No description provided for @parentQ33.
  ///
  /// In ru, this message translates to:
  /// **'В чём я уже сегодня забочусь о себе по-родительски?'**
  String get parentQ33;

  /// No description provided for @parentQ34.
  ///
  /// In ru, this message translates to:
  /// **'Что мешает мне говорить с собой мягко?'**
  String get parentQ34;

  /// No description provided for @parentQ35.
  ///
  /// In ru, this message translates to:
  /// **'Какие слова поддержки мне важно слышать каждый день?'**
  String get parentQ35;

  /// No description provided for @parentQ36.
  ///
  /// In ru, this message translates to:
  /// **'Каким поступком я подтвержу эти слова на этой неделе?'**
  String get parentQ36;

  /// No description provided for @parentQ37.
  ///
  /// In ru, this message translates to:
  /// **'В каких ситуациях я соглашаюсь, хотя хочу отказаться?'**
  String get parentQ37;

  /// No description provided for @parentQ38.
  ///
  /// In ru, this message translates to:
  /// **'Что я чувствую, когда мои границы нарушают?'**
  String get parentQ38;

  /// No description provided for @parentQ39.
  ///
  /// In ru, this message translates to:
  /// **'Чего я боюсь, когда говорю «нет»?'**
  String get parentQ39;

  /// No description provided for @parentQ40.
  ///
  /// In ru, this message translates to:
  /// **'Какая граница нужна мне сейчас в первую очередь?'**
  String get parentQ40;

  /// No description provided for @parentQ41.
  ///
  /// In ru, this message translates to:
  /// **'Какими словами я могу спокойно о ней сказать?'**
  String get parentQ41;

  /// No description provided for @parentQ42.
  ///
  /// In ru, this message translates to:
  /// **'Как я позабочусь о себе, если мою границу не примут?'**
  String get parentQ42;

  /// No description provided for @parentQ43.
  ///
  /// In ru, this message translates to:
  /// **'Как я сейчас забочусь о сне, еде, отдыхе и движении?'**
  String get parentQ43;

  /// No description provided for @parentQ44.
  ///
  /// In ru, this message translates to:
  /// **'Какие мои потребности чаще всего остаются без внимания?'**
  String get parentQ44;

  /// No description provided for @parentQ45.
  ///
  /// In ru, this message translates to:
  /// **'Что помогает мне в течение дня возвращаться к себе?'**
  String get parentQ45;

  /// No description provided for @parentQ46.
  ///
  /// In ru, this message translates to:
  /// **'Как я отмечаю свои успехи, даже небольшие?'**
  String get parentQ46;

  /// No description provided for @parentQ47.
  ///
  /// In ru, this message translates to:
  /// **'С кем я могу делиться тем, что со мной происходит?'**
  String get parentQ47;

  /// No description provided for @parentQ48.
  ///
  /// In ru, this message translates to:
  /// **'Какую одну привычку заботы я хочу закрепить?'**
  String get parentQ48;

  /// No description provided for @weeksPlan.
  ///
  /// In ru, this message translates to:
  /// **'План недель'**
  String get weeksPlan;

  /// No description provided for @kitPageTitle.
  ///
  /// In ru, this message translates to:
  /// **'Шаг {n} • инструменты'**
  String kitPageTitle(int n);

  /// No description provided for @entryMeetingNote.
  ///
  /// In ru, this message translates to:
  /// **'Заметка с группы'**
  String get entryMeetingNote;

  /// No description provided for @practiceRequestTitle.
  ///
  /// In ru, this message translates to:
  /// **'От чувства к просьбе'**
  String get practiceRequestTitle;

  /// No description provided for @practiceParentPathTitle.
  ///
  /// In ru, this message translates to:
  /// **'Путь любящего родителя'**
  String get practiceParentPathTitle;

  /// No description provided for @practiceAmendsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Возмещение ущерба'**
  String get practiceAmendsTitle;

  /// No description provided for @practiceStep4ExTitle.
  ///
  /// In ru, this message translates to:
  /// **'Упражнения шага 4'**
  String get practiceStep4ExTitle;

  /// No description provided for @practiceStep4TablesTitle.
  ///
  /// In ru, this message translates to:
  /// **'Таблицы шага 4'**
  String get practiceStep4TablesTitle;

  /// No description provided for @practiceReflectionTitle.
  ///
  /// In ru, this message translates to:
  /// **'Размышления по шагу'**
  String get practiceReflectionTitle;

  /// No description provided for @practiceReadingThoughtsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Мысли о чтении'**
  String get practiceReadingThoughtsTitle;

  /// No description provided for @practiceStepToolsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Практики шагов'**
  String get practiceStepToolsTitle;

  /// No description provided for @practicePartTalkTitle.
  ///
  /// In ru, this message translates to:
  /// **'Диалог с частью'**
  String get practicePartTalkTitle;

  /// No description provided for @practiceFullInventoryTitle.
  ///
  /// In ru, this message translates to:
  /// **'Инвентаризация по тетради'**
  String get practiceFullInventoryTitle;

  /// No description provided for @parentStageTitle1.
  ///
  /// In ru, this message translates to:
  /// **'Безопасное место'**
  String get parentStageTitle1;

  /// No description provided for @parentStageTitle2.
  ///
  /// In ru, this message translates to:
  /// **'Знакомство с внутренней семьёй'**
  String get parentStageTitle2;

  /// No description provided for @parentStageTitle3.
  ///
  /// In ru, this message translates to:
  /// **'Утешить ребёнка'**
  String get parentStageTitle3;

  /// No description provided for @parentStageTitle4.
  ///
  /// In ru, this message translates to:
  /// **'Поддержать подростка'**
  String get parentStageTitle4;

  /// No description provided for @parentStageTitle5.
  ///
  /// In ru, this message translates to:
  /// **'Голос критика'**
  String get parentStageTitle5;

  /// No description provided for @parentStageTitle6.
  ///
  /// In ru, this message translates to:
  /// **'Слова и поступки родителя'**
  String get parentStageTitle6;

  /// No description provided for @parentStageTitle7.
  ///
  /// In ru, this message translates to:
  /// **'Мои границы'**
  String get parentStageTitle7;

  /// No description provided for @parentStageTitle8.
  ///
  /// In ru, this message translates to:
  /// **'Ежедневная забота'**
  String get parentStageTitle8;

  /// No description provided for @practiceTabOverview.
  ///
  /// In ru, this message translates to:
  /// **'Обзор'**
  String get practiceTabOverview;

  /// No description provided for @practiceTabJournal.
  ///
  /// In ru, this message translates to:
  /// **'Журнал'**
  String get practiceTabJournal;

  /// No description provided for @practiceTabCounters.
  ///
  /// In ru, this message translates to:
  /// **'Счётчики'**
  String get practiceTabCounters;

  /// No description provided for @practiceCalendarSub.
  ///
  /// In ru, this message translates to:
  /// **'Дни, чувства и повторяющиеся ситуации'**
  String get practiceCalendarSub;

  /// No description provided for @practiceSecState.
  ///
  /// In ru, this message translates to:
  /// **'Моё состояние'**
  String get practiceSecState;

  /// No description provided for @practiceSecFamily.
  ///
  /// In ru, this message translates to:
  /// **'Внутренняя семья'**
  String get practiceSecFamily;

  /// No description provided for @practiceSecSupport.
  ///
  /// In ru, this message translates to:
  /// **'Поддержка'**
  String get practiceSecSupport;

  /// No description provided for @practiceSecParent.
  ///
  /// In ru, this message translates to:
  /// **'Путь любящего родителя'**
  String get practiceSecParent;

  /// No description provided for @practiceSecTools.
  ///
  /// In ru, this message translates to:
  /// **'Инструменты шагов'**
  String get practiceSecTools;

  /// No description provided for @practiceFeelingsCircle.
  ///
  /// In ru, this message translates to:
  /// **'Круг и список чувств'**
  String get practiceFeelingsCircle;

  /// No description provided for @practicePartsHint.
  ///
  /// In ru, this message translates to:
  /// **'Диалог от лица любящего родителя'**
  String get practicePartsHint;

  /// No description provided for @practiceSupportPlan.
  ///
  /// In ru, this message translates to:
  /// **'Мой план поддержки'**
  String get practiceSupportPlan;

  /// No description provided for @practicePeers.
  ///
  /// In ru, this message translates to:
  /// **'Попутчики'**
  String get practicePeers;

  /// No description provided for @practiceNotebookHint.
  ///
  /// In ru, this message translates to:
  /// **'Заметки с групп, теги и мысли в цитаты'**
  String get practiceNotebookHint;

  /// No description provided for @practiceAllSteps.
  ///
  /// In ru, this message translates to:
  /// **'Все 12 шагов'**
  String get practiceAllSteps;

  /// No description provided for @practiceAllStepsHint.
  ///
  /// In ru, this message translates to:
  /// **'Упражнения и тексты по каждому шагу'**
  String get practiceAllStepsHint;

  /// No description provided for @practiceDailyInventory.
  ///
  /// In ru, this message translates to:
  /// **'Ежедневная инвентаризация'**
  String get practiceDailyInventory;

  /// No description provided for @practiceDailyInventoryHint.
  ///
  /// In ru, this message translates to:
  /// **'Шаг 10 • короткий самоанализ'**
  String get practiceDailyInventoryHint;

  /// No description provided for @practiceFullInventoryHint.
  ///
  /// In ru, this message translates to:
  /// **'Шаг 10 • вопросы из вашего EPUB'**
  String get practiceFullInventoryHint;

  /// No description provided for @practiceStep12Service.
  ///
  /// In ru, this message translates to:
  /// **'Шаг 12 • опыт и служение'**
  String get practiceStep12Service;

  /// No description provided for @practiceStep12ServiceHint.
  ///
  /// In ru, this message translates to:
  /// **'Как делиться опытом и сохранять границы'**
  String get practiceStep12ServiceHint;

  /// No description provided for @practiceSteps89.
  ///
  /// In ru, this message translates to:
  /// **'Шаги 8 и 9'**
  String get practiceSteps89;

  /// No description provided for @parentStageQ1.
  ///
  /// In ru, this message translates to:
  /// **'Где я могу выдохнуть?'**
  String get parentStageQ1;

  /// No description provided for @parentStageQ2.
  ///
  /// In ru, this message translates to:
  /// **'Что я могу изменить вокруг себя прямо сейчас?'**
  String get parentStageQ2;

  /// No description provided for @parentStageQ3.
  ///
  /// In ru, this message translates to:
  /// **'Какая часть меня сейчас говорит?'**
  String get parentStageQ3;

  /// No description provided for @parentStageQ4.
  ///
  /// In ru, this message translates to:
  /// **'Что она пытается защитить?'**
  String get parentStageQ4;

  /// No description provided for @parentStageQ5.
  ///
  /// In ru, this message translates to:
  /// **'Что меня огорчило или напугало?'**
  String get parentStageQ5;

  /// No description provided for @parentStageQ6.
  ///
  /// In ru, this message translates to:
  /// **'Что мне хотелось услышать от взрослого?'**
  String get parentStageQ6;

  /// No description provided for @parentStageQ7.
  ///
  /// In ru, this message translates to:
  /// **'Какого выбора мне не хватает?'**
  String get parentStageQ7;

  /// No description provided for @parentStageQ8.
  ///
  /// In ru, this message translates to:
  /// **'Как можно отстоять своё решение без нападения?'**
  String get parentStageQ8;

  /// No description provided for @parentStageQ9.
  ///
  /// In ru, this message translates to:
  /// **'Какая фраза звучит во мне?'**
  String get parentStageQ9;

  /// No description provided for @parentStageQ10.
  ///
  /// In ru, this message translates to:
  /// **'Как сказать то же самое с уважением к себе?'**
  String get parentStageQ10;

  /// No description provided for @parentStageQ11.
  ///
  /// In ru, this message translates to:
  /// **'Что я хочу сказать себе сейчас?'**
  String get parentStageQ11;

  /// No description provided for @parentStageQ12.
  ///
  /// In ru, this message translates to:
  /// **'Каким поступком я могу подтвердить эти слова?'**
  String get parentStageQ12;

  /// No description provided for @parentStageQ13.
  ///
  /// In ru, this message translates to:
  /// **'На что я не готов соглашаться?'**
  String get parentStageQ13;

  /// No description provided for @parentStageQ14.
  ///
  /// In ru, this message translates to:
  /// **'Моя короткая фраза для отказа'**
  String get parentStageQ14;

  /// No description provided for @parentStageQ15.
  ///
  /// In ru, this message translates to:
  /// **'Что сегодня помогло?'**
  String get parentStageQ15;

  /// No description provided for @parentStageQ16.
  ///
  /// In ru, this message translates to:
  /// **'Что я повторю завтра?'**
  String get parentStageQ16;

  /// No description provided for @historySearchHint.
  ///
  /// In ru, this message translates to:
  /// **'Поиск по записям'**
  String get historySearchHint;

  /// No description provided for @historyChipAll.
  ///
  /// In ru, this message translates to:
  /// **'Все'**
  String get historyChipAll;

  /// No description provided for @historyChipCrisis.
  ///
  /// In ru, this message translates to:
  /// **'Кризисные'**
  String get historyChipCrisis;

  /// No description provided for @historyEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Здесь появятся ваши записи'**
  String get historyEmpty;

  /// No description provided for @historyNoMatch.
  ///
  /// In ru, this message translates to:
  /// **'Нет подходящих записей'**
  String get historyNoMatch;

  /// No description provided for @historyRemoved.
  ///
  /// In ru, this message translates to:
  /// **'Недавно убранные'**
  String get historyRemoved;

  /// No description provided for @historyRemovedSub.
  ///
  /// In ru, this message translates to:
  /// **'Вернуть запись, убранную из списка'**
  String get historyRemovedSub;

  /// No description provided for @removedEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Здесь появятся записи, которые вы убрали из списка.'**
  String get removedEmpty;

  /// No description provided for @removedNoText.
  ///
  /// In ru, this message translates to:
  /// **'Без текста'**
  String get removedNoText;

  /// No description provided for @removedRestore.
  ///
  /// In ru, this message translates to:
  /// **'Вернуть'**
  String get removedRestore;

  /// No description provided for @removedRestoredMsg.
  ///
  /// In ru, this message translates to:
  /// **'Запись возвращена'**
  String get removedRestoredMsg;

  /// No description provided for @counterNew.
  ///
  /// In ru, this message translates to:
  /// **'Новый счётчик'**
  String get counterNew;

  /// No description provided for @counterEdit.
  ///
  /// In ru, this message translates to:
  /// **'Изменить счётчик'**
  String get counterEdit;

  /// No description provided for @counterNameLabel.
  ///
  /// In ru, this message translates to:
  /// **'Подпись'**
  String get counterNameLabel;

  /// No description provided for @counterNameHint.
  ///
  /// In ru, this message translates to:
  /// **'Например, трезвость'**
  String get counterNameHint;

  /// No description provided for @counterNameError.
  ///
  /// In ru, this message translates to:
  /// **'Укажите, что отслеживать'**
  String get counterNameError;

  /// No description provided for @counterDateError.
  ///
  /// In ru, this message translates to:
  /// **'Введите дату не позже сегодня'**
  String get counterDateError;

  /// No description provided for @counterDateLabel.
  ///
  /// In ru, this message translates to:
  /// **'Дата начала'**
  String get counterDateLabel;

  /// No description provided for @counterDateHelper.
  ///
  /// In ru, this message translates to:
  /// **'ДД.ММ.ГГГГ'**
  String get counterDateHelper;

  /// No description provided for @counterDelete.
  ///
  /// In ru, this message translates to:
  /// **'Удалить счётчик'**
  String get counterDelete;

  /// No description provided for @counterDeleteConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Удалить этот счётчик?'**
  String get counterDeleteConfirm;

  /// No description provided for @save.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить'**
  String get save;

  /// No description provided for @counterAdd.
  ///
  /// In ru, this message translates to:
  /// **'Добавить счётчик'**
  String get counterAdd;

  /// No description provided for @counterNote.
  ///
  /// In ru, this message translates to:
  /// **'Считаются календарные дни. В день начала счётчик показывает 0.'**
  String get counterNote;

  /// No description provided for @counterSince.
  ///
  /// In ru, this message translates to:
  /// **'С {date}'**
  String counterSince(String date);

  /// No description provided for @editOneActionHint.
  ///
  /// In ru, this message translates to:
  /// **'Одно конкретное действие'**
  String get editOneActionHint;

  /// No description provided for @editAllFeelings.
  ///
  /// In ru, this message translates to:
  /// **'Все чувства'**
  String get editAllFeelings;

  /// No description provided for @editTags.
  ///
  /// In ru, this message translates to:
  /// **'Теги'**
  String get editTags;

  /// No description provided for @editSituationTags.
  ///
  /// In ru, this message translates to:
  /// **'Метки ситуации'**
  String get editSituationTags;

  /// No description provided for @editTagsSubNotebook.
  ///
  /// In ru, this message translates to:
  /// **'Необязательно • для поиска в блокноте'**
  String get editTagsSubNotebook;

  /// No description provided for @editTagsSubReview.
  ///
  /// In ru, this message translates to:
  /// **'Необязательно • для личного обзора'**
  String get editTagsSubReview;

  /// No description provided for @editOwnTag.
  ///
  /// In ru, this message translates to:
  /// **'Свой тег'**
  String get editOwnTag;

  /// No description provided for @editOwnLabel.
  ///
  /// In ru, this message translates to:
  /// **'Своя метка'**
  String get editOwnLabel;

  /// No description provided for @editTagPrompt.
  ///
  /// In ru, this message translates to:
  /// **'Короткая метка'**
  String get editTagPrompt;

  /// No description provided for @editMyWording.
  ///
  /// In ru, this message translates to:
  /// **'Моя формулировка'**
  String get editMyWording;

  /// No description provided for @editRequestEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Выберите слова или напишите свои.'**
  String get editRequestEmpty;

  /// No description provided for @editRequestNote.
  ///
  /// In ru, this message translates to:
  /// **'Текст остаётся в журнале. Автоматической отправки нет.'**
  String get editRequestNote;

  /// No description provided for @editSaveClose.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить и закрыть'**
  String get editSaveClose;

  /// No description provided for @editAppendPast.
  ///
  /// In ru, this message translates to:
  /// **'Дополнить прошлую запись'**
  String get editAppendPast;

  /// No description provided for @editHistoryTitle.
  ///
  /// In ru, this message translates to:
  /// **'История'**
  String get editHistoryTitle;

  /// No description provided for @editRestoreVersion.
  ///
  /// In ru, this message translates to:
  /// **'Вернуть эту версию?'**
  String get editRestoreVersion;

  /// No description provided for @editVersionHistory.
  ///
  /// In ru, this message translates to:
  /// **'История версий'**
  String get editVersionHistory;

  /// No description provided for @editRemoveConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Убрать запись из списка? История сохранится.'**
  String get editRemoveConfirm;

  /// No description provided for @editRemove.
  ///
  /// In ru, this message translates to:
  /// **'Убрать из списка'**
  String get editRemove;

  /// No description provided for @crisisHint1.
  ///
  /// In ru, this message translates to:
  /// **'Кратко: что произошло.'**
  String get crisisHint1;

  /// No description provided for @crisisHint2.
  ///
  /// In ru, this message translates to:
  /// **'Страх, обида, беспомощность, стыд, пустота.'**
  String get crisisHint2;

  /// No description provided for @crisisHint3.
  ///
  /// In ru, this message translates to:
  /// **'Что именно промелькнуло в голове в этот момент.'**
  String get crisisHint3;

  /// No description provided for @crisisHint4.
  ///
  /// In ru, this message translates to:
  /// **'Как в этой ситуации проявляется критика к самому себе.'**
  String get crisisHint4;

  /// No description provided for @crisisHint5.
  ///
  /// In ru, this message translates to:
  /// **'Какая поддержка или ресурс могла бы помочь прямо сейчас.'**
  String get crisisHint5;

  /// No description provided for @crisisHint6.
  ///
  /// In ru, this message translates to:
  /// **'Конкретный шаг, фраза или мысль для снижения напряжения.'**
  String get crisisHint6;

  /// No description provided for @feeling1.
  ///
  /// In ru, this message translates to:
  /// **'Страх'**
  String get feeling1;

  /// No description provided for @feeling2.
  ///
  /// In ru, this message translates to:
  /// **'Обида'**
  String get feeling2;

  /// No description provided for @feeling3.
  ///
  /// In ru, this message translates to:
  /// **'Беспомощность'**
  String get feeling3;

  /// No description provided for @feeling4.
  ///
  /// In ru, this message translates to:
  /// **'Стыд'**
  String get feeling4;

  /// No description provided for @feeling5.
  ///
  /// In ru, this message translates to:
  /// **'Пустота'**
  String get feeling5;

  /// No description provided for @feeling6.
  ///
  /// In ru, this message translates to:
  /// **'Злость'**
  String get feeling6;

  /// No description provided for @feeling7.
  ///
  /// In ru, this message translates to:
  /// **'Тревога'**
  String get feeling7;

  /// No description provided for @feeling8.
  ///
  /// In ru, this message translates to:
  /// **'Грусть'**
  String get feeling8;

  /// No description provided for @feeling9.
  ///
  /// In ru, this message translates to:
  /// **'Одиночество'**
  String get feeling9;

  /// No description provided for @feeling10.
  ///
  /// In ru, this message translates to:
  /// **'Вина'**
  String get feeling10;

  /// No description provided for @feeling11.
  ///
  /// In ru, this message translates to:
  /// **'Растерянность'**
  String get feeling11;

  /// No description provided for @feeling12.
  ///
  /// In ru, this message translates to:
  /// **'Боль'**
  String get feeling12;

  /// No description provided for @feeling13.
  ///
  /// In ru, this message translates to:
  /// **'Усталость'**
  String get feeling13;

  /// No description provided for @feeling14.
  ///
  /// In ru, this message translates to:
  /// **'Недоверие'**
  String get feeling14;

  /// No description provided for @feeling15.
  ///
  /// In ru, this message translates to:
  /// **'Зависть'**
  String get feeling15;

  /// No description provided for @feeling16.
  ///
  /// In ru, this message translates to:
  /// **'Разочарование'**
  String get feeling16;

  /// No description provided for @feeling17.
  ///
  /// In ru, this message translates to:
  /// **'Спокойствие'**
  String get feeling17;

  /// No description provided for @feeling18.
  ///
  /// In ru, this message translates to:
  /// **'Облегчение'**
  String get feeling18;

  /// No description provided for @feeling19.
  ///
  /// In ru, this message translates to:
  /// **'Радость'**
  String get feeling19;

  /// No description provided for @feeling20.
  ///
  /// In ru, this message translates to:
  /// **'Нежность'**
  String get feeling20;

  /// No description provided for @feeling21.
  ///
  /// In ru, this message translates to:
  /// **'Гордость'**
  String get feeling21;

  /// No description provided for @feeling22.
  ///
  /// In ru, this message translates to:
  /// **'Интерес'**
  String get feeling22;

  /// No description provided for @feeling23.
  ///
  /// In ru, this message translates to:
  /// **'Надежда'**
  String get feeling23;

  /// No description provided for @feeling24.
  ///
  /// In ru, this message translates to:
  /// **'Благодарность'**
  String get feeling24;

  /// No description provided for @topic1.
  ///
  /// In ru, this message translates to:
  /// **'Критика'**
  String get topic1;

  /// No description provided for @topic2.
  ///
  /// In ru, this message translates to:
  /// **'Конфликт'**
  String get topic2;

  /// No description provided for @topic3.
  ///
  /// In ru, this message translates to:
  /// **'Отказ'**
  String get topic3;

  /// No description provided for @topic4.
  ///
  /// In ru, this message translates to:
  /// **'Одиночество'**
  String get topic4;

  /// No description provided for @topic5.
  ///
  /// In ru, this message translates to:
  /// **'Спешка'**
  String get topic5;

  /// No description provided for @topic6.
  ///
  /// In ru, this message translates to:
  /// **'Усталость'**
  String get topic6;

  /// No description provided for @topic7.
  ///
  /// In ru, this message translates to:
  /// **'Границы'**
  String get topic7;

  /// No description provided for @topic8.
  ///
  /// In ru, this message translates to:
  /// **'Неопределённость'**
  String get topic8;

  /// No description provided for @topic9.
  ///
  /// In ru, this message translates to:
  /// **'Работа'**
  String get topic9;

  /// No description provided for @topic10.
  ///
  /// In ru, this message translates to:
  /// **'Семья'**
  String get topic10;

  /// No description provided for @topic11.
  ///
  /// In ru, this message translates to:
  /// **'Отношения'**
  String get topic11;

  /// No description provided for @topic12.
  ///
  /// In ru, this message translates to:
  /// **'Деньги'**
  String get topic12;

  /// No description provided for @need1.
  ///
  /// In ru, this message translates to:
  /// **'Безопасность'**
  String get need1;

  /// No description provided for @need2.
  ///
  /// In ru, this message translates to:
  /// **'Отдых'**
  String get need2;

  /// No description provided for @need3.
  ///
  /// In ru, this message translates to:
  /// **'Принятие'**
  String get need3;

  /// No description provided for @need4.
  ///
  /// In ru, this message translates to:
  /// **'Ясность'**
  String get need4;

  /// No description provided for @need5.
  ///
  /// In ru, this message translates to:
  /// **'Близость'**
  String get need5;

  /// No description provided for @need6.
  ///
  /// In ru, this message translates to:
  /// **'Пространство'**
  String get need6;

  /// No description provided for @need7.
  ///
  /// In ru, this message translates to:
  /// **'Уважение'**
  String get need7;

  /// No description provided for @need8.
  ///
  /// In ru, this message translates to:
  /// **'Поддержка'**
  String get need8;

  /// No description provided for @need9.
  ///
  /// In ru, this message translates to:
  /// **'Выбор'**
  String get need9;

  /// No description provided for @need10.
  ///
  /// In ru, this message translates to:
  /// **'Тишина'**
  String get need10;

  /// No description provided for @need11.
  ///
  /// In ru, this message translates to:
  /// **'Забота'**
  String get need11;

  /// No description provided for @need12.
  ///
  /// In ru, this message translates to:
  /// **'Движение'**
  String get need12;

  /// No description provided for @requestPhrase1.
  ///
  /// In ru, this message translates to:
  /// **'Можешь послушать меня пять минут без советов?'**
  String get requestPhrase1;

  /// No description provided for @requestPhrase2.
  ///
  /// In ru, this message translates to:
  /// **'Можем договориться о времени для разговора?'**
  String get requestPhrase2;

  /// No description provided for @requestPhrase3.
  ///
  /// In ru, this message translates to:
  /// **'Мне нужна пауза. Давай вернёмся к этому позже.'**
  String get requestPhrase3;

  /// No description provided for @requestPhrase4.
  ///
  /// In ru, this message translates to:
  /// **'Можешь просто побыть рядом?'**
  String get requestPhrase4;

  /// No description provided for @requestTextFeel.
  ///
  /// In ru, this message translates to:
  /// **'Сейчас я чувствую: {v}.'**
  String requestTextFeel(String v);

  /// No description provided for @requestTextNeed.
  ///
  /// In ru, this message translates to:
  /// **'Мне важно: {v}.'**
  String requestTextNeed(String v);

  /// No description provided for @calendarTitle.
  ///
  /// In ru, this message translates to:
  /// **'Мои наблюдения'**
  String get calendarTitle;

  /// No description provided for @month1.
  ///
  /// In ru, this message translates to:
  /// **'Январь'**
  String get month1;

  /// No description provided for @month2.
  ///
  /// In ru, this message translates to:
  /// **'Февраль'**
  String get month2;

  /// No description provided for @month3.
  ///
  /// In ru, this message translates to:
  /// **'Март'**
  String get month3;

  /// No description provided for @month4.
  ///
  /// In ru, this message translates to:
  /// **'Апрель'**
  String get month4;

  /// No description provided for @month5.
  ///
  /// In ru, this message translates to:
  /// **'Май'**
  String get month5;

  /// No description provided for @month6.
  ///
  /// In ru, this message translates to:
  /// **'Июнь'**
  String get month6;

  /// No description provided for @month7.
  ///
  /// In ru, this message translates to:
  /// **'Июль'**
  String get month7;

  /// No description provided for @month8.
  ///
  /// In ru, this message translates to:
  /// **'Август'**
  String get month8;

  /// No description provided for @month9.
  ///
  /// In ru, this message translates to:
  /// **'Сентябрь'**
  String get month9;

  /// No description provided for @month10.
  ///
  /// In ru, this message translates to:
  /// **'Октябрь'**
  String get month10;

  /// No description provided for @month11.
  ///
  /// In ru, this message translates to:
  /// **'Ноябрь'**
  String get month11;

  /// No description provided for @month12.
  ///
  /// In ru, this message translates to:
  /// **'Декабрь'**
  String get month12;

  /// No description provided for @calendarPrevMonth.
  ///
  /// In ru, this message translates to:
  /// **'Прошлый месяц'**
  String get calendarPrevMonth;

  /// No description provided for @calendarNextMonth.
  ///
  /// In ru, this message translates to:
  /// **'Следующий месяц'**
  String get calendarNextMonth;

  /// No description provided for @calendarReport.
  ///
  /// In ru, this message translates to:
  /// **'За месяц'**
  String get calendarReport;

  /// No description provided for @calendarDaySemantics.
  ///
  /// In ru, this message translates to:
  /// **'{date}, записей: {n}'**
  String calendarDaySemantics(String date, int n);

  /// No description provided for @calendarDotsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Что означают точки'**
  String get calendarDotsTitle;

  /// No description provided for @calendarDotsNote.
  ///
  /// In ru, this message translates to:
  /// **'До трёх групп чувств за день. Однотонная метка означает запись без распознанной группы.'**
  String get calendarDotsNote;

  /// No description provided for @calendarToday.
  ///
  /// In ru, this message translates to:
  /// **'К сегодня'**
  String get calendarToday;

  /// No description provided for @calendarDayEmpty.
  ///
  /// In ru, this message translates to:
  /// **'На этот день записей нет.'**
  String get calendarDayEmpty;

  /// No description provided for @calendarMarkFeelings.
  ///
  /// In ru, this message translates to:
  /// **'Отметить чувства'**
  String get calendarMarkFeelings;

  /// No description provided for @calendarStats.
  ///
  /// In ru, this message translates to:
  /// **'Записей: {entries} • дней: {days}'**
  String calendarStats(int entries, int days);

  /// No description provided for @calendarReportNote.
  ///
  /// In ru, this message translates to:
  /// **'Считаются только указанные вами слова и метки, один раз на запись. Это не оценка и не вывод о причинах. Нажмите строку, чтобы увидеть примеры.'**
  String get calendarReportNote;

  /// No description provided for @calendarSituations.
  ///
  /// In ru, this message translates to:
  /// **'Ситуации и триггеры'**
  String get calendarSituations;

  /// No description provided for @calendarSituationsEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Добавьте метки в кризисной, самопроверке или дневнике Критика.'**
  String get calendarSituationsEmpty;

  /// No description provided for @calendarFeelingsEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Заполните поле «Мои чувства», чтобы увидеть сводку.'**
  String get calendarFeelingsEmpty;

  /// No description provided for @calendarCountOf.
  ///
  /// In ru, this message translates to:
  /// **'{n} из {total}'**
  String calendarCountOf(int n, int total);

  /// No description provided for @fieldWhatINeed.
  ///
  /// In ru, this message translates to:
  /// **'Что мне нужно'**
  String get fieldWhatINeed;

  /// No description provided for @fieldWhatICanAskFor.
  ///
  /// In ru, this message translates to:
  /// **'О чём могу попросить'**
  String get fieldWhatICanAskFor;

  /// No description provided for @fieldKidAfraid.
  ///
  /// In ru, this message translates to:
  /// **'Чего я испугался?'**
  String get fieldKidAfraid;

  /// No description provided for @fieldKidHear.
  ///
  /// In ru, this message translates to:
  /// **'Что я хочу услышать?'**
  String get fieldKidHear;

  /// No description provided for @fieldKidCare.
  ///
  /// In ru, this message translates to:
  /// **'Как я позабочусь о себе?'**
  String get fieldKidCare;

  /// No description provided for @fieldTeenFreedom.
  ///
  /// In ru, this message translates to:
  /// **'Где мне нужна свобода?'**
  String get fieldTeenFreedom;

  /// No description provided for @fieldTeenBoundary.
  ///
  /// In ru, this message translates to:
  /// **'Какую границу обозначить?'**
  String get fieldTeenBoundary;

  /// No description provided for @fieldTeenAlly.
  ///
  /// In ru, this message translates to:
  /// **'Кто на моей стороне?'**
  String get fieldTeenAlly;

  /// No description provided for @fieldLoveWords.
  ///
  /// In ru, this message translates to:
  /// **'Тёплые слова себе'**
  String get fieldLoveWords;

  /// No description provided for @fieldLoveAction.
  ///
  /// In ru, this message translates to:
  /// **'Действие на сегодня'**
  String get fieldLoveAction;

  /// No description provided for @fieldCriticWhat.
  ///
  /// In ru, this message translates to:
  /// **'Что произошло'**
  String get fieldCriticWhat;

  /// No description provided for @fieldCriticSaid.
  ///
  /// In ru, this message translates to:
  /// **'Что сказал Внутренний Критик'**
  String get fieldCriticSaid;

  /// No description provided for @fieldCriticFacts.
  ///
  /// In ru, this message translates to:
  /// **'Что я знаю точно, без оценок'**
  String get fieldCriticFacts;

  /// No description provided for @fieldCriticParent.
  ///
  /// In ru, this message translates to:
  /// **'Как ответит Любящий Родитель'**
  String get fieldCriticParent;

  /// No description provided for @fieldCriticNext.
  ///
  /// In ru, this message translates to:
  /// **'Мой следующий шаг'**
  String get fieldCriticNext;

  /// No description provided for @fieldNeedNow.
  ///
  /// In ru, this message translates to:
  /// **'Что мне сейчас нужно'**
  String get fieldNeedNow;

  /// No description provided for @fieldAskFor.
  ///
  /// In ru, this message translates to:
  /// **'О чём я хочу попросить'**
  String get fieldAskFor;

  /// No description provided for @fieldHurtWho.
  ///
  /// In ru, this message translates to:
  /// **'Кто'**
  String get fieldHurtWho;

  /// No description provided for @fieldHurtConsequences.
  ///
  /// In ru, this message translates to:
  /// **'Последствия'**
  String get fieldHurtConsequences;

  /// No description provided for @fieldHurtNeeded.
  ///
  /// In ru, this message translates to:
  /// **'Что мне было нужно'**
  String get fieldHurtNeeded;

  /// No description provided for @fieldHurtBounds.
  ///
  /// In ru, this message translates to:
  /// **'Мои границы'**
  String get fieldHurtBounds;

  /// No description provided for @fieldAmendsTo.
  ///
  /// In ru, this message translates to:
  /// **'Кому'**
  String get fieldAmendsTo;

  /// No description provided for @fieldAmendsHarm.
  ///
  /// In ru, this message translates to:
  /// **'Какой ущерб причинил я'**
  String get fieldAmendsHarm;

  /// No description provided for @fieldAmendsReady.
  ///
  /// In ru, this message translates to:
  /// **'Готовность'**
  String get fieldAmendsReady;

  /// No description provided for @fieldAmendsRisks.
  ///
  /// In ru, this message translates to:
  /// **'Риски для меня и других'**
  String get fieldAmendsRisks;

  /// No description provided for @fieldAmendsSafe.
  ///
  /// In ru, this message translates to:
  /// **'Безопасный способ или отказ от контакта'**
  String get fieldAmendsSafe;

  /// No description provided for @fieldAmendsDone.
  ///
  /// In ru, this message translates to:
  /// **'Что сделано'**
  String get fieldAmendsDone;

  /// No description provided for @fieldAmendsResult.
  ///
  /// In ru, this message translates to:
  /// **'Результат'**
  String get fieldAmendsResult;

  /// No description provided for @fieldPersonAlias.
  ///
  /// In ru, this message translates to:
  /// **'Псевдоним'**
  String get fieldPersonAlias;

  /// No description provided for @fieldPersonGen.
  ///
  /// In ru, this message translates to:
  /// **'Поколение'**
  String get fieldPersonGen;

  /// No description provided for @fieldPersonRole.
  ///
  /// In ru, this message translates to:
  /// **'Роль'**
  String get fieldPersonRole;

  /// No description provided for @fieldPersonPatterns.
  ///
  /// In ru, this message translates to:
  /// **'Повторяющиеся модели'**
  String get fieldPersonPatterns;

  /// No description provided for @fieldPersonStrengths.
  ///
  /// In ru, this message translates to:
  /// **'Сильные стороны'**
  String get fieldPersonStrengths;

  /// No description provided for @fieldPersonNotes.
  ///
  /// In ru, this message translates to:
  /// **'Наблюдения'**
  String get fieldPersonNotes;

  /// No description provided for @fieldEdgeKin.
  ///
  /// In ru, this message translates to:
  /// **'Родство'**
  String get fieldEdgeKin;

  /// No description provided for @fieldEdgeContact.
  ///
  /// In ru, this message translates to:
  /// **'Близость, конфликт, контакт'**
  String get fieldEdgeContact;

  /// No description provided for @fieldGroup.
  ///
  /// In ru, this message translates to:
  /// **'Группа'**
  String get fieldGroup;

  /// No description provided for @fieldSupportNotice.
  ///
  /// In ru, this message translates to:
  /// **'Как я замечаю, что мне трудно'**
  String get fieldSupportNotice;

  /// No description provided for @fieldSupportGround.
  ///
  /// In ru, this message translates to:
  /// **'Что помогает мне вернуться в настоящее'**
  String get fieldSupportGround;

  /// No description provided for @fieldSupportSafe.
  ///
  /// In ru, this message translates to:
  /// **'Куда я могу перейти, чтобы быть в безопасности'**
  String get fieldSupportSafe;

  /// No description provided for @fieldSupportWords.
  ///
  /// In ru, this message translates to:
  /// **'Какие слова мне важно услышать'**
  String get fieldSupportWords;

  /// No description provided for @fieldSupportStep.
  ///
  /// In ru, this message translates to:
  /// **'Мой следующий небольшой шаг'**
  String get fieldSupportStep;

  /// No description provided for @fieldPeerName.
  ///
  /// In ru, this message translates to:
  /// **'Имя или псевдоним'**
  String get fieldPeerName;

  /// No description provided for @fieldPeerPhone.
  ///
  /// In ru, this message translates to:
  /// **'Телефон'**
  String get fieldPeerPhone;

  /// No description provided for @fieldPeerWhen.
  ///
  /// In ru, this message translates to:
  /// **'Когда можно связаться'**
  String get fieldPeerWhen;

  /// No description provided for @fieldPeerAsk.
  ///
  /// In ru, this message translates to:
  /// **'О чём можно попросить'**
  String get fieldPeerAsk;

  /// No description provided for @editAction.
  ///
  /// In ru, this message translates to:
  /// **'Изменить'**
  String get editAction;

  /// No description provided for @exportAction.
  ///
  /// In ru, this message translates to:
  /// **'Экспортировать'**
  String get exportAction;

  /// No description provided for @deleteAction.
  ///
  /// In ru, this message translates to:
  /// **'Удалить'**
  String get deleteAction;

  /// No description provided for @backAction.
  ///
  /// In ru, this message translates to:
  /// **'Назад'**
  String get backAction;

  /// No description provided for @nextAction.
  ///
  /// In ru, this message translates to:
  /// **'Далее'**
  String get nextAction;

  /// No description provided for @feelSelectHint.
  ///
  /// In ru, this message translates to:
  /// **'Отмечайте чувства — они появятся крупными буквами сверху и сохранятся.'**
  String get feelSelectHint;

  /// No description provided for @feelOwn.
  ///
  /// In ru, this message translates to:
  /// **'Своё чувство'**
  String get feelOwn;

  /// No description provided for @feelDetails.
  ///
  /// In ru, this message translates to:
  /// **'{name}: подробнее'**
  String feelDetails(String name);

  /// No description provided for @feelChosen.
  ///
  /// In ru, this message translates to:
  /// **'Выбранные чувства'**
  String get feelChosen;

  /// No description provided for @feelClear.
  ///
  /// In ru, this message translates to:
  /// **'Очистить выбранные'**
  String get feelClear;

  /// No description provided for @feelTabWheel.
  ///
  /// In ru, this message translates to:
  /// **'Круг'**
  String get feelTabWheel;

  /// No description provided for @feelTabBranches.
  ///
  /// In ru, this message translates to:
  /// **'Ветви'**
  String get feelTabBranches;

  /// No description provided for @feelTabSearch.
  ///
  /// In ru, this message translates to:
  /// **'Поиск'**
  String get feelTabSearch;

  /// No description provided for @feelWheelHint.
  ///
  /// In ru, this message translates to:
  /// **'Нажмите на лепесток: откроются его чувства.'**
  String get feelWheelHint;

  /// No description provided for @feelSearchHint.
  ///
  /// In ru, this message translates to:
  /// **'Найти чувство'**
  String get feelSearchHint;

  /// No description provided for @feelNoMatches.
  ///
  /// In ru, this message translates to:
  /// **'Нет совпадений'**
  String get feelNoMatches;

  /// No description provided for @feelTip.
  ///
  /// In ru, this message translates to:
  /// **'Это подсказки, а не оценка. Можно испытывать несколько чувств одновременно.'**
  String get feelTip;

  /// No description provided for @feelCompose.
  ///
  /// In ru, this message translates to:
  /// **'Подобрать потребность и просьбу'**
  String get feelCompose;

  /// No description provided for @feelAddToEntry.
  ///
  /// In ru, this message translates to:
  /// **'Добавить в запись • {n}'**
  String feelAddToEntry(int n);

  /// No description provided for @feelFamilyDislike.
  ///
  /// In ru, this message translates to:
  /// **'Неприязнь'**
  String get feelFamilyDislike;

  /// No description provided for @feelFamilyCalm.
  ///
  /// In ru, this message translates to:
  /// **'Покой'**
  String get feelFamilyCalm;

  /// No description provided for @feelFamilyWarmth.
  ///
  /// In ru, this message translates to:
  /// **'Тепло'**
  String get feelFamilyWarmth;

  /// No description provided for @feelW1.
  ///
  /// In ru, this message translates to:
  /// **'Настороженность'**
  String get feelW1;

  /// No description provided for @feelW2.
  ///
  /// In ru, this message translates to:
  /// **'Беспокойство'**
  String get feelW2;

  /// No description provided for @feelW3.
  ///
  /// In ru, this message translates to:
  /// **'Испуг'**
  String get feelW3;

  /// No description provided for @feelW4.
  ///
  /// In ru, this message translates to:
  /// **'Ужас'**
  String get feelW4;

  /// No description provided for @feelW5.
  ///
  /// In ru, this message translates to:
  /// **'Паника'**
  String get feelW5;

  /// No description provided for @feelW6.
  ///
  /// In ru, this message translates to:
  /// **'Недовольство'**
  String get feelW6;

  /// No description provided for @feelW7.
  ///
  /// In ru, this message translates to:
  /// **'Досада'**
  String get feelW7;

  /// No description provided for @feelW8.
  ///
  /// In ru, this message translates to:
  /// **'Раздражение'**
  String get feelW8;

  /// No description provided for @feelW9.
  ///
  /// In ru, this message translates to:
  /// **'Возмущение'**
  String get feelW9;

  /// No description provided for @feelW10.
  ///
  /// In ru, this message translates to:
  /// **'Гнев'**
  String get feelW10;

  /// No description provided for @feelW11.
  ///
  /// In ru, this message translates to:
  /// **'Ярость'**
  String get feelW11;

  /// No description provided for @feelW12.
  ///
  /// In ru, this message translates to:
  /// **'Сожаление'**
  String get feelW12;

  /// No description provided for @feelW13.
  ///
  /// In ru, this message translates to:
  /// **'Печаль'**
  String get feelW13;

  /// No description provided for @feelW14.
  ///
  /// In ru, this message translates to:
  /// **'Тоска'**
  String get feelW14;

  /// No description provided for @feelW15.
  ///
  /// In ru, this message translates to:
  /// **'Горе'**
  String get feelW15;

  /// No description provided for @feelW16.
  ///
  /// In ru, this message translates to:
  /// **'Неловкость'**
  String get feelW16;

  /// No description provided for @feelW17.
  ///
  /// In ru, this message translates to:
  /// **'Смущение'**
  String get feelW17;

  /// No description provided for @feelW18.
  ///
  /// In ru, this message translates to:
  /// **'Замешательство'**
  String get feelW18;

  /// No description provided for @feelW19.
  ///
  /// In ru, this message translates to:
  /// **'Уязвимость'**
  String get feelW19;

  /// No description provided for @feelW20.
  ///
  /// In ru, this message translates to:
  /// **'Раскаяние'**
  String get feelW20;

  /// No description provided for @feelW21.
  ///
  /// In ru, this message translates to:
  /// **'Унижение'**
  String get feelW21;

  /// No description provided for @feelW22.
  ///
  /// In ru, this message translates to:
  /// **'Стыд за себя'**
  String get feelW22;

  /// No description provided for @feelW23.
  ///
  /// In ru, this message translates to:
  /// **'Скованность'**
  String get feelW23;

  /// No description provided for @feelW24.
  ///
  /// In ru, this message translates to:
  /// **'Сомнение'**
  String get feelW24;

  /// No description provided for @feelW25.
  ///
  /// In ru, this message translates to:
  /// **'Отстранённость'**
  String get feelW25;

  /// No description provided for @feelW26.
  ///
  /// In ru, this message translates to:
  /// **'Раздосадованность'**
  String get feelW26;

  /// No description provided for @feelW27.
  ///
  /// In ru, this message translates to:
  /// **'Отторжение'**
  String get feelW27;

  /// No description provided for @feelW28.
  ///
  /// In ru, this message translates to:
  /// **'Брезгливость'**
  String get feelW28;

  /// No description provided for @feelW29.
  ///
  /// In ru, this message translates to:
  /// **'Отвращение'**
  String get feelW29;

  /// No description provided for @feelW30.
  ///
  /// In ru, this message translates to:
  /// **'Умиротворение'**
  String get feelW30;

  /// No description provided for @feelW31.
  ///
  /// In ru, this message translates to:
  /// **'Расслабленность'**
  String get feelW31;

  /// No description provided for @feelW32.
  ///
  /// In ru, this message translates to:
  /// **'Безопасность'**
  String get feelW32;

  /// No description provided for @feelW33.
  ///
  /// In ru, this message translates to:
  /// **'Уверенность'**
  String get feelW33;

  /// No description provided for @feelW34.
  ///
  /// In ru, this message translates to:
  /// **'Принятие'**
  String get feelW34;

  /// No description provided for @feelW35.
  ///
  /// In ru, this message translates to:
  /// **'Безмятежность'**
  String get feelW35;

  /// No description provided for @feelW36.
  ///
  /// In ru, this message translates to:
  /// **'Симпатия'**
  String get feelW36;

  /// No description provided for @feelW37.
  ///
  /// In ru, this message translates to:
  /// **'Доверие'**
  String get feelW37;

  /// No description provided for @feelW38.
  ///
  /// In ru, this message translates to:
  /// **'Сочувствие'**
  String get feelW38;

  /// No description provided for @feelW39.
  ///
  /// In ru, this message translates to:
  /// **'Близость'**
  String get feelW39;

  /// No description provided for @feelW40.
  ///
  /// In ru, this message translates to:
  /// **'Признательность'**
  String get feelW40;

  /// No description provided for @feelW41.
  ///
  /// In ru, this message translates to:
  /// **'Любовь'**
  String get feelW41;

  /// No description provided for @feelW42.
  ///
  /// In ru, this message translates to:
  /// **'Удовольствие'**
  String get feelW42;

  /// No description provided for @feelW43.
  ///
  /// In ru, this message translates to:
  /// **'Воодушевление'**
  String get feelW43;

  /// No description provided for @feelW44.
  ///
  /// In ru, this message translates to:
  /// **'Вдохновение'**
  String get feelW44;

  /// No description provided for @feelW45.
  ///
  /// In ru, this message translates to:
  /// **'Восторг'**
  String get feelW45;

  /// No description provided for @feelW46.
  ///
  /// In ru, this message translates to:
  /// **'Ликование'**
  String get feelW46;

  /// No description provided for @feelX1.
  ///
  /// In ru, this message translates to:
  /// **'Оцепенение'**
  String get feelX1;

  /// No description provided for @feelX2.
  ///
  /// In ru, this message translates to:
  /// **'Опустошённость'**
  String get feelX2;

  /// No description provided for @feelX3.
  ///
  /// In ru, this message translates to:
  /// **'Не знаю, что чувствую'**
  String get feelX3;

  /// No description provided for @noteWriteFirst.
  ///
  /// In ru, this message translates to:
  /// **'Сначала напишите мысль'**
  String get noteWriteFirst;

  /// No description provided for @noteQuoteRemoved.
  ///
  /// In ru, this message translates to:
  /// **'Убрано из «Моих цитат»'**
  String get noteQuoteRemoved;

  /// No description provided for @notePlace.
  ///
  /// In ru, this message translates to:
  /// **'Группы • {date}'**
  String notePlace(String date);

  /// No description provided for @noteQuoteAdd.
  ///
  /// In ru, this message translates to:
  /// **'В цитаты'**
  String get noteQuoteAdd;

  /// No description provided for @noteQuoteAddedBtn.
  ///
  /// In ru, this message translates to:
  /// **'В цитатах'**
  String get noteQuoteAddedBtn;

  /// No description provided for @noteNew.
  ///
  /// In ru, this message translates to:
  /// **'Новая заметка'**
  String get noteNew;

  /// No description provided for @noteSearchHint.
  ///
  /// In ru, this message translates to:
  /// **'Поиск по заметкам и тегам'**
  String get noteSearchHint;

  /// No description provided for @noteEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Здесь появятся заметки с групп. Нажмите «Новая заметка», чтобы записать мысль.'**
  String get noteEmpty;

  /// No description provided for @noteFooter.
  ///
  /// In ru, this message translates to:
  /// **'Заметки хранятся только на устройстве. Их можно дополнить или убрать. Звёздочка переносит мысль в «Мои цитаты».'**
  String get noteFooter;

  /// No description provided for @tagStep.
  ///
  /// In ru, this message translates to:
  /// **'Шаг'**
  String get tagStep;

  /// No description provided for @tagTradition.
  ///
  /// In ru, this message translates to:
  /// **'Традиция'**
  String get tagTradition;

  /// No description provided for @tagExperience.
  ///
  /// In ru, this message translates to:
  /// **'Опыт'**
  String get tagExperience;

  /// No description provided for @tagFeelings.
  ///
  /// In ru, this message translates to:
  /// **'Чувства'**
  String get tagFeelings;

  /// No description provided for @tagQuestion.
  ///
  /// In ru, this message translates to:
  /// **'Вопрос'**
  String get tagQuestion;

  /// No description provided for @tagGratitude.
  ///
  /// In ru, this message translates to:
  /// **'Благодарность'**
  String get tagGratitude;

  /// No description provided for @tagService.
  ///
  /// In ru, this message translates to:
  /// **'Служение'**
  String get tagService;

  /// No description provided for @tagSponsor.
  ///
  /// In ru, this message translates to:
  /// **'Спонсор'**
  String get tagSponsor;

  /// No description provided for @traitsTitle.
  ///
  /// In ru, this message translates to:
  /// **'14 черт'**
  String get traitsTitle;

  /// No description provided for @traitsIntro.
  ///
  /// In ru, this message translates to:
  /// **'Авторские ориентиры для размышления, не официальный перевод. Полный текст доступен в таблице РКО.'**
  String get traitsIntro;

  /// No description provided for @traitsFlip.
  ///
  /// In ru, this message translates to:
  /// **'Оборотная сторона: {v}'**
  String traitsFlip(String v);

  /// No description provided for @traitsOther.
  ///
  /// In ru, this message translates to:
  /// **'Другой список: {v}'**
  String traitsOther(String v);

  /// No description provided for @famOpenMap.
  ///
  /// In ru, this message translates to:
  /// **'Открыть схему и связи'**
  String get famOpenMap;

  /// No description provided for @famPersonTitle.
  ///
  /// In ru, this message translates to:
  /// **'Человек'**
  String get famPersonTitle;

  /// No description provided for @famIntro.
  ///
  /// In ru, this message translates to:
  /// **'Используйте псевдонимы. Поколение: 0 для себя, 1 для родителей, 2 для бабушек и дедушек, −1 для детей.'**
  String get famIntro;

  /// No description provided for @famNoName.
  ///
  /// In ru, this message translates to:
  /// **'Без имени'**
  String get famNoName;

  /// No description provided for @famAdd.
  ///
  /// In ru, this message translates to:
  /// **'Добавить человека'**
  String get famAdd;

  /// No description provided for @famFilter.
  ///
  /// In ru, this message translates to:
  /// **'Фильтр по семейной модели'**
  String get famFilter;

  /// No description provided for @famGeneration.
  ///
  /// In ru, this message translates to:
  /// **'Поколение {n}'**
  String famGeneration(int n);

  /// No description provided for @famLinkTwo.
  ///
  /// In ru, this message translates to:
  /// **'Связать двух людей'**
  String get famLinkTwo;

  /// No description provided for @famWho.
  ///
  /// In ru, this message translates to:
  /// **'Кто?'**
  String get famWho;

  /// No description provided for @famWithWhom.
  ///
  /// In ru, this message translates to:
  /// **'С кем?'**
  String get famWithWhom;

  /// No description provided for @famEdgeTitle.
  ///
  /// In ru, this message translates to:
  /// **'Связь'**
  String get famEdgeTitle;

  /// No description provided for @invAll.
  ///
  /// In ru, this message translates to:
  /// **'Все ситуации и таблица'**
  String get invAll;

  /// No description provided for @invNew.
  ///
  /// In ru, this message translates to:
  /// **'Новая ситуация'**
  String get invNew;

  /// No description provided for @invTable.
  ///
  /// In ru, this message translates to:
  /// **'Таблица'**
  String get invTable;

  /// No description provided for @invAddColumn.
  ///
  /// In ru, this message translates to:
  /// **'Добавить колонку'**
  String get invAddColumn;

  /// No description provided for @invColumnName.
  ///
  /// In ru, this message translates to:
  /// **'Название'**
  String get invColumnName;

  /// No description provided for @invRowTitle.
  ///
  /// In ru, this message translates to:
  /// **'Инвентаризация'**
  String get invRowTitle;

  /// No description provided for @invPageTitle.
  ///
  /// In ru, this message translates to:
  /// **'Шаг 4 • обиды'**
  String get invPageTitle;

  /// No description provided for @amendQuickIntro.
  ///
  /// In ru, this message translates to:
  /// **'Если есть риск вреда, можно отложить контакт.'**
  String get amendQuickIntro;

  /// No description provided for @amendList.
  ///
  /// In ru, this message translates to:
  /// **'Список и выбор имени'**
  String get amendList;

  /// No description provided for @amendIntro.
  ///
  /// In ru, this message translates to:
  /// **'Это не требование связаться с человеком. Если есть риск вреда, можно отложить действие и обсудить альтернативы.'**
  String get amendIntro;

  /// No description provided for @amendFresh.
  ///
  /// In ru, this message translates to:
  /// **'С чистого листа'**
  String get amendFresh;

  /// No description provided for @amendOnlyName.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать только имя'**
  String get amendOnlyName;

  /// No description provided for @amendNoBlame.
  ///
  /// In ru, this message translates to:
  /// **'Без переноса обиды'**
  String get amendNoBlame;

  /// No description provided for @wbTitle.
  ///
  /// In ru, this message translates to:
  /// **'Шаг 4 • упражнения'**
  String get wbTitle;

  /// No description provided for @wbOpenInBook.
  ///
  /// In ru, this message translates to:
  /// **'Открыть в тетради'**
  String get wbOpenInBook;

  /// No description provided for @wbFillTable.
  ///
  /// In ru, this message translates to:
  /// **'Заполнить таблицу {n}'**
  String wbFillTable(int n);

  /// No description provided for @wbMyEntries.
  ///
  /// In ru, this message translates to:
  /// **'Мои записи'**
  String get wbMyEntries;

  /// No description provided for @fieldWhatINoticed.
  ///
  /// In ru, this message translates to:
  /// **'Что я заметил'**
  String get fieldWhatINoticed;

  /// No description provided for @fieldTryToday.
  ///
  /// In ru, this message translates to:
  /// **'Что попробую сегодня'**
  String get fieldTryToday;

  /// No description provided for @pathIntro.
  ///
  /// In ru, this message translates to:
  /// **'Авторский маршрут для самостоятельной работы, не текст и не перевод книги ACA. Можно выбрать любую практику, прерваться или вернуться позже.'**
  String get pathIntro;

  /// No description provided for @pathOpenGuide.
  ///
  /// In ru, this message translates to:
  /// **'Открыть мой путеводитель'**
  String get pathOpenGuide;

  /// No description provided for @pathImportGuide.
  ///
  /// In ru, this message translates to:
  /// **'Импортировать путеводитель • EPUB'**
  String get pathImportGuide;

  /// No description provided for @pathGuideQuestions.
  ///
  /// In ru, this message translates to:
  /// **'Вопросы по главам путеводителя'**
  String get pathGuideQuestions;

  /// No description provided for @pathGuideQuestionsSub.
  ///
  /// In ru, this message translates to:
  /// **'Выключено — авторские темы. Ответы обоих вариантов хранятся отдельно и не пропадают при переключении.'**
  String get pathGuideQuestionsSub;

  /// No description provided for @pathWorksheets.
  ///
  /// In ru, this message translates to:
  /// **'Рабочие листы и аудио ACA'**
  String get pathWorksheets;

  /// No description provided for @pathWorksheetsSub.
  ///
  /// In ru, this message translates to:
  /// **'Официальные дополнительные материалы на английском'**
  String get pathWorksheetsSub;

  /// No description provided for @dayTitle.
  ///
  /// In ru, this message translates to:
  /// **'Чтение • {date}'**
  String dayTitle(String date);

  /// No description provided for @dayLoadError.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось получить чтение на эту дату. Проверьте подключение или откройте канал.'**
  String get dayLoadError;

  /// No description provided for @dayChannelPost.
  ///
  /// In ru, this message translates to:
  /// **'Группа «Весна» • {published}'**
  String dayChannelPost(String published);

  /// No description provided for @dayMyThoughts.
  ///
  /// In ru, this message translates to:
  /// **'Мои мысли'**
  String get dayMyThoughts;

  /// No description provided for @dayRefresh.
  ///
  /// In ru, this message translates to:
  /// **'Обновить с t.me'**
  String get dayRefresh;

  /// No description provided for @dayOpenChannel.
  ///
  /// In ru, this message translates to:
  /// **'Посмотреть публикации в канале'**
  String get dayOpenChannel;

  /// No description provided for @dayOfficial.
  ///
  /// In ru, this message translates to:
  /// **'Официальное чтение ACA • английский'**
  String get dayOfficial;

  /// No description provided for @supCall112.
  ///
  /// In ru, this message translates to:
  /// **'Позвонить 112'**
  String get supCall112;

  /// No description provided for @supBadNumber.
  ///
  /// In ru, this message translates to:
  /// **'Проверьте номер в карточке контакта'**
  String get supBadNumber;

  /// No description provided for @supNoApp.
  ///
  /// In ru, this message translates to:
  /// **'Нет подходящего приложения. Номер можно скопировать из карточки.'**
  String get supNoApp;

  /// No description provided for @supPeerTitle.
  ///
  /// In ru, this message translates to:
  /// **'Контакт поддержки'**
  String get supPeerTitle;

  /// No description provided for @supPeerIntro.
  ///
  /// In ru, this message translates to:
  /// **'Указывайте только согласованные контакты. Данные остаются на этом устройстве и не входят в резервную копию.'**
  String get supPeerIntro;

  /// No description provided for @supDraftTitle.
  ///
  /// In ru, this message translates to:
  /// **'Черновик SMS • проверьте текст'**
  String get supDraftTitle;

  /// No description provided for @supFallbackContact.
  ///
  /// In ru, this message translates to:
  /// **'Контакт'**
  String get supFallbackContact;

  /// No description provided for @supEditContact.
  ///
  /// In ru, this message translates to:
  /// **'Изменить контакт'**
  String get supEditContact;

  /// No description provided for @supDial.
  ///
  /// In ru, this message translates to:
  /// **'Набрать'**
  String get supDial;

  /// No description provided for @supSms.
  ///
  /// In ru, this message translates to:
  /// **'Черновик SMS'**
  String get supSms;

  /// No description provided for @supAddContact.
  ///
  /// In ru, this message translates to:
  /// **'Добавить контакт'**
  String get supAddContact;

  /// No description provided for @supPeersIntro.
  ///
  /// In ru, this message translates to:
  /// **'Только на этом устройстве. Звонок и отправка сообщения требуют вашего действия в приложении связи.'**
  String get supPeersIntro;

  /// No description provided for @supEmptyHint.
  ///
  /// In ru, this message translates to:
  /// **'Если удобно, почувствуйте опору под ногами. Назовите три предмета вокруг. Что могло бы помочь прямо сейчас?'**
  String get supEmptyHint;

  /// No description provided for @supPlanCreate.
  ///
  /// In ru, this message translates to:
  /// **'Составить план поддержки'**
  String get supPlanCreate;

  /// No description provided for @supPlanEdit.
  ///
  /// In ru, this message translates to:
  /// **'Изменить план поддержки'**
  String get supPlanEdit;

  /// No description provided for @supFooter.
  ///
  /// In ru, this message translates to:
  /// **'При угрозе жизни или здоровью звоните 112. Кнопка открывает телефон, приложение само помощь не вызывает.'**
  String get supFooter;

  /// No description provided for @tmrSilentVibrate.
  ///
  /// In ru, this message translates to:
  /// **'Без звука • вибрация, когда время вышло.'**
  String get tmrSilentVibrate;

  /// No description provided for @tmrSilent.
  ///
  /// In ru, this message translates to:
  /// **'Без звука и вибрации.'**
  String get tmrSilent;

  /// No description provided for @tmrSeconds.
  ///
  /// In ru, this message translates to:
  /// **'{n} с'**
  String tmrSeconds(int n);

  /// No description provided for @tmrMinutes.
  ///
  /// In ru, this message translates to:
  /// **'{n} мин'**
  String tmrMinutes(int n);

  /// No description provided for @tmrTimeUp.
  ///
  /// In ru, this message translates to:
  /// **'Время вышло'**
  String get tmrTimeUp;

  /// No description provided for @tmrRemaining.
  ///
  /// In ru, this message translates to:
  /// **'Осталось не больше {n} секунд'**
  String tmrRemaining(int n);

  /// No description provided for @tmrMinuteSilence.
  ///
  /// In ru, this message translates to:
  /// **'Минута молчания'**
  String get tmrMinuteSilence;

  /// No description provided for @tmrSharing.
  ///
  /// In ru, this message translates to:
  /// **'Высказывание {n}'**
  String tmrSharing(int n);

  /// No description provided for @tmrTimeToShare.
  ///
  /// In ru, this message translates to:
  /// **'Время для высказывания'**
  String get tmrTimeToShare;

  /// No description provided for @tmrPause.
  ///
  /// In ru, this message translates to:
  /// **'Пауза'**
  String get tmrPause;

  /// No description provided for @tmrAgain.
  ///
  /// In ru, this message translates to:
  /// **'Ещё раз'**
  String get tmrAgain;

  /// No description provided for @tmrResume.
  ///
  /// In ru, this message translates to:
  /// **'Продолжить'**
  String get tmrResume;

  /// No description provided for @tmrStart.
  ///
  /// In ru, this message translates to:
  /// **'Начать'**
  String get tmrStart;

  /// No description provided for @tmrNextSpeaker.
  ///
  /// In ru, this message translates to:
  /// **'Следующий выступающий'**
  String get tmrNextSpeaker;

  /// No description provided for @tmrReset.
  ///
  /// In ru, this message translates to:
  /// **'Сбросить'**
  String get tmrReset;

  /// No description provided for @tmrBubble.
  ///
  /// In ru, this message translates to:
  /// **'Плавающий кружок'**
  String get tmrBubble;

  /// No description provided for @tmrBubbleBoth.
  ///
  /// In ru, this message translates to:
  /// **'Внутри приложения и поверх других приложений'**
  String get tmrBubbleBoth;

  /// No description provided for @tmrBubbleAllow.
  ///
  /// In ru, this message translates to:
  /// **'Внутри приложения • разрешите показ поверх других приложений'**
  String get tmrBubbleAllow;

  /// No description provided for @tmrBubbleInApp.
  ///
  /// In ru, this message translates to:
  /// **'Внутри приложения • остаётся после выхода с экрана таймера'**
  String get tmrBubbleInApp;

  /// No description provided for @tmrVibrate.
  ///
  /// In ru, this message translates to:
  /// **'Вибрация в конце'**
  String get tmrVibrate;

  /// No description provided for @tmrVibrateSub.
  ///
  /// In ru, this message translates to:
  /// **'Только на этом устройстве, без звука'**
  String get tmrVibrateSub;

  /// No description provided for @tmrBubbleControls.
  ///
  /// In ru, this message translates to:
  /// **'Управление кружком'**
  String get tmrBubbleControls;

  /// No description provided for @tmrBubbleControlsSub.
  ///
  /// In ru, this message translates to:
  /// **'Одно нажатие ставит таймер на паузу, ещё одно — возобновляет. Двойное нажатие сбрасывает время и переключает на следующего выступающего. Долгое нажатие открывает таймер.'**
  String get tmrBubbleControlsSub;

  /// No description provided for @tmrOverlay.
  ///
  /// In ru, this message translates to:
  /// **'Разрешить поверх других приложений'**
  String get tmrOverlay;

  /// No description provided for @tmrOverlaySub.
  ///
  /// In ru, this message translates to:
  /// **'Нужно, чтобы кружок был виден вне приложения'**
  String get tmrOverlaySub;

  /// No description provided for @tmrNotify.
  ///
  /// In ru, this message translates to:
  /// **'Уведомления'**
  String get tmrNotify;

  /// No description provided for @tmrNotifySub.
  ///
  /// In ru, this message translates to:
  /// **'Отсчёт и сигнал «Время вышло» в шторке, без звука'**
  String get tmrNotifySub;

  /// No description provided for @tmrDesktopNote.
  ///
  /// In ru, this message translates to:
  /// **'Системные уведомления и кружок поверх других приложений доступны на Android. Кружок внутри приложения работает везде.'**
  String get tmrDesktopNote;

  /// No description provided for @prepIntro.
  ///
  /// In ru, this message translates to:
  /// **'Отметьте только нужные абзацы. Ничего не отправляется. Выбор действует до закрытия этого экрана.'**
  String get prepIntro;

  /// No description provided for @prepEmpty.
  ///
  /// In ru, this message translates to:
  /// **'В подборке пока нет ответов.'**
  String get prepEmpty;

  /// No description provided for @prepReadingTitle.
  ///
  /// In ru, this message translates to:
  /// **'Для чтения'**
  String get prepReadingTitle;

  /// No description provided for @prepReadChosen.
  ///
  /// In ru, this message translates to:
  /// **'Читать выбранное • {n}'**
  String prepReadChosen(int n);

  /// No description provided for @tmrNotifyDenied.
  ///
  /// In ru, this message translates to:
  /// **'Разрешите уведомления в настройках Android'**
  String get tmrNotifyDenied;

  /// No description provided for @tmrSemPause.
  ///
  /// In ru, this message translates to:
  /// **'Нажмите, чтобы поставить на паузу.'**
  String get tmrSemPause;

  /// No description provided for @tmrSemResume.
  ///
  /// In ru, this message translates to:
  /// **'Нажмите, чтобы возобновить.'**
  String get tmrSemResume;

  /// No description provided for @tmrSemantics.
  ///
  /// In ru, this message translates to:
  /// **'Таймер {label}, высказывание {speaker}. {state} Двойное нажатие сбрасывает время и переключает на следующего выступающего. Долгое нажатие открывает таймер.'**
  String tmrSemantics(String label, int speaker, String state);

  /// No description provided for @preSpeakerTitle.
  ///
  /// In ru, this message translates to:
  /// **'Преамбула спикерского собрания'**
  String get preSpeakerTitle;

  /// No description provided for @preHintSpeaker.
  ///
  /// In ru, this message translates to:
  /// **'Шаблон ведущего спикерского собрания, а не официальный текст сообщества. Свою версию можно добавить в разделе «Преамбулы».'**
  String get preHintSpeaker;

  /// No description provided for @preSpeakerBadge.
  ///
  /// In ru, this message translates to:
  /// **'Спикерское собрание'**
  String get preSpeakerBadge;

  /// No description provided for @preFallback.
  ///
  /// In ru, this message translates to:
  /// **'Преамбула'**
  String get preFallback;

  /// No description provided for @preSourceDocx.
  ///
  /// In ru, this message translates to:
  /// **'из DOCX'**
  String get preSourceDocx;

  /// No description provided for @preSourceOdt.
  ///
  /// In ru, this message translates to:
  /// **'из ODT'**
  String get preSourceOdt;

  /// No description provided for @preSourceClipboard.
  ///
  /// In ru, this message translates to:
  /// **'из буфера обмена'**
  String get preSourceClipboard;

  /// No description provided for @preSourceOwn.
  ///
  /// In ru, this message translates to:
  /// **'своя'**
  String get preSourceOwn;

  /// No description provided for @preTileSpeaker.
  ///
  /// In ru, this message translates to:
  /// **'Своя спикерская'**
  String get preTileSpeaker;

  /// No description provided for @preTileOwn.
  ///
  /// In ru, this message translates to:
  /// **'Своя'**
  String get preTileOwn;

  /// No description provided for @preExportNotFound.
  ///
  /// In ru, this message translates to:
  /// **'Преамбула не найдена'**
  String get preExportNotFound;

  /// No description provided for @preExportSaved.
  ///
  /// In ru, this message translates to:
  /// **'Преамбула сохранена'**
  String get preExportSaved;

  /// No description provided for @preExportFailed.
  ///
  /// In ru, this message translates to:
  /// **'Преамбула не сохранена'**
  String get preExportFailed;

  /// No description provided for @preNoneYet.
  ///
  /// In ru, this message translates to:
  /// **'Своих преамбул пока нет'**
  String get preNoneYet;

  /// No description provided for @preChooseExport.
  ///
  /// In ru, this message translates to:
  /// **'Какую преамбулу экспортировать?'**
  String get preChooseExport;

  /// No description provided for @preDeleteConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Удалить преамбулу?'**
  String get preDeleteConfirm;

  /// No description provided for @preDeleted.
  ///
  /// In ru, this message translates to:
  /// **'Преамбула удалена'**
  String get preDeleted;

  /// No description provided for @preEmptyReader.
  ///
  /// In ru, this message translates to:
  /// **'Текст преамбулы пока пуст. Нажмите «Изменить».'**
  String get preEmptyReader;

  /// No description provided for @preNewSpeakerTitle.
  ///
  /// In ru, this message translates to:
  /// **'Новая спикерская преамбула'**
  String get preNewSpeakerTitle;

  /// No description provided for @preNewOwnTitle.
  ///
  /// In ru, this message translates to:
  /// **'Новая преамбула'**
  String get preNewOwnTitle;

  /// No description provided for @preEditTitle.
  ///
  /// In ru, this message translates to:
  /// **'Изменить преамбулу'**
  String get preEditTitle;

  /// No description provided for @preNeedText.
  ///
  /// In ru, this message translates to:
  /// **'Добавьте текст преамбулы'**
  String get preNeedText;

  /// No description provided for @preDefaultSpeakerTitle.
  ///
  /// In ru, this message translates to:
  /// **'Моя спикерская преамбула'**
  String get preDefaultSpeakerTitle;

  /// No description provided for @preDefaultOwnTitle.
  ///
  /// In ru, this message translates to:
  /// **'Моя преамбула'**
  String get preDefaultOwnTitle;

  /// No description provided for @preSpeakerEditorNote.
  ///
  /// In ru, this message translates to:
  /// **'Спикерская преамбула • для собрания со спикером'**
  String get preSpeakerEditorNote;

  /// No description provided for @preTitleLabel.
  ///
  /// In ru, this message translates to:
  /// **'Название'**
  String get preTitleLabel;

  /// No description provided for @preTitleHint.
  ///
  /// In ru, this message translates to:
  /// **'Например, преамбула нашей группы'**
  String get preTitleHint;

  /// No description provided for @preTextLabel.
  ///
  /// In ru, this message translates to:
  /// **'Текст преамбулы'**
  String get preTextLabel;

  /// No description provided for @preTextHint.
  ///
  /// In ru, this message translates to:
  /// **'Каждый абзац — с новой строки'**
  String get preTextHint;

  /// No description provided for @preDeleteBtn.
  ///
  /// In ru, this message translates to:
  /// **'Удалить преамбулу'**
  String get preDeleteBtn;

  /// No description provided for @preAddSpeakerTitle.
  ///
  /// In ru, this message translates to:
  /// **'Своя спикерская преамбула'**
  String get preAddSpeakerTitle;

  /// No description provided for @preAddOwnTitle.
  ///
  /// In ru, this message translates to:
  /// **'Своя преамбула'**
  String get preAddOwnTitle;

  /// No description provided for @preErrReadDoc.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось прочитать документ'**
  String get preErrReadDoc;

  /// No description provided for @preWhereFrom.
  ///
  /// In ru, this message translates to:
  /// **'Откуда взять текст'**
  String get preWhereFrom;

  /// No description provided for @preFromFile.
  ///
  /// In ru, this message translates to:
  /// **'Из файла DOCX или ODT'**
  String get preFromFile;

  /// No description provided for @preFromFileSub.
  ///
  /// In ru, this message translates to:
  /// **'Текст документа станет абзацами преамбулы'**
  String get preFromFileSub;

  /// No description provided for @preFromClipboard.
  ///
  /// In ru, this message translates to:
  /// **'Из буфера обмена'**
  String get preFromClipboard;

  /// No description provided for @preFromClipboardSub.
  ///
  /// In ru, this message translates to:
  /// **'Вставьте скопированный текст'**
  String get preFromClipboardSub;

  /// No description provided for @preWrite.
  ///
  /// In ru, this message translates to:
  /// **'Написать текстом'**
  String get preWrite;

  /// No description provided for @preWriteSub.
  ///
  /// In ru, this message translates to:
  /// **'Пустая преамбула с нуля'**
  String get preWriteSub;

  /// No description provided for @preStorageNote.
  ///
  /// In ru, this message translates to:
  /// **'Файлы читаются на устройстве. Преамбула хранится только в зашифрованном журнале и попадает в резервную копию.'**
  String get preStorageNote;

  /// No description provided for @preErrType.
  ///
  /// In ru, this message translates to:
  /// **'Поддерживаются файлы DOCX и ODT'**
  String get preErrType;

  /// No description provided for @preErrTooLarge.
  ///
  /// In ru, this message translates to:
  /// **'Файл больше 5 МБ'**
  String get preErrTooLarge;

  /// No description provided for @preErrNoText.
  ///
  /// In ru, this message translates to:
  /// **'В документе не найден текст'**
  String get preErrNoText;

  /// No description provided for @preErrClipboardEmpty.
  ///
  /// In ru, this message translates to:
  /// **'В буфере обмена нет текста'**
  String get preErrClipboardEmpty;

  /// No description provided for @preErrOpenFile.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось открыть файл'**
  String get preErrOpenFile;

  /// No description provided for @preErrArchiveBig.
  ///
  /// In ru, this message translates to:
  /// **'Слишком большой архив'**
  String get preErrArchiveBig;

  /// No description provided for @preErrOpenDoc.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось открыть документ'**
  String get preErrOpenDoc;

  /// No description provided for @preErrTextBig.
  ///
  /// In ru, this message translates to:
  /// **'Текст документа слишком большой'**
  String get preErrTextBig;

  /// No description provided for @grTraditions.
  ///
  /// In ru, this message translates to:
  /// **'12 Традиций'**
  String get grTraditions;

  /// No description provided for @grPromises.
  ///
  /// In ru, this message translates to:
  /// **'12 Обещаний'**
  String get grPromises;

  /// No description provided for @grSolution.
  ///
  /// In ru, this message translates to:
  /// **'Решение • любящий родитель'**
  String get grSolution;

  /// No description provided for @grFlipLaundry.
  ///
  /// In ru, this message translates to:
  /// **'Оборотная сторона'**
  String get grFlipLaundry;

  /// No description provided for @grOtherList.
  ///
  /// In ru, this message translates to:
  /// **'Другой список'**
  String get grOtherList;

  /// No description provided for @grFlipOther.
  ///
  /// In ru, this message translates to:
  /// **'Оборотная сторона Другого списка'**
  String get grFlipOther;

  /// No description provided for @grFormat.
  ///
  /// In ru, this message translates to:
  /// **'Официальная преамбула'**
  String get grFormat;

  /// No description provided for @grPairs.
  ///
  /// In ru, this message translates to:
  /// **'14 черт попарно'**
  String get grPairs;

  /// No description provided for @grPairsSub.
  ///
  /// In ru, this message translates to:
  /// **'Черта и её оборотная сторона. Вторую пару можно раскрыть.'**
  String get grPairsSub;

  /// No description provided for @grBuilder.
  ///
  /// In ru, this message translates to:
  /// **'Конструктор чтения'**
  String get grBuilder;

  /// No description provided for @grBuilderSub.
  ///
  /// In ru, this message translates to:
  /// **'Выберите варианты для каждого номера'**
  String get grBuilderSub;

  /// No description provided for @grMyList.
  ///
  /// In ru, this message translates to:
  /// **'Мой список'**
  String get grMyList;

  /// No description provided for @grReadChosen.
  ///
  /// In ru, this message translates to:
  /// **'Читать выбранное'**
  String get grReadChosen;

  /// No description provided for @grTraitHints.
  ///
  /// In ru, this message translates to:
  /// **'Авторские подсказки'**
  String get grTraitHints;

  /// No description provided for @grSummaryTable.
  ///
  /// In ru, this message translates to:
  /// **'Сводная таблица РКО'**
  String get grSummaryTable;

  /// No description provided for @grReadingNow.
  ///
  /// In ru, this message translates to:
  /// **'Читаем сейчас'**
  String get grReadingNow;

  /// No description provided for @grHidePair.
  ///
  /// In ru, this message translates to:
  /// **'Скрыть вторую пару'**
  String get grHidePair;

  /// No description provided for @grShowPair.
  ///
  /// In ru, this message translates to:
  /// **'Показать вторую пару'**
  String get grShowPair;

  /// No description provided for @grWholeList.
  ///
  /// In ru, this message translates to:
  /// **'Весь список'**
  String get grWholeList;

  /// No description provided for @grOneByOne.
  ///
  /// In ru, this message translates to:
  /// **'По одному'**
  String get grOneByOne;

  /// No description provided for @grToStart.
  ///
  /// In ru, this message translates to:
  /// **'В начало'**
  String get grToStart;

  /// No description provided for @grNoPrev.
  ///
  /// In ru, this message translates to:
  /// **'Предыдущего текста нет'**
  String get grNoPrev;

  /// No description provided for @grNoNext.
  ///
  /// In ru, this message translates to:
  /// **'Следующего текста нет'**
  String get grNoNext;

  /// No description provided for @grPrevText.
  ///
  /// In ru, this message translates to:
  /// **'Предыдущий текст'**
  String get grPrevText;

  /// No description provided for @grNextText.
  ///
  /// In ru, this message translates to:
  /// **'Следующий текст'**
  String get grNextText;

  /// No description provided for @grPrevItem.
  ///
  /// In ru, this message translates to:
  /// **'Предыдущий пункт'**
  String get grPrevItem;

  /// No description provided for @grNextItem.
  ///
  /// In ru, this message translates to:
  /// **'Следующий пункт'**
  String get grNextItem;

  /// No description provided for @grSource.
  ///
  /// In ru, this message translates to:
  /// **'РКО • {title}'**
  String grSource(String title);

  /// No description provided for @qrHead.
  ///
  /// In ru, this message translates to:
  /// **'Перенос на другое устройство'**
  String get qrHead;

  /// No description provided for @qrSummary.
  ///
  /// In ru, this message translates to:
  /// **'Самый простой способ: одно устройство показывает меняющийся QR-код, другое снимает его камерой. Интернет и Wi‑Fi не нужны.'**
  String get qrSummary;

  /// No description provided for @helpQrHowTitle.
  ///
  /// In ru, this message translates to:
  /// **'Как это работает'**
  String get helpQrHowTitle;

  /// No description provided for @helpQrHowText.
  ///
  /// In ru, this message translates to:
  /// **'На устройстве, откуда переносите записи, нажмите «Отправить по QR-коду» и «Показать код». На втором нажмите «Получить по QR-коду» и наведите камеру на экран первого. Код меняется несколько раз в секунду — держите камеру неподвижно, пока полоска не заполнится. Чтобы данные совпали на обоих устройствах, повторите в обратную сторону.'**
  String get helpQrHowText;

  /// No description provided for @helpQrPinTitle.
  ///
  /// In ru, this message translates to:
  /// **'Зачем PIN-код'**
  String get helpQrPinTitle;

  /// No description provided for @helpQrPinText.
  ///
  /// In ru, this message translates to:
  /// **'Данные в QR-коде зашифрованы. Расшифровать их можно только PIN-кодом из 6 цифр, который виден на экране отправителя. Введите его на втором устройстве. Если кто-то сфотографирует код, без PIN он ничего не прочитает.'**
  String get helpQrPinText;

  /// No description provided for @helpQrBooksTitle.
  ///
  /// In ru, this message translates to:
  /// **'Книги EPUB'**
  String get helpQrBooksTitle;

  /// No description provided for @helpQrBooksText.
  ///
  /// In ru, this message translates to:
  /// **'По умолчанию переносятся только ваши записи — это быстро, обычно несколько секунд. Книги можно добавить переключателем и выбрать нужные. Книги большие: каждый мегабайт занимает около минуты показа кода.'**
  String get helpQrBooksText;

  /// No description provided for @qrSendTitle.
  ///
  /// In ru, this message translates to:
  /// **'Отправить по QR-коду'**
  String get qrSendTitle;

  /// No description provided for @qrSendSub.
  ///
  /// In ru, this message translates to:
  /// **'Показать код на этом устройстве'**
  String get qrSendSub;

  /// No description provided for @qrReceiveTitle.
  ///
  /// In ru, this message translates to:
  /// **'Получить по QR-коду'**
  String get qrReceiveTitle;

  /// No description provided for @qrReceiveSub.
  ///
  /// In ru, this message translates to:
  /// **'Снять код камерой этого устройства'**
  String get qrReceiveSub;

  /// No description provided for @qrNoCamera.
  ///
  /// In ru, this message translates to:
  /// **'На этом устройстве нет сканера. Получайте данные на телефоне или планшете.'**
  String get qrNoCamera;

  /// No description provided for @settingsAdvancedTitle.
  ///
  /// In ru, this message translates to:
  /// **'Для продвинутых пользователей'**
  String get settingsAdvancedTitle;

  /// No description provided for @qrSendIntro.
  ///
  /// In ru, this message translates to:
  /// **'Записи будут зашифрованы. На втором устройстве откройте «Получить по QR-коду».'**
  String get qrSendIntro;

  /// No description provided for @qrBooksTitle.
  ///
  /// In ru, this message translates to:
  /// **'Добавить книги EPUB'**
  String get qrBooksTitle;

  /// No description provided for @qrBooksSub.
  ///
  /// In ru, this message translates to:
  /// **'Выберите книги ниже. Передача займёт дольше.'**
  String get qrBooksSub;

  /// No description provided for @qrBooksNone.
  ///
  /// In ru, this message translates to:
  /// **'Загруженных книг нет'**
  String get qrBooksNone;

  /// No description provided for @qrBooksSlow.
  ///
  /// In ru, this message translates to:
  /// **'Выбрано много: передача займёт несколько минут. Держите оба экрана включёнными.'**
  String get qrBooksSlow;

  /// No description provided for @qrShowCode.
  ///
  /// In ru, this message translates to:
  /// **'Показать код'**
  String get qrShowCode;

  /// No description provided for @qrPreparing.
  ///
  /// In ru, this message translates to:
  /// **'Шифруем…'**
  String get qrPreparing;

  /// No description provided for @qrPrepareFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось подготовить данные.'**
  String get qrPrepareFailed;

  /// No description provided for @qrSendShowHint.
  ///
  /// In ru, this message translates to:
  /// **'Наведите камеру второго устройства на этот код и держите, пока он не заполнит полоску.'**
  String get qrSendShowHint;

  /// No description provided for @qrPinLabel.
  ///
  /// In ru, this message translates to:
  /// **'PIN-код для второго устройства'**
  String get qrPinLabel;

  /// No description provided for @qrStop.
  ///
  /// In ru, this message translates to:
  /// **'Остановить'**
  String get qrStop;

  /// No description provided for @qrReceiveIntro.
  ///
  /// In ru, this message translates to:
  /// **'Наведите камеру на код на другом устройстве. Кадры можно ловить в любом порядке.'**
  String get qrReceiveIntro;

  /// No description provided for @qrWaiting.
  ///
  /// In ru, this message translates to:
  /// **'Ищем код…'**
  String get qrWaiting;

  /// No description provided for @qrEnterPin.
  ///
  /// In ru, this message translates to:
  /// **'Ввести PIN-код'**
  String get qrEnterPin;

  /// No description provided for @qrAskPin.
  ///
  /// In ru, this message translates to:
  /// **'PIN-код с экрана отправителя'**
  String get qrAskPin;

  /// No description provided for @qrWrongPin.
  ///
  /// In ru, this message translates to:
  /// **'PIN-код не подошёл. Проверьте цифры и попробуйте снова.'**
  String get qrWrongPin;

  /// No description provided for @qrDone.
  ///
  /// In ru, this message translates to:
  /// **'Готово. Записи объединены с теми, что уже были на этом устройстве.'**
  String get qrDone;

  /// No description provided for @qrFrameInfo.
  ///
  /// In ru, this message translates to:
  /// **'Кадр {i} из {n} • полный круг ≈ {s} с'**
  String qrFrameInfo(int i, int n, int s);

  /// No description provided for @qrProgress.
  ///
  /// In ru, this message translates to:
  /// **'Получено {got} из {n}'**
  String qrProgress(int got, int n);

  /// No description provided for @qrReceived.
  ///
  /// In ru, this message translates to:
  /// **'Получено записей: {n}'**
  String qrReceived(int n);

  /// No description provided for @qrSizeKb.
  ///
  /// In ru, this message translates to:
  /// **'{n} КБ'**
  String qrSizeKb(int n);

  /// No description provided for @qrSizeMb.
  ///
  /// In ru, this message translates to:
  /// **'{n} МБ'**
  String qrSizeMb(String n);

  /// No description provided for @updateTitle.
  ///
  /// In ru, this message translates to:
  /// **'Обновления'**
  String get updateTitle;

  /// No description provided for @updateTileSub.
  ///
  /// In ru, this message translates to:
  /// **'Установлена версия {version}'**
  String updateTileSub(String version);

  /// No description provided for @updateAvailable.
  ///
  /// In ru, this message translates to:
  /// **'Доступна версия {version}'**
  String updateAvailable(String version);

  /// No description provided for @updateUpToDate.
  ///
  /// In ru, this message translates to:
  /// **'У вас последняя версия {version}'**
  String updateUpToDate(String version);

  /// No description provided for @updateLastChecked.
  ///
  /// In ru, this message translates to:
  /// **'Проверено: {date}'**
  String updateLastChecked(String date);

  /// No description provided for @updateNeverChecked.
  ///
  /// In ru, this message translates to:
  /// **'Ещё не проверялось'**
  String get updateNeverChecked;

  /// No description provided for @updateDownloading.
  ///
  /// In ru, this message translates to:
  /// **'Скачивание: {percent}%'**
  String updateDownloading(int percent);

  /// No description provided for @updateInstall.
  ///
  /// In ru, this message translates to:
  /// **'Скачать и установить {version}'**
  String updateInstall(String version);

  /// No description provided for @updateWhatsNew.
  ///
  /// In ru, this message translates to:
  /// **'Что нового'**
  String get updateWhatsNew;

  /// No description provided for @updateOpenPage.
  ///
  /// In ru, this message translates to:
  /// **'Открыть страницу выпуска на GitHub'**
  String get updateOpenPage;

  /// No description provided for @updateNoneFound.
  ///
  /// In ru, this message translates to:
  /// **'Новых версий нет.'**
  String get updateNoneFound;

  /// No description provided for @updateCheckFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось проверить: нет связи с GitHub. Попробуйте позже.'**
  String get updateCheckFailed;

  /// No description provided for @updateChecking.
  ///
  /// In ru, this message translates to:
  /// **'Проверяем…'**
  String get updateChecking;

  /// No description provided for @updateCheckNow.
  ///
  /// In ru, this message translates to:
  /// **'Проверить сейчас'**
  String get updateCheckNow;

  /// No description provided for @updateAutoTitle.
  ///
  /// In ru, this message translates to:
  /// **'Проверять обновления автоматически'**
  String get updateAutoTitle;

  /// No description provided for @updateAutoSub.
  ///
  /// In ru, this message translates to:
  /// **'Раз в сутки при открытии приложения'**
  String get updateAutoSub;

  /// No description provided for @updateHelp.
  ///
  /// In ru, this message translates to:
  /// **'Приложение спрашивает у GitHub только номер последней версии, ваши записи никуда не отправляются. Файл скачивается с официальной страницы выпусков, проверяется по размеру и контрольной сумме, затем Android попросит подтвердить установку. Записи сохраняются: новая версия ставится поверх старой.'**
  String get updateHelp;

  /// No description provided for @updateCardText.
  ///
  /// In ru, this message translates to:
  /// **'Сейчас установлена {version}. Обновление сохранит все записи.'**
  String updateCardText(String version);

  /// No description provided for @updateLater.
  ///
  /// In ru, this message translates to:
  /// **'Пропустить'**
  String get updateLater;

  /// No description provided for @updateAction.
  ///
  /// In ru, this message translates to:
  /// **'Обновить'**
  String get updateAction;

  /// No description provided for @updateNoApk.
  ///
  /// In ru, this message translates to:
  /// **'В выпуске нет файла для Android. Открываю страницу выпуска.'**
  String get updateNoApk;

  /// No description provided for @updateAllowInstall.
  ///
  /// In ru, this message translates to:
  /// **'Разрешите установку из этого приложения, затем вернитесь и нажмите ещё раз.'**
  String get updateAllowInstall;

  /// No description provided for @updateBadFile.
  ///
  /// In ru, this message translates to:
  /// **'Файл повреждён или подменён: контрольная сумма не совпала. Установка отменена.'**
  String get updateBadFile;

  /// No description provided for @updateDownloadFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось скачать обновление. Проверьте интернет и попробуйте ещё раз.'**
  String get updateDownloadFailed;

  /// No description provided for @updateConflict.
  ///
  /// In ru, this message translates to:
  /// **'Android не может обновить: установленная версия подписана другим ключом (например, тестовая сборка). Скачайте файл со страницы выпуска и установите вручную.'**
  String get updateConflict;

  /// No description provided for @updateAborted.
  ///
  /// In ru, this message translates to:
  /// **'Установка отменена.'**
  String get updateAborted;

  /// No description provided for @updateInstallFailed.
  ///
  /// In ru, this message translates to:
  /// **'Установка не удалась. {message}'**
  String updateInstallFailed(String message);

  /// No description provided for @hostStageOpenTitle.
  ///
  /// In ru, this message translates to:
  /// **'Открытие'**
  String get hostStageOpenTitle;

  /// No description provided for @hostStageOpenHint.
  ///
  /// In ru, this message translates to:
  /// **'Приветствие, телефоны, цель встречи, минута молчания'**
  String get hostStageOpenHint;

  /// No description provided for @hostStageReadingsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Чтения'**
  String get hostStageReadingsTitle;

  /// No description provided for @hostStageReadingsHint.
  ///
  /// In ru, this message translates to:
  /// **'Кого попросить прочитать'**
  String get hostStageReadingsHint;

  /// No description provided for @hostStageRulesTitle.
  ///
  /// In ru, this message translates to:
  /// **'Новичкам и правила'**
  String get hostStageRulesTitle;

  /// No description provided for @hostStageRulesHint.
  ///
  /// In ru, this message translates to:
  /// **'Приветствие новичков, анонимность, без перекрёстных высказываний'**
  String get hostStageRulesHint;

  /// No description provided for @hostStageSharingTitle.
  ///
  /// In ru, this message translates to:
  /// **'Высказывания'**
  String get hostStageSharingTitle;

  /// No description provided for @hostStageSharingHint.
  ///
  /// In ru, this message translates to:
  /// **'Тема собрания и порядок высказываний'**
  String get hostStageSharingHint;

  /// No description provided for @hostStageTraditionTitle.
  ///
  /// In ru, this message translates to:
  /// **'Седьмая Традиция'**
  String get hostStageTraditionTitle;

  /// No description provided for @hostStageTraditionHint.
  ///
  /// In ru, this message translates to:
  /// **'Корзинка и чтение 12 Традиций'**
  String get hostStageTraditionHint;

  /// No description provided for @hostStageAnnouncementsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Объявления'**
  String get hostStageAnnouncementsTitle;

  /// No description provided for @hostStageAnnouncementsHint.
  ///
  /// In ru, this message translates to:
  /// **'Секретарь, казначей, интергруппа'**
  String get hostStageAnnouncementsHint;

  /// No description provided for @hostStageClosingTitle.
  ///
  /// In ru, this message translates to:
  /// **'Завершение'**
  String get hostStageClosingTitle;

  /// No description provided for @hostStageClosingHint.
  ///
  /// In ru, this message translates to:
  /// **'Обещания и заключительная молитва'**
  String get hostStageClosingHint;

  /// No description provided for @hostClosingPrayer.
  ///
  /// In ru, this message translates to:
  /// **'Заключительная молитва'**
  String get hostClosingPrayer;

  /// No description provided for @hostPreambleOfficial.
  ///
  /// In ru, this message translates to:
  /// **'Официальная'**
  String get hostPreambleOfficial;

  /// No description provided for @hostPreambleSpeaker.
  ///
  /// In ru, this message translates to:
  /// **'Спикерская'**
  String get hostPreambleSpeaker;

  /// No description provided for @hostPreambleCustom.
  ///
  /// In ru, this message translates to:
  /// **'Своя преамбула'**
  String get hostPreambleCustom;

  /// No description provided for @hostModeTitle.
  ///
  /// In ru, this message translates to:
  /// **'Провести собрание'**
  String get hostModeTitle;

  /// No description provided for @hostModeSub.
  ///
  /// In ru, this message translates to:
  /// **'Этапы по официальному формату: тексты ведущего и таймер'**
  String get hostModeSub;

  /// No description provided for @hostPreambleCardTitle.
  ///
  /// In ru, this message translates to:
  /// **'Преамбула собрания'**
  String get hostPreambleCardTitle;

  /// No description provided for @hostOfficialHint.
  ///
  /// In ru, this message translates to:
  /// **'Текст ведущего на каждом этапе открывается с нужного места официального формата.'**
  String get hostOfficialHint;

  /// No description provided for @hostPreambleHint.
  ///
  /// In ru, this message translates to:
  /// **'Кнопка «Преамбула» на каждом этапе открывает выбранный текст целиком.'**
  String get hostPreambleHint;

  /// No description provided for @hostShareTimeTitle.
  ///
  /// In ru, this message translates to:
  /// **'Время высказывания'**
  String get hostShareTimeTitle;

  /// No description provided for @hostTimerRunningNote.
  ///
  /// In ru, this message translates to:
  /// **'Таймер уже идёт. Другое время можно выбрать, когда он остановится.'**
  String get hostTimerRunningNote;

  /// No description provided for @hostTimerStartNote.
  ///
  /// In ru, this message translates to:
  /// **'Кнопка «Таймер» на этапе высказываний начнёт отсчёт с этого времени.'**
  String get hostTimerStartNote;

  /// No description provided for @hostProgress.
  ///
  /// In ru, this message translates to:
  /// **'Пройдено {done} из {total}'**
  String hostProgress(int done, int total);

  /// No description provided for @hostResetMarks.
  ///
  /// In ru, this message translates to:
  /// **'Сбросить отметки'**
  String get hostResetMarks;

  /// No description provided for @hostMarksPublicNote.
  ///
  /// In ru, this message translates to:
  /// **'Отметки живут до выхода с экрана.'**
  String get hostMarksPublicNote;

  /// No description provided for @hostMarksSavedNote.
  ///
  /// In ru, this message translates to:
  /// **'Отметки хранятся 6 часов.'**
  String get hostMarksSavedNote;

  /// No description provided for @hostMarkDone.
  ///
  /// In ru, this message translates to:
  /// **'Отметить пройденным'**
  String get hostMarkDone;

  /// No description provided for @hostMarkUndone.
  ///
  /// In ru, this message translates to:
  /// **'Отметить не пройденным'**
  String get hostMarkUndone;

  /// No description provided for @hostHostText.
  ///
  /// In ru, this message translates to:
  /// **'Текст ведущего'**
  String get hostHostText;

  /// No description provided for @hostAllDone.
  ///
  /// In ru, this message translates to:
  /// **'Все этапы пройдены.'**
  String get hostAllDone;

  /// No description provided for @hostAllDoneNote.
  ///
  /// In ru, this message translates to:
  /// **'Возвращайтесь! Программа работает!'**
  String get hostAllDoneNote;

  /// No description provided for @hostTemplatesTitle.
  ///
  /// In ru, this message translates to:
  /// **'Шаблоны группы'**
  String get hostTemplatesTitle;

  /// No description provided for @hostTemplatesIntro.
  ///
  /// In ru, this message translates to:
  /// **'Шаблон хранит преамбулу и время высказываний для одной группы. Примените его перед собранием — выбор подставится сразу.'**
  String get hostTemplatesIntro;

  /// No description provided for @hostTemplateNew.
  ///
  /// In ru, this message translates to:
  /// **'Новый шаблон'**
  String get hostTemplateNew;

  /// No description provided for @hostTemplateEdit.
  ///
  /// In ru, this message translates to:
  /// **'Изменить шаблон'**
  String get hostTemplateEdit;

  /// No description provided for @hostTemplatesEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Пока нет шаблонов. Создайте первый — например, для собрания во вторник.'**
  String get hostTemplatesEmpty;

  /// No description provided for @hostTemplateApply.
  ///
  /// In ru, this message translates to:
  /// **'Применить'**
  String get hostTemplateApply;

  /// No description provided for @hostTemplateDeleteConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Удалить шаблон «{name}»?'**
  String hostTemplateDeleteConfirm(String name);

  /// No description provided for @hostTemplatesNote.
  ///
  /// In ru, this message translates to:
  /// **'Шаблоны хранятся в зашифрованном виде на устройстве и входят в резервную копию. В заблокированном приложении они не показываются.'**
  String get hostTemplatesNote;

  /// No description provided for @hostTemplateNameRequired.
  ///
  /// In ru, this message translates to:
  /// **'Введите название группы'**
  String get hostTemplateNameRequired;

  /// No description provided for @hostTemplateNameLabel.
  ///
  /// In ru, this message translates to:
  /// **'Название группы'**
  String get hostTemplateNameLabel;

  /// No description provided for @hostTemplateNameHint.
  ///
  /// In ru, this message translates to:
  /// **'Например, «Вторник» или «Спикерское»'**
  String get hostTemplateNameHint;

  /// No description provided for @hostTemplateEditorNote.
  ///
  /// In ru, this message translates to:
  /// **'Шаблон подставит выбранную преамбулу и время таймера, когда вы примените его в режиме ведущего.'**
  String get hostTemplateEditorNote;

  /// No description provided for @hostTemplateTooltip.
  ///
  /// In ru, this message translates to:
  /// **'Шаблон: {name}'**
  String hostTemplateTooltip(String name);

  /// No description provided for @hostTemplateApplied.
  ///
  /// In ru, this message translates to:
  /// **'Шаблон «{name}» применён'**
  String hostTemplateApplied(String name);

  /// No description provided for @hostTemplateAppliedRunning.
  ///
  /// In ru, this message translates to:
  /// **'Шаблон «{name}»: преамбула выбрана, таймер уже идёт'**
  String hostTemplateAppliedRunning(String name);

  /// No description provided for @meetingNoPermission.
  ///
  /// In ru, this message translates to:
  /// **'Разрешите уведомления в настройках Android. Собрание сохранено без напоминания.'**
  String get meetingNoPermission;

  /// No description provided for @meetingReminderFailed.
  ///
  /// In ru, this message translates to:
  /// **'Собрание сохранено, но напоминание не включилось. Попробуйте ещё раз.'**
  String get meetingReminderFailed;

  /// No description provided for @meetingWhenNow.
  ///
  /// In ru, this message translates to:
  /// **'сейчас идёт'**
  String get meetingWhenNow;

  /// No description provided for @meetingTodayAt.
  ///
  /// In ru, this message translates to:
  /// **'сегодня в {time}'**
  String meetingTodayAt(String time);

  /// No description provided for @meetingTomorrowAt.
  ///
  /// In ru, this message translates to:
  /// **'завтра в {time}'**
  String meetingTomorrowAt(String time);

  /// No description provided for @meetingWeekdayAt.
  ///
  /// In ru, this message translates to:
  /// **'{day} в {time}'**
  String meetingWeekdayAt(String day, String time);

  /// No description provided for @meetingDateAt.
  ///
  /// In ru, this message translates to:
  /// **'{date} в {time}'**
  String meetingDateAt(String date, String time);

  /// No description provided for @meetingSummaryEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Добавьте день, время и ссылку своей группы'**
  String get meetingSummaryEmpty;

  /// No description provided for @meetingSummaryNext.
  ///
  /// In ru, this message translates to:
  /// **'Ближайшее: {when} • {title}'**
  String meetingSummaryNext(String when, String title);

  /// No description provided for @meetingReminderOn.
  ///
  /// In ru, this message translates to:
  /// **'Напоминание включено'**
  String get meetingReminderOn;

  /// No description provided for @meetingLead1h.
  ///
  /// In ru, this message translates to:
  /// **'1 час'**
  String get meetingLead1h;

  /// No description provided for @meetingLeadMinutes.
  ///
  /// In ru, this message translates to:
  /// **'{n} минут'**
  String meetingLeadMinutes(int n);

  /// No description provided for @meetingPlanTitle.
  ///
  /// In ru, this message translates to:
  /// **'Мои собрания'**
  String get meetingPlanTitle;

  /// No description provided for @meetingNewTitle.
  ///
  /// In ru, this message translates to:
  /// **'Новое собрание'**
  String get meetingNewTitle;

  /// No description provided for @meetingEditTitle.
  ///
  /// In ru, this message translates to:
  /// **'Собрание'**
  String get meetingEditTitle;

  /// No description provided for @meetingNextTitle.
  ///
  /// In ru, this message translates to:
  /// **'Ближайшее собрание'**
  String get meetingNextTitle;

  /// No description provided for @meetingHappening.
  ///
  /// In ru, this message translates to:
  /// **'Сейчас идёт'**
  String get meetingHappening;

  /// No description provided for @meetingOpenLink.
  ///
  /// In ru, this message translates to:
  /// **'Открыть ссылку'**
  String get meetingOpenLink;

  /// No description provided for @meetingInfoReminders.
  ///
  /// In ru, this message translates to:
  /// **'Расписание хранится только на этом устройстве и попадает в резервную копию. Напоминания о собраниях будут приходить на Android.'**
  String get meetingInfoReminders;

  /// No description provided for @meetingInfoNoReminders.
  ///
  /// In ru, this message translates to:
  /// **'Расписание хранится только на этом устройстве и попадает в резервную копию. Системных напоминаний на этой платформе нет.'**
  String get meetingInfoNoReminders;

  /// No description provided for @meetingInfo.
  ///
  /// In ru, this message translates to:
  /// **'Расписание хранится только на этом устройстве и попадает в резервную копию.'**
  String get meetingInfo;

  /// No description provided for @meetingAdd.
  ///
  /// In ru, this message translates to:
  /// **'Добавить собрание'**
  String get meetingAdd;

  /// No description provided for @meetingEmptyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Пока нет собраний'**
  String get meetingEmptyTitle;

  /// No description provided for @meetingEmptyBody.
  ///
  /// In ru, this message translates to:
  /// **'Добавьте свою группу: день недели, время и место или ссылку. Ближайшее собрание появится здесь, а на Android придёт напоминание до начала.'**
  String get meetingEmptyBody;

  /// No description provided for @meetingAll.
  ///
  /// In ru, this message translates to:
  /// **'Все собрания'**
  String get meetingAll;

  /// No description provided for @meetingReminderSem.
  ///
  /// In ru, this message translates to:
  /// **'Напоминание за {lead}'**
  String meetingReminderSem(String lead);

  /// No description provided for @meetingStartTime.
  ///
  /// In ru, this message translates to:
  /// **'Время начала'**
  String get meetingStartTime;

  /// No description provided for @meetingTitleRequired.
  ///
  /// In ru, this message translates to:
  /// **'Укажите название собрания'**
  String get meetingTitleRequired;

  /// No description provided for @meetingDeleteConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Удалить собрание из расписания?'**
  String get meetingDeleteConfirm;

  /// No description provided for @meetingDeleted.
  ///
  /// In ru, this message translates to:
  /// **'Собрание удалено'**
  String get meetingDeleted;

  /// No description provided for @meetingEditorNoReminders.
  ///
  /// In ru, this message translates to:
  /// **'Расписание хранится только на этом устройстве. Системные напоминания о собраниях доступны на Android.'**
  String get meetingEditorNoReminders;

  /// No description provided for @meetingTitleLabel.
  ///
  /// In ru, this message translates to:
  /// **'Название'**
  String get meetingTitleLabel;

  /// No description provided for @meetingTitleHint.
  ///
  /// In ru, this message translates to:
  /// **'Например, «Вечерняя группа»'**
  String get meetingTitleHint;

  /// No description provided for @meetingWeekdayHead.
  ///
  /// In ru, this message translates to:
  /// **'День недели'**
  String get meetingWeekdayHead;

  /// No description provided for @meetingPlaceLabel.
  ///
  /// In ru, this message translates to:
  /// **'Место или ссылка'**
  String get meetingPlaceLabel;

  /// No description provided for @meetingPlaceHint.
  ///
  /// In ru, this message translates to:
  /// **'Адрес или https://…'**
  String get meetingPlaceHint;

  /// No description provided for @meetingNoteHint.
  ///
  /// In ru, this message translates to:
  /// **'Код входа, телефон, что взять'**
  String get meetingNoteHint;

  /// No description provided for @meetingRemind.
  ///
  /// In ru, this message translates to:
  /// **'Напоминать о собрании'**
  String get meetingRemind;

  /// No description provided for @meetingLeadBefore.
  ///
  /// In ru, this message translates to:
  /// **'За {lead} до начала'**
  String meetingLeadBefore(String lead);

  /// No description provided for @meetingLeadChip.
  ///
  /// In ru, this message translates to:
  /// **'за {lead}'**
  String meetingLeadChip(String lead);

  /// No description provided for @meetingRemindAndroidOnly.
  ///
  /// In ru, this message translates to:
  /// **'Напоминание об этом собрании настроено на Android; на этом устройстве оно не сработает.'**
  String get meetingRemindAndroidOnly;

  /// No description provided for @meetingSaving.
  ///
  /// In ru, this message translates to:
  /// **'Сохраняю…'**
  String get meetingSaving;

  /// No description provided for @meetingSave.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить собрание'**
  String get meetingSave;

  /// No description provided for @meetingDelete.
  ///
  /// In ru, this message translates to:
  /// **'Удалить собрание'**
  String get meetingDelete;

  /// No description provided for @eveningTitle.
  ///
  /// In ru, this message translates to:
  /// **'Итог дня'**
  String get eveningTitle;

  /// No description provided for @eveningWhenHead.
  ///
  /// In ru, this message translates to:
  /// **'Когда показывать'**
  String get eveningWhenHead;

  /// No description provided for @eveningShowOnHome.
  ///
  /// In ru, this message translates to:
  /// **'Показывать на главной'**
  String get eveningShowOnHome;

  /// No description provided for @eveningShowOnHomeYes.
  ///
  /// In ru, this message translates to:
  /// **'Карточка появляется на главной после выбранного часа, пока вы её не скроете. Днём её не видно.'**
  String get eveningShowOnHomeYes;

  /// No description provided for @eveningShowOnHomeNo.
  ///
  /// In ru, this message translates to:
  /// **'Сейчас карточка на главной выключена. Включите переключатель выше — и она будет появляться после выбранного часа.'**
  String get eveningShowOnHomeNo;

  /// No description provided for @eveningNowAfter.
  ///
  /// In ru, this message translates to:
  /// **'Сейчас: после {time}. Настройка действует только на этом устройстве.'**
  String eveningNowAfter(String time);

  /// No description provided for @eveningPastSummaries.
  ///
  /// In ru, this message translates to:
  /// **'Прошлые итоги'**
  String get eveningPastSummaries;

  /// No description provided for @eveningSetReminder.
  ///
  /// In ru, this message translates to:
  /// **'Настроить напоминание'**
  String get eveningSetReminder;

  /// No description provided for @eveningWhenOnHome.
  ///
  /// In ru, this message translates to:
  /// **'Когда показывать на главной'**
  String get eveningWhenOnHome;

  /// No description provided for @eveningPastEmptyHead.
  ///
  /// In ru, this message translates to:
  /// **'Пока пусто'**
  String get eveningPastEmptyHead;

  /// No description provided for @eveningPastEmptyBody.
  ///
  /// In ru, this message translates to:
  /// **'Здесь появятся итоги прошлых дней, когда в них будут записи.'**
  String get eveningPastEmptyBody;

  /// No description provided for @eveningPastIntro.
  ///
  /// In ru, this message translates to:
  /// **'Итоги собираются из ваших записей за день. Их можно перечитать в любой момент.'**
  String get eveningPastIntro;

  /// No description provided for @eveningEmptyToday.
  ///
  /// In ru, this message translates to:
  /// **'Сегодня без записей — это тоже нормально.'**
  String get eveningEmptyToday;

  /// No description provided for @eveningMarked.
  ///
  /// In ru, this message translates to:
  /// **'Вы отметили: {feelings}'**
  String eveningMarked(String feelings);

  /// No description provided for @eveningFoundTimeToday.
  ///
  /// In ru, this message translates to:
  /// **'Вы сегодня нашли время для себя.'**
  String get eveningFoundTimeToday;

  /// No description provided for @eveningFoundTimePast.
  ///
  /// In ru, this message translates to:
  /// **'В этот день вы нашли время для себя.'**
  String get eveningFoundTimePast;

  /// No description provided for @eveningTags.
  ///
  /// In ru, this message translates to:
  /// **'Метки: {topics}'**
  String eveningTags(String topics);

  /// No description provided for @eveningQuote.
  ///
  /// In ru, this message translates to:
  /// **'«{quote}»'**
  String eveningQuote(String quote);

  /// No description provided for @eveningWhatHelped.
  ///
  /// In ru, this message translates to:
  /// **'Что сегодня помогло?'**
  String get eveningWhatHelped;

  /// No description provided for @eveningHide.
  ///
  /// In ru, this message translates to:
  /// **'Скрыть до завтра'**
  String get eveningHide;

  /// No description provided for @homeBlockEvening.
  ///
  /// In ru, this message translates to:
  /// **'Итог дня'**
  String get homeBlockEvening;

  /// No description provided for @homeBlockEveningSub.
  ///
  /// In ru, this message translates to:
  /// **'После {time} • изменить время'**
  String homeBlockEveningSub(String time);

  /// No description provided for @homeBlockStepSub.
  ///
  /// In ru, this message translates to:
  /// **'Следующий вопрос шага и ответ в одно касание'**
  String get homeBlockStepSub;

  /// No description provided for @stepDayTitle.
  ///
  /// In ru, this message translates to:
  /// **'Шаг дня'**
  String get stepDayTitle;

  /// No description provided for @stepDayProgress.
  ///
  /// In ru, this message translates to:
  /// **'{done} из {total}'**
  String stepDayProgress(int done, int total);

  /// No description provided for @stepDayAllAnswered.
  ///
  /// In ru, this message translates to:
  /// **'Все вопросы шага отвечены'**
  String get stepDayAllAnswered;

  /// No description provided for @stepDayForReflection.
  ///
  /// In ru, this message translates to:
  /// **'Для размышления'**
  String get stepDayForReflection;

  /// No description provided for @stepDayOpenStep.
  ///
  /// In ru, this message translates to:
  /// **'Открыть шаг'**
  String get stepDayOpenStep;

  /// No description provided for @stepDayWriteReflection.
  ///
  /// In ru, this message translates to:
  /// **'Записать размышление'**
  String get stepDayWriteReflection;

  /// No description provided for @stepDayAnswer.
  ///
  /// In ru, this message translates to:
  /// **'Ответить'**
  String get stepDayAnswer;

  /// No description provided for @wipeConfirmWord.
  ///
  /// In ru, this message translates to:
  /// **'СТЕРЕТЬ'**
  String get wipeConfirmWord;

  /// No description provided for @wipeTitleQuestion.
  ///
  /// In ru, this message translates to:
  /// **'Стереть все данные?'**
  String get wipeTitleQuestion;

  /// No description provided for @wipeIntroBody.
  ///
  /// In ru, this message translates to:
  /// **'На этом устройстве будут удалены все записи, книги, история, пароль, напоминания и настройки.\n\nСохранённые вами файлы резервных копий останутся. Восстановить данные после стирания нельзя.'**
  String get wipeIntroBody;

  /// No description provided for @wipeContinue.
  ///
  /// In ru, this message translates to:
  /// **'Продолжить'**
  String get wipeContinue;

  /// No description provided for @wipeConfirmTitle.
  ///
  /// In ru, this message translates to:
  /// **'Подтвердите стирание'**
  String get wipeConfirmTitle;

  /// No description provided for @wipeConfirmBody.
  ///
  /// In ru, this message translates to:
  /// **'Напишите слово {word}, чтобы подтвердить. Это действие нельзя отменить.'**
  String wipeConfirmBody(String word);

  /// No description provided for @wipeConfirmButton.
  ///
  /// In ru, this message translates to:
  /// **'Стереть навсегда'**
  String get wipeConfirmButton;

  /// No description provided for @wipeTitle.
  ///
  /// In ru, this message translates to:
  /// **'Стереть все данные'**
  String get wipeTitle;

  /// No description provided for @wipeBusy.
  ///
  /// In ru, this message translates to:
  /// **'Стираю данные…'**
  String get wipeBusy;

  /// No description provided for @wipeTileSub.
  ///
  /// In ru, this message translates to:
  /// **'Удалить записи, книги, пароль и настройки на этом устройстве'**
  String get wipeTileSub;

  /// No description provided for @wipeFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось стереть данные. Записи не изменены.'**
  String get wipeFailed;

  /// No description provided for @wipeDone.
  ///
  /// In ru, this message translates to:
  /// **'Все данные на этом устройстве стёрты'**
  String get wipeDone;

  /// No description provided for @retryAction.
  ///
  /// In ru, this message translates to:
  /// **'Повторить'**
  String get retryAction;

  /// No description provided for @biometricOn.
  ///
  /// In ru, this message translates to:
  /// **'Вход по отпечатку включён'**
  String get biometricOn;

  /// No description provided for @biometricOff.
  ///
  /// In ru, this message translates to:
  /// **'Вход по отпечатку не включён'**
  String get biometricOff;

  /// No description provided for @biometricNotConfirmed.
  ///
  /// In ru, this message translates to:
  /// **'Отпечаток не подтверждён. Вход по паролю работает как раньше.'**
  String get biometricNotConfirmed;

  /// No description provided for @biometricTitle.
  ///
  /// In ru, this message translates to:
  /// **'Вход по отпечатку'**
  String get biometricTitle;

  /// No description provided for @biometricSubReady.
  ///
  /// In ru, this message translates to:
  /// **'Быстрый вход на этом устройстве. Пароль остаётся запасным входом.'**
  String get biometricSubReady;

  /// No description provided for @biometricSubUnavailable.
  ///
  /// In ru, this message translates to:
  /// **'Отпечаток сейчас недоступен. Вход по паролю работает как раньше.'**
  String get biometricSubUnavailable;

  /// No description provided for @biometricConfirming.
  ///
  /// In ru, this message translates to:
  /// **'Подтвердите отпечаток…'**
  String get biometricConfirming;

  /// No description provided for @biometricOpen.
  ///
  /// In ru, this message translates to:
  /// **'Открыть по отпечатку'**
  String get biometricOpen;

  /// No description provided for @biometricFailedPassword.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось подтвердить. Введите пароль.'**
  String get biometricFailedPassword;

  /// No description provided for @backupToday.
  ///
  /// In ru, this message translates to:
  /// **'сегодня'**
  String get backupToday;

  /// No description provided for @backupYesterday.
  ///
  /// In ru, this message translates to:
  /// **'вчера'**
  String get backupYesterday;

  /// No description provided for @backupStatusNever.
  ///
  /// In ru, this message translates to:
  /// **'Копия ещё не создавалась'**
  String get backupStatusNever;

  /// No description provided for @backupStatusLast.
  ///
  /// In ru, this message translates to:
  /// **'Последняя копия: {date}'**
  String backupStatusLast(String date);

  /// No description provided for @backupSaving.
  ///
  /// In ru, this message translates to:
  /// **'Сохраняю копию…'**
  String get backupSaving;

  /// No description provided for @eveningTileOn.
  ///
  /// In ru, this message translates to:
  /// **'На главной после {time}'**
  String eveningTileOn(String time);

  /// No description provided for @eveningTileOff.
  ///
  /// In ru, this message translates to:
  /// **'На главной выключен'**
  String get eveningTileOff;

  /// No description provided for @preBusyPreparing.
  ///
  /// In ru, this message translates to:
  /// **'Подготавливаю текст…'**
  String get preBusyPreparing;

  /// No description provided for @preBusyReadingDoc.
  ///
  /// In ru, this message translates to:
  /// **'Читаю документ…'**
  String get preBusyReadingDoc;

  /// No description provided for @preBusyReadingClipboard.
  ///
  /// In ru, this message translates to:
  /// **'Читаю буфер обмена…'**
  String get preBusyReadingClipboard;

  /// No description provided for @preBusyPreparingText.
  ///
  /// In ru, this message translates to:
  /// **'Готовлю текст…'**
  String get preBusyPreparingText;

  /// No description provided for @greetingMorning.
  ///
  /// In ru, this message translates to:
  /// **'Доброе утро'**
  String get greetingMorning;

  /// No description provided for @greetingDay.
  ///
  /// In ru, this message translates to:
  /// **'Добрый день'**
  String get greetingDay;

  /// No description provided for @greetingEvening.
  ///
  /// In ru, this message translates to:
  /// **'Добрый вечер'**
  String get greetingEvening;

  /// No description provided for @greetingNight.
  ///
  /// In ru, this message translates to:
  /// **'Доброй ночи'**
  String get greetingNight;

  /// No description provided for @homeQuietSub.
  ///
  /// In ru, this message translates to:
  /// **'Дыхание и несколько минут тишины'**
  String get homeQuietSub;

  /// No description provided for @homeCalmSub.
  ///
  /// In ru, this message translates to:
  /// **'Поддерживающие фразы под рукой'**
  String get homeCalmSub;

  /// No description provided for @homeWeekSub.
  ///
  /// In ru, this message translates to:
  /// **'Записи и чувства за семь дней'**
  String get homeWeekSub;

  /// No description provided for @homeTreeSub.
  ///
  /// In ru, this message translates to:
  /// **'Листья-опоры и черты выживания'**
  String get homeTreeSub;

  /// No description provided for @homeReminderSub.
  ///
  /// In ru, this message translates to:
  /// **'Напоминание на сегодня'**
  String get homeReminderSub;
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

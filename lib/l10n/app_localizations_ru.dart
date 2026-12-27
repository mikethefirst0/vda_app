// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Моя опора';

  @override
  String get cancel => 'Отмена';

  @override
  String get done => 'Готово';

  @override
  String get yes => 'Да';

  @override
  String get undo => 'Отменить';

  @override
  String get wrongPassword => 'Неверный пароль';

  @override
  String get diskWriteError =>
      'Ошибка записи на диск. Не закрывайте приложение.';

  @override
  String get storageOpenError =>
      'Хранилище не открыто. Проверьте системную связку ключей. Данные не перезаписаны.';

  @override
  String aboutLine(String version) {
    return 'Моя опора $version • независимое приложение, не официальный материал ВДА (ACA)';
  }

  @override
  String get titleHome => 'Моя опора';

  @override
  String get titleLibrary => 'Библиотека';

  @override
  String get titleSteps => 'Шаги';

  @override
  String get titleGroups => 'Группы';

  @override
  String get titlePractices => 'Практики';

  @override
  String get navToday => 'Сегодня';

  @override
  String get navBooks => 'Книги';

  @override
  String get navSteps => 'Шаги';

  @override
  String get navGroups => 'Группы';

  @override
  String get navPractices => 'Практики';

  @override
  String get tooltipQuiet => 'Тихая пауза';

  @override
  String get tooltipNotebook => 'Личный блокнот';

  @override
  String get tooltipSearch => 'Поиск';

  @override
  String get tooltipLock => 'Заблокировать';

  @override
  String get tooltipSettings => 'Настройки';

  @override
  String get tooltipBookmarks => 'Закладки и заметки';

  @override
  String get lockSpaceTitle => 'Личное пространство';

  @override
  String get lockPasswordPrompt => 'Пароль приложения';

  @override
  String get lockUnlock => 'Открыть';

  @override
  String get lockCrisisTile => 'Новая кризисная';

  @override
  String get crisisTitle => 'Кризисная';

  @override
  String get welcomeSkip => 'Пропустить';

  @override
  String get welcomeSpaceTitle => 'Ваше личное пространство';

  @override
  String get welcomeSpaceLocal =>
      'Записи хранятся только на этом устройстве и зашифрованы.';

  @override
  String get welcomeSpaceNoAccount =>
      'Без аккаунтов и рекламы. Перенести данные на другое устройство можно через вашу сеть Wi‑Fi, без интернета.';

  @override
  String get welcomeSpaceIndependent =>
      'Независимое приложение, не официальный материал ВДА (ACA).';

  @override
  String get welcomeLockTitle => 'Защитить вход?';

  @override
  String get welcomeLockBody =>
      'Пароль на вход спрашивается при запуске и при возвращении в приложение. Запомните его: восстановить пароль нельзя. Поставить или выключить его можно в настройках.';

  @override
  String get welcomeSetPassword => 'Задать пароль';

  @override
  String get welcomeLater => 'Позже';

  @override
  String get welcomePasswordSet => 'Пароль задан';

  @override
  String get welcomeHomeTitle => 'Что показывать на главной?';

  @override
  String get welcomeHomeBody => 'Выбор можно поменять в любой момент.';

  @override
  String get welcomeNewcomer => 'Я новичок';

  @override
  String get welcomeProgram => 'Я в программе';

  @override
  String get welcomeNewcomerDesc =>
      'Только главное: чтение дня, кризисная, тихая пауза и карточки самоуспокоения.';

  @override
  String get welcomeProgramDesc =>
      'Все блоки: шаги, практики, обзор недели и дерево опор.';

  @override
  String get welcomeTune => 'Настроить подробно';

  @override
  String get welcomeNext => 'Далее';

  @override
  String get welcomeStart => 'Начать';

  @override
  String get askNewPassword => 'Новый пароль • от 8 символов';

  @override
  String get askRepeatPassword => 'Повторите пароль';

  @override
  String get passwordShortOrMismatch => 'Пароль слишком короткий или не совпал';

  @override
  String get settingsTitle => 'Данные и доступ';

  @override
  String get settingsAppearanceTile => 'Внешний вид и шрифт';

  @override
  String get settingsHomeTile => 'Главный экран';

  @override
  String get settingsFeedsTile => 'Мои ежедневники';

  @override
  String get settingsRemindersTile => 'Напоминания';

  @override
  String get settingsPrivacyHead => 'Приватность';

  @override
  String get settingsSetPassword => 'Установить пароль';

  @override
  String get settingsDisablePassword => 'Выключить пароль';

  @override
  String get settingsCurrentPassword => 'Текущий пароль';

  @override
  String get settingsPasswordSub =>
      'Блокировка интерфейса при запуске и паузе. На компьютере блокируйте вручную.';

  @override
  String get settingsGroupsBeforeUnlock => 'Группы до входа';

  @override
  String get settingsCrisisBeforeUnlock => 'Новая кризисная до входа';

  @override
  String get settingsHidePreview => 'Скрывать экран в недавних';

  @override
  String get settingsHidePreviewSubAndroid =>
      'В списке открытых приложений не видно записей. На Android 12 и более ранних версиях также запрещает снимки экрана.';

  @override
  String get settingsHidePreviewSub =>
      'В списке открытых приложений не видно записей.';

  @override
  String get settingsBackupHead => 'Резервная копия';

  @override
  String get settingsBackupSummary =>
      'Запасная копия записей, книг и истории. Настройки в неё не входят.';

  @override
  String get helpTitle => 'Как это работает?';

  @override
  String get helpBackupWhatTitle => 'Что такое файл копии';

  @override
  String get helpBackupWhatText =>
      'Это зашифрованный файл, в котором лежат ваши книги, записи и история. Настройки приложения в него не входят. Без фразы или ключа файл не открыть.';

  @override
  String get helpBackupWhereTitle => 'Где хранить файл';

  @override
  String get helpBackupWhereText =>
      'Не держите копию только в телефоне. Сохраните её в другое место: например, на компьютер или на флешку.';

  @override
  String get helpBackupKeyTitle => 'Фраза и ключ';

  @override
  String get helpBackupKeyText =>
      'Фразу придумываете вы сами — не короче 12 символов. Ключ программа создаёт сама и показывает один раз после сохранения файла. Копию открывает любой из них: и фраза, и ключ. Храните их отдельно от файла.';

  @override
  String get helpBackupMergeTitle => '«Восстановить» и «объединить»';

  @override
  String get helpBackupMergeText =>
      'При восстановлении записи из копии добавляются к вашим: ничего не удаляется. Если одна и та же запись есть и в телефоне, и в копии, остаётся более новая версия.';

  @override
  String get settingsCreateBackup => 'Создать защищённый файл';

  @override
  String get askBackupPhrase => 'Фраза для копии • от 12 символов';

  @override
  String get askRepeatPhrase => 'Повторите фразу';

  @override
  String get errorBackupPhrase => 'Проверьте длину и совпадение';

  @override
  String get backupKeyTitle => 'Ключ для этой копии';

  @override
  String get backupKeyNote =>
      'Сохраните отдельно. Подойдёт или этот ключ, или фраза.';

  @override
  String get backupNotSaved => 'Копия не сохранена';

  @override
  String get settingsRestoreByKey => 'Восстановить по ключу';

  @override
  String get settingsRestoreByPhrase => 'Восстановить по фразе';

  @override
  String get askBackupKey => 'Резервный ключ';

  @override
  String get askBackupPhraseShort => 'Фраза копии';

  @override
  String get confirmMergeBackup => 'Объединить записи с этой копией?';

  @override
  String get backupTooLarge => 'Копия больше 128 МБ';

  @override
  String get backupWriteFailed => 'Не удалось записать на диск';

  @override
  String get backupRead => 'Копия прочитана';

  @override
  String get backupOpenFailed =>
      'Не удалось открыть копию. Проверьте файл и ключ.';

  @override
  String get settingsLanHead => 'Локальная сеть • экспериментально';

  @override
  String get settingsLanSummary =>
      'Обмен записями между вашими устройствами в одной сети Wi‑Fi, без интернета.';

  @override
  String get helpLanWhyTitle => 'Зачем доступ к сети';

  @override
  String get helpLanWhyText =>
      'Приложение использует локальную сеть только для того, чтобы передавать записи между двумя вашими устройствами в одной сети Wi‑Fi. В интернет и разработчику ничего не отправляется. Доступ нужен, только пока включён обмен. Если Android попросит разрешение на поиск устройств в локальной сети — это именно для этого.';

  @override
  String get helpLanKeyTitle => 'Общий секретный ключ';

  @override
  String get helpLanKeyText =>
      'На обоих устройствах должен быть один и тот же ключ: скопируйте ключ с первого устройства на второе. Ключ защищает обмен, поэтому не отправляйте его посторонним.';

  @override
  String get helpLanHostTitle => 'IPv4 первого устройства';

  @override
  String get helpLanHostText =>
      'На первом устройстве оставьте поле пустым. На втором укажите IPv4 первого устройства — его адрес в сети Wi‑Fi. Первое устройство показывает свой адрес в строке состояния, когда обмен включён, например 192.168.1.5.';

  @override
  String get helpLanBooksTitle => 'Разрешаю обмен EPUB';

  @override
  String get helpLanBooksText =>
      'Включите этот переключатель на обоих устройствах, если хотите передавать не только записи, но и книги EPUB.';

  @override
  String get helpLanFreqTitle => 'Как часто идёт обмен';

  @override
  String get helpLanFreqText =>
      'Устройства обмениваются данными каждые 45 секунд через порт 47631, пока обе программы открыты. После перезапуска программы нажмите «Включить обмен» заново.';

  @override
  String get settingsLanKeyLabel => 'Общий секретный ключ';

  @override
  String get settingsLanKeyHelper => 'Один и тот же ключ на обоих устройствах';

  @override
  String get settingsLanHostLabel => 'IPv4 первого устройства';

  @override
  String get settingsLanHostHelper =>
      'На первом устройстве оставьте пустым: оно покажет свой адрес после включения обмена.';

  @override
  String get settingsLanBooksTitle => 'Разрешаю обмен EPUB';

  @override
  String get settingsLanBooksSub => 'Включить на обоих устройствах';

  @override
  String get errorLanStart => 'Проверьте IP, ключ и порт 47631';

  @override
  String get settingsLanStart => 'Включить обмен';

  @override
  String get settingsLanStop => 'Остановить';

  @override
  String get appearanceTitle => 'Внешний вид';

  @override
  String get appearanceThemeHead => 'Тема';

  @override
  String get themeSystem => 'Системная';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get appearancePaletteHead => 'Палитра';

  @override
  String get paletteCherry => 'Вишня';

  @override
  String get paletteForest => 'Лес';

  @override
  String get paletteLavender => 'Лаванда';

  @override
  String get paletteSea => 'Море';

  @override
  String get paletteTerracotta => 'Терракота';

  @override
  String get appearancePaperTitle => 'Тёплый фон бумаги';

  @override
  String get appearancePaperSub => 'В светлом режиме';

  @override
  String get appearanceMotionTitle => 'Плавные переходы';

  @override
  String get appearanceMotionSub => 'Карточки, темы и дерево';

  @override
  String get appearanceSwipeHead => 'Свайп в книге';

  @override
  String get swipeScreen => 'Экран';

  @override
  String get swipeSection => 'Раздел';

  @override
  String get appearanceFontHead => 'Шрифт';

  @override
  String get fontSystem => 'Системный';

  @override
  String get fontBook => 'Книжный';

  @override
  String get fontMono => 'Моно';

  @override
  String get appearanceScaleHead => 'Масштаб интерфейса';

  @override
  String appearanceReadingHead(int size) {
    return 'Чтение • $size пт';
  }

  @override
  String appearanceLeading(String value) {
    return 'Межстрочный интервал  $value';
  }

  @override
  String get appearancePreview =>
      'Мне можно двигаться в своём темпе. Даже маленький шаг имеет значение.';

  @override
  String get appearanceLanguageHead => 'Язык';

  @override
  String get languageSystem => 'Система';

  @override
  String get languageRussian => 'Русский';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageNote =>
      'Английская версия переводится постепенно: настройки, знакомство и навигация уже на английском, остальные разделы — следом.';
}

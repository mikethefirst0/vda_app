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
  String get storageRetry => 'Повторить';

  @override
  String get storageOpenRetryHint =>
      'Данные на устройстве не изменены. Повторите попытку или перезапустите приложение.';

  @override
  String get storageOpenRetryFailed =>
      'Хранилище всё ещё не открывается. Попробуйте ещё раз.';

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
      'Только главное: чтение дня, кризисная, тихая пауза, карточки самоуспокоения и вечерний «Итог дня».';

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
  String get settingsLookHead => 'Внешний вид и разделы';

  @override
  String get settingsAppearanceSub => 'Тема, палитра и шрифт';

  @override
  String get settingsHomeSub => 'Блоки экрана «Сегодня»';

  @override
  String get settingsFeedsSub => 'Порядок и видимость';

  @override
  String get settingsRhythmHead => 'Ритм дня';

  @override
  String get settingsRemindersSub => 'Время мягких напоминаний';

  @override
  String get settingsAppHead => 'Приложение';

  @override
  String get settingsDangerHead => 'Удаление данных';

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
  String get backupReminderTitle => 'Сделайте резервную копию';

  @override
  String get backupReminderNever =>
      'Записи пока хранятся только на этом устройстве. Сохраните зашифрованную копию на компьютер или флешку.';

  @override
  String backupReminderLast(String date) {
    return 'Последняя копия: $date. Сохраните новую копию на компьютер или флешку.';
  }

  @override
  String get backupReminderLater => 'Позже';

  @override
  String get backupReminderAction => 'Создать копию';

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
  String get appearanceHapticsTitle => 'Тактильный отклик';

  @override
  String get appearanceHapticsSub =>
      'Лёгкая вибрация на касания и завершённые шаги';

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
      'Английская версия переводится постепенно: навигация, знакомство, настройки, внешний вид, все вкладки, журнал, инструменты групп (чувства, блокнот, преамбулы, таймер, тексты), формы, путеводитель и поддержка уже на английском, остальное — следом.';

  @override
  String get homeBuilderTitle => 'Главный экран';

  @override
  String get homeBuilderIntro =>
      'Включите нужные блоки. Порядок меняется перетаскиванием за значок справа. Настройка действует только на этом устройстве.';

  @override
  String get homeBuilderReset => 'Вернуть как было';

  @override
  String get homeBlockDay => 'Ежедневник';

  @override
  String get homeBlockCrisis => 'Кризисная и поддержка';

  @override
  String get homeBlockQuick => 'Быстрые действия';

  @override
  String get homeBlockStep => 'Текущая работа по шагу';

  @override
  String get homeBlockRitual => 'Практика по времени суток';

  @override
  String get homeBlockQuiet => 'Тихая пауза';

  @override
  String get homeBlockCalm => 'Карточки самоуспокоения';

  @override
  String get homeBlockWeek => 'Обзор недели';

  @override
  String get homeBlockParts => 'Карта внутренних частей';

  @override
  String get homeBlockTree => 'Дерево опор';

  @override
  String get homeCrisisFill => 'Заполнить кризисную';

  @override
  String get homeNeedSupport => 'Мне нужна поддержка';

  @override
  String get homeCustomize => 'Настроить главный экран';

  @override
  String get feedsTitle => 'Мои ежедневники';

  @override
  String get feedsOrderHead => 'Порядок чтения';

  @override
  String get feedsAutoTitle => 'Загружать при открытии приложения';

  @override
  String get feedsAutoSub =>
      'Раз в день запрашивать чтения у t.me. Сервис увидит IP и дату, но не личные записи.';

  @override
  String get feedsDragHint =>
      'Перетащите за ручку. Первый включённый источник с доступным изданием будет на главной. Скрытие не удаляет записи.';

  @override
  String get feedNotLoaded => 'Книга не загружена';

  @override
  String get feedPrimary => 'Основной';

  @override
  String get feedHidden => 'Скрыт';

  @override
  String get feedEnabled => 'Включён';

  @override
  String get feedsTapHint =>
      'Нажмите на название, чтобы поставить источник первым.';

  @override
  String get feedsLoadOwn => 'Загрузить свой EPUB';

  @override
  String get feedVda => 'ВДА';

  @override
  String get feedInnerChild => 'Внутренний ребёнок';

  @override
  String get feedMyEpub => 'Мой EPUB';

  @override
  String get dayCardSetup => 'Настроить ежедневники';

  @override
  String dayCardToday(String date, String name) {
    return 'Сегодня, $date  ·  $name';
  }

  @override
  String get dayCardReadFull => 'Читать полностью →';

  @override
  String get dayCardOpenBook => 'Открыть книгу →';

  @override
  String get dayCardLoadFeed => 'Загрузить чтение с t.me →';

  @override
  String get quickHowAmI => 'Как я?';

  @override
  String get quickCalendar => 'Календарь';

  @override
  String get quickQuotes => 'Цитаты';

  @override
  String get quickCritic => 'Критик';

  @override
  String get checkTitle => 'Как я сейчас?';

  @override
  String stepContextLine(String unit, int week) {
    return '$unit • неделя $week';
  }

  @override
  String unitStep(int n) {
    return 'Шаг $n';
  }

  @override
  String unitChapter(int n) {
    return 'Глава $n';
  }

  @override
  String unitTopic(int n) {
    return 'Тема $n';
  }

  @override
  String get firstRound => 'Первый круг';

  @override
  String get ritualMorning => 'Утреннее намерение';

  @override
  String get ritualThanks => 'Список благодарностей';

  @override
  String get ritualReview => 'Вечерняя инвентаризация';

  @override
  String get ritualDone => 'Сегодня записано • можно дополнить';

  @override
  String get ritualShort => 'Короткая запись';

  @override
  String get remindersTitle => 'Напоминания';

  @override
  String get remindersAndroidNote =>
      'Местное время. Android может задержать уведомление для экономии заряда. В нём не будет записей, имён или названий практик.';

  @override
  String get remindersOtherNote =>
      'Напоминания появятся на вкладке «Сегодня» при открытом приложении. Системных уведомлений на этой платформе нет.';

  @override
  String get reminderSlot0 => 'Чтение дня';

  @override
  String get reminderSlot1 => 'Вечерняя инвентаризация';

  @override
  String get reminderSlot2 => 'Итог дня';

  @override
  String get reminderSlot3 => 'Шаг дня';

  @override
  String get statusOff => 'Выключено';

  @override
  String reminderDailyAt(String time) {
    return 'Ежедневно в $time • изменить';
  }

  @override
  String get reminderHide => 'Скрыть до завтра';

  @override
  String get reminderNeedPermission =>
      'Разрешите уведомления в настройках Android. Время не изменено.';

  @override
  String get reminderFailed =>
      'Не удалось настроить напоминание. Попробуйте ещё раз.';

  @override
  String get treeHint =>
      'Зелёный лист — опора. Нажатие покажет черту красным. Удержание открывает полный текст.';

  @override
  String get treeShowTraits => 'Показать все черты';

  @override
  String get treeShowSupports => 'Показать все опоры';

  @override
  String treeSupportLabel(int n) {
    return 'Опора $n';
  }

  @override
  String treeTraitLabel(int n) {
    return 'Черта $n';
  }

  @override
  String get lanStatusConnecting => 'Соединение';

  @override
  String lanStatusWaiting(String addresses) {
    return 'Ожидание • $addresses';
  }

  @override
  String lanStatusUpdated(String time) {
    return 'Обновлено $time';
  }

  @override
  String get lanStatusNoLink => 'Нет связи • повтор через 45 с';

  @override
  String get lanStatusTooLarge =>
      'Данные больше 64 МБ • выключите обмен EPUB на обоих устройствах';

  @override
  String get groupsEnNote =>
      'Тексты ACA на английском не входят в приложение: кнопки ниже открывают официальные страницы adultchildren.org во внешнем браузере.';

  @override
  String get groupsEnReadingsHead => 'Тексты ACA на английском';

  @override
  String get acaProblemTitle => 'Проблема';

  @override
  String get acaProblemSub => 'Описание семейной болезни';

  @override
  String get acaSolutionTitle => 'Решение';

  @override
  String get acaSolutionSub => 'Что даёт выздоровление';

  @override
  String get acaLaundryTitle => 'Список характерных черт';

  @override
  String get acaLaundrySub => '14 черт взрослого ребёнка';

  @override
  String get acaStepsTitle => 'Двенадцать шагов';

  @override
  String get acaStepsSub => 'Программа выздоровления';

  @override
  String get acaTraditionsTitle => 'Двенадцать традиций';

  @override
  String get acaTraditionsSub => 'Как работают группы и сообщество';

  @override
  String get acaPromisesTitle => 'Обещания';

  @override
  String get acaPromisesSub => 'Что обещает программа';

  @override
  String get acaSerenityTitle => 'Молитва о душевном покое';

  @override
  String get acaSerenitySub => 'Молитва, которую часто читают на собраниях';

  @override
  String get acaReadingsTitle => 'Тексты для собраний';

  @override
  String get acaReadingsSub => 'Все тексты собраний на одной странице';

  @override
  String get groupsEnMeetingsHead => 'Найти группу';

  @override
  String get groupsMeetingSearch => 'Поиск собраний';

  @override
  String get groupsMeetingSearchSub => 'Очные и онлайн-группы по всему миру';

  @override
  String get groupsDailyMeditation => 'Ежедневное чтение ACA';

  @override
  String get groupsDailyMeditationSub => 'Официальный ежедневник на английском';

  @override
  String get groupsFreeLiterature => 'Бесплатные материалы';

  @override
  String get groupsFreeLiteratureSub => 'Официальные брошюры и тексты';

  @override
  String get groupsEnToolsHead => 'Раздел для участников';

  @override
  String get groupsTimer => 'Таймер';

  @override
  String get groupsTimerSub => 'Минута молчания и высказывания';

  @override
  String get groupsFeelings => 'Список чувств';

  @override
  String get groupsNotebook => 'Личный блокнот';

  @override
  String get groupsNotebookSub => 'Заметки с групп, теги и мысли в цитаты';

  @override
  String get groupsEnToolsNote =>
      'Остальные разделы приложения пока на русском.';

  @override
  String get quietBody =>
      'Почувствуйте опору под ногами.\nДышите в своём темпе.';

  @override
  String get quietStopMotion => 'Остановить движение';

  @override
  String get quietResumeMotion => 'Продолжить движение';

  @override
  String get quietFinish => 'Завершить';

  @override
  String get linkError => 'Не удалось открыть ссылку';

  @override
  String get ok => 'Понятно';

  @override
  String get replaceAction => 'Заменить';

  @override
  String get loadAction => 'Загрузить';

  @override
  String get bookSlot0 => 'Большая красная книга';

  @override
  String get bookSlot1 => 'Жёлтая тетрадь';

  @override
  String get bookSlot2 => 'Ежедневник';

  @override
  String get bookSlot3 => 'Путеводитель по любящему родителю';

  @override
  String get bookGeneric => 'Книга';

  @override
  String bookNumbered(int n) {
    return 'Книга $n';
  }

  @override
  String get transferTitle => 'Перенос книг';

  @override
  String get transferTileSub => 'Инструкция, свои EPUB и пакетный импорт';

  @override
  String get libraryQuotesTile => 'Мои цитаты и закладки';

  @override
  String get libraryDailyTile => 'Ежедневники • читать по дате';

  @override
  String libraryContinue(int section, int total) {
    return 'Продолжить • раздел $section из $total';
  }

  @override
  String get libraryBookActions => 'Действия с книгой';

  @override
  String get libraryReplaceEpub => 'Заменить EPUB';

  @override
  String get libraryOtherBooks => 'Другие книги';

  @override
  String get libraryDeleteBook => 'Удалить книгу';

  @override
  String get libraryParentMaterials => 'Материалы любящего родителя';

  @override
  String get libraryNote =>
      'Оригиналы не изменяются. Отметки сохраняются для конкретного файла. Редакция перевода не проверяется автоматически.';

  @override
  String get dailyTitle => 'Ежедневник';

  @override
  String get dailyManageSub => 'Настроить порядок и видимость';

  @override
  String dailyReadToday(String date) {
    return 'Читать сегодня • $date';
  }

  @override
  String get dailyReadTodaySub =>
      'Два текста группы «Весна» • загрузка с t.me по нажатию';

  @override
  String get dailyPickDate => 'Выбрать день';

  @override
  String get dailyNote =>
      'Групповые публикации, редакция перевода не подтверждена. Поиск по дню и месяцу, возможны публикации предыдущих лет.';

  @override
  String get dailyLoadEpub => 'Загрузить своё издание EPUB';

  @override
  String get dailyRkoTitle => 'Литература РКО';

  @override
  String get dailyRkoSub => 'Каталог, не автоматическая проверка редакции';

  @override
  String get dailyEnglishTitle => 'Ежедневное чтение ACA • английский';

  @override
  String get epubChoose => 'Выберите EPUB';

  @override
  String get epubTooLarge => 'EPUB больше 12 МБ';

  @override
  String get epubReplaceConfirm =>
      'Заменить книгу? Заметки привязаны к прежнему файлу.';

  @override
  String get epubReadFailed =>
      'Не удалось прочитать EPUB. Нужен текстовый файл без DRM до 12 МБ.';

  @override
  String get readerEndOfSection => 'конец раздела';

  @override
  String readerMinutesLeft(int n) {
    return 'ещё $n мин';
  }

  @override
  String readerHoursLeft(int n) {
    return 'ещё $n ч';
  }

  @override
  String get readerContents => 'Оглавление';

  @override
  String get readerSearchTitle => 'Найти в книге';

  @override
  String readerSearchFound(int n) {
    return 'Найдено: $n';
  }

  @override
  String get readerSearchEmpty => 'В книге нет такой фразы';

  @override
  String get readerIllustration => 'Иллюстрация';

  @override
  String get readerEndOfBook => 'Конец книги';

  @override
  String get readerAppearance => 'Оформление';

  @override
  String get readerMarks => 'Закладки';

  @override
  String get readerFullscreen => 'Во весь экран';

  @override
  String get readerPrevSection => 'Предыдущий раздел';

  @override
  String get readerNextSection => 'Следующий раздел';

  @override
  String readerSectionOf(int n, int total, String remaining) {
    return 'Раздел $n из $total · $remaining';
  }

  @override
  String get readerShowBars => 'Показать панель';

  @override
  String get readerFontSmaller => 'Уменьшить шрифт';

  @override
  String get readerFontLarger => 'Увеличить шрифт';

  @override
  String get readerPageTone => 'Тема страницы';

  @override
  String get readerToneAuto => 'Авто';

  @override
  String get readerToneWhite => 'Белая';

  @override
  String get readerTonePaper => 'Бумага';

  @override
  String get readerToneGray => 'Серая';

  @override
  String get readerToneNight => 'Ночь';

  @override
  String readerToneLabel(String name) {
    return 'Тема страницы: $name';
  }

  @override
  String get readerLineHeight => 'Межстрочный интервал';

  @override
  String get readerSpacingTight => 'Плотно';

  @override
  String get readerSpacingNormal => 'Обычно';

  @override
  String get readerSpacingLoose => 'Свободно';

  @override
  String get readerMarginsHead => 'Поля';

  @override
  String get readerMarginNarrow => 'Узкие';

  @override
  String get readerMarginNormal => 'Обычные';

  @override
  String get readerMarginWide => 'Широкие';

  @override
  String get readerJustifyTitle => 'Выравнивание по ширине';

  @override
  String get readerSwipeSectionTitle => 'Свайп листает раздел';

  @override
  String get readerSwipeScreenSub => 'Иначе — экран';

  @override
  String get transferIntro =>
      'Приложение не содержит книг и не скачивает их из сети. Сюда можно перенести свои файлы EPUB, купленные в официальных магазинах, например на ЛитРес.';

  @override
  String get transferImporting => 'Импорт…';

  @override
  String get transferImportOne => 'Импортировать EPUB';

  @override
  String get transferImportMany => 'Импортировать несколько EPUB';

  @override
  String get transferHowHead => 'Как перенести книгу';

  @override
  String get transferStep1 =>
      '1. Купите книгу в официальном магазине, например на ЛитРес.';

  @override
  String get transferStep2 =>
      '2. Скачайте свой файл EPUB без защиты DRM на устройство.';

  @override
  String get transferStep3 =>
      '3. Нажмите «Импортировать EPUB» или «Импортировать несколько EPUB» и выберите один или несколько файлов.';

  @override
  String get transferStep4 =>
      '4. Приложение предложит раздел для каждой знакомой книги; при совпадении лишние можно положить в «Другие книги». Незнакомые книги добавляются в «Другие книги» сразу.';

  @override
  String get transferNote =>
      'Поддерживаются файлы EPUB до 12 МБ без DRM. Файлы читаются локально и не отправляются в сеть. Заметки привязаны к конкретному файлу; при замене книги они остаются у прежнего файла.';

  @override
  String get transferBuyHead => 'Купить книги';

  @override
  String get transferLitresCatalog => 'ЛитРес • каталог';

  @override
  String get transferLitresCatalogSub => 'Официальный магазин электронных книг';

  @override
  String get transferLitresSearch => 'ЛитРес • поиск книг ВДА';

  @override
  String get transferLitresSearchSub => 'Поиск по названию или автору';

  @override
  String get transferNoneLoaded => 'Книги не загружены';

  @override
  String get transferDone => 'Импорт завершён';

  @override
  String transferLoaded(int n) {
    return 'Загружено: $n';
  }

  @override
  String transferNotLoaded(int n) {
    return 'Не загружено: $n';
  }

  @override
  String get transferBusy => 'Импорт уже выполняется';

  @override
  String get transferPickerFailed => 'Не удалось открыть выбор файлов';

  @override
  String transferNeedEpub(String file) {
    return '$file: нужен файл EPUB';
  }

  @override
  String get transferFileTooLarge => 'файл больше 12 МБ';

  @override
  String transferFileUnreadable(String file) {
    return '$file: не удалось прочитать EPUB (нужен файл без DRM до 12 МБ)';
  }

  @override
  String get transferCancelled => 'Импорт отменён';

  @override
  String get transferBookLoaded => 'Книга загружена';

  @override
  String transferBooksLoaded(int n) {
    return 'Загружено книг: $n';
  }

  @override
  String transferAlreadyInLibrary(String file) {
    return '$file: книга уже в библиотеке';
  }

  @override
  String transferDuplicateFile(String file) {
    return '$file: этот файл выбран дважды';
  }

  @override
  String transferSlotTaken(String file, String slot) {
    return '$file: для «$slot» уже выбран другой файл';
  }

  @override
  String get transferDeleteConfirm =>
      'Удалить книгу из библиотеки? Заметки и цитаты сохранятся.';

  @override
  String get transferBookDeleted => 'Книга удалена';

  @override
  String get transferReplaceTitle => 'Заменить книги?';

  @override
  String get transferReplaceBody =>
      'Новые файлы займут места уже загруженных книг. Заметки и цитаты останутся привязаны к прежним файлам.';

  @override
  String get transferWhereTitle => 'Куда добавить книги?';

  @override
  String get transferWhereBody =>
      'Выберите раздел для каждой книги. Если несколько книг претендуют на одно место, лишние можно положить в «Другие книги».';

  @override
  String get quotesTitle => 'Мои цитаты';

  @override
  String get quotesFavorites => 'Избранное';

  @override
  String get quotesBookmarks => 'Закладки';

  @override
  String get quotesSearchHint => 'Текст или источник';

  @override
  String get quotesNoMatches => 'Совпадений нет';

  @override
  String get quotesEmptyFavorites =>
      'Выделите слова в книге, ежедневнике или тексте группы. В меню выделения выберите «В избранное». Или отметьте заметку звёздочкой в «Личном блокноте».';

  @override
  String get quotesEmptyBookmarks =>
      'Пока нет закладок. Их можно добавить через выделение текста.';

  @override
  String get quotesStar => 'В избранное';

  @override
  String get quotesUnstar => 'Убрать из избранного';

  @override
  String get quotesOpenInBook => 'Открыть в книге';

  @override
  String get quotesOpenInGroup => 'Открыть на группе';

  @override
  String get quotesOpenNote => 'Открыть заметку';

  @override
  String get quotesOpenPreamble => 'Открыть преамбулу';

  @override
  String get quotesSaved => 'Сохранено в «Мои цитаты»';

  @override
  String get quotesUnstarred => 'Убрано из избранного';

  @override
  String get sourceGroups => 'Группы';

  @override
  String get sourceMeetingNotes => 'Заметки с группы';

  @override
  String get sourcePreambles => 'Преамбулы';

  @override
  String get sourceDaily => 'Ежедневник';

  @override
  String get sourceBook => 'Книга';

  @override
  String get annTitle => 'Закладки и заметки';

  @override
  String get annEmpty =>
      'Выделите фразу в тексте и выберите «Закладка», «Заметка» или «Маркер».';

  @override
  String get annBookmarks => 'Закладки';

  @override
  String get annNotes => 'Заметки';

  @override
  String get annMarks => 'Маркер';

  @override
  String get annFragment => 'Фрагмент';

  @override
  String get annNote => 'Заметка';

  @override
  String get annToText => 'К тексту';

  @override
  String get annRemove => 'Убрать';

  @override
  String get annRemoved => 'Отметка убрана';

  @override
  String get annAddBookmark => 'Закладка';

  @override
  String get annRemoveBookmark => 'Убрать закладку';

  @override
  String get annRemoveMark => 'Снять маркер';

  @override
  String get annBookmarkAdded => 'Закладка добавлена';

  @override
  String get annBookmarkRemoved => 'Закладка убрана';

  @override
  String get annToTopicQuestions => 'В вопросы темы';

  @override
  String annToStep(int n) {
    return 'В шаг $n';
  }

  @override
  String get fieldComment => 'Комментарий';

  @override
  String get searchTitle => 'Поиск';

  @override
  String get searchHint => 'Поиск по записям, цитатам и книгам';

  @override
  String get searchEmpty => 'Ничего не найдено';

  @override
  String get searchPrompt =>
      'Введите хотя бы две буквы. Поиск идёт только на устройстве.';

  @override
  String get searchGroupEntries => 'Записи';

  @override
  String get searchGroupQuotes => 'Цитаты и заметки';

  @override
  String get searchGroupPreambles => 'Преамбулы';

  @override
  String get searchGroupBooks => 'Книги';

  @override
  String get searchFragment => 'Фрагмент';

  @override
  String get searchPreamble => 'Преамбула';

  @override
  String get calmTitle => 'Самоуспокоение';

  @override
  String get calmOwnCard => 'Моя карточка';

  @override
  String get calmRemoveConfirm => 'Убрать эту карточку?';

  @override
  String get calmRemove => 'Убрать';

  @override
  String get calmPrev => 'Предыдущая карточка';

  @override
  String get calmNext => 'Следующая карточка';

  @override
  String calmCounter(int n, int total) {
    return '$n из $total';
  }

  @override
  String get calmChipPeers => 'Попутчики';

  @override
  String get calmChipOwn => 'Своя карточка';

  @override
  String get calmOwnPrompt => 'Что помогает именно мне';

  @override
  String get calmFooter => 'Короткие подсказки, не медицинская помощь.';

  @override
  String get calmBreathTitle => 'Выдох длиннее вдоха';

  @override
  String get calmBreathBody =>
      'Вдохни носом на четыре счёта. Выдохни ртом на шесть. Повтори пять раз. Плечи можно опустить.';

  @override
  String get calmFiveTitle => 'Пять опор вокруг';

  @override
  String get calmFiveBody =>
      'Назови про себя пять предметов, которые видишь. Четыре звука. Три ощущения в теле. Два запаха. Один вкус.';

  @override
  String get calmFeetTitle => 'Стопы на полу';

  @override
  String get calmFeetBody =>
      'Поставь обе стопы на пол. Почувствуй, как пол держит тебя. Слегка надави пятками и отпусти.';

  @override
  String get calmHereTitle => 'Где я и сколько мне лет';

  @override
  String get calmHereBody =>
      'Назови сегодняшнюю дату, место, где находишься, и свой возраст. То, что всплыло, могло случиться давно. Сейчас ты взрослый и можешь выбирать.';

  @override
  String get calmParentTitle => 'Слова любящего родителя';

  @override
  String get calmParentBody =>
      'Я с тобой. Тебе не нужно справляться в одиночку. Это чувство сильное, и оно пройдёт. Чувствовать это не стыдно.';

  @override
  String get calmWaterTitle => 'Прохладная вода';

  @override
  String get calmWaterBody =>
      'Умойся прохладной водой или подержи руки под струёй полминуты. Заметь температуру и ощущение на коже.';

  @override
  String get calmWaitTitle => 'Не решать сейчас';

  @override
  String get calmWaitBody =>
      'Важное решение может подождать двадцать минут. Выпей воды, пройдись, подыши. Потом вернись к вопросу.';

  @override
  String get calmHelpTitle => 'Позвать на помощь';

  @override
  String get calmHelpBody =>
      'Напиши или позвони тому, кому доверяешь. Можно начать с одной фразы: «Мне сейчас трудно, можешь побыть на связи?»';

  @override
  String get reviewTitle => 'Обзор недели';

  @override
  String get reviewPrev => 'Предыдущая неделя';

  @override
  String get reviewNext => 'Следующая неделя';

  @override
  String get reviewEmpty =>
      'За эту неделю записей нет. Это не оценка: обзор просто собирает то, что уже записано.';

  @override
  String reviewSummary(int entries, int days, int answers) {
    return 'Записей: $entries • дней с записями: $days из 7 • ответов по шагам: $answers';
  }

  @override
  String get reviewFeelings => 'Чувства';

  @override
  String get reviewThemes => 'Метки ситуаций';

  @override
  String get reviewNotes => 'Итоги недель по шагам';

  @override
  String get reviewTile => 'Что я замечаю';

  @override
  String get reviewCalendar => 'Календарь чувств';

  @override
  String get reviewFooter =>
      'Подсчёт выполняется на устройстве. Причины и диагнозы не определяются.';

  @override
  String get weekdayMon => 'Пн';

  @override
  String get weekdayTue => 'Вт';

  @override
  String get weekdayWed => 'Ср';

  @override
  String get weekdayThu => 'Чт';

  @override
  String get weekdayFri => 'Пт';

  @override
  String get weekdaySat => 'Сб';

  @override
  String get weekdaySun => 'Вс';

  @override
  String get fieldAnswer => 'Ответ';

  @override
  String get fieldEntry => 'Запись';

  @override
  String get fieldSituation => 'Ситуация';

  @override
  String get fieldMyFeelings => 'Мои чувства';

  @override
  String get fieldThoughts => 'Мысли';

  @override
  String get fieldInnerCritic => 'Внутренний Критик';

  @override
  String get fieldLovingParent => 'Любящий родитель';

  @override
  String get fieldWhatCanIDo => 'Что можно сделать';

  @override
  String get fieldReviewRepeated => 'Что повторялось';

  @override
  String get fieldReviewHelped => 'Что помогало';

  @override
  String get fieldReviewNext => 'Что возьму в следующую неделю';

  @override
  String get fieldWeekNoteLearned => 'Что я понял за эту неделю';

  @override
  String get fieldWeekNoteNext => 'Что беру в следующую';

  @override
  String get fieldPartWhen => 'Когда появляется';

  @override
  String get fieldPartFeels => 'Что чувствует';

  @override
  String get fieldPartProtects => 'От чего защищает';

  @override
  String get fieldPartNeeds => 'Что ей нужно от меня';

  @override
  String get partsTitle => 'Внутренние части';

  @override
  String get partsIntro =>
      'Нажмите на часть, чтобы поговорить с ней от лица любящего родителя. Авторская практика, не текст литературы ВДА.';

  @override
  String get partsAdd => 'Добавить часть';

  @override
  String get partsAddSub => 'Например: Контролёр, Спасатель';

  @override
  String get partsNamePrompt => 'Название части';

  @override
  String get partsExists => 'Такая часть уже есть';

  @override
  String get partsKid => 'Внутренний ребёнок';

  @override
  String get partsTeen => 'Внутренний подросток';

  @override
  String get partsCritic => 'Внутренний Критик';

  @override
  String get partsParent => 'Любящий родитель';

  @override
  String get partsOpener1 => 'Я рядом. Что ты сейчас чувствуешь?';

  @override
  String get partsOpener2 => 'Чего ты боишься?';

  @override
  String get partsOpener3 => 'Что тебе сейчас нужно?';

  @override
  String get partsOpener4 => 'Спасибо, что бережёшь меня.';

  @override
  String get partsAbout => 'О части';

  @override
  String get partsAboutSub =>
      'Когда появляется, что чувствует, от чего защищает';

  @override
  String get partsQuestions => 'Запись по вопросам';

  @override
  String partsPast(int n) {
    return 'Прошлые диалоги • $n';
  }

  @override
  String get partsRemoveConfirm =>
      'Убрать часть с карты? Диалоги останутся в журнале.';

  @override
  String get partsRemove => 'Убрать с карты';

  @override
  String partsSpeaks(String name) {
    return 'Говорит: $name';
  }

  @override
  String get partsSend => 'Добавить реплику';

  @override
  String get stepAlreadyAdded => 'Уже добавлено';

  @override
  String stepAdded(String unit) {
    return 'Добавлено • $unit';
  }

  @override
  String get stepLoadGuideFirst =>
      'Сначала загрузите путеводитель в разделе «Книги» или добавьте вопросы вручную';

  @override
  String get stepLoadWorkbookFirst =>
      'Сначала загрузите Жёлтую тетрадь или добавьте вопросы вручную';

  @override
  String stepItemsTitle(String unit) {
    return 'Пункты • $unit';
  }

  @override
  String get stepItemsIntro =>
      'Проверьте распознавание. Отметьте пункты своего шага по порядку книги. Отдельный абзац можно добавить из читалки.';

  @override
  String stepAddCount(int n) {
    return 'Добавить: $n';
  }

  @override
  String meetingSmallGroup(String unit) {
    return 'Малая группа • $unit';
  }

  @override
  String get meetingReadyToRead => 'Что я готов прочитать';

  @override
  String get meetingNoteSub => 'Записать мысль с группы • теги и цитаты';

  @override
  String get meetingAllSheet => 'Общий лист';

  @override
  String get meetingHideAnswers => 'Скрыть ответы';

  @override
  String stepItemN(int n) {
    return 'Пункт $n';
  }

  @override
  String get meetingAnswerOrAdd => 'Ответить или дополнить';

  @override
  String get meetingAfterTitle => 'Заметка после встречи';

  @override
  String get meetingAfterPage => 'После встречи';

  @override
  String get meetingAfterResonated => 'Что откликнулось';

  @override
  String get meetingAfterTry => 'Что хочу попробовать';

  @override
  String get stepItemTextPrompt => 'Текст пункта';

  @override
  String get stepPickGuideQuestions => 'Выбрать вопросы из путеводителя';

  @override
  String get stepPickWorkbook => 'Разобрать пункты Жёлтой тетради';

  @override
  String get stepAddQuestionManual => 'Добавить вопрос вручную';

  @override
  String get stepAddOwnTopic => 'Добавить свою тему';

  @override
  String get stepTopicName => 'Название темы';

  @override
  String stepCheckQueue(int n) {
    return 'Проверить очередь • $n';
  }

  @override
  String get stepQueueTitle => 'Очередь';

  @override
  String get stepEditOrClear => 'Изменить или очистить для удаления';

  @override
  String get stepPrompt1 => 'Что я больше не могу контролировать?';

  @override
  String get stepPrompt2 => 'Где я нахожу поддержку?';

  @override
  String get stepPrompt3 => 'Какой выбор я могу сделать сегодня?';

  @override
  String get stepPrompt4 => 'Что я замечаю в истории семьи?';

  @override
  String get stepPrompt5 => 'С кем мне безопасно поделиться?';

  @override
  String get stepPrompt6 => 'Какая защита мне больше не нужна?';

  @override
  String get stepPrompt7 => 'О какой помощи я хочу попросить?';

  @override
  String get stepPrompt8 => 'Какой ущерб я причинил и к чему готов?';

  @override
  String get stepPrompt9 =>
      'Как исправить последствия, не причиняя нового вреда?';

  @override
  String get stepPrompt10 => 'Что сегодня требует внимания?';

  @override
  String get stepPrompt11 => 'Что помогает мне остановиться и прислушаться?';

  @override
  String get stepPrompt12 => 'Чем я могу поделиться, уважая границы?';

  @override
  String get stepRoundsTitle => 'Продолжить или начать заново';

  @override
  String get stepNewRound => 'Новый круг';

  @override
  String get stepRoundName => 'Название круга';

  @override
  String stepWeekOf(int n, int total) {
    return 'Неделя $n из $total';
  }

  @override
  String get stepPlanButton => 'План';

  @override
  String stepAnswersLine(int done, int total) {
    return 'Ответы: $done из $total';
  }

  @override
  String stepAnswersOverall(int filled, int total) {
    return ' • всего $filled из $total';
  }

  @override
  String get meetingReadAtMeeting => 'Читать на встрече';

  @override
  String stepWeekDoneNext(int n) {
    return 'Неделя завершена • к неделе $n';
  }

  @override
  String stepGoToWeek(int n) {
    return 'Перейти к неделе $n';
  }

  @override
  String get stepAddOwnQuestion => 'Добавить свой вопрос';

  @override
  String get stepParentPractices => 'Практики любящего родителя';

  @override
  String stepToolsTitle(int n) {
    return 'Инструменты шага $n';
  }

  @override
  String get stepFamilyEx1 => 'Упражнение 1 • семейное дерево';

  @override
  String get stepWorkbookForms => 'Упражнения и таблицы из тетради';

  @override
  String get stepFamilyTree => 'Семейное дерево';

  @override
  String get stepResentments => 'Инвентаризация обид';

  @override
  String get stepAmends => 'Ущерб и возмещение';

  @override
  String get stepEveningReview => 'Вечерний обзор';

  @override
  String get stepEveningQ1 => 'За что я себе благодарен?';

  @override
  String get stepEveningQ2 => 'Где мне было трудно?';

  @override
  String get stepEveningQ3 => 'Что можно исправить завтра?';

  @override
  String stepMyAnswers(String unit) {
    return 'Мои ответы • $unit';
  }

  @override
  String get stepMyAnswersSub => 'Всё по порядку недель, только чтение';

  @override
  String get stepSetupQuestions => 'Настроить вопросы';

  @override
  String get stepMaterials => 'Материалы по шагу';

  @override
  String get stepMaterialsShort => 'Материалы';

  @override
  String get stepParentMaterials => 'Материалы любящего родителя';

  @override
  String get stepReflections => 'Мои размышления';

  @override
  String get stepAuthorPrompt => 'Авторская подсказка';

  @override
  String get stepReflectionHint => 'Для размышления • авторская подсказка';

  @override
  String get stepMyAnswerHint => 'Мой ответ';

  @override
  String get stepExpandAnswer => 'Развернуть ответ';

  @override
  String get stepGuidedAnswer => 'Ответ по схеме';

  @override
  String get stepUntitled => 'Без названия';

  @override
  String get kitLimitsTitle => 'Что в моих силах';

  @override
  String get kitLimitsQ1 => 'Что произошло';

  @override
  String get kitLimitsQ2 => 'На что я не могу повлиять';

  @override
  String get kitLimitsQ3 => 'Что мне доступно сегодня';

  @override
  String get kitLimitsQ4 => 'К кому я могу обратиться';

  @override
  String get kitSupportTitle => 'Список опор';

  @override
  String get kitSupportQ1 => 'Кто или что помогает мне вернуться к ясности';

  @override
  String get kitSupportQ2 => 'Какую помощь мне трудно принять';

  @override
  String get kitSupportQ3 => 'Как я попрошу о поддержке';

  @override
  String get kitChoiceTitle => 'Отпустить контроль';

  @override
  String get kitChoiceQ1 => 'Что я пытаюсь контролировать';

  @override
  String get kitChoiceQ2 => 'Что я готов доверить Высшей Силе в моём понимании';

  @override
  String get kitChoiceQ3 => 'Какой шаг остаётся за мной';

  @override
  String get kitFearTitle => 'Инвентаризация страхов';

  @override
  String get kitFearQ1 => 'Чего я боюсь';

  @override
  String get kitFearQ2 => 'Что я знаю точно';

  @override
  String get kitFearQ3 => 'Что я предполагаю';

  @override
  String get kitFearQ4 => 'Что поможет мне позаботиться о себе';

  @override
  String get kitShareTitle => 'Подготовка к разговору';

  @override
  String get kitShareQ1 => 'С кем мне безопасно говорить';

  @override
  String get kitShareQ2 => 'Чем я хочу поделиться';

  @override
  String get kitShareQ3 => 'О чём пока не готов говорить';

  @override
  String get kitShareQ4 => 'Как я позабочусь о себе после разговора';

  @override
  String get kitPatternsTitle => 'Черта выживания и её цена';

  @override
  String get kitPatternsQ1 => 'Какая черта проявилась';

  @override
  String get kitPatternsQ2 => 'Как она защищала меня раньше';

  @override
  String get kitPatternsQ3 => 'Как она мешает сейчас';

  @override
  String get kitPatternsQ4 => 'Что я хочу попробовать вместо неё';

  @override
  String get kitRequestTitle => 'Моя просьба о помощи';

  @override
  String get kitRequestQ1 => 'С чем мне трудно справиться';

  @override
  String get kitRequestQ2 => 'О чём я хочу попросить';

  @override
  String get kitRequestQ3 => 'Как я замечу даже небольшую перемену';

  @override
  String get kitReadyTitle => 'Список готовности';

  @override
  String get kitReadyQ1 => 'Псевдоним или инициалы';

  @override
  String get kitReadyQ2 => 'Какой вред причинил я';

  @override
  String get kitReadyQ3 => 'К чему я готов сейчас';

  @override
  String get kitReadyQ4 => 'Что нужно обсудить до действий';

  @override
  String get kitSafeTitle => 'Проверка перед возмещением';

  @override
  String get kitSafeQ1 => 'Что я хочу исправить';

  @override
  String get kitSafeQ2 => 'Кому контакт может навредить';

  @override
  String get kitSafeQ3 => 'Какая есть безопасная альтернатива';

  @override
  String get kitSafeQ4 => 'Что я сначала обсужу с попутчиком';

  @override
  String get kitPauseTitle => 'Самоанализ в моменте';

  @override
  String get kitPauseQ1 => 'Что сейчас со мной';

  @override
  String get kitPauseQ3 => 'Как я отреагировал';

  @override
  String get kitPauseQ4 => 'Где моя ответственность';

  @override
  String get kitPauseQ5 => 'Что можно исправить сейчас';

  @override
  String get kitReviewTitle => 'Ежедневная инвентаризация';

  @override
  String get kitReviewQ1 => 'Что сегодня получилось';

  @override
  String get kitReviewQ3 => 'Где я действовал по привычке';

  @override
  String get kitReviewQ4 => 'Где я ошибся и что могу признать';

  @override
  String get kitReviewQ5 => 'Что стоит исправить без нового вреда';

  @override
  String get kitReviewQ6 => 'За что похвалю себя';

  @override
  String get kitReviewQ7 => 'Что попробую завтра';

  @override
  String get kitThanksTitle => 'Список благодарностей';

  @override
  String get kitThanksQ1 => 'Что хорошего я заметил';

  @override
  String get kitThanksQ2 => 'Кому я благодарен';

  @override
  String get kitThanksQ3 => 'За что я благодарен себе';

  @override
  String get kitMorningTitle => 'Утреннее намерение';

  @override
  String get kitMorningQ1 => 'Что я чувствую после пробуждения';

  @override
  String get kitMorningQ2 => 'О чём я хочу помолиться или поразмышлять';

  @override
  String get kitMorningQ3 => 'Какой принцип я применю сегодня';

  @override
  String get kitCardTitle => 'Карточка поддержки';

  @override
  String get kitCardQ1 => 'Что важно помнить';

  @override
  String get kitCardQ2 => 'Мои слова поддержки';

  @override
  String get kitCardQ3 => 'Кому могу позвонить';

  @override
  String get kitStoryTitle => 'Поделиться опытом';

  @override
  String get kitStoryQ1 => 'Что было трудно раньше';

  @override
  String get kitStoryQ2 => 'Что помогло мне в ВДА';

  @override
  String get kitStoryQ3 => 'Что изменилось на конкретном примере';

  @override
  String get kitStoryQ4 => 'Чем хочу поделиться от первого лица';

  @override
  String get kitStoryQ5 => 'Что оставлю личным';

  @override
  String get kitServiceTitle => 'Моё служение';

  @override
  String get kitServiceQ1 => 'Что нужно группе';

  @override
  String get kitServiceQ2 => 'Какую конкретную задачу я могу взять';

  @override
  String get kitServiceQ3 => 'Сколько времени и сил у меня есть';

  @override
  String get kitServiceQ4 => 'Когда я пересмотрю обязательство';

  @override
  String get kitServiceQ5 => 'Как я сохраню свои границы';

  @override
  String get kitPrincipleTitle => 'Принципы в повседневной жизни';

  @override
  String get kitPrincipleQ1 => 'Какой принцип я выбрал';

  @override
  String get kitPrincipleQ2 => 'Где сегодня я его применил';

  @override
  String get kitPrincipleQ3 => 'Что изменилось';

  @override
  String get kitPrincipleQ4 => 'Что хочу повторить';

  @override
  String get prayersTitle => 'Молитвы и медитации';

  @override
  String get prayersSerenity => 'Молитва о душевном покое';

  @override
  String get prayersSerenitySub => 'Базовый текст ВДА';

  @override
  String get prayersStepsHead => 'Молитвы по шагам';

  @override
  String get prayersLoadNote =>
      'Загрузите свою БКК или Жёлтую тетрадь, чтобы открыть молитвы шагов 3, 5 и 7.';

  @override
  String get prayersSilenceHead => 'Тишина и размышление';

  @override
  String get inventoryTitle => 'Инвентаризация • шаг 10';

  @override
  String get kit12ShareHead => 'Как передавать опыт';

  @override
  String get kit12ShareText =>
      'Говорите о том, что помогло именно вам. Можно начать с одной ситуации: что случилось, какой инструмент вы попробовали и что изменилось. Не обязательно рассказывать всю историю семьи.';

  @override
  String get kit12GroupHead => 'Что можно сделать для группы';

  @override
  String get kit12GroupText =>
      'Встретить новичка, показать расписание, зачитать текст или помочь подготовить помещение. Сначала уточните, нужна ли помощь. Можно выбрать небольшую задачу и договориться о сроке.';

  @override
  String get kit12BoundsHead => 'Где проходит граница';

  @override
  String get kit12BoundsText =>
      'Спросите, хочет ли человек услышать ваш опыт. Уважайте отказ и анонимность, не пересказывайте чужие истории. Служение не требует быть доступным постоянно.';

  @override
  String get kit9Note =>
      'При риске вреда можно отложить контакт. Запись в списке не обязывает связываться с человеком.';

  @override
  String get kitPracticesHead => 'Авторские практики';

  @override
  String get kitWorkbookTables => 'Таблицы из тетради';

  @override
  String get kitTraits => '14 характерных особенностей';

  @override
  String get kitAmendsList => 'Список возмещения ущерба';

  @override
  String get kitWorkbookQuestions => 'Вопросы Жёлтой тетради';

  @override
  String get kitMeetingFormat => 'Пример ведения собрания';

  @override
  String get kitReadingHead => 'Чтение';

  @override
  String kitBookStep(String book, int n) {
    return '$book • шаг $n';
  }

  @override
  String get kitTwelveSteps => '12 Шагов';

  @override
  String get kitsTitle => 'Инструменты 12 шагов';

  @override
  String weeksPlanTitle(String label) {
    return 'План недель • $label';
  }

  @override
  String get weeksShuffle => 'Перемешать';

  @override
  String get weeksShuffledMsg => 'Вопросы без ответа перемешаны';

  @override
  String get weeksInOrder => 'По порядку';

  @override
  String get weeksQuestionChip => 'Вопрос';

  @override
  String get weeksQuestionText => 'Текст вопроса';

  @override
  String get weeksPerWeekTooltip => 'Вопросов в неделе';

  @override
  String weeksPerWeekN(int n) {
    return 'По $n в неделе';
  }

  @override
  String get weeksPlanHint =>
      'Удерживайте вопрос, чтобы перетащить его в любую неделю. Стрелки сдвигают на одну позицию. Ответ переезжает вместе с вопросом.';

  @override
  String get weeksPlanEmpty =>
      'Вопросов пока нет. Добавьте свой или выберите из книги.';

  @override
  String weeksWeekHeading(int n) {
    return 'Неделя $n';
  }

  @override
  String get weeksWeekCurrent => ' • текущая';

  @override
  String get weeksOpen => 'Открыть';

  @override
  String get weeksHasAnswer => 'Есть ответ';

  @override
  String get weeksNoAnswer => 'Без ответа';

  @override
  String get weeksUp => 'Выше';

  @override
  String get weeksDown => 'Ниже';

  @override
  String get weeksQuestionMenu => 'Действия с вопросом';

  @override
  String get weeksRemoveConfirm => 'Убрать вопрос вместе с ответом?';

  @override
  String weeksToWeek(int n) {
    return 'В неделю $n';
  }

  @override
  String get weeksToNewWeek => 'В новую неделю';

  @override
  String get weeksEditText => 'Изменить текст';

  @override
  String get weeksDropNewWeek =>
      'Перетащите вопрос сюда, чтобы начать новую неделю';

  @override
  String get weeksWeekNote => 'Итог недели';

  @override
  String weeksWeekNoteN(int n) {
    return 'Итог недели $n';
  }

  @override
  String get weeksCopiedMsg =>
      'Ответы скопированы. Буфер обмена виден другим приложениям.';

  @override
  String get weeksCopyAnswers => 'Скопировать ответы';

  @override
  String get weeksParentPrompt =>
      'Что сейчас нужно моему внутреннему ребёнку и как я могу о нём позаботиться?';

  @override
  String get parentQ1 =>
      'Где и рядом с кем я чувствую себя в безопасности? Что именно даёт мне это ощущение?';

  @override
  String get parentQ2 =>
      'По каким сигналам тела я замечаю, что мне небезопасно?';

  @override
  String get parentQ3 =>
      'Что помогает мне успокоиться, когда я встревожен, и при этом не вредит мне?';

  @override
  String get parentQ4 =>
      'Какое место, настоящее или воображаемое, я могу сделать своим убежищем? Как оно выглядит?';

  @override
  String get parentQ5 =>
      'Какие обстоятельства или люди сейчас отнимают у меня ощущение безопасности?';

  @override
  String get parentQ6 =>
      'Какой один шаг я могу сделать на этой неделе, чтобы мне стало спокойнее?';

  @override
  String get parentQ7 =>
      'Какие внутренние голоса или части я замечаю в себе чаще всего?';

  @override
  String get parentQ8 =>
      'В каких ситуациях во мне включается ребёнок, подросток, критик?';

  @override
  String get parentQ9 =>
      'Какая часть обычно принимает решения, когда мне страшно?';

  @override
  String get parentQ10 =>
      'Что каждая из этих частей пытается для меня сделать?';

  @override
  String get parentQ11 =>
      'К какой части мне труднее всего относиться с теплом? Почему?';

  @override
  String get parentQ12 =>
      'Как я могу дать понять своим частям, что готов их слушать?';

  @override
  String get parentQ13 =>
      'Что я помню о себе маленьком: что я любил, чего боялся?';

  @override
  String get parentQ14 => 'Чего мне больше всего не хватало в детстве?';

  @override
  String get parentQ15 =>
      'В каких сегодняшних ситуациях я чувствую себя маленьким и беспомощным?';

  @override
  String get parentQ16 =>
      'Что мой внутренний ребёнок хотел бы услышать от взрослого?';

  @override
  String get parentQ17 =>
      'Что приносит моему внутреннему ребёнку радость и как давно я это делал?';

  @override
  String get parentQ18 =>
      'Какое обещание я могу дать ему и выполнить на этой неделе?';

  @override
  String get parentQ19 =>
      'Что вызывало во мне протест или злость в подростковом возрасте?';

  @override
  String get parentQ20 =>
      'Как мой внутренний подросток защищает меня сегодня: сарказмом, бунтом, уходом?';

  @override
  String get parentQ21 => 'От чего он пытается меня уберечь?';

  @override
  String get parentQ22 =>
      'Где мне сейчас не хватает права на собственный выбор?';

  @override
  String get parentQ23 =>
      'Как я могу признать его злость, не позволяя ей управлять моими поступками?';

  @override
  String get parentQ24 => 'О чём я хочу с ним договориться?';

  @override
  String get parentQ25 => 'Какие фразы внутреннего критика я слышу чаще всего?';

  @override
  String get parentQ26 => 'Чей голос или чьи слова они мне напоминают?';

  @override
  String get parentQ27 => 'В какие моменты критик становится громче?';

  @override
  String get parentQ28 => 'От чего критик пытается меня защитить?';

  @override
  String get parentQ29 => 'Что я чувствую в теле, когда верю его словам?';

  @override
  String get parentQ30 =>
      'Как сказать себе то же самое по существу, но с уважением?';

  @override
  String get parentQ31 =>
      'Каким я представляю любящего родителя: как он говорит, смотрит, поступает?';

  @override
  String get parentQ32 =>
      'Кто в моей жизни относился ко мне так и что я из этого запомнил?';

  @override
  String get parentQ33 => 'В чём я уже сегодня забочусь о себе по-родительски?';

  @override
  String get parentQ34 => 'Что мешает мне говорить с собой мягко?';

  @override
  String get parentQ35 =>
      'Какие слова поддержки мне важно слышать каждый день?';

  @override
  String get parentQ36 =>
      'Каким поступком я подтвержу эти слова на этой неделе?';

  @override
  String get parentQ37 =>
      'В каких ситуациях я соглашаюсь, хотя хочу отказаться?';

  @override
  String get parentQ38 => 'Что я чувствую, когда мои границы нарушают?';

  @override
  String get parentQ39 => 'Чего я боюсь, когда говорю «нет»?';

  @override
  String get parentQ40 => 'Какая граница нужна мне сейчас в первую очередь?';

  @override
  String get parentQ41 => 'Какими словами я могу спокойно о ней сказать?';

  @override
  String get parentQ42 =>
      'Как я позабочусь о себе, если мою границу не примут?';

  @override
  String get parentQ43 =>
      'Как я сейчас забочусь о сне, еде, отдыхе и движении?';

  @override
  String get parentQ44 =>
      'Какие мои потребности чаще всего остаются без внимания?';

  @override
  String get parentQ45 => 'Что помогает мне в течение дня возвращаться к себе?';

  @override
  String get parentQ46 => 'Как я отмечаю свои успехи, даже небольшие?';

  @override
  String get parentQ47 => 'С кем я могу делиться тем, что со мной происходит?';

  @override
  String get parentQ48 => 'Какую одну привычку заботы я хочу закрепить?';

  @override
  String get weeksPlan => 'План недель';

  @override
  String kitPageTitle(int n) {
    return 'Шаг $n • инструменты';
  }

  @override
  String get entryMeetingNote => 'Заметка с группы';

  @override
  String get practiceRequestTitle => 'От чувства к просьбе';

  @override
  String get practiceParentPathTitle => 'Путь любящего родителя';

  @override
  String get practiceAmendsTitle => 'Возмещение ущерба';

  @override
  String get practiceStep4ExTitle => 'Упражнения шага 4';

  @override
  String get practiceStep4TablesTitle => 'Таблицы шага 4';

  @override
  String get practiceReflectionTitle => 'Размышления по шагу';

  @override
  String get practiceReadingThoughtsTitle => 'Мысли о чтении';

  @override
  String get practiceStepToolsTitle => 'Практики шагов';

  @override
  String get practicePartTalkTitle => 'Диалог с частью';

  @override
  String get practiceFullInventoryTitle => 'Инвентаризация по тетради';

  @override
  String get parentStageTitle1 => 'Безопасное место';

  @override
  String get parentStageTitle2 => 'Знакомство с внутренней семьёй';

  @override
  String get parentStageTitle3 => 'Утешить ребёнка';

  @override
  String get parentStageTitle4 => 'Поддержать подростка';

  @override
  String get parentStageTitle5 => 'Голос критика';

  @override
  String get parentStageTitle6 => 'Слова и поступки родителя';

  @override
  String get parentStageTitle7 => 'Мои границы';

  @override
  String get parentStageTitle8 => 'Ежедневная забота';

  @override
  String get practiceTabOverview => 'Обзор';

  @override
  String get practiceTabJournal => 'Журнал';

  @override
  String get practiceTabCounters => 'Счётчики';

  @override
  String get practiceCalendarSub => 'Дни, чувства и повторяющиеся ситуации';

  @override
  String get practiceSecState => 'Моё состояние';

  @override
  String get practiceSecFamily => 'Внутренняя семья';

  @override
  String get practiceSecSupport => 'Поддержка';

  @override
  String get practiceSecParent => 'Путь любящего родителя';

  @override
  String get practiceSecTools => 'Инструменты шагов';

  @override
  String get practiceFeelingsCircle => 'Круг и список чувств';

  @override
  String get practicePartsHint => 'Диалог от лица любящего родителя';

  @override
  String get practiceSupportPlan => 'Мой план поддержки';

  @override
  String get practicePeers => 'Попутчики';

  @override
  String get practiceNotebookHint => 'Заметки с групп, теги и мысли в цитаты';

  @override
  String get practiceAllSteps => 'Все 12 шагов';

  @override
  String get practiceAllStepsHint => 'Упражнения и тексты по каждому шагу';

  @override
  String get practiceDailyInventory => 'Ежедневная инвентаризация';

  @override
  String get practiceDailyInventoryHint => 'Шаг 10 • короткий самоанализ';

  @override
  String get practiceFullInventoryHint => 'Шаг 10 • вопросы из вашего EPUB';

  @override
  String get practiceStep12Service => 'Шаг 12 • опыт и служение';

  @override
  String get practiceStep12ServiceHint =>
      'Как делиться опытом и сохранять границы';

  @override
  String get practiceSteps89 => 'Шаги 8 и 9';

  @override
  String get parentStageQ1 => 'Где я могу выдохнуть?';

  @override
  String get parentStageQ2 => 'Что я могу изменить вокруг себя прямо сейчас?';

  @override
  String get parentStageQ3 => 'Какая часть меня сейчас говорит?';

  @override
  String get parentStageQ4 => 'Что она пытается защитить?';

  @override
  String get parentStageQ5 => 'Что меня огорчило или напугало?';

  @override
  String get parentStageQ6 => 'Что мне хотелось услышать от взрослого?';

  @override
  String get parentStageQ7 => 'Какого выбора мне не хватает?';

  @override
  String get parentStageQ8 => 'Как можно отстоять своё решение без нападения?';

  @override
  String get parentStageQ9 => 'Какая фраза звучит во мне?';

  @override
  String get parentStageQ10 => 'Как сказать то же самое с уважением к себе?';

  @override
  String get parentStageQ11 => 'Что я хочу сказать себе сейчас?';

  @override
  String get parentStageQ12 => 'Каким поступком я могу подтвердить эти слова?';

  @override
  String get parentStageQ13 => 'На что я не готов соглашаться?';

  @override
  String get parentStageQ14 => 'Моя короткая фраза для отказа';

  @override
  String get parentStageQ15 => 'Что сегодня помогло?';

  @override
  String get parentStageQ16 => 'Что я повторю завтра?';

  @override
  String get historySearchHint => 'Поиск по записям';

  @override
  String get historyChipAll => 'Все';

  @override
  String get historyChipCrisis => 'Кризисные';

  @override
  String get historyEmpty => 'Здесь появятся ваши записи';

  @override
  String get historyNoMatch => 'Нет подходящих записей';

  @override
  String get historyRemoved => 'Недавно убранные';

  @override
  String get historyRemovedSub => 'Вернуть запись, убранную из списка';

  @override
  String get removedEmpty =>
      'Здесь появятся записи, которые вы убрали из списка.';

  @override
  String get removedNoText => 'Без текста';

  @override
  String get removedRestore => 'Вернуть';

  @override
  String get removedRestoredMsg => 'Запись возвращена';

  @override
  String get counterNew => 'Новый счётчик';

  @override
  String get counterEdit => 'Изменить счётчик';

  @override
  String get counterNameLabel => 'Подпись';

  @override
  String get counterNameHint => 'Например, трезвость';

  @override
  String get counterNameError => 'Укажите, что отслеживать';

  @override
  String get counterDateError => 'Введите дату не позже сегодня';

  @override
  String get counterDateLabel => 'Дата начала';

  @override
  String get counterDateHelper => 'ДД.ММ.ГГГГ';

  @override
  String get counterDelete => 'Удалить счётчик';

  @override
  String get counterDeleteConfirm => 'Удалить этот счётчик?';

  @override
  String get save => 'Сохранить';

  @override
  String get counterAdd => 'Добавить счётчик';

  @override
  String get counterNote =>
      'Считаются календарные дни. В день начала счётчик показывает 0.';

  @override
  String counterSince(String date) {
    return 'С $date';
  }

  @override
  String get editOneActionHint => 'Одно конкретное действие';

  @override
  String get editAllFeelings => 'Все чувства';

  @override
  String get editTags => 'Теги';

  @override
  String get editSituationTags => 'Метки ситуации';

  @override
  String get editTagsSubNotebook => 'Необязательно • для поиска в блокноте';

  @override
  String get editTagsSubReview => 'Необязательно • для личного обзора';

  @override
  String get editOwnTag => 'Свой тег';

  @override
  String get editOwnLabel => 'Своя метка';

  @override
  String get editTagPrompt => 'Короткая метка';

  @override
  String get editMyWording => 'Моя формулировка';

  @override
  String get editRequestEmpty => 'Выберите слова или напишите свои.';

  @override
  String get editRequestNote =>
      'Текст остаётся в журнале. Автоматической отправки нет.';

  @override
  String get editSaveClose => 'Сохранить и закрыть';

  @override
  String get editAppendPast => 'Дополнить прошлую запись';

  @override
  String get editHistoryTitle => 'История';

  @override
  String get editRestoreVersion => 'Вернуть эту версию?';

  @override
  String get editVersionHistory => 'История версий';

  @override
  String get editRemoveConfirm =>
      'Убрать запись из списка? История сохранится.';

  @override
  String get editRemove => 'Убрать из списка';

  @override
  String get crisisHint1 => 'Кратко: что произошло.';

  @override
  String get crisisHint2 => 'Страх, обида, беспомощность, стыд, пустота.';

  @override
  String get crisisHint3 => 'Что именно промелькнуло в голове в этот момент.';

  @override
  String get crisisHint4 =>
      'Как в этой ситуации проявляется критика к самому себе.';

  @override
  String get crisisHint5 =>
      'Какая поддержка или ресурс могла бы помочь прямо сейчас.';

  @override
  String get crisisHint6 =>
      'Конкретный шаг, фраза или мысль для снижения напряжения.';

  @override
  String get feeling1 => 'Страх';

  @override
  String get feeling2 => 'Обида';

  @override
  String get feeling3 => 'Беспомощность';

  @override
  String get feeling4 => 'Стыд';

  @override
  String get feeling5 => 'Пустота';

  @override
  String get feeling6 => 'Злость';

  @override
  String get feeling7 => 'Тревога';

  @override
  String get feeling8 => 'Грусть';

  @override
  String get feeling9 => 'Одиночество';

  @override
  String get feeling10 => 'Вина';

  @override
  String get feeling11 => 'Растерянность';

  @override
  String get feeling12 => 'Боль';

  @override
  String get feeling13 => 'Усталость';

  @override
  String get feeling14 => 'Недоверие';

  @override
  String get feeling15 => 'Зависть';

  @override
  String get feeling16 => 'Разочарование';

  @override
  String get feeling17 => 'Спокойствие';

  @override
  String get feeling18 => 'Облегчение';

  @override
  String get feeling19 => 'Радость';

  @override
  String get feeling20 => 'Нежность';

  @override
  String get feeling21 => 'Гордость';

  @override
  String get feeling22 => 'Интерес';

  @override
  String get feeling23 => 'Надежда';

  @override
  String get feeling24 => 'Благодарность';

  @override
  String get topic1 => 'Критика';

  @override
  String get topic2 => 'Конфликт';

  @override
  String get topic3 => 'Отказ';

  @override
  String get topic4 => 'Одиночество';

  @override
  String get topic5 => 'Спешка';

  @override
  String get topic6 => 'Усталость';

  @override
  String get topic7 => 'Границы';

  @override
  String get topic8 => 'Неопределённость';

  @override
  String get topic9 => 'Работа';

  @override
  String get topic10 => 'Семья';

  @override
  String get topic11 => 'Отношения';

  @override
  String get topic12 => 'Деньги';

  @override
  String get need1 => 'Безопасность';

  @override
  String get need2 => 'Отдых';

  @override
  String get need3 => 'Принятие';

  @override
  String get need4 => 'Ясность';

  @override
  String get need5 => 'Близость';

  @override
  String get need6 => 'Пространство';

  @override
  String get need7 => 'Уважение';

  @override
  String get need8 => 'Поддержка';

  @override
  String get need9 => 'Выбор';

  @override
  String get need10 => 'Тишина';

  @override
  String get need11 => 'Забота';

  @override
  String get need12 => 'Движение';

  @override
  String get requestPhrase1 => 'Можешь послушать меня пять минут без советов?';

  @override
  String get requestPhrase2 => 'Можем договориться о времени для разговора?';

  @override
  String get requestPhrase3 => 'Мне нужна пауза. Давай вернёмся к этому позже.';

  @override
  String get requestPhrase4 => 'Можешь просто побыть рядом?';

  @override
  String requestTextFeel(String v) {
    return 'Сейчас я чувствую: $v.';
  }

  @override
  String requestTextNeed(String v) {
    return 'Мне важно: $v.';
  }

  @override
  String get calendarTitle => 'Мои наблюдения';

  @override
  String get month1 => 'Январь';

  @override
  String get month2 => 'Февраль';

  @override
  String get month3 => 'Март';

  @override
  String get month4 => 'Апрель';

  @override
  String get month5 => 'Май';

  @override
  String get month6 => 'Июнь';

  @override
  String get month7 => 'Июль';

  @override
  String get month8 => 'Август';

  @override
  String get month9 => 'Сентябрь';

  @override
  String get month10 => 'Октябрь';

  @override
  String get month11 => 'Ноябрь';

  @override
  String get month12 => 'Декабрь';

  @override
  String get calendarPrevMonth => 'Прошлый месяц';

  @override
  String get calendarNextMonth => 'Следующий месяц';

  @override
  String get calendarReport => 'За месяц';

  @override
  String calendarDaySemantics(String date, int n) {
    return '$date, записей: $n';
  }

  @override
  String get calendarDotsTitle => 'Что означают точки';

  @override
  String get calendarDotsNote =>
      'До трёх групп чувств за день. Однотонная метка означает запись без распознанной группы.';

  @override
  String get calendarToday => 'К сегодня';

  @override
  String get calendarDayEmpty => 'На этот день записей нет.';

  @override
  String get calendarMarkFeelings => 'Отметить чувства';

  @override
  String calendarStats(int entries, int days) {
    return 'Записей: $entries • дней: $days';
  }

  @override
  String get calendarReportNote =>
      'Считаются только указанные вами слова и метки, один раз на запись. Это не оценка и не вывод о причинах. Нажмите строку, чтобы увидеть примеры.';

  @override
  String get calendarSituations => 'Ситуации и триггеры';

  @override
  String get calendarSituationsEmpty =>
      'Добавьте метки в кризисной, самопроверке или дневнике Критика.';

  @override
  String get calendarFeelingsEmpty =>
      'Заполните поле «Мои чувства», чтобы увидеть сводку.';

  @override
  String calendarCountOf(int n, int total) {
    return '$n из $total';
  }

  @override
  String get fieldWhatINeed => 'Что мне нужно';

  @override
  String get fieldWhatICanAskFor => 'О чём могу попросить';

  @override
  String get fieldKidAfraid => 'Чего я испугался?';

  @override
  String get fieldKidHear => 'Что я хочу услышать?';

  @override
  String get fieldKidCare => 'Как я позабочусь о себе?';

  @override
  String get fieldTeenFreedom => 'Где мне нужна свобода?';

  @override
  String get fieldTeenBoundary => 'Какую границу обозначить?';

  @override
  String get fieldTeenAlly => 'Кто на моей стороне?';

  @override
  String get fieldLoveWords => 'Тёплые слова себе';

  @override
  String get fieldLoveAction => 'Действие на сегодня';

  @override
  String get fieldCriticWhat => 'Что произошло';

  @override
  String get fieldCriticSaid => 'Что сказал Внутренний Критик';

  @override
  String get fieldCriticFacts => 'Что я знаю точно, без оценок';

  @override
  String get fieldCriticParent => 'Как ответит Любящий Родитель';

  @override
  String get fieldCriticNext => 'Мой следующий шаг';

  @override
  String get fieldNeedNow => 'Что мне сейчас нужно';

  @override
  String get fieldAskFor => 'О чём я хочу попросить';

  @override
  String get fieldHurtWho => 'Кто';

  @override
  String get fieldHurtConsequences => 'Последствия';

  @override
  String get fieldHurtNeeded => 'Что мне было нужно';

  @override
  String get fieldHurtBounds => 'Мои границы';

  @override
  String get fieldAmendsTo => 'Кому';

  @override
  String get fieldAmendsHarm => 'Какой ущерб причинил я';

  @override
  String get fieldAmendsReady => 'Готовность';

  @override
  String get fieldAmendsRisks => 'Риски для меня и других';

  @override
  String get fieldAmendsSafe => 'Безопасный способ или отказ от контакта';

  @override
  String get fieldAmendsDone => 'Что сделано';

  @override
  String get fieldAmendsResult => 'Результат';

  @override
  String get fieldPersonAlias => 'Псевдоним';

  @override
  String get fieldPersonGen => 'Поколение';

  @override
  String get fieldPersonRole => 'Роль';

  @override
  String get fieldPersonPatterns => 'Повторяющиеся модели';

  @override
  String get fieldPersonStrengths => 'Сильные стороны';

  @override
  String get fieldPersonNotes => 'Наблюдения';

  @override
  String get fieldEdgeKin => 'Родство';

  @override
  String get fieldEdgeContact => 'Близость, конфликт, контакт';

  @override
  String get fieldGroup => 'Группа';

  @override
  String get fieldSupportNotice => 'Как я замечаю, что мне трудно';

  @override
  String get fieldSupportGround => 'Что помогает мне вернуться в настоящее';

  @override
  String get fieldSupportSafe =>
      'Куда я могу перейти, чтобы быть в безопасности';

  @override
  String get fieldSupportWords => 'Какие слова мне важно услышать';

  @override
  String get fieldSupportStep => 'Мой следующий небольшой шаг';

  @override
  String get fieldPeerName => 'Имя или псевдоним';

  @override
  String get fieldPeerPhone => 'Телефон';

  @override
  String get fieldPeerWhen => 'Когда можно связаться';

  @override
  String get fieldPeerAsk => 'О чём можно попросить';

  @override
  String get editAction => 'Изменить';

  @override
  String get exportAction => 'Экспортировать';

  @override
  String get deleteAction => 'Удалить';

  @override
  String get backAction => 'Назад';

  @override
  String get nextAction => 'Далее';

  @override
  String get feelSelectHint =>
      'Отмечайте чувства — они появятся крупными буквами сверху и сохранятся.';

  @override
  String get feelOwn => 'Своё чувство';

  @override
  String feelDetails(String name) {
    return '$name: подробнее';
  }

  @override
  String get feelChosen => 'Выбранные чувства';

  @override
  String get feelClear => 'Очистить выбранные';

  @override
  String get feelTabWheel => 'Круг';

  @override
  String get feelTabBranches => 'Ветви';

  @override
  String get feelTabSearch => 'Поиск';

  @override
  String get feelWheelHint => 'Нажмите на лепесток: откроются его чувства.';

  @override
  String get feelSearchHint => 'Найти чувство';

  @override
  String get feelNoMatches => 'Нет совпадений';

  @override
  String get feelTip =>
      'Это подсказки, а не оценка. Можно испытывать несколько чувств одновременно.';

  @override
  String get feelCompose => 'Подобрать потребность и просьбу';

  @override
  String feelAddToEntry(int n) {
    return 'Добавить в запись • $n';
  }

  @override
  String get feelFamilyDislike => 'Неприязнь';

  @override
  String get feelFamilyCalm => 'Покой';

  @override
  String get feelFamilyWarmth => 'Тепло';

  @override
  String get feelW1 => 'Настороженность';

  @override
  String get feelW2 => 'Беспокойство';

  @override
  String get feelW3 => 'Испуг';

  @override
  String get feelW4 => 'Ужас';

  @override
  String get feelW5 => 'Паника';

  @override
  String get feelW6 => 'Недовольство';

  @override
  String get feelW7 => 'Досада';

  @override
  String get feelW8 => 'Раздражение';

  @override
  String get feelW9 => 'Возмущение';

  @override
  String get feelW10 => 'Гнев';

  @override
  String get feelW11 => 'Ярость';

  @override
  String get feelW12 => 'Сожаление';

  @override
  String get feelW13 => 'Печаль';

  @override
  String get feelW14 => 'Тоска';

  @override
  String get feelW15 => 'Горе';

  @override
  String get feelW16 => 'Неловкость';

  @override
  String get feelW17 => 'Смущение';

  @override
  String get feelW18 => 'Замешательство';

  @override
  String get feelW19 => 'Уязвимость';

  @override
  String get feelW20 => 'Раскаяние';

  @override
  String get feelW21 => 'Унижение';

  @override
  String get feelW22 => 'Стыд за себя';

  @override
  String get feelW23 => 'Скованность';

  @override
  String get feelW24 => 'Сомнение';

  @override
  String get feelW25 => 'Отстранённость';

  @override
  String get feelW26 => 'Раздосадованность';

  @override
  String get feelW27 => 'Отторжение';

  @override
  String get feelW28 => 'Брезгливость';

  @override
  String get feelW29 => 'Отвращение';

  @override
  String get feelW30 => 'Умиротворение';

  @override
  String get feelW31 => 'Расслабленность';

  @override
  String get feelW32 => 'Безопасность';

  @override
  String get feelW33 => 'Уверенность';

  @override
  String get feelW34 => 'Принятие';

  @override
  String get feelW35 => 'Безмятежность';

  @override
  String get feelW36 => 'Симпатия';

  @override
  String get feelW37 => 'Доверие';

  @override
  String get feelW38 => 'Сочувствие';

  @override
  String get feelW39 => 'Близость';

  @override
  String get feelW40 => 'Признательность';

  @override
  String get feelW41 => 'Любовь';

  @override
  String get feelW42 => 'Удовольствие';

  @override
  String get feelW43 => 'Воодушевление';

  @override
  String get feelW44 => 'Вдохновение';

  @override
  String get feelW45 => 'Восторг';

  @override
  String get feelW46 => 'Ликование';

  @override
  String get feelX1 => 'Оцепенение';

  @override
  String get feelX2 => 'Опустошённость';

  @override
  String get feelX3 => 'Не знаю, что чувствую';

  @override
  String get noteWriteFirst => 'Сначала напишите мысль';

  @override
  String get noteQuoteRemoved => 'Убрано из «Моих цитат»';

  @override
  String notePlace(String date) {
    return 'Группы • $date';
  }

  @override
  String get noteQuoteAdd => 'В цитаты';

  @override
  String get noteQuoteAddedBtn => 'В цитатах';

  @override
  String get noteNew => 'Новая заметка';

  @override
  String get noteSearchHint => 'Поиск по заметкам и тегам';

  @override
  String get noteEmpty =>
      'Здесь появятся заметки с групп. Нажмите «Новая заметка», чтобы записать мысль.';

  @override
  String get noteFooter =>
      'Заметки хранятся только на устройстве. Их можно дополнить или убрать. Звёздочка переносит мысль в «Мои цитаты».';

  @override
  String get tagStep => 'Шаг';

  @override
  String get tagTradition => 'Традиция';

  @override
  String get tagExperience => 'Опыт';

  @override
  String get tagFeelings => 'Чувства';

  @override
  String get tagQuestion => 'Вопрос';

  @override
  String get tagGratitude => 'Благодарность';

  @override
  String get tagService => 'Служение';

  @override
  String get tagSponsor => 'Спонсор';

  @override
  String get traitsTitle => '14 черт';

  @override
  String get traitsIntro =>
      'Авторские ориентиры для размышления, не официальный перевод. Полный текст доступен в таблице РКО.';

  @override
  String traitsFlip(String v) {
    return 'Оборотная сторона: $v';
  }

  @override
  String traitsOther(String v) {
    return 'Другой список: $v';
  }

  @override
  String get famOpenMap => 'Открыть схему и связи';

  @override
  String get famPersonTitle => 'Человек';

  @override
  String get famIntro =>
      'Используйте псевдонимы. Поколение: 0 для себя, 1 для родителей, 2 для бабушек и дедушек, −1 для детей.';

  @override
  String get famNoName => 'Без имени';

  @override
  String get famAdd => 'Добавить человека';

  @override
  String get famFilter => 'Фильтр по семейной модели';

  @override
  String famGeneration(int n) {
    return 'Поколение $n';
  }

  @override
  String get famLinkTwo => 'Связать двух людей';

  @override
  String get famWho => 'Кто?';

  @override
  String get famWithWhom => 'С кем?';

  @override
  String get famEdgeTitle => 'Связь';

  @override
  String get invAll => 'Все ситуации и таблица';

  @override
  String get invNew => 'Новая ситуация';

  @override
  String get invTable => 'Таблица';

  @override
  String get invAddColumn => 'Добавить колонку';

  @override
  String get invColumnName => 'Название';

  @override
  String get invRowTitle => 'Инвентаризация';

  @override
  String get invPageTitle => 'Шаг 4 • обиды';

  @override
  String get amendQuickIntro => 'Если есть риск вреда, можно отложить контакт.';

  @override
  String get amendList => 'Список и выбор имени';

  @override
  String get amendIntro =>
      'Это не требование связаться с человеком. Если есть риск вреда, можно отложить действие и обсудить альтернативы.';

  @override
  String get amendFresh => 'С чистого листа';

  @override
  String get amendOnlyName => 'Выбрать только имя';

  @override
  String get amendNoBlame => 'Без переноса обиды';

  @override
  String get wbTitle => 'Шаг 4 • упражнения';

  @override
  String get wbOpenInBook => 'Открыть в тетради';

  @override
  String wbFillTable(int n) {
    return 'Заполнить таблицу $n';
  }

  @override
  String get wbMyEntries => 'Мои записи';

  @override
  String get fieldWhatINoticed => 'Что я заметил';

  @override
  String get fieldTryToday => 'Что попробую сегодня';

  @override
  String get pathIntro =>
      'Авторский маршрут для самостоятельной работы, не текст и не перевод книги ACA. Можно выбрать любую практику, прерваться или вернуться позже.';

  @override
  String get pathOpenGuide => 'Открыть мой путеводитель';

  @override
  String get pathImportGuide => 'Импортировать путеводитель • EPUB';

  @override
  String get pathGuideQuestions => 'Вопросы по главам путеводителя';

  @override
  String get pathGuideQuestionsSub =>
      'Выключено — авторские темы. Ответы обоих вариантов хранятся отдельно и не пропадают при переключении.';

  @override
  String get pathWorksheets => 'Рабочие листы и аудио ACA';

  @override
  String get pathWorksheetsSub =>
      'Официальные дополнительные материалы на английском';

  @override
  String dayTitle(String date) {
    return 'Чтение • $date';
  }

  @override
  String get dayLoadError =>
      'Не удалось получить чтение на эту дату. Проверьте подключение или откройте канал.';

  @override
  String dayChannelPost(String published) {
    return 'Группа «Весна» • $published';
  }

  @override
  String get dayMyThoughts => 'Мои мысли';

  @override
  String get dayRefresh => 'Обновить с t.me';

  @override
  String get dayOpenChannel => 'Посмотреть публикации в канале';

  @override
  String get dayOfficial => 'Официальное чтение ACA • английский';

  @override
  String get supCall112 => 'Позвонить 112';

  @override
  String get supBadNumber => 'Проверьте номер в карточке контакта';

  @override
  String get supNoApp =>
      'Нет подходящего приложения. Номер можно скопировать из карточки.';

  @override
  String get supPeerTitle => 'Контакт поддержки';

  @override
  String get supPeerIntro =>
      'Указывайте только согласованные контакты. Данные остаются на этом устройстве и не входят в резервную копию.';

  @override
  String get supDraftTitle => 'Черновик SMS • проверьте текст';

  @override
  String get supFallbackContact => 'Контакт';

  @override
  String get supEditContact => 'Изменить контакт';

  @override
  String get supDial => 'Набрать';

  @override
  String get supSms => 'Черновик SMS';

  @override
  String get supAddContact => 'Добавить контакт';

  @override
  String get supPeersIntro =>
      'Только на этом устройстве. Звонок и отправка сообщения требуют вашего действия в приложении связи.';

  @override
  String get supEmptyHint =>
      'Если удобно, почувствуйте опору под ногами. Назовите три предмета вокруг. Что могло бы помочь прямо сейчас?';

  @override
  String get supPlanCreate => 'Составить план поддержки';

  @override
  String get supPlanEdit => 'Изменить план поддержки';

  @override
  String get supFooter =>
      'При угрозе жизни или здоровью звоните 112. Кнопка открывает телефон, приложение само помощь не вызывает.';

  @override
  String get tmrSilentVibrate => 'Без звука • вибрация, когда время вышло.';

  @override
  String get tmrSilent => 'Без звука и вибрации.';

  @override
  String tmrSeconds(int n) {
    return '$n с';
  }

  @override
  String tmrMinutes(int n) {
    return '$n мин';
  }

  @override
  String get tmrTimeUp => 'Время вышло';

  @override
  String tmrRemaining(int n) {
    return 'Осталось не больше $n секунд';
  }

  @override
  String get tmrMinuteSilence => 'Минута молчания';

  @override
  String tmrSharing(int n) {
    return 'Высказывание $n';
  }

  @override
  String get tmrTimeToShare => 'Время для высказывания';

  @override
  String get tmrPause => 'Пауза';

  @override
  String get tmrAgain => 'Ещё раз';

  @override
  String get tmrResume => 'Продолжить';

  @override
  String get tmrStart => 'Начать';

  @override
  String get tmrNextSpeaker => 'Следующий выступающий';

  @override
  String get tmrReset => 'Сбросить';

  @override
  String get tmrBubble => 'Плавающий кружок';

  @override
  String get tmrBubbleBoth => 'Внутри приложения и поверх других приложений';

  @override
  String get tmrBubbleAllow =>
      'Внутри приложения • разрешите показ поверх других приложений';

  @override
  String get tmrBubbleInApp =>
      'Внутри приложения • остаётся после выхода с экрана таймера';

  @override
  String get tmrVibrate => 'Вибрация в конце';

  @override
  String get tmrVibrateSub => 'Только на этом устройстве, без звука';

  @override
  String get tmrBubbleControls => 'Управление кружком';

  @override
  String get tmrBubbleControlsSub =>
      'Одно нажатие ставит таймер на паузу, ещё одно — возобновляет. Двойное нажатие сбрасывает время и переключает на следующего выступающего. Долгое нажатие открывает таймер.';

  @override
  String get tmrOverlay => 'Разрешить поверх других приложений';

  @override
  String get tmrOverlaySub => 'Нужно, чтобы кружок был виден вне приложения';

  @override
  String get tmrNotify => 'Уведомления';

  @override
  String get tmrNotifySub =>
      'Отсчёт и сигнал «Время вышло» в шторке, без звука';

  @override
  String get tmrDesktopNote =>
      'Системные уведомления и кружок поверх других приложений доступны на Android. Кружок внутри приложения работает везде.';

  @override
  String get prepIntro =>
      'Отметьте только нужные абзацы. Ничего не отправляется. Выбор действует до закрытия этого экрана.';

  @override
  String get prepEmpty => 'В подборке пока нет ответов.';

  @override
  String get prepReadingTitle => 'Для чтения';

  @override
  String prepReadChosen(int n) {
    return 'Читать выбранное • $n';
  }

  @override
  String get tmrNotifyDenied => 'Разрешите уведомления в настройках Android';

  @override
  String get tmrSemPause => 'Нажмите, чтобы поставить на паузу.';

  @override
  String get tmrSemResume => 'Нажмите, чтобы возобновить.';

  @override
  String tmrSemantics(String label, int speaker, String state) {
    return 'Таймер $label, высказывание $speaker. $state Двойное нажатие сбрасывает время и переключает на следующего выступающего. Долгое нажатие открывает таймер.';
  }

  @override
  String get preSpeakerTitle => 'Преамбула спикерского собрания';

  @override
  String get preHintSpeaker =>
      'Шаблон ведущего спикерского собрания, а не официальный текст сообщества. Свою версию можно добавить в разделе «Преамбулы».';

  @override
  String get preSpeakerBadge => 'Спикерское собрание';

  @override
  String get preFallback => 'Преамбула';

  @override
  String get preSourceDocx => 'из DOCX';

  @override
  String get preSourceOdt => 'из ODT';

  @override
  String get preSourceClipboard => 'из буфера обмена';

  @override
  String get preSourceOwn => 'своя';

  @override
  String get preTileSpeaker => 'Своя спикерская';

  @override
  String get preTileOwn => 'Своя';

  @override
  String get preExportNotFound => 'Преамбула не найдена';

  @override
  String get preExportSaved => 'Преамбула сохранена';

  @override
  String get preExportFailed => 'Преамбула не сохранена';

  @override
  String get preNoneYet => 'Своих преамбул пока нет';

  @override
  String get preChooseExport => 'Какую преамбулу экспортировать?';

  @override
  String get preDeleteConfirm => 'Удалить преамбулу?';

  @override
  String get preDeleted => 'Преамбула удалена';

  @override
  String get preEmptyReader => 'Текст преамбулы пока пуст. Нажмите «Изменить».';

  @override
  String get preNewSpeakerTitle => 'Новая спикерская преамбула';

  @override
  String get preNewOwnTitle => 'Новая преамбула';

  @override
  String get preEditTitle => 'Изменить преамбулу';

  @override
  String get preNeedText => 'Добавьте текст преамбулы';

  @override
  String get preDefaultSpeakerTitle => 'Моя спикерская преамбула';

  @override
  String get preDefaultOwnTitle => 'Моя преамбула';

  @override
  String get preSpeakerEditorNote =>
      'Спикерская преамбула • для собрания со спикером';

  @override
  String get preTitleLabel => 'Название';

  @override
  String get preTitleHint => 'Например, преамбула нашей группы';

  @override
  String get preTextLabel => 'Текст преамбулы';

  @override
  String get preTextHint => 'Каждый абзац — с новой строки';

  @override
  String get preDeleteBtn => 'Удалить преамбулу';

  @override
  String get preAddSpeakerTitle => 'Своя спикерская преамбула';

  @override
  String get preAddOwnTitle => 'Своя преамбула';

  @override
  String get preErrReadDoc => 'Не удалось прочитать документ';

  @override
  String get preWhereFrom => 'Откуда взять текст';

  @override
  String get preFromFile => 'Из файла DOCX или ODT';

  @override
  String get preFromFileSub => 'Текст документа станет абзацами преамбулы';

  @override
  String get preFromClipboard => 'Из буфера обмена';

  @override
  String get preFromClipboardSub => 'Вставьте скопированный текст';

  @override
  String get preWrite => 'Написать текстом';

  @override
  String get preWriteSub => 'Пустая преамбула с нуля';

  @override
  String get preStorageNote =>
      'Файлы читаются на устройстве. Преамбула хранится только в зашифрованном журнале и попадает в резервную копию.';

  @override
  String get preErrType => 'Поддерживаются файлы DOCX и ODT';

  @override
  String get preErrTooLarge => 'Файл больше 5 МБ';

  @override
  String get preErrNoText => 'В документе не найден текст';

  @override
  String get preErrClipboardEmpty => 'В буфере обмена нет текста';

  @override
  String get preErrOpenFile => 'Не удалось открыть файл';

  @override
  String get preErrArchiveBig => 'Слишком большой архив';

  @override
  String get preErrOpenDoc => 'Не удалось открыть документ';

  @override
  String get preErrTextBig => 'Текст документа слишком большой';

  @override
  String get grTraditions => '12 Традиций';

  @override
  String get grPromises => '12 Обещаний';

  @override
  String get grSolution => 'Решение • любящий родитель';

  @override
  String get grFlipLaundry => 'Оборотная сторона';

  @override
  String get grOtherList => 'Другой список';

  @override
  String get grFlipOther => 'Оборотная сторона Другого списка';

  @override
  String get grFormat => 'Официальная преамбула';

  @override
  String get grPairs => '14 черт попарно';

  @override
  String get grPairsSub =>
      'Черта и её оборотная сторона. Вторую пару можно раскрыть.';

  @override
  String get grBuilder => 'Конструктор чтения';

  @override
  String get grBuilderSub => 'Выберите варианты для каждого номера';

  @override
  String get grMyList => 'Мой список';

  @override
  String get grReadChosen => 'Читать выбранное';

  @override
  String get grTraitHints => 'Авторские подсказки';

  @override
  String get grSummaryTable => 'Сводная таблица РКО';

  @override
  String get grReadingNow => 'Читаем сейчас';

  @override
  String get grHidePair => 'Скрыть вторую пару';

  @override
  String get grShowPair => 'Показать вторую пару';

  @override
  String get grWholeList => 'Весь список';

  @override
  String get grOneByOne => 'По одному';

  @override
  String get grToStart => 'В начало';

  @override
  String get grNoPrev => 'Предыдущего текста нет';

  @override
  String get grNoNext => 'Следующего текста нет';

  @override
  String get grPrevText => 'Предыдущий текст';

  @override
  String get grNextText => 'Следующий текст';

  @override
  String get grPrevItem => 'Предыдущий пункт';

  @override
  String get grNextItem => 'Следующий пункт';

  @override
  String grSource(String title) {
    return 'РКО • $title';
  }

  @override
  String get qrHead => 'Перенос на другое устройство';

  @override
  String get qrSummary =>
      'Самый простой способ: одно устройство показывает меняющийся QR-код, другое снимает его камерой. Интернет и Wi‑Fi не нужны.';

  @override
  String get helpQrHowTitle => 'Как это работает';

  @override
  String get helpQrHowText =>
      'На устройстве, откуда переносите записи, нажмите «Отправить по QR-коду» и «Показать код». На втором нажмите «Получить по QR-коду» и наведите камеру на экран первого. Код меняется несколько раз в секунду — держите камеру неподвижно, пока полоска не заполнится. Чтобы данные совпали на обоих устройствах, повторите в обратную сторону.';

  @override
  String get helpQrPinTitle => 'Зачем PIN-код';

  @override
  String get helpQrPinText =>
      'Данные в QR-коде зашифрованы. Расшифровать их можно только PIN-кодом из 6 цифр, который виден на экране отправителя. Введите его на втором устройстве. Если кто-то сфотографирует код, без PIN он ничего не прочитает.';

  @override
  String get helpQrBooksTitle => 'Книги EPUB';

  @override
  String get helpQrBooksText =>
      'По умолчанию переносятся только ваши записи — это быстро, обычно несколько секунд. Книги можно добавить переключателем и выбрать нужные. Книги большие: каждый мегабайт занимает около минуты показа кода.';

  @override
  String get qrSendTitle => 'Отправить по QR-коду';

  @override
  String get qrSendSub => 'Показать код на этом устройстве';

  @override
  String get qrReceiveTitle => 'Получить по QR-коду';

  @override
  String get qrReceiveSub => 'Снять код камерой этого устройства';

  @override
  String get qrNoCamera =>
      'На этом устройстве нет сканера. Получайте данные на телефоне или планшете.';

  @override
  String get settingsAdvancedTitle => 'Для продвинутых пользователей';

  @override
  String get qrSendIntro =>
      'Записи будут зашифрованы. На втором устройстве откройте «Получить по QR-коду».';

  @override
  String get qrBooksTitle => 'Добавить книги EPUB';

  @override
  String get qrBooksSub => 'Выберите книги ниже. Передача займёт дольше.';

  @override
  String get qrBooksNone => 'Загруженных книг нет';

  @override
  String get qrBooksSlow =>
      'Выбрано много: передача займёт несколько минут. Держите оба экрана включёнными.';

  @override
  String get qrShowCode => 'Показать код';

  @override
  String get qrPreparing => 'Шифруем…';

  @override
  String get qrPrepareFailed => 'Не удалось подготовить данные.';

  @override
  String get qrSendShowHint =>
      'Наведите камеру второго устройства на этот код и держите, пока он не заполнит полоску.';

  @override
  String get qrPinLabel => 'PIN-код для второго устройства';

  @override
  String get qrStop => 'Остановить';

  @override
  String get qrReceiveIntro =>
      'Наведите камеру на код на другом устройстве. Кадры можно ловить в любом порядке.';

  @override
  String get qrWaiting => 'Ищем код…';

  @override
  String get qrEnterPin => 'Ввести PIN-код';

  @override
  String get qrAskPin => 'PIN-код с экрана отправителя';

  @override
  String get qrWrongPin =>
      'PIN-код не подошёл. Проверьте цифры и попробуйте снова.';

  @override
  String get qrDone =>
      'Готово. Записи объединены с теми, что уже были на этом устройстве.';

  @override
  String qrFrameInfo(int i, int n, int s) {
    return 'Кадр $i из $n • полный круг ≈ $s с';
  }

  @override
  String qrProgress(int got, int n) {
    return 'Получено $got из $n';
  }

  @override
  String qrReceived(int n) {
    return 'Получено записей: $n';
  }

  @override
  String qrSizeKb(int n) {
    return '$n КБ';
  }

  @override
  String qrSizeMb(String n) {
    return '$n МБ';
  }

  @override
  String get updateTitle => 'Обновления';

  @override
  String updateTileSub(String version) {
    return 'Установлена версия $version';
  }

  @override
  String updateAvailable(String version) {
    return 'Доступна версия $version';
  }

  @override
  String updateUpToDate(String version) {
    return 'У вас последняя версия $version';
  }

  @override
  String updateLastChecked(String date) {
    return 'Проверено: $date';
  }

  @override
  String get updateNeverChecked => 'Ещё не проверялось';

  @override
  String updateDownloading(int percent) {
    return 'Скачивание: $percent%';
  }

  @override
  String updateInstall(String version) {
    return 'Скачать и установить $version';
  }

  @override
  String get updateWhatsNew => 'Что нового';

  @override
  String get updateOpenPage => 'Открыть страницу выпуска на GitHub';

  @override
  String get updateNoneFound => 'Новых версий нет.';

  @override
  String get updateCheckFailed =>
      'Не удалось проверить: нет связи с GitHub. Попробуйте позже.';

  @override
  String get updateChecking => 'Проверяем…';

  @override
  String get updateCheckNow => 'Проверить сейчас';

  @override
  String get updateAutoTitle => 'Проверять обновления автоматически';

  @override
  String get updateAutoSub => 'Раз в сутки при открытии приложения';

  @override
  String get updateHelp =>
      'Приложение спрашивает у GitHub только номер последней версии, ваши записи никуда не отправляются. Файл скачивается с официальной страницы выпусков, проверяется по размеру и контрольной сумме, затем Android попросит подтвердить установку. Записи сохраняются: новая версия ставится поверх старой.';

  @override
  String updateCardText(String version) {
    return 'Сейчас установлена $version. Обновление сохранит все записи.';
  }

  @override
  String get updateLater => 'Пропустить';

  @override
  String get updateAction => 'Обновить';

  @override
  String get updateNoApk =>
      'В выпуске нет файла для Android. Открываю страницу выпуска.';

  @override
  String get updateAllowInstall =>
      'Разрешите установку из этого приложения, затем вернитесь и нажмите ещё раз.';

  @override
  String get updateBadFile =>
      'Файл повреждён или подменён: контрольная сумма не совпала. Установка отменена.';

  @override
  String get updateDownloadFailed =>
      'Не удалось скачать обновление. Проверьте интернет и попробуйте ещё раз.';

  @override
  String get updateConflict =>
      'Android не может обновить: установленная версия подписана другим ключом (например, тестовая сборка). Скачайте файл со страницы выпуска и установите вручную.';

  @override
  String get updateAborted => 'Установка отменена.';

  @override
  String updateInstallFailed(String message) {
    return 'Установка не удалась. $message';
  }

  @override
  String get hostStageOpenTitle => 'Открытие';

  @override
  String get hostStageOpenHint =>
      'Приветствие, телефоны, цель встречи, минута молчания';

  @override
  String get hostStageReadingsTitle => 'Чтения';

  @override
  String get hostStageReadingsHint => 'Кого попросить прочитать';

  @override
  String get hostStageRulesTitle => 'Новичкам и правила';

  @override
  String get hostStageRulesHint =>
      'Приветствие новичков, анонимность, без перекрёстных высказываний';

  @override
  String get hostStageSharingTitle => 'Высказывания';

  @override
  String get hostStageSharingHint => 'Тема собрания и порядок высказываний';

  @override
  String get hostStageTraditionTitle => 'Седьмая Традиция';

  @override
  String get hostStageTraditionHint => 'Корзинка и чтение 12 Традиций';

  @override
  String get hostStageAnnouncementsTitle => 'Объявления';

  @override
  String get hostStageAnnouncementsHint => 'Секретарь, казначей, интергруппа';

  @override
  String get hostStageClosingTitle => 'Завершение';

  @override
  String get hostStageClosingHint => 'Обещания и заключительная молитва';

  @override
  String get hostClosingPrayer => 'Заключительная молитва';

  @override
  String get hostPreambleOfficial => 'Официальная';

  @override
  String get hostPreambleSpeaker => 'Спикерская';

  @override
  String get hostPreambleCustom => 'Своя преамбула';

  @override
  String get hostModeTitle => 'Провести собрание';

  @override
  String get hostModeSub =>
      'Этапы по официальному формату: тексты ведущего и таймер';

  @override
  String get hostPreambleCardTitle => 'Преамбула собрания';

  @override
  String get hostOfficialHint =>
      'Текст ведущего на каждом этапе открывается с нужного места официального формата.';

  @override
  String get hostPreambleHint =>
      'Кнопка «Преамбула» на каждом этапе открывает выбранный текст целиком.';

  @override
  String get hostShareTimeTitle => 'Время высказывания';

  @override
  String get hostTimerRunningNote =>
      'Таймер уже идёт. Другое время можно выбрать, когда он остановится.';

  @override
  String get hostTimerStartNote =>
      'Кнопка «Таймер» на этапе высказываний начнёт отсчёт с этого времени.';

  @override
  String hostProgress(int done, int total) {
    return 'Пройдено $done из $total';
  }

  @override
  String get hostResetMarks => 'Сбросить отметки';

  @override
  String get hostMarksPublicNote => 'Отметки живут до выхода с экрана.';

  @override
  String get hostMarksSavedNote => 'Отметки хранятся 6 часов.';

  @override
  String get hostMarkDone => 'Отметить пройденным';

  @override
  String get hostMarkUndone => 'Отметить не пройденным';

  @override
  String get hostHostText => 'Текст ведущего';

  @override
  String get hostAllDone => 'Все этапы пройдены.';

  @override
  String get hostAllDoneNote => 'Возвращайтесь! Программа работает!';

  @override
  String get hostTemplatesTitle => 'Шаблоны группы';

  @override
  String get hostTemplatesIntro =>
      'Шаблон хранит преамбулу и время высказываний для одной группы. Примените его перед собранием — выбор подставится сразу.';

  @override
  String get hostTemplateNew => 'Новый шаблон';

  @override
  String get hostTemplateEdit => 'Изменить шаблон';

  @override
  String get hostTemplatesEmpty =>
      'Пока нет шаблонов. Создайте первый — например, для собрания во вторник.';

  @override
  String get hostTemplateApply => 'Применить';

  @override
  String hostTemplateDeleteConfirm(String name) {
    return 'Удалить шаблон «$name»?';
  }

  @override
  String get hostTemplatesNote =>
      'Шаблоны хранятся в зашифрованном виде на устройстве и входят в резервную копию. В заблокированном приложении они не показываются.';

  @override
  String get hostTemplateNameRequired => 'Введите название группы';

  @override
  String get hostTemplateNameLabel => 'Название группы';

  @override
  String get hostTemplateNameHint => 'Например, «Вторник» или «Спикерское»';

  @override
  String get hostTemplateEditorNote =>
      'Шаблон подставит выбранную преамбулу и время таймера, когда вы примените его в режиме ведущего.';

  @override
  String hostTemplateTooltip(String name) {
    return 'Шаблон: $name';
  }

  @override
  String hostTemplateApplied(String name) {
    return 'Шаблон «$name» применён';
  }

  @override
  String hostTemplateAppliedRunning(String name) {
    return 'Шаблон «$name»: преамбула выбрана, таймер уже идёт';
  }

  @override
  String get meetingNoPermission =>
      'Разрешите уведомления в настройках Android. Собрание сохранено без напоминания.';

  @override
  String get meetingReminderFailed =>
      'Собрание сохранено, но напоминание не включилось. Попробуйте ещё раз.';

  @override
  String get meetingWhenNow => 'сейчас идёт';

  @override
  String meetingTodayAt(String time) {
    return 'сегодня в $time';
  }

  @override
  String meetingTomorrowAt(String time) {
    return 'завтра в $time';
  }

  @override
  String meetingWeekdayAt(String day, String time) {
    return '$day в $time';
  }

  @override
  String meetingDateAt(String date, String time) {
    return '$date в $time';
  }

  @override
  String get meetingSummaryEmpty =>
      'Добавьте день, время и ссылку своей группы';

  @override
  String meetingSummaryNext(String when, String title) {
    return 'Ближайшее: $when • $title';
  }

  @override
  String get meetingReminderOn => 'Напоминание включено';

  @override
  String get meetingLead1h => '1 час';

  @override
  String meetingLeadMinutes(int n) {
    return '$n минут';
  }

  @override
  String get meetingPlanTitle => 'Мои собрания';

  @override
  String get meetingNewTitle => 'Новое собрание';

  @override
  String get meetingEditTitle => 'Собрание';

  @override
  String get meetingNextTitle => 'Ближайшее собрание';

  @override
  String get meetingHappening => 'Сейчас идёт';

  @override
  String get meetingOpenLink => 'Открыть ссылку';

  @override
  String get meetingInfoReminders =>
      'Расписание хранится только на этом устройстве и попадает в резервную копию. Напоминания о собраниях будут приходить на Android.';

  @override
  String get meetingInfoNoReminders =>
      'Расписание хранится только на этом устройстве и попадает в резервную копию. Системных напоминаний на этой платформе нет.';

  @override
  String get meetingInfo =>
      'Расписание хранится только на этом устройстве и попадает в резервную копию.';

  @override
  String get meetingAdd => 'Добавить собрание';

  @override
  String get meetingEmptyTitle => 'Пока нет собраний';

  @override
  String get meetingEmptyBody =>
      'Добавьте свою группу: день недели, время и место или ссылку. Ближайшее собрание появится здесь, а на Android придёт напоминание до начала.';

  @override
  String get meetingAll => 'Все собрания';

  @override
  String meetingReminderSem(String lead) {
    return 'Напоминание за $lead';
  }

  @override
  String get meetingStartTime => 'Время начала';

  @override
  String get meetingTitleRequired => 'Укажите название собрания';

  @override
  String get meetingDeleteConfirm => 'Удалить собрание из расписания?';

  @override
  String get meetingDeleted => 'Собрание удалено';

  @override
  String get meetingEditorNoReminders =>
      'Расписание хранится только на этом устройстве. Системные напоминания о собраниях доступны на Android.';

  @override
  String get meetingTitleLabel => 'Название';

  @override
  String get meetingTitleHint => 'Например, «Вечерняя группа»';

  @override
  String get meetingWeekdayHead => 'День недели';

  @override
  String get meetingPlaceLabel => 'Место или ссылка';

  @override
  String get meetingPlaceHint => 'Адрес или https://…';

  @override
  String get meetingNoteHint => 'Код входа, телефон, что взять';

  @override
  String get meetingRemind => 'Напоминать о собрании';

  @override
  String meetingLeadBefore(String lead) {
    return 'За $lead до начала';
  }

  @override
  String meetingLeadChip(String lead) {
    return 'за $lead';
  }

  @override
  String get meetingRemindAndroidOnly =>
      'Напоминание об этом собрании настроено на Android; на этом устройстве оно не сработает.';

  @override
  String get meetingSaving => 'Сохраняю…';

  @override
  String get meetingSave => 'Сохранить собрание';

  @override
  String get meetingDelete => 'Удалить собрание';

  @override
  String get eveningTitle => 'Итог дня';

  @override
  String get eveningWhenHead => 'Когда показывать';

  @override
  String get eveningShowOnHome => 'Показывать на главной';

  @override
  String get eveningShowOnHomeYes =>
      'Карточка появляется на главной после выбранного часа, пока вы её не скроете. Днём её не видно.';

  @override
  String get eveningShowOnHomeNo =>
      'Сейчас карточка на главной выключена. Включите переключатель выше — и она будет появляться после выбранного часа.';

  @override
  String eveningNowAfter(String time) {
    return 'Сейчас: после $time. Настройка действует только на этом устройстве.';
  }

  @override
  String get eveningPastSummaries => 'Прошлые итоги';

  @override
  String get eveningSetReminder => 'Настроить напоминание';

  @override
  String get eveningWhenOnHome => 'Когда показывать на главной';

  @override
  String get eveningPastEmptyHead => 'Пока пусто';

  @override
  String get eveningPastEmptyBody =>
      'Здесь появятся итоги прошлых дней, когда в них будут записи.';

  @override
  String get eveningPastIntro =>
      'Итоги собираются из ваших записей за день. Их можно перечитать в любой момент.';

  @override
  String get eveningEmptyToday => 'Сегодня без записей — это тоже нормально.';

  @override
  String eveningMarked(String feelings) {
    return 'Вы отметили: $feelings';
  }

  @override
  String get eveningFoundTimeToday => 'Вы сегодня нашли время для себя.';

  @override
  String get eveningFoundTimePast => 'В этот день вы нашли время для себя.';

  @override
  String eveningTags(String topics) {
    return 'Метки: $topics';
  }

  @override
  String eveningQuote(String quote) {
    return '«$quote»';
  }

  @override
  String get eveningWhatHelped => 'Что сегодня помогло?';

  @override
  String get eveningHide => 'Скрыть до завтра';

  @override
  String get homeBlockEvening => 'Итог дня';

  @override
  String homeBlockEveningSub(String time) {
    return 'После $time • изменить время';
  }

  @override
  String get homeBlockStepSub => 'Следующий вопрос шага и ответ в одно касание';

  @override
  String get stepDayTitle => 'Шаг дня';

  @override
  String stepDayProgress(int done, int total) {
    return '$done из $total';
  }

  @override
  String get stepDayAllAnswered => 'Все вопросы шага отвечены';

  @override
  String get stepDayForReflection => 'Для размышления';

  @override
  String get stepDayOpenStep => 'Открыть шаг';

  @override
  String get stepDayWriteReflection => 'Записать размышление';

  @override
  String get stepDayAnswer => 'Ответить';

  @override
  String get wipeConfirmWord => 'СТЕРЕТЬ';

  @override
  String get wipeTitleQuestion => 'Стереть все данные?';

  @override
  String get wipeIntroBody =>
      'На этом устройстве будут удалены все записи, книги, история, пароль, напоминания и настройки.\n\nСохранённые вами файлы резервных копий останутся. Восстановить данные после стирания нельзя.';

  @override
  String get wipeContinue => 'Продолжить';

  @override
  String get wipeConfirmTitle => 'Подтвердите стирание';

  @override
  String wipeConfirmBody(String word) {
    return 'Напишите слово $word, чтобы подтвердить. Это действие нельзя отменить.';
  }

  @override
  String get wipeConfirmButton => 'Стереть навсегда';

  @override
  String get wipeTitle => 'Стереть все данные';

  @override
  String get wipeBusy => 'Стираю данные…';

  @override
  String get wipeTileSub =>
      'Удалить записи, книги, пароль и настройки на этом устройстве';

  @override
  String get wipeFailed => 'Не удалось стереть данные. Записи не изменены.';

  @override
  String get wipeDone => 'Все данные на этом устройстве стёрты';

  @override
  String get retryAction => 'Повторить';

  @override
  String get biometricOn => 'Вход по отпечатку включён';

  @override
  String get biometricOff => 'Вход по отпечатку не включён';

  @override
  String get biometricNotConfirmed =>
      'Отпечаток не подтверждён. Вход по паролю работает как раньше.';

  @override
  String get biometricTitle => 'Вход по отпечатку';

  @override
  String get biometricSubReady =>
      'Быстрый вход на этом устройстве. Пароль остаётся запасным входом.';

  @override
  String get biometricSubUnavailable =>
      'Отпечаток сейчас недоступен. Вход по паролю работает как раньше.';

  @override
  String get biometricConfirming => 'Подтвердите отпечаток…';

  @override
  String get biometricOpen => 'Открыть по отпечатку';

  @override
  String get biometricFailedPassword =>
      'Не удалось подтвердить. Введите пароль.';

  @override
  String get backupToday => 'сегодня';

  @override
  String get backupYesterday => 'вчера';

  @override
  String get backupStatusNever => 'Копия ещё не создавалась';

  @override
  String backupStatusLast(String date) {
    return 'Последняя копия: $date';
  }

  @override
  String get backupSaving => 'Сохраняю копию…';

  @override
  String eveningTileOn(String time) {
    return 'На главной после $time';
  }

  @override
  String get eveningTileOff => 'На главной выключен';

  @override
  String get preBusyPreparing => 'Подготавливаю текст…';

  @override
  String get preBusyReadingDoc => 'Читаю документ…';

  @override
  String get preBusyReadingClipboard => 'Читаю буфер обмена…';

  @override
  String get preBusyPreparingText => 'Готовлю текст…';

  @override
  String get greetingMorning => 'Доброе утро';

  @override
  String get greetingDay => 'Добрый день';

  @override
  String get greetingEvening => 'Добрый вечер';

  @override
  String get greetingNight => 'Доброй ночи';

  @override
  String get homeQuietSub => 'Дыхание и несколько минут тишины';

  @override
  String get homeCalmSub => 'Поддерживающие фразы под рукой';

  @override
  String get homeWeekSub => 'Записи и чувства за семь дней';

  @override
  String get homeTreeSub => 'Листья-опоры и черты выживания';

  @override
  String get homeReminderSub => 'Напоминание на сегодня';
}

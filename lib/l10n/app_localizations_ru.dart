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
      'Английская версия переводится постепенно: навигация, знакомство, настройки, внешний вид, вкладки «Сегодня» и «Книги» (библиотека, перенос книг и читалка) уже на английском, остальные разделы — следом.';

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
  String stepSummaryLine(String unit, int week, int done, int total) {
    return '$unit • неделя $week • $done из $total';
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
}

part of 'main.dart';

/// UI language preference (`_locale`): 'ru', 'en' or absent = follow system.
/// Anything else falls back to the system language, then to Russian.
Locale resolveAppLocale(String? pref, Iterable<Locale> system) {
  if (pref == 'ru' || pref == 'en') {
    return Locale(pref!);
  }
  for (final l in system) {
    if (l.languageCode == 'en') {
      return const Locale('en');
    }
    if (l.languageCode == 'ru') {
      return const Locale('ru');
    }
  }
  return const Locale('ru');
}

/// The locale the app is currently showing: manual override in settings,
/// otherwise the first supported system language, otherwise Russian.
Locale effectiveLocale() {
  final pref = v.get('_locale');
  List<Locale> system = const [];
  try {
    final p = WidgetsBinding.instance.platformDispatcher;
    system = p.locales.isEmpty ? [p.locale] : p.locales;
  } catch (_) {
    /* No binding (pure unit tests): Russian. */
  }
  return resolveAppLocale(pref is String ? pref : null, system);
}

/// Localized strings for the current UI language. A getter (not a cached
/// value) so widgets rebuilt after a language change always see the new text.
AppLocalizations get L => lookupAppLocalizations(effectiveLocale());

/// Display name of a palette; stored values (`_palette`) stay unchanged.
String paletteLabel(String name) => switch (name) {
  'Вишня' => L.paletteCherry,
  'Лес' => L.paletteForest,
  'Лаванда' => L.paletteLavender,
  'Море' => L.paletteSea,
  'Терракота' => L.paletteTerracotta,
  _ => name,
};

/// Display name of a daily reader; stored `_order` / `_hide` values stay Russian.
String feedLabel(String name) => switch (name) {
  'ВДА' => L.feedVda,
  'Внутренний ребёнок' => L.feedInnerChild,
  'Мой EPUB' => L.feedMyEpub,
  _ => name,
};

/// Display label of a home block; stored `_home` ids are stable keys.
String homeBlockLabel(String id) => switch (id) {
  'day' => L.homeBlockDay,
  'crisis' => L.homeBlockCrisis,
  'quick' => L.homeBlockQuick,
  'step' => L.homeBlockStep,
  'ritual' => L.homeBlockRitual,
  'quiet' => L.homeBlockQuiet,
  'calm' => L.homeBlockCalm,
  'week' => L.homeBlockWeek,
  'parts' => L.homeBlockParts,
  'tree' => L.homeBlockTree,
  'evening' => L.homeBlockEvening,
  _ => homeBlocks[id] ?? id,
};

const _monthsEn = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// Date for display only: «27 декабря» / «27 December». Storage keys keep
/// using [dateLabel] so saved readings and EPUB dates are still found.
String dateText(DateTime d) => effectiveLocale().languageCode == 'en'
    ? '${d.day} ${_monthsEn[d.month - 1]}'
    : dateLabel(d);

const _weekdaysFull = {
  'ru': [
    'Понедельник',
    'Вторник',
    'Среда',
    'Четверг',
    'Пятница',
    'Суббота',
    'Воскресенье',
  ],
  'en': [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ],
};

/// «Вторник, 29 декабря» / «Tuesday, 29 December».
String weekdayDateText(DateTime d) =>
    '${_weekdaysFull[effectiveLocale().languageCode]![d.weekday - 1]}, '
    '${dateText(d)}';

/// LAN exchange status from `Vault.status` (stored as Russian text, also read
/// by older versions and tests) shown in the current UI language.
String lanStatusLabel(String status) {
  if (effectiveLocale().languageCode != 'en') {
    return status;
  }
  const waiting = 'Ожидание • ';
  const updated = 'Обновлено ';
  if (status == 'Выключено') {
    return L.statusOff;
  }
  if (status == 'Соединение') {
    return L.lanStatusConnecting;
  }
  if (status == 'Нет связи • повтор через 45 с') {
    return L.lanStatusNoLink;
  }
  if (status == tooLargeStatus) {
    return L.lanStatusTooLarge;
  }
  if (status.startsWith(waiting)) {
    return L.lanStatusWaiting(status.substring(waiting.length));
  }
  if (status.startsWith(updated)) {
    return L.lanStatusUpdated(status.substring(updated.length));
  }
  return status;
}

/// Display name of a fixed library slot; stored slot numbers stay unchanged.
String bookSlotLabel(int slot) => switch (slot) {
  0 => L.bookSlot0,
  1 => L.bookSlot1,
  2 => L.bookSlot2,
  3 => L.bookSlot3,
  _ => bookTitle(slot),
};

/// Display name of a reader page tone; stored `_rtheme` values stay Russian.
String readerToneLabel(String name) => switch (name) {
  'Как в приложении' => L.readerToneAuto,
  'Белая' => L.readerToneWhite,
  'Бумага' => L.readerTonePaper,
  'Серая' => L.readerToneGray,
  'Ночь' => L.readerToneNight,
  _ => name,
};

/// Display name of a reader font option; stored `_font` values stay Russian.
String fontOptionLabel(String name) => switch (name) {
  'Системный' => L.fontSystem,
  'Книжный' => L.fontBook,
  'Моно' => L.fontMono,
  _ => name,
};

/// Display name of a line-spacing option; stored `_leading` keys stay Russian.
String spacingOptionLabel(String name) => switch (name) {
  'Плотно' => L.readerSpacingTight,
  'Обычно' => L.readerSpacingNormal,
  'Свободно' => L.readerSpacingLoose,
  _ => name,
};

/// Display name of a margin option; stored `_margins` values stay Russian.
String marginOptionLabel(String name) => switch (name) {
  'Узкие' => L.readerMarginNarrow,
  'Обычные' => L.readerMarginNormal,
  'Широкие' => L.readerMarginWide,
  _ => name,
};

/// Display name of a stored entry field; stored field names stay Russian.
String fieldLabel(String field) => switch (field) {
  'Комментарий' => L.fieldComment,
  'Ответ' => L.fieldAnswer,
  'Запись' => L.fieldEntry,
  'Ситуация' => L.fieldSituation,
  'Мои чувства' => L.fieldMyFeelings,
  'Мысли' => L.fieldThoughts,
  'Внутренний Критик' => L.fieldInnerCritic,
  'Любящий родитель' => L.fieldLovingParent,
  'Что можно сделать' => L.fieldWhatCanIDo,
  'Заметка' => L.annNote,
  'Что повторялось' => L.fieldReviewRepeated,
  'Что помогало' => L.fieldReviewHelped,
  'Что возьму в следующую неделю' => L.fieldReviewNext,
  'Что я понял за эту неделю' => L.fieldWeekNoteLearned,
  'Что беру в следующую' => L.fieldWeekNoteNext,
  'Когда появляется' => L.fieldPartWhen,
  'Что чувствует' => L.fieldPartFeels,
  'От чего защищает' => L.fieldPartProtects,
  'Что ей нужно от меня' => L.fieldPartNeeds,
  'Что откликнулось' => L.meetingAfterResonated,
  'Что хочу попробовать' => L.meetingAfterTry,
  'Что мне нужно' => L.fieldWhatINeed,
  'О чём могу попросить' => L.fieldWhatICanAskFor,
  'Чего я испугался?' => L.fieldKidAfraid,
  'Что я хочу услышать?' => L.fieldKidHear,
  'Как я позабочусь о себе?' => L.fieldKidCare,
  'Где мне нужна свобода?' => L.fieldTeenFreedom,
  'Какую границу обозначить?' => L.fieldTeenBoundary,
  'Кто на моей стороне?' => L.fieldTeenAlly,
  'Тёплые слова себе' => L.fieldLoveWords,
  'Действие на сегодня' => L.fieldLoveAction,
  'За что я себе благодарен?' => L.stepEveningQ1,
  'Где мне было трудно?' => L.stepEveningQ2,
  'Что можно исправить завтра?' => L.stepEveningQ3,
  'Что произошло' => L.fieldCriticWhat,
  'Что сказал Внутренний Критик' => L.fieldCriticSaid,
  'Что я знаю точно, без оценок' => L.fieldCriticFacts,
  'Как ответит Любящий Родитель' => L.fieldCriticParent,
  'Мой следующий шаг' => L.fieldCriticNext,
  'Что мне сейчас нужно' => L.fieldNeedNow,
  'О чём я хочу попросить' => L.fieldAskFor,
  'Кто' => L.fieldHurtWho,
  'Последствия' => L.fieldHurtConsequences,
  'Что мне было нужно' => L.fieldHurtNeeded,
  'Мои границы' => L.fieldHurtBounds,
  'Кому' => L.fieldAmendsTo,
  'Какой ущерб причинил я' => L.fieldAmendsHarm,
  'Готовность' => L.fieldAmendsReady,
  'Риски для меня и других' => L.fieldAmendsRisks,
  'Безопасный способ или отказ от контакта' => L.fieldAmendsSafe,
  'Что сделано' => L.fieldAmendsDone,
  'Результат' => L.fieldAmendsResult,
  'Псевдоним' => L.fieldPersonAlias,
  'Поколение' => L.fieldPersonGen,
  'Роль' => L.fieldPersonRole,
  'Повторяющиеся модели' => L.fieldPersonPatterns,
  'Сильные стороны' => L.fieldPersonStrengths,
  'Наблюдения' => L.fieldPersonNotes,
  'Родство' => L.fieldEdgeKin,
  'Близость, конфликт, контакт' => L.fieldEdgeContact,
  'Группа' => L.fieldGroup,
  'Как я замечаю, что мне трудно' => L.fieldSupportNotice,
  'Что помогает мне вернуться в настоящее' => L.fieldSupportGround,
  'Куда я могу перейти, чтобы быть в безопасности' => L.fieldSupportSafe,
  'Какие слова мне важно услышать' => L.fieldSupportWords,
  'Мой следующий небольшой шаг' => L.fieldSupportStep,
  'Имя или псевдоним' => L.fieldPeerName,
  'Телефон' => L.fieldPeerPhone,
  'Когда можно связаться' => L.fieldPeerWhen,
  'О чём можно попросить' => L.fieldPeerAsk,
  'Где я могу выдохнуть?' => L.parentStageQ1,
  'Что я могу изменить вокруг себя прямо сейчас?' => L.parentStageQ2,
  'Какая часть меня сейчас говорит?' => L.parentStageQ3,
  'Что она пытается защитить?' => L.parentStageQ4,
  'Что меня огорчило или напугало?' => L.parentStageQ5,
  'Что мне хотелось услышать от взрослого?' => L.parentStageQ6,
  'Какого выбора мне не хватает?' => L.parentStageQ7,
  'Как можно отстоять своё решение без нападения?' => L.parentStageQ8,
  'Какая фраза звучит во мне?' => L.parentStageQ9,
  'Как сказать то же самое с уважением к себе?' => L.parentStageQ10,
  'Что я хочу сказать себе сейчас?' => L.parentStageQ11,
  'Каким поступком я могу подтвердить эти слова?' => L.parentStageQ12,
  'На что я не готов соглашаться?' => L.parentStageQ13,
  'Моя короткая фраза для отказа' => L.parentStageQ14,
  'Что сегодня помогло?' => L.parentStageQ15,
  'Что я повторю завтра?' => L.parentStageQ16,
  'Что я заметил' => L.fieldWhatINoticed,
  'Что попробую сегодня' => L.fieldTryToday,
  _ => field,
};

/// Display name of a part; stored `parts` names stay Russian.
String partLabel(String name) => switch (name) {
  'Внутренний ребёнок' => L.partsKid,
  'Внутренний подросток' => L.partsTeen,
  'Внутренний Критик' => L.partsCritic,
  'Любящий родитель' => L.partsParent,
  _ => name,
};

/// Display title of a journal entry kind; stored titles stay Russian.
String practiceTitleLabel(String title) => switch (title) {
  'Внутренний Критик' => L.fieldInnerCritic,
  'От чувства к просьбе' => L.practiceRequestTitle,
  'Кризисная' => L.crisisTitle,
  'Как я сейчас?' => L.checkTitle,
  'Вечерний обзор' => L.stepEveningReview,
  'Внутренний ребёнок' => L.partsKid,
  'Внутренний подросток' => L.partsTeen,
  'Любящий родитель' => L.partsParent,
  'Путь любящего родителя' => L.practiceParentPathTitle,
  'Инвентаризация обид' => L.stepResentments,
  'Возмещение ущерба' => L.practiceAmendsTitle,
  'Упражнения шага 4' => L.practiceStep4ExTitle,
  'Таблицы шага 4' => L.practiceStep4TablesTitle,
  'Размышления по шагу' => L.practiceReflectionTitle,
  'Мысли о чтении' => L.practiceReadingThoughtsTitle,
  'Практики шагов' => L.practiceStepToolsTitle,
  'Диалог с частью' => L.practicePartTalkTitle,
  'Обзор недели' => L.reviewTitle,
  'Заметки с группы' => L.sourceMeetingNotes,
  'Заметка с группы' => L.entryMeetingNote,
  'Инвентаризация по тетради' => L.practiceFullInventoryTitle,
  'Безопасное место' => L.parentStageTitle1,
  'Знакомство с внутренней семьёй' => L.parentStageTitle2,
  'Утешить ребёнка' => L.parentStageTitle3,
  'Поддержать подростка' => L.parentStageTitle4,
  'Голос критика' => L.parentStageTitle5,
  'Слова и поступки родителя' => L.parentStageTitle6,
  'Мои границы' => L.parentStageTitle7,
  'Ежедневная забота' => L.parentStageTitle8,
  _ => title,
};

/// Display name of a search result group; group ids stay Russian.
String searchGroupLabel(String group) => switch (group) {
  'Записи' => L.searchGroupEntries,
  'Цитаты и заметки' => L.searchGroupQuotes,
  'Преамбулы' => L.searchGroupPreambles,
  'Книги' => L.searchGroupBooks,
  _ => group,
};

bool get _isEn => effectiveLocale().languageCode == 'en';

/// Localized title of a loving-parent journey stage (0-based); stored path
/// labels in [pathLabels] and [parentStages] stay Russian.
String parentStageTitleL(int index) => switch (index) {
  0 => L.parentStageTitle1,
  1 => L.parentStageTitle2,
  2 => L.parentStageTitle3,
  3 => L.parentStageTitle4,
  4 => L.parentStageTitle5,
  5 => L.parentStageTitle6,
  6 => L.parentStageTitle7,
  7 => L.parentStageTitle8,
  _ => pathLabels[index],
};

/// Localized [title, question 1, question 2] of each journey stage.
List<List<String>> get parentStagesL => [
  for (final (i, p) in parentStages.indexed)
    [parentStageTitleL(i), fieldLabel(p[1]), fieldLabel(p[2])],
];

/// Days count for display: «5 дней» / «5 days».
String daysText(int n) =>
    _isEn ? (n == 1 ? '1 day' : '$n days') : '$n ${daysLabel(n)}';

/// Localized month name (1–12); stored month titles stay Russian.
String monthTitle(int month) => switch (month) {
  1 => L.month1,
  2 => L.month2,
  3 => L.month3,
  4 => L.month4,
  5 => L.month5,
  6 => L.month6,
  7 => L.month7,
  8 => L.month8,
  9 => L.month9,
  10 => L.month10,
  11 => L.month11,
  12 => L.month12,
  _ => monthTitles[month - 1],
};

/// Short weekday name, Monday first (0 = Mon).
String weekdayShort(int index) => switch (index) {
  0 => L.weekdayMon,
  1 => L.weekdayTue,
  2 => L.weekdayWed,
  3 => L.weekdayThu,
  4 => L.weekdayFri,
  5 => L.weekdaySat,
  _ => L.weekdaySun,
};

/// English prepositional weekday phrases for labels like «on Wednesday at
/// 19:00»; the Russian originals stay in [meetingWeekdayIn].
const _meetingWeekdayInEn = [
  'on Monday',
  'on Tuesday',
  'on Wednesday',
  'on Thursday',
  'on Friday',
  'on Saturday',
  'on Sunday',
];

/// Prepositional weekday phrase for a meeting label (ISO weekday 1–7).
String meetingWeekdayInLabel(int weekday) =>
    _isEn ? _meetingWeekdayInEn[weekday - 1] : meetingWeekdayIn[weekday - 1];

/// Field tips for a crisis entry; RU keeps the canonical [hints] list.
List<String> get crisisHints => _isEn
    ? [
        L.crisisHint1,
        L.crisisHint2,
        L.crisisHint3,
        L.crisisHint4,
        L.crisisHint5,
        L.crisisHint6,
      ]
    : hints;

/// Feeling words offered as chips in the journal editor.
List<String> get feelingsUi => _isEn
    ? [
        L.feeling1,
        L.feeling2,
        L.feeling3,
        L.feeling4,
        L.feeling5,
        L.feeling6,
        L.feeling7,
        L.feeling8,
        L.feeling9,
        L.feeling10,
        L.feeling11,
        L.feeling12,
        L.feeling13,
        L.feeling14,
        L.feeling15,
        L.feeling16,
        L.feeling17,
        L.feeling18,
        L.feeling19,
        L.feeling20,
        L.feeling21,
        L.feeling22,
        L.feeling23,
        L.feeling24,
      ]
    : feelings;

/// Situation tag suggestions in the journal editor; stored tags are free-form.
List<String> get topicOptionsUi => _isEn
    ? [
        L.topic1,
        L.topic2,
        L.topic3,
        L.topic4,
        L.topic5,
        L.topic6,
        L.topic7,
        L.topic8,
        L.topic9,
        L.topic10,
        L.topic11,
        L.topic12,
      ]
    : topicOptions;

/// Need words offered when composing a request.
List<String> get needWords => _isEn
    ? [
        L.need1,
        L.need2,
        L.need3,
        L.need4,
        L.need5,
        L.need6,
        L.need7,
        L.need8,
        L.need9,
        L.need10,
        L.need11,
        L.need12,
      ]
    : needs;

/// Ready-made request phrases.
List<String> get requestPhrases => _isEn
    ? [L.requestPhrase1, L.requestPhrase2, L.requestPhrase3, L.requestPhrase4]
    : requests;

/// Meeting note tag suggestions; tags are free-form and stored as shown.
List<String> get meetingTagOptionsUi => _isEn
    ? [
        L.tagStep,
        L.tagTradition,
        L.tagExperience,
        L.tagFeelings,
        L.tagQuestion,
        L.tagGratitude,
        L.tagService,
        L.tagSponsor,
      ]
    : meetingTagOptions;

/// Display label of a feeling word from the wheel and the feelings list;
/// canonical words stay Russian in storage, custom words come back as typed.
String feelingWordLabel(String word) {
  if (!_isEn) {
    return word;
  }
  return switch (word) {
    'Страх' => L.feeling1,
    'Обида' => L.feeling2,
    'Беспомощность' => L.feeling3,
    'Стыд' => L.feeling4,
    'Пустота' => L.feeling5,
    'Злость' => L.feeling6,
    'Тревога' => L.feeling7,
    'Грусть' => L.feeling8,
    'Одиночество' => L.feeling9,
    'Вина' => L.feeling10,
    'Растерянность' => L.feeling11,
    'Боль' => L.feeling12,
    'Усталость' => L.feeling13,
    'Недоверие' => L.feeling14,
    'Зависть' => L.feeling15,
    'Разочарование' => L.feeling16,
    'Спокойствие' => L.feeling17,
    'Облегчение' => L.feeling18,
    'Радость' => L.feeling19,
    'Нежность' => L.feeling20,
    'Гордость' => L.feeling21,
    'Интерес' => L.feeling22,
    'Надежда' => L.feeling23,
    'Благодарность' => L.feeling24,
    'Неприязнь' => L.feelFamilyDislike,
    'Покой' => L.feelFamilyCalm,
    'Тепло' => L.feelFamilyWarmth,
    'Настороженность' => L.feelW1,
    'Беспокойство' => L.feelW2,
    'Испуг' => L.feelW3,
    'Ужас' => L.feelW4,
    'Паника' => L.feelW5,
    'Недовольство' => L.feelW6,
    'Досада' => L.feelW7,
    'Раздражение' => L.feelW8,
    'Возмущение' => L.feelW9,
    'Гнев' => L.feelW10,
    'Ярость' => L.feelW11,
    'Сожаление' => L.feelW12,
    'Печаль' => L.feelW13,
    'Тоска' => L.feelW14,
    'Горе' => L.feelW15,
    'Неловкость' => L.feelW16,
    'Смущение' => L.feelW17,
    'Замешательство' => L.feelW18,
    'Уязвимость' => L.feelW19,
    'Раскаяние' => L.feelW20,
    'Унижение' => L.feelW21,
    'Стыд за себя' => L.feelW22,
    'Скованность' => L.feelW23,
    'Сомнение' => L.feelW24,
    'Отстранённость' => L.feelW25,
    'Раздосадованность' => L.feelW26,
    'Отторжение' => L.feelW27,
    'Брезгливость' => L.feelW28,
    'Отвращение' => L.feelW29,
    'Умиротворение' => L.feelW30,
    'Расслабленность' => L.feelW31,
    'Безопасность' => L.feelW32,
    'Уверенность' => L.feelW33,
    'Принятие' => L.feelW34,
    'Безмятежность' => L.feelW35,
    'Симпатия' => L.feelW36,
    'Доверие' => L.feelW37,
    'Сочувствие' => L.feelW38,
    'Близость' => L.feelW39,
    'Признательность' => L.feelW40,
    'Любовь' => L.feelW41,
    'Удовольствие' => L.feelW42,
    'Воодушевление' => L.feelW43,
    'Вдохновение' => L.feelW44,
    'Восторг' => L.feelW45,
    'Ликование' => L.feelW46,
    'Оцепенение' => L.feelX1,
    'Опустошённость' => L.feelX2,
    'Не знаю, что чувствую' => L.feelX3,
    _ => word,
  };
}

/// Display label of a situation tag picked in the journal editor; canonical
/// tags stay Russian in storage, custom tags come back as typed.
String topicLabel(String word) {
  if (!_isEn) {
    return word;
  }
  final lower = word.toLowerCase();
  final i = topicOptions.indexWhere((t) => t.toLowerCase() == lower);
  return i < 0 ? word : topicOptionsUi[i];
}

/// Display title of a built-in group text; stored ids and the Russian ACA
/// text bodies stay unchanged.
String groupTitleLabel(String id) => switch (id) {
  '12steps' => L.kitTwelveSteps,
  '12traditions' => L.grTraditions,
  'promises' => L.grPromises,
  'the_solution' => L.grSolution,
  'laundry_list' => L.kitTraits,
  'flip-side-luandry-list' => L.grFlipLaundry,
  'other-list' => L.grOtherList,
  'flip-side-other-list' => L.grFlipOther,
  'the_problem' => L.acaProblemTitle,
  'aca-serenity-prayer' => L.acaSerenityTitle,
  'sample-meeting-format' => L.grFormat,
  _ => L.grPairs,
};

/// The composed request sentence for display; storage keeps the fields.
String composeRequestText(Map data) {
  final f = (data[requestFields[0]] ?? '').toString().trim();
  final n = (data[requestFields[1]] ?? '').toString().trim();
  final r = (data[requestFields[2]] ?? '').toString().trim();
  return [
    if (f.isNotEmpty) _isEn ? L.requestTextFeel(f) : 'Сейчас я чувствую: $f.',
    if (n.isNotEmpty) _isEn ? L.requestTextNeed(n) : 'Мне важно: $n.',
    if (r.isNotEmpty) r,
  ].join(' ');
}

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
  _ => id,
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

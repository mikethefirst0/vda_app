part of 'main.dart';

Map<String, (int, String, List<String>)> get stepExercises => {
  'limits': (
    1,
    L.kitLimitsTitle,
    [L.kitLimitsQ1, L.kitLimitsQ2, L.kitLimitsQ3, L.kitLimitsQ4],
  ),
  'support': (
    2,
    L.kitSupportTitle,
    [L.kitSupportQ1, L.kitSupportQ2, L.kitSupportQ3],
  ),
  'choice': (
    3,
    L.kitChoiceTitle,
    [L.kitChoiceQ1, L.kitChoiceQ2, L.kitChoiceQ3],
  ),
  'fear': (
    4,
    L.kitFearTitle,
    [L.kitFearQ1, L.kitFearQ2, L.kitFearQ3, L.fieldMyFeelings, L.kitFearQ4],
  ),
  'share': (
    5,
    L.kitShareTitle,
    [L.kitShareQ1, L.kitShareQ2, L.kitShareQ3, L.kitShareQ4],
  ),
  'patterns': (
    6,
    L.kitPatternsTitle,
    [L.kitPatternsQ1, L.kitPatternsQ2, L.kitPatternsQ3, L.kitPatternsQ4],
  ),
  'request': (
    7,
    L.kitRequestTitle,
    [L.kitRequestQ1, L.kitRequestQ2, L.kitRequestQ3],
  ),
  'ready': (
    8,
    L.kitReadyTitle,
    [L.kitReadyQ1, L.kitReadyQ2, L.kitReadyQ3, L.kitReadyQ4],
  ),
  'safe': (
    9,
    L.kitSafeTitle,
    [L.kitSafeQ1, L.kitSafeQ2, L.kitSafeQ3, L.kitSafeQ4],
  ),
  'pause': (
    10,
    L.kitPauseTitle,
    [L.kitPauseQ1, L.fieldMyFeelings, L.kitPauseQ3, L.kitPauseQ4, L.kitPauseQ5],
  ),
  'review': (
    10,
    L.kitReviewTitle,
    [
      L.kitReviewQ1,
      L.fieldMyFeelings,
      L.kitReviewQ3,
      L.kitReviewQ4,
      L.kitReviewQ5,
      L.kitReviewQ6,
      L.kitReviewQ7,
    ],
  ),
  'thanks': (
    10,
    L.kitThanksTitle,
    [L.kitThanksQ1, L.kitThanksQ2, L.kitThanksQ3],
  ),
  'morning': (
    11,
    L.kitMorningTitle,
    [L.kitMorningQ1, L.kitMorningQ2, L.kitMorningQ3],
  ),
  'card': (
    11,
    L.kitCardTitle,
    [L.kitCardQ1, L.kitCardQ2, L.kitCardQ3],
  ),
  'story': (
    12,
    L.kitStoryTitle,
    [L.kitStoryQ1, L.kitStoryQ2, L.kitStoryQ3, L.kitStoryQ4, L.kitStoryQ5],
  ),
  'service': (
    12,
    L.kitServiceTitle,
    [L.kitServiceQ1, L.kitServiceQ2, L.kitServiceQ3, L.kitServiceQ4, L.kitServiceQ5],
  ),
  'principle': (
    12,
    L.kitPrincipleTitle,
    [L.kitPrincipleQ1, L.kitPrincipleQ2, L.kitPrincipleQ3, L.kitPrincipleQ4],
  ),
};

List<(int, int, String)> sourceSections(String pattern) {
  final result = <(int, int, String)>[];
  final seen = <String>{};
  final re = RegExp(pattern, caseSensitive: false);
  for (final slot in [1, 0]) {
    final chapters = v.get('book:$slot')?['chapters'] as List? ?? [];
    for (final (i, ch) in chapters.indexed) {
      final title = ch['title']
          .toString()
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
      if (re.hasMatch(title) && seen.add(title.toLowerCase())) {
        result.add((slot, i, title));
      }
    }
  }
  return result;
}

Widget sourceSection((int, int, String) entry) => tile(
  entry.$3,
  () => readBook(entry.$1, entry.$2),
  sub: bookSlotLabel(entry.$1),
  icon: Icons.menu_book_outlined,
);

void prayers() {
  final texts = sourceSections(r'^Молитва (Третьего|Пятого|Седьмого) Шага');
  final meditations = sourceSections(
    r'^(Утверждения.медитации|Медитативное упражнение|Медитация и анализ мотивов|Только сегодня$)',
  );
  page(
    L.prayersTitle,
    () => list([
      tile(
        L.prayersSerenity,
        () => openGroup('aca-serenity-prayer'),
        sub: L.prayersSerenitySub,
      ),
      if (texts.isNotEmpty) ...[
        head(L.prayersStepsHead),
        for (final e in texts) sourceSection(e),
      ] else
        Text(L.prayersLoadNote),
      head(L.prayersSilenceHead),
      tile(L.homeBlockQuiet, quiet),
      for (final e in meditations) sourceSection(e),
    ]),
  );
}

void startExercise(String key) {
  final e = stepExercises[key]!;
  journal('tool:$key', '${e.$1} • ${e.$2}', e.$3);
}

void fullInventory() {
  final b = v.get('book:1');
  final questions = [
    for (final q in b?['tasks'] ?? [])
      if (q['step'] == 10) q['text'].toString(),
  ];
  if (questions.isEmpty) {
    startExercise('review');
    return;
  }
  journal('tool:full', L.inventoryTitle, questions);
}

void stepKit(int n) {
  final sources = n == 12
      ? sourceSections(
          r'^(Основная мысль Двенадцатого Шага|Служение . это любовь|Двенадцатый Шаг . это начало|Отдавать то, что получили)',
        )
      : <(int, int, String)>[];
  page(
    L.kitPageTitle(n),
    () => list([
      Text(
        readings['12steps']![n - 1],
        style: TextStyle(fontSize: typeSize, height: leading),
      ),
      if (n == 12) ...[
        head(L.kit12ShareHead),
        Text(L.kit12ShareText),
        head(L.kit12GroupHead),
        Text(L.kit12GroupText),
        head(L.kit12BoundsHead),
        Text(L.kit12BoundsText),
      ],
      if (n == 9) Text(L.kit9Note),
      head(L.kitPracticesHead),
      for (final e in stepExercises.entries)
        if (e.value.$1 == n)
          tile(
            e.value.$2,
            () => startExercise(e.key),
            icon: Icons.edit_outlined,
          ),
      if (n == 1 || n == 4) tile(L.stepFamilyTree, family),
      if (n == 4) ...[
        tile(L.stepResentments, inventory),
        if (v.get('book:1')?['tasks'] != null)
          tile(L.kitWorkbookTables, workbookForms),
      ],
      if (n == 6 || n == 7)
        tile(L.kitTraits, () => traitHub()),
      if (n == 8 || n == 9) tile(L.kitAmendsList, amends),
      if (n == 10 && hasInventory)
        tile(L.kitWorkbookQuestions, fullInventory),
      if ([3, 5, 7, 11].contains(n)) tile(L.prayersTitle, prayers),
      if (n == 11) tile(L.homeBlockQuiet, quiet),
      if (n == 12)
        tile(
          L.kitMeetingFormat,
          () => openGroup('sample-meeting-format'),
        ),
      head(L.kitReadingHead),
      for (final e in sources) sourceSection(e),
      for (final slot in [1, 0])
        if (v.get('book:$slot')?['steps']?['$n'] != null)
          tile(
            L.kitBookStep(bookSlotLabel(slot), n),
            () => readBook(slot, v.get('book:$slot')['steps']['$n']),
          ),
      tile(L.kitTwelveSteps, () => openGroup('12steps', start: n - 1)),
    ]),
  );
}

bool get hasInventory =>
    (v.get('book:1')?['tasks'] as List? ?? []).any((q) => q['step'] == 10);
void allKits() => page(
  L.kitsTitle,
  () => list([
    for (int n = 1; n <= 12; n++)
      tile(
        L.unitStep(n),
        () => stepKit(n),
        sub: stepExercises.values
            .where((e) => e.$1 == n)
            .map((e) => e.$2)
            .join(' • '),
      ),
  ]),
);

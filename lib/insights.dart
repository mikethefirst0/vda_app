part of 'main.dart';

String entryTitle(String id) {
  final p = id.split(':');
  if (p.first == 'tool') {
    return stepExercises[p[1]]?.$2 ?? 'Инвентаризация по тетради';
  }
  if (p.first == 'meeting') {
    return 'Заметка с группы';
  }
  if (p.first == 'parent') {
    final n = int.tryParse(p[1]);
    if (n != null && n >= 0 && n < parentStages.length) {
      return pathLabels[n];
    }
  }
  return practiceNames[p.first]!;
}

/// Display title of a journal entry in the current UI language.
String entryTitleLabel(String id) {
  final p = id.split(':');
  if (p.first == 'tool') {
    return stepExercises[p[1]]?.$2 ?? L.practiceFullInventoryTitle;
  }
  if (p.first == 'meeting') {
    return L.entryMeetingNote;
  }
  if (p.first == 'parent') {
    final n = int.tryParse(p[1]);
    if (n != null && n >= 0 && n < parentStages.length) {
      return practiceTitleLabel(pathLabels[n]);
    }
  }
  return practiceTitleLabel(entryTitle(id));
}

void reopenEntry(String id) {
  final p = id.split(':'), kind = p.first;
  if (kind == 'meeting') {
    editMeetingNote(id);
    return;
  }
  final stage = kind == 'parent' ? int.tryParse(p[1]) : null;
  final data = v.get(id) as Map;
  final fields = <String>{
    if (kind == 'tool') ...?stepExercises[p[1]]?.$3,
    if (kind == 'tool' && p[1] == 'full')
      for (final q in v.get('book:1')?['tasks'] ?? [])
        if (q['step'] == 10) q['text'].toString(),
    ...?practiceFields[kind],
    if (stage != null && stage >= 0 && stage < parentStages.length)
      ...parentStages[stage].skip(1),
    for (final e in data.entries)
      if (e.value is String && !e.key.toString().startsWith('_'))
        e.key.toString(),
  }.toList();
  edit(
    id,
    entryTitleLabel(id),
    fields,
    request: kind == 'request',
    tips: kind == 'cr' && fields.length == crisis.length ? crisisHints : null,
  );
}

const topicOptions = [
  'Критика',
  'Конфликт',
  'Отказ',
  'Одиночество',
  'Спешка',
  'Усталость',
  'Границы',
  'Неопределённость',
  'Работа',
  'Семья',
  'Отношения',
  'Деньги',
];
const monthTitles = [
  'Январь',
  'Февраль',
  'Март',
  'Апрель',
  'Май',
  'Июнь',
  'Июль',
  'Август',
  'Сентябрь',
  'Октябрь',
  'Ноябрь',
  'Декабрь',
];
const criticFields = [
  'Что произошло',
  'Что сказал Внутренний Критик',
  'Мои чувства',
  'Что я знаю точно, без оценок',
  'Как ответит Любящий Родитель',
  'Мой следующий шаг',
];
void critic() => journal('critic', L.fieldInnerCritic, criticFields);
List<String> journalIds() => v
    .ids('')
    .where(
      (id) =>
          practiceNames.containsKey(id.split(':').first) && v.get(id) is Map,
    )
    .toList();
DateTime entryDay(String id) {
  final t = int.tryParse(id.split(':').last);
  final created = t != null && t > 100000000000000 && t < 9000000000000000
      ? t
      : v.rows[id]['t'] as int;
  return DateUtils.dateOnly(DateTime.fromMicrosecondsSinceEpoch(created));
}

Iterable<String> moods(String id) {
  final value = (v.get(id)?['Мои чувства'] ?? '').toString();
  final seen = <String>{};
  return value
      .split(RegExp(r'[,;\n]'))
      .map((x) => x.trim())
      .where((x) => x.isNotEmpty && x.length < 60 && seen.add(x.toLowerCase()));
}

Set<String> topics(String id) => Set<String>.from(v.get(id)?['_topics'] ?? []);
List<MapEntry<String, List<String>>> ranked(
  Iterable<String> ids,
  Iterable<String> Function(String) read, {
  bool keepCase = false,
}) {
  final result = <String, List<String>>{};
  for (final id in ids) {
    final words = read(id).map((s) => s.trim()).where((s) => s.isNotEmpty);
    // Free-form words merge case-insensitively and are shown capitalised;
    // ready-made titles keep their exact spelling.
    final terms = keepCase
        ? words.toSet()
        : words.map((s) => s.toLowerCase()).toSet();
    for (final term in terms) {
      final label = keepCase
          ? term
          : term.substring(0, 1).toUpperCase() + term.substring(1);
      (result[label] ??= []).add(id);
    }
  }
  return result.entries.toList()..sort((a, b) {
    final diff = b.value.length.compareTo(a.value.length);
    return diff == 0 ? a.key.compareTo(b.key) : diff;
  });
}

void openCalendar() => page(L.calendarTitle, () => EmotionCalendar());

class EmotionCalendar extends StatefulWidget {
  const EmotionCalendar({super.key});
  @override
  State<EmotionCalendar> createState() => _EmotionCalendarState();
}

class _EmotionCalendarState extends State<EmotionCalendar> {
  DateTime selected = DateUtils.dateOnly(DateTime.now());
  bool report = false;
  void shift(int diff) => setState(() {
    final next = DateTime(selected.year, selected.month + diff);
    selected = DateUtils.isSameMonth(next, DateTime.now())
        ? DateUtils.dateOnly(DateTime.now())
        : next;
  });
  Widget record(String id) => Card(
    child: ListTile(
      title: Text(entryTitleLabel(id)),
      subtitle: Text(
        [
          dayNumber(entryDay(id)),
          if (moods(id).isNotEmpty)
            moods(id).map(feelingWordLabel).join(', ')
          else
            preview(id),
        ].join(' • '),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      onTap: () => reopenEntry(id),
    ),
  );
  Widget ranking(
    String title,
    List<String> ids,
    Iterable<String> Function(String) read,
    String empty, {
    String Function(String)? label,
  }) {
    final rows = ranked(ids, read);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        head(title),
        if (rows.isEmpty) Text(empty),
        for (final row in rows)
          Card(
            child: ExpansionTile(
              title: Text(label?.call(row.key) ?? row.key),
              subtitle: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: LinearProgressIndicator(
                  value: row.value.length / ids.length,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              trailing: Text(L.calendarCountOf(row.value.length, ids.length)),
              children: [for (final id in row.value) record(id)],
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final today = DateUtils.dateOnly(DateTime.now());
    final first = DateTime(selected.year, selected.month);
    final length = DateUtils.getDaysInMonth(selected.year, selected.month);
    final ids = journalIds()
        .where((id) => DateUtils.isSameMonth(entryDay(id), selected))
        .toList();
    final days = <int, List<String>>{};
    for (final id in ids) {
      (days[entryDay(id).day] ??= []).add(id);
    }
    final scheme = Theme.of(context).colorScheme;
    Widget cell(int day) {
      final date = DateTime(first.year, first.month, day);
      final here = selected.day == day;
      final entries = days[day] ?? [];
      final colors = <Color>{};
      for (final id in entries) {
        for (final value in moods(id)) {
          final n = feelingFamilies.entries.toList().indexWhere(
            (e) =>
                e.key.toLowerCase() == value.toLowerCase() ||
                e.value.any((x) => x.toLowerCase() == value.toLowerCase()),
          );
          if (n >= 0) {
            colors.add(Color(petalColors[n]));
          }
        }
      }
      if (colors.isEmpty && entries.isNotEmpty) {
        colors.add(here ? scheme.onPrimary : scheme.primary);
      }
      return Semantics(
        label: L.calendarDaySemantics(dateText(date), entries.length),
        selected: here,
        child: InkWell(
          key: ValueKey('calendar-$day'),
          borderRadius: BorderRadius.circular(14),
          onTap: date.isAfter(today)
              ? null
              : () => setState(() => selected = date),
          child: AnimatedContainer(
            duration: transition,
            margin: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: here
                  ? scheme.primary
                  : entries.isNotEmpty
                  ? scheme.surfaceContainerHighest
                  : null,
              border: date == today ? Border.all(color: scheme.primary) : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$day',
                  style: TextStyle(
                    fontWeight: entries.isEmpty
                        ? FontWeight.normal
                        : FontWeight.bold,
                    color: here
                        ? scheme.onPrimary
                        : date.isAfter(today)
                        ? scheme.outline
                        : null,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (final color in colors.take(3))
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 1),
                        height: 6,
                        width: 6,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: color,
                          border: Border.all(color: scheme.outline, width: .5),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    }

    final selectedIds = days[selected.day] ?? [];
    return list([
      Row(
        children: [
          IconButton(
            tooltip: L.calendarPrevMonth,
            onPressed: () => shift(-1),
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(
            child: Text(
              '${monthTitle(first.month)} ${first.year}',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          IconButton(
            tooltip: L.calendarNextMonth,
            onPressed: DateUtils.isSameMonth(selected, today)
                ? null
                : () => shift(1),
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
      Center(
        child: SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: false, label: Text(L.quickCalendar)),
            ButtonSegment(value: true, label: Text(L.calendarReport)),
          ],
          selected: {report},
          onSelectionChanged: (s) => setState(() => report = s.first),
        ),
      ),
      const SizedBox(height: 12),
      if (!report) ...[
        Row(
          children: [
            for (var w = 0; w < 7; w++)
              Expanded(child: Center(child: Text(weekdayShort(w)))),
          ],
        ),
        for (int i = 0; i < first.weekday - 1 + length; i += 7)
          SizedBox(
            height: 52,
            child: Row(
              children: [
                for (int j = 0; j < 7; j++)
                  Expanded(
                    child:
                        i + j < first.weekday - 1 ||
                            i + j >= first.weekday - 1 + length
                        ? const SizedBox()
                        : cell(i + j - first.weekday + 2),
                  ),
              ],
            ),
          ),
        ExpansionTile(
          title: Text(L.calendarDotsTitle),
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 6,
              children: [
                for (final (i, name) in feelingFamilies.keys.indexed)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 5,
                        backgroundColor: Color(petalColors[i]),
                      ),
                      const SizedBox(width: 4),
                      Text(feelingWordLabel(name)),
                    ],
                  ),
              ],
            ),
            Text(L.calendarDotsNote),
          ],
        ),
        Row(
          children: [
            Expanded(child: head(dateText(selected))),
            TextButton(
              onPressed: () => setState(() => selected = today),
              child: Text(L.calendarToday),
            ),
          ],
        ),
        if (selectedIds.isEmpty) Text(L.calendarDayEmpty),
        for (final id in selectedIds) record(id),
        if (selected == today)
          FilledButton.icon(
            onPressed: () =>
                journal('check', L.checkTitle, practiceFields['check']!),
            icon: const Icon(Icons.add),
            label: Text(L.calendarMarkFeelings),
          ),
      ] else ...[
        head(L.calendarStats(ids.length, days.length)),
        Text(L.calendarReportNote),
        ranking(
          L.calendarSituations,
          ids,
          topics,
          L.calendarSituationsEmpty,
          label: topicLabel,
        ),
        ranking(
          L.reviewFeelings,
          ids,
          moods,
          L.calendarFeelingsEmpty,
          label: feelingWordLabel,
        ),
      ],
    ]);
  }
}

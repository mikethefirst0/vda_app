part of 'main.dart';

const reviewFields = [
  'Что повторялось',
  'Что помогало',
  'Что возьму в следующую неделю',
];
List<String> get weekdays => [
  L.weekdayMon,
  L.weekdayTue,
  L.weekdayWed,
  L.weekdayThu,
  L.weekdayFri,
  L.weekdaySat,
  L.weekdaySun,
];

DateTime weekStart(DateTime day) =>
    DateUtils.dateOnly(day).subtract(Duration(days: day.weekday - 1));

String weekLabel(DateTime start) {
  final end = DateUtils.addDaysToDate(start, 6);
  return start.month == end.month
      ? '${start.day}–${dateText(end)}'
      : '${dateText(start)} – ${dateText(end)}';
}

/// Сводка недели: только подсчёты по своим записям, без оценок и выводов.
class WeekStats {
  WeekStats(this.start) {
    final end = DateUtils.addDaysToDate(start, 7);
    bool inside(DateTime d) => !d.isBefore(start) && d.isBefore(end);
    for (final id in journalIds()) {
      if (id.startsWith('review:') || !answered(v.get(id))) {
        continue;
      }
      final day = entryDay(id);
      if (inside(day)) {
        entries.add(id);
        perDay[(day.difference(start).inHours / 24).round().clamp(0, 6)]++;
      }
    }
    for (final id in v.ids('a:')) {
      final t = DateTime.fromMicrosecondsSinceEpoch(v.rows[id]['t'] as int);
      if (inside(t) && answered(v.get(id))) {
        answers++;
      }
    }
    for (final id in v.ids('weeknote:')) {
      final t = DateTime.fromMicrosecondsSinceEpoch(v.rows[id]['t'] as int);
      if (inside(t) && answered(v.get(id))) {
        notes.add(id);
      }
    }
  }
  final DateTime start;
  final entries = <String>[];
  final perDay = List<int>.filled(7, 0);
  final notes = <String>[];
  int answers = 0;
  int get activeDays => perDay.where((n) => n > 0).length;
  List<MapEntry<String, List<String>>> get feelings => ranked(entries, moods);
  List<MapEntry<String, List<String>>> get themes => ranked(entries, topics);
  List<MapEntry<String, List<String>>> get kinds =>
      ranked(entries, (id) => [entryTitleLabel(id)], keepCase: true);
  bool get empty => entries.isEmpty && answers == 0 && notes.isEmpty;
}

void weekReview() => page(L.reviewTitle, () => const WeekReview());

class WeekReview extends StatefulWidget {
  const WeekReview({super.key});
  @override
  State<WeekReview> createState() => _WeekReviewState();
}

class _WeekReviewState extends State<WeekReview> {
  DateTime start = weekStart(DateTime.now());
  @override
  Widget build(BuildContext context) {
    final stats = WeekStats(start);
    final scheme = Theme.of(context).colorScheme;
    final peak = stats.perDay.fold<int>(1, math.max);
    final current = start == weekStart(DateTime.now());
    final record = 'review:${start.microsecondsSinceEpoch}';
    Widget chips(
      List<MapEntry<String, List<String>>> items, {
      String Function(String)? label,
    }) => Wrap(
      spacing: 6,
      runSpacing: 2,
      children: [
        for (final e in items.take(8))
          Chip(
            visualDensity: VisualDensity.compact,
            label: Text('${label?.call(e.key) ?? e.key} • ${e.value.length}'),
          ),
      ],
    );
    return list([
      Row(
        children: [
          IconButton(
            tooltip: L.reviewPrev,
            onPressed: () =>
                setState(() => start = DateUtils.addDaysToDate(start, -7)),
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(
            child: Text(
              weekLabel(start),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
          ),
          IconButton(
            tooltip: L.reviewNext,
            onPressed: current
                ? null
                : () =>
                      setState(() => start = DateUtils.addDaysToDate(start, 7)),
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
      if (stats.empty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(L.reviewEmpty),
        )
      else ...[
        Text(
          L.reviewSummary(
            stats.entries.length,
            stats.activeDays,
            stats.answers,
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 96,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final (i, n) in stats.perDay.indexed)
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        n == 0 ? '' : '$n',
                        style: const TextStyle(fontSize: 12),
                      ),
                      Container(
                        height: 6 + 46 * n / peak,
                        margin: const EdgeInsets.symmetric(horizontal: 7),
                        decoration: BoxDecoration(
                          color: n == 0
                              ? scheme.surfaceContainerHighest
                              : scheme.primary,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(weekdays[i], style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        if (stats.feelings.isNotEmpty) ...[
          head(L.reviewFeelings),
          chips(stats.feelings, label: feelingWordLabel),
        ],
        if (stats.themes.isNotEmpty) ...[
          head(L.reviewThemes),
          chips(stats.themes, label: topicLabel),
        ],
        if (stats.kinds.isNotEmpty) ...[
          head(L.titlePractices),
          chips(stats.kinds),
        ],
        if (stats.notes.isNotEmpty) ...[
          head(L.reviewNotes),
          for (final id in stats.notes)
            for (final e in (v.get(id) as Map).entries)
              if (e.value is String && e.value.trim().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text('${fieldLabel(e.key)}: ${e.value}'),
                ),
        ],
      ],
      const SizedBox(height: 8),
      tile(
        L.reviewTile,
        () => edit(
          record,
          '${L.reviewTitle} • ${weekLabel(start)}',
          reviewFields,
        ),
        sub: answered(v.get(record))
            ? preview(record)
            : reviewFields.map(fieldLabel).join(' • '),
        icon: Icons.edit_note,
      ),
      tile(L.reviewCalendar, openCalendar, icon: Icons.calendar_month_outlined),
      Text(L.reviewFooter),
    ]);
  }
}

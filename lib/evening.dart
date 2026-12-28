part of 'main.dart';

// Gentle evening summary («Итог дня»): an opt-in home card that closes the
// day with the user's own words — feelings noted today, their tags and one
// favorite quote. No scores, streaks or guilt. Design notes and tone rules:
// docs/design/evening-summary.md.

const eveningHourDefault = 19;

/// Hours offered on the «Итог дня» settings page.
const eveningHours = [16, 17, 18, 19, 20, 21, 22, 23];

/// How many previous days «Прошлые итоги» looks back through.
const eveningHistoryDays = 14;

int _dayIndex(DateTime d) =>
    DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/
    Duration.millisecondsPerDay;

/// Hour after which the card appears (`_evening_hour`, device-only).
int eveningHour() {
  final saved = v.get('_evening_hour');
  return saved is int && saved >= 0 && saved <= 23 ? saved : eveningHourDefault;
}

String eveningHourLabel(int hour) => '${hour.toString().padLeft(2, '0')}:00';

/// Summary of one day, built only from what the user already recorded:
/// journal entries of [day], their «Мои чувства» fields and `_topics` tags,
/// plus one favorite quote picked deterministically by date.
class DaySummary {
  const DaySummary({
    required this.entries,
    required this.feelings,
    required this.topics,
    required this.quote,
  });

  final int entries;
  final List<String> feelings;
  final List<String> topics;
  final String? quote;

  bool get empty => entries == 0;
}

bool _hasEveningContent(Map data) =>
    data.values.whereType<String>().any((x) => x.trim().isNotEmpty) ||
    (data['_topics'] is List &&
        (data['_topics'] as List).any(
          (t) => t is String && t.trim().isNotEmpty,
        ));

int _entryStamp(String id) {
  final t = int.tryParse(id.split(':').last);
  return t != null && t > 100000000000000 && t < 9000000000000000
      ? t
      : v.rows[id]['t'] as int;
}

DaySummary daySummary(DateTime day) {
  final date = DateUtils.dateOnly(day);
  var entries = 0;
  final feelings = <String>[];
  final seen = <String>{};
  final tags = <String>{};
  // Chronological order: feelings read the way the user's day unfolded.
  final ids = journalIds().where((id) => entryDay(id) == date).toList()
    ..sort((a, b) => _entryStamp(a).compareTo(_entryStamp(b)));
  for (final id in ids) {
    final data = v.get(id);
    // Corrupted or empty records are skipped instead of breaking the card.
    if (data is! Map || !_hasEveningContent(data)) {
      continue;
    }
    entries++;
    for (final m in moods(id)) {
      if (seen.add(m.toLowerCase())) {
        feelings.add(m);
      }
    }
    final rawTags = data['_topics'];
    if (rawTags is List) {
      for (final tag in rawTags) {
        if (tag is String && tag.trim().isNotEmpty) {
          tags.add(tag.trim());
        }
      }
    }
  }
  final sortedTags = tags.toList()..sort();
  return DaySummary(
    entries: entries,
    feelings: feelings,
    topics: sortedTags,
    quote: eveningQuote(date),
  );
}

/// One favorite quote per day. The favorites are sorted first, so the choice
/// stays the same while the list of favorites is unchanged.
String? eveningQuote(DateTime day) {
  final favorites = v.ids('favorite:')..sort();
  if (favorites.isEmpty) {
    return null;
  }
  final dayIndex = _dayIndex(day);
  // Start at the day's slot and walk forward so broken or empty favorites are
  // skipped instead of hiding a valid quote.
  for (var i = 0; i < favorites.length; i++) {
    final item = v.get(favorites[(dayIndex + i) % favorites.length]);
    if (item is! Map) {
      continue;
    }
    final text = item['preview'];
    if (text is String && text.trim().isNotEmpty) {
      return text.trim();
    }
  }
  return null;
}

/// Previous days with something to look back on, newest first, within
/// [days] days before [today]. Summaries are rebuilt from the encrypted
/// journal, so the history adds no storage and stays on this device.
List<DateTime> eveningHistory(DateTime today, {int days = eveningHistoryDays}) {
  final end = _dayIndex(today);
  final dates = <DateTime>{};
  for (final id in journalIds()) {
    final data = v.get(id);
    if (data is! Map || !_hasEveningContent(data)) {
      continue;
    }
    final day = entryDay(id);
    final age = end - _dayIndex(day);
    if (age >= 1 && age <= days) {
      dates.add(day);
    }
  }
  return dates.toList()..sort((a, b) => b.compareTo(a));
}

/// Day heading for «Прошлые итоги»: adds the year when the day is not in
/// [today]'s year (for example, the first days of January).
String eveningDayLabel(DateTime day, DateTime today) {
  final label = dateLabel(day);
  return day.year == today.year ? label : '$label ${day.year}';
}

bool showEvening(DateTime now) =>
    now.hour >= eveningHour() && v.get('_evening_seen') != dayNumber(now);

/// Whether the «Итог дня» block is on the home screen: the saved `_home`
/// order or the current preset (`homeDefault` / `newcomerHome`). The block is
/// opt-in for «Я в программе», so this is the single source of truth for the
/// settings switch and the home builder.
bool eveningOnHome() => homeOrder().contains('evening');

/// Hides the card for the rest of [now]'s day (`_evening_seen`).
void hideEvening(DateTime now) => pref('_evening_seen', dayNumber(now));

Widget _eveningLink(IconData icon, String label, VoidCallback tap) =>
    TextButton.icon(
      style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
      onPressed: tap,
      icon: Icon(icon, size: 18),
      label: Text(label),
    );

void eveningSettings() => page('Итог дня', () {
  final onHome = eveningOnHome();
  return list([
    head('Когда показывать'),
    SwitchListTile(
      key: const ValueKey('evening-home'),
      contentPadding: EdgeInsets.zero,
      title: const Text('Показывать на главной'),
      value: onHome,
      onChanged: (on) => setHomeBlock('evening', on),
    ),
    Text(
      onHome
          ? 'Карточка появляется на главной после выбранного часа, пока вы её не скроете. Днём её не видно.'
          : 'Сейчас карточка на главной выключена. Включите переключатель выше — и она будет появляться после выбранного часа.',
    ),
    const SizedBox(height: 8),
    Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final h in eveningHours)
          ChoiceChip(
            label: Text(eveningHourLabel(h)),
            selected: eveningHour() == h,
            onSelected: (_) => pref('_evening_hour', h),
          ),
      ],
    ),
    const SizedBox(height: 8),
    Text(
      'Сейчас: после ${eveningHourLabel(eveningHour())}. Настройка действует только на этом устройстве.',
    ),
    Align(
      alignment: Alignment.centerLeft,
      child: Wrap(
        spacing: 4,
        runSpacing: 0,
        children: [
          _eveningLink(Icons.history, 'Прошлые итоги', eveningHistoryPage),
          _eveningLink(
            Icons.notifications_none,
            'Настроить напоминание',
            reminders,
          ),
        ],
      ),
    ),
  ]);
});

/// Focused page opened from the «Итог дня» reminder prompt. Shows the same
/// summary regardless of the evening hour or whether the home block is on.
void eveningPage() => page(
  'Итог дня',
  () => list([
    EveningCard(summary: daySummary(DateTime.now()), showHeader: false),
    const SizedBox(height: 8),
    Align(
      alignment: Alignment.centerLeft,
      child: Wrap(
        spacing: 4,
        runSpacing: 0,
        children: [
          _eveningLink(Icons.history, 'Прошлые итоги', eveningHistoryPage),
          _eveningLink(
            Icons.schedule_outlined,
            'Когда показывать на главной',
            eveningSettings,
          ),
        ],
      ),
    ),
  ]),
);

/// «Прошлые итоги»: one gentle card per previous day that has journal
/// entries. Nothing is saved separately — every card is rebuilt from the
/// encrypted journal, so the page works offline and leaves no new data.
void eveningHistoryPage() => page('Прошлые итоги', () {
  final today = DateTime.now();
  final days = eveningHistory(today);
  if (days.isEmpty) {
    return list([
      head('Пока пусто'),
      const Text(
        'Здесь появятся итоги прошлых дней, когда в них будут записи.',
      ),
    ]);
  }
  return list([
    const Text(
      'Итоги собираются из ваших записей за день. Их можно перечитать в любой момент.',
    ),
    for (final day in days) ...[
      Semantics(header: true, child: head(eveningDayLabel(day, today))),
      EveningCard(summary: daySummary(day), showHeader: false, past: true),
    ],
  ]);
});

/// Home block «Итог дня». Renders nothing before the evening hour or after
/// «Скрыть до завтра», so it never takes space when it is not wanted.
class EveningSummary extends StatefulWidget {
  const EveningSummary({super.key});
  @override
  State<EveningSummary> createState() => _EveningSummaryState();
}

class _EveningSummaryState extends State<EveningSummary>
    with WidgetsBindingObserver {
  Timer? timer;
  bool? _shown;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Rebuild only when the evening hour arrives while the home screen is open.
    timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted && showEvening(DateTime.now()) != _shown) {
        setState(() {});
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _hide() {
    // pref() saves `_evening_seen` and notifies the vault; setState also
    // covers the case where the card is shown outside the app's listener.
    setState(() => hideEvening(DateTime.now()));
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final visible = showEvening(now);
    _shown = visible;
    if (!visible) {
      return const SizedBox.shrink();
    }
    return EveningCard(summary: daySummary(now), onHide: _hide);
  }
}

/// Visual card with the day's summary. Shared by the home block, the
/// reminder destination page and «Прошлые итоги». [onHide] adds «Скрыть до
/// завтра», [showHeader] the «Итог дня» heading (the other pages have it in
/// their AppBar). [past] is for previous days: the copy is not about today
/// and the «Что сегодня помогло?» action is hidden.
class EveningCard extends StatelessWidget {
  const EveningCard({
    super.key,
    required this.summary,
    this.onHide,
    this.showHeader = true,
    this.past = false,
  });

  final DaySummary summary;
  final VoidCallback? onHide;
  final bool showHeader;
  final bool past;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final small = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final action = TextButton.styleFrom(
      minimumSize: const Size(48, 48),
      padding: const EdgeInsets.symmetric(horizontal: 12),
    );
    final feelings = summary.feelings.take(6).join(', ');
    final topics = summary.topics.take(6).join(' • ');
    return Card(
      child: Padding(
        padding: EdgeInsets.fromLTRB(4, showHeader ? 12 : 4, 4, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showHeader) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    Icon(
                      Icons.nights_stay_outlined,
                      size: 20,
                      color: scheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          'Итог дня',
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (summary.empty)
                    const Text('Сегодня без записей — это тоже нормально.')
                  else ...[
                    if (summary.feelings.isNotEmpty)
                      Text(
                        'Вы отметили: $feelings'
                        '${summary.feelings.length > 6 ? '…' : '.'}',
                      )
                    else
                      Text(
                        past
                            ? 'В этот день вы нашли время для себя.'
                            : 'Вы сегодня нашли время для себя.',
                      ),
                    if (summary.topics.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Метки: $topics${summary.topics.length > 6 ? ' …' : ''}',
                        style: small,
                      ),
                    ],
                  ],
                  if (summary.quote != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      '«${summary.quote}»',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (!past || onHide != null) ...[
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Wrap(
                  spacing: 4,
                  runSpacing: 0,
                  children: [
                    if (!past)
                      TextButton.icon(
                        style: action,
                        onPressed: () => startExercise('thanks'),
                        icon: const Icon(
                          Icons.volunteer_activism_outlined,
                          size: 18,
                        ),
                        label: const Text('Что сегодня помогло?'),
                      ),
                    if (onHide != null)
                      TextButton(
                        style: action,
                        onPressed: onHide,
                        child: const Text('Скрыть до завтра'),
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

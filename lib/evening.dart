part of 'main.dart';

// Gentle evening summary («Итог дня»): an opt-in home card that closes the
// day with the user's own words — feelings noted today, their tags and one
// favorite quote. No scores, streaks or guilt. Design notes and tone rules:
// docs/design/evening-summary.md.

const eveningHourDefault = 19;

/// Hours offered on the «Итог дня» settings page.
const eveningHours = [16, 17, 18, 19, 20, 21, 22, 23];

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
  final dayIndex =
      DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;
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

bool showEvening(DateTime now) =>
    now.hour >= eveningHour() && v.get('_evening_seen') != dayNumber(now);

/// Hides the card for the rest of [now]'s day (`_evening_seen`).
void hideEvening(DateTime now) => pref('_evening_seen', dayNumber(now));

void eveningSettings() => page(
  'Итог дня',
  () => list([
    head('Когда показывать'),
    const Text(
      'Карточка появляется на главной после выбранного часа, пока вы её не скроете. Днём её не видно.',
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
      child: TextButton.icon(
        style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
        onPressed: reminders,
        icon: const Icon(Icons.notifications_none, size: 18),
        label: const Text('Настроить напоминание'),
      ),
    ),
  ]),
);

/// Focused page opened from the «Итог дня» reminder prompt. Shows the same
/// summary regardless of the evening hour or whether the home block is on.
void eveningPage() => page(
  'Итог дня',
  () => list([
    EveningCard(summary: daySummary(DateTime.now()), showHeader: false),
    const SizedBox(height: 8),
    Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
        onPressed: eveningSettings,
        icon: const Icon(Icons.schedule_outlined, size: 18),
        label: const Text('Когда показывать на главной'),
      ),
    ),
  ]),
);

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

/// Visual card with the day's summary. Shared by the home block and the
/// reminder destination page. [onHide] adds «Скрыть до завтра», [showHeader]
/// the «Итог дня» heading (the destination page has it in its AppBar).
class EveningCard extends StatelessWidget {
  const EveningCard({
    super.key,
    required this.summary,
    this.onHide,
    this.showHeader = true,
  });

  final DaySummary summary;
  final VoidCallback? onHide;
  final bool showHeader;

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
                      const Text('Вы сегодня нашли время для себя.'),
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
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: Wrap(
                spacing: 4,
                runSpacing: 0,
                children: [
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
        ),
      ),
    );
  }
}

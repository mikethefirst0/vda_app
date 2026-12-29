part of 'main.dart';

const practiceFields = <String, List<String>>{
  'critic': criticFields,
  'request': requestFields,
  'cr': crisis,
  'check': ['Мои чувства', 'Что мне нужно', 'О чём могу попросить'],
  'kid': [
    'Чего я испугался?',
    'Что я хочу услышать?',
    'Как я позабочусь о себе?',
  ],
  'teen': [
    'Где мне нужна свобода?',
    'Какую границу обозначить?',
    'Кто на моей стороне?',
  ],
  'love': ['Тёплые слова себе', 'Действие на сегодня'],
  'evening': [
    'За что я себе благодарен?',
    'Где мне было трудно?',
    'Что можно исправить завтра?',
  ],
};
const practiceNames = {
  'critic': 'Внутренний Критик',
  'request': 'От чувства к просьбе',
  'cr': 'Кризисная',
  'check': 'Как я сейчас?',
  'evening': 'Вечерний обзор',
  'kid': 'Внутренний ребёнок',
  'teen': 'Внутренний подросток',
  'love': 'Любящий родитель',
  'parent': 'Путь любящего родителя',
  'hurt': 'Инвентаризация обид',
  'repair': 'Возмещение ущерба',
  'ex': 'Упражнения шага 4',
  'grid': 'Таблицы шага 4',
  'reflection': 'Размышления по шагу',
  'reflection-day': 'Мысли о чтении',
  'tool': 'Практики шагов',
  'talk': 'Диалог с частью',
  'review': 'Обзор недели',
  'meeting': 'Заметки с группы',
};
const pathLabels = [
  'Безопасное место',
  'Знакомство с внутренней семьёй',
  'Утешить ребёнка',
  'Поддержать подростка',
  'Голос критика',
  'Слова и поступки родителя',
  'Мои границы',
  'Ежедневная забота',
];

Widget practice() => const PracticeTabs();

class PracticeTabs extends StatefulWidget {
  const PracticeTabs({super.key});
  @override
  State<PracticeTabs> createState() => _PracticeTabsState();
}

class _PracticeTabsState extends State<PracticeTabs> {
  int tab = 0;
  String? filter;
  String query = '';
  void showTab(int n, {String? only}) => setState(() {
    tab = n;
    filter = only;
    query = '';
  });
  Widget section(String name, IconData icon, List<Widget> rows) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 2, 8, 8),
            child: Row(
              children: [
                Icon(icon, size: 19, color: scheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    name,
                    style: TextStyle(
                      color: scheme.primary,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final (i, row) in rows.indexed) ...[
                  if (i > 0)
                    const Divider(height: 1, indent: 16, endIndent: 16),
                  row,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget line(String title, VoidCallback action, {Widget? end, String? hint}) =>
      ListTile(
        title: Text(title),
        subtitle: hint == null ? null : Text(hint),
        onTap: action,
        trailing: end ?? const Icon(Icons.chevron_right),
      );
  Widget entry(String key) => line(
    practiceTitleLabel(practiceNames[key]!),
    () => journal(
      key,
      practiceTitleLabel(practiceNames[key]!),
      practiceFields[key]!,
      tips: key == 'cr' ? crisisHints : null,
    ),
    end: key == 'cr'
        ? TextButton.icon(
            onPressed: () => showTab(1, only: 'cr'),
            icon: const Icon(Icons.history),
            label: Text('${v.ids("cr:").length}'),
          )
        : null,
  );
  Widget overview() => list([
    Card(
      child: ListTile(
        leading: const Icon(Icons.calendar_month_outlined),
        title: Text(L.reviewCalendar),
        subtitle: Text(L.practiceCalendarSub),
        onTap: openCalendar,
      ),
    ),
    section(L.practiceSecState, Icons.favorite_outline, [
      entry('cr'),
      entry('check'),
      entry('evening'),
      line(L.practiceFeelingsCircle, () => openFeelings()),
      line(L.homeBlockCalm, calmDeck),
      line(L.reviewTitle, weekReview),
    ]),
    section(L.practiceSecFamily, Icons.people_outline, [
      line(L.homeBlockParts, innerMap, hint: L.practicePartsHint),
      entry('kid'),
      entry('teen'),
      entry('love'),
      entry('critic'),
    ]),
    section(L.practiceSecSupport, Icons.volunteer_activism_outlined, [
      line(L.practiceSupportPlan, support),
      line(L.practicePeers, peers),
      line(L.tooltipNotebook, meetingNotes, hint: L.practiceNotebookHint),
      line(L.practiceRequestTitle, () => composeRequest()),
      line(L.remindersTitle, reminders),
    ]),
    section(L.practiceSecParent, Icons.spa_outlined, [
      for (final (i, p) in parentStagesL.indexed)
        line(
          p[0],
          () => journal(
            'parent:$i',
            practiceTitleLabel(parentStages[i].first),
            parentStages[i].skip(1).toList(),
          ),
          hint: p[1],
        ),
    ]),
    section(L.practiceSecTools, Icons.route_outlined, [
      line(L.practiceAllSteps, allKits, hint: L.practiceAllStepsHint),
      line(L.prayersTitle, prayers),
      line(
        L.practiceDailyInventory,
        () => startExercise('review'),
        hint: L.practiceDailyInventoryHint,
      ),
      if (hasInventory)
        line(
          L.practiceFullInventoryTitle,
          fullInventory,
          hint: L.practiceFullInventoryHint,
        ),
      line(L.ritualThanks, () => startExercise('thanks')),
      line(L.ritualMorning, () => startExercise('morning')),
      line(
        L.practiceStep12Service,
        () => stepKit(12),
        hint: L.practiceStep12ServiceHint,
      ),
      line(L.stepFamilyTree, quickPerson),
      line(L.stepResentments, () => inventory(quick: true)),
      line(L.practiceSteps89, () => amends(quick: true)),
    ]),
  ]);

  Widget history() {
    final all = journalIds();
    final hits = all
        .where(
          (id) =>
              (filter == null || id.startsWith('$filter:')) &&
              (query.isEmpty ||
                  '${entryTitleLabel(id)} ${(v.get(id) as Map).values.join(" ")}'
                      .toLowerCase()
                      .contains(query)),
        )
        .toList();
    return list([
      TextField(
        decoration: InputDecoration(
          hintText: L.historySearchHint,
          prefixIcon: const Icon(Icons.search),
        ),
        onChanged: (s) => setState(() => query = s.trim().toLowerCase()),
      ),
      const SizedBox(height: 8),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final key in <String?>[
              null,
              'cr',
              ...practiceNames.keys.where(
                (k) => k != 'cr' && all.any((id) => id.startsWith('$k:')),
              ),
            ])
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(
                    key == null
                        ? L.historyChipAll
                        : key == 'cr'
                        ? L.historyChipCrisis
                        : practiceTitleLabel(practiceNames[key]!),
                  ),
                  selected: filter == key,
                  onSelected: (_) => setState(() => filter = key),
                ),
              ),
          ],
        ),
      ),
      if (hits.isEmpty)
        emptyState(
          all.isEmpty ? Icons.auto_stories_outlined : Icons.search_off_outlined,
          all.isEmpty ? L.historyEmpty : L.historyNoMatch,
        ),
      for (final id in hits)
        Card(
          child: ListTile(
            title: Text(entryTitleLabel(id)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dayNumber(entryDay(id)),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Text(preview(id), maxLines: 2, overflow: TextOverflow.ellipsis),
                if (topics(id).isNotEmpty)
                  Text(
                    topics(id).map(topicLabel).join(' • '),
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
              ],
            ),
            trailing: const Icon(Icons.edit_outlined),
            onTap: () => reopenEntry(id),
          ),
        ),
      if (removedIds().isNotEmpty)
        tile(
          L.historyRemoved,
          removedRecords,
          sub: L.historyRemovedSub,
          icon: Icons.restore_from_trash_outlined,
        ),
    ]);
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
        child: Row(
          children: [
            for (final (i, name) in [
              L.practiceTabOverview,
              L.practiceTabJournal,
              L.practiceTabCounters,
            ].indexed)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: TextButton(
                    style: TextButton.styleFrom(
                      backgroundColor: tab == i
                          ? Theme.of(context).colorScheme.primaryContainer
                          : null,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                    ),
                    onPressed: () => showTab(i),
                    child: FittedBox(child: Text(name)),
                  ),
                ),
              ),
          ],
        ),
      ),
      Expanded(
        child: KeyedSubtree(
          key: ValueKey(tab),
          child: ListenableBuilder(
            listenable: v,
            builder: (_, _) => switch (tab) {
              0 => overview(),
              1 => history(),
              _ => const Counters(),
            },
          ),
        ),
      ),
    ],
  );
}

String dayNumber(DateTime d) =>
    '${d.day.toString().padLeft(2, "0")}.${d.month.toString().padLeft(2, "0")}.${d.year}';
int elapsedDays(DateTime from, DateTime today) => DateTime.utc(
  today.year,
  today.month,
  today.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;
String daysLabel(int n) => n % 100 >= 11 && n % 100 <= 14
    ? 'дней'
    : switch (n % 10) {
        1 => 'день',
        2 || 3 || 4 => 'дня',
        _ => 'дней',
      };
DateTime? enteredDate(String input) {
  final m = RegExp(r'^(\d{1,2})[./-](\d{1,2})[./-](\d{4})$')
      .firstMatch(input.trim());
  if (m == null) {
    return null;
  }
  final y = int.parse(m[3]!), month = int.parse(m[2]!), day = int.parse(m[1]!);
  final date = DateTime(y, month, day);
  return date.year == y &&
          date.month == month &&
          date.day == day &&
          y >= 1900 &&
          !date.isAfter(DateTime.now())
      ? date
      : null;
}

class Counters extends StatefulWidget {
  const Counters({super.key});
  @override
  State<Counters> createState() => _CountersState();
}

class _CountersState extends State<Counters> with WidgetsBindingObserver {
  Timer? timer;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    schedule();
  }

  void schedule() {
    timer?.cancel();
    final now = DateTime.now();
    timer = Timer(
      DateTime(now.year, now.month, now.day + 1).difference(now),
      () {
        if (mounted) {
          setState(() {});
          schedule();
        }
      },
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      setState(() {});
      schedule();
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> form([String? id]) async {
    final data = id == null ? null : v.get(id);
    final name = TextEditingController(text: data?['name'] ?? '');
    final date = TextEditingController(
      text: dayNumber(
        data == null ? DateTime.now() : DateTime.parse(data['date']),
      ),
    );
    final formKey = GlobalKey<FormState>();
    await showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        scrollable: true,
        title: Text(id == null ? L.counterNew : L.counterEdit),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: name,
                autofocus: id == null,
                decoration: InputDecoration(
                  labelText: L.counterNameLabel,
                  hintText: L.counterNameHint,
                ),
                validator: (s) =>
                    s == null || s.trim().isEmpty ? L.counterNameError : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: date,
                keyboardType: TextInputType.datetime,
                validator: (s) =>
                    enteredDate(s ?? '') == null ? L.counterDateError : null,
                decoration: InputDecoration(
                  labelText: L.counterDateLabel,
                  helperText: L.counterDateHelper,
                  suffixIcon: IconButton(
                    tooltip: L.quickCalendar,
                    icon: const Icon(Icons.calendar_month_outlined),
                    onPressed: () async {
                      final chosen = await showDatePicker(
                        context: c,
                        firstDate: DateTime(1900),
                        initialDate: enteredDate(date.text) ?? DateTime.now(),
                        lastDate: DateTime.now(),
                      );
                      if (chosen != null && c.mounted) {
                        date.text = dayNumber(chosen);
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          if (id != null)
            IconButton(
              tooltip: L.counterDelete,
              onPressed: () async {
                if (await confirm(L.counterDeleteConfirm) && c.mounted) {
                  v.put(id, null);
                  Navigator.pop(c);
                }
              },
              icon: const Icon(Icons.delete_outline),
            ),
          TextButton(onPressed: () => Navigator.pop(c), child: Text(L.cancel)),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                v.put(id ?? 'date:${uid()}', {
                  'name': name.text.trim(),
                  'date': enteredDate(date.text)!.toIso8601String(),
                });
                Navigator.pop(c);
              }
            },
            child: Text(L.save),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: v,
    builder: (_, _) => list([
      FilledButton.icon(
        onPressed: () => form(),
        icon: const Icon(Icons.add),
        label: Text(L.counterAdd),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(L.counterNote),
      ),
      for (final id in v.ids('date:'))
        Builder(
          builder: (c) {
            final item = v.get(id);
            final d = DateTime.parse(item['date']),
                days = elapsedDays(d, DateTime.now());
            return Card(
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                title: Text(
                  item['name'],
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      daysText(days),
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(c).colorScheme.primary,
                      ),
                    ),
                    Text(L.counterSince(dayNumber(d))),
                  ],
                ),
                trailing: const Icon(Icons.edit_outlined),
                onTap: () => form(id),
              ),
            );
          },
        ),
    ]),
  );
}

List<String> removedIds() =>
    v.rows.keys.where((id) {
      final row = v.rows[id];
      if (id.startsWith('_') || id.startsWith('book:') || row is! Map) {
        return false;
      }
      if (!practiceNames.containsKey(id.split(':').first)) {
        return false;
      }
      final h = row['h'];
      return row['v'] == null &&
          h is List &&
          h.isNotEmpty &&
          h.first['v'] is Map;
    }).toList()..sort(
      (a, b) => (v.rows[b]['t'] as int).compareTo(v.rows[a]['t'] as int),
    );

Map removedVersion(String id) => (v.rows[id]['h'] as List).first['v'] as Map;

void restoreRecord(String id) => v.put(id, removedVersion(id));

String removedPreview(String id) =>
    removedVersion(id).values
        .whereType<String>()
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .firstOrNull ??
    L.removedNoText;

void removedRecords() => page(
  L.historyRemoved,
  () => ListenableBuilder(
    listenable: v,
    builder: (c, _) {
      final ids = removedIds();
      return list([
        if (ids.isEmpty)
          emptyState(Icons.restore_from_trash_outlined, L.removedEmpty),
        for (final id in ids)
          Card(
            child: ListTile(
              title: Text(entryTitleLabel(id)),
              subtitle: Text(
                '${stamp(v.rows[id]['t'] as int)}\n${removedPreview(id)}',
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: TextButton(
                onPressed: () {
                  restoreRecord(id);
                  say(L.removedRestoredMsg);
                },
                child: Text(L.removedRestore),
              ),
            ),
          ),
      ]);
    },
  ),
);

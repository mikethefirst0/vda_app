part of 'main.dart';

const homeBlocks = <String, String>{
  'day': 'Ежедневник',
  'crisis': 'Кризисная и поддержка',
  'quick': 'Быстрые действия',
  'step': 'Шаг дня',
  'ritual': 'Практика по времени суток',
  'quiet': 'Тихая пауза',
  'calm': 'Карточки самоуспокоения',
  'week': 'Обзор недели',
  'parts': 'Карта внутренних частей',
  'tree': 'Дерево опор',
  'evening': 'Итог дня',
};
const homeDefault = [
  'day',
  'crisis',
  'quick',
  'step',
  'ritual',
  'quiet',
  'calm',
  'week',
  'tree',
];

/// Видимые блоки главной по порядку. Настройка хранится только на устройстве.
List<String> homeOrder() {
  final saved = v.get('_home');
  return saved is List
      ? [
          for (final id in saved)
            if (homeBlocks.containsKey(id)) id as String,
        ]
      : homeDefault;
}

void setHomeBlock(String id, bool on) {
  final order = homeOrder();
  pref('_home', [
    for (final x in order)
      if (x != id) x,
    if (on) id,
  ]);
}

void homeBuilder() => page(() => L.homeBuilderTitle, () {
  final order = homeOrder();
  final rows = [
    ...order,
    for (final id in homeBlocks.keys)
      if (!order.contains(id)) id,
  ];
  return Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 840),
      child: ReorderableListView(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 70),
        buildDefaultDragHandles: false,
        header: Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(L.homeBuilderIntro),
        ),
        footer: Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => pref('_home', null),
            child: Text(L.homeBuilderReset),
          ),
        ),
        onReorderItem: (from, to) {
          final next = [...rows];
          next.insert(to.clamp(0, next.length - 1), next.removeAt(from));
          pref('_home', [
            for (final id in next)
              if (order.contains(id)) id,
          ]);
        },
        children: [
          for (final (i, id) in rows.indexed)
            Card(
              key: ValueKey('home-$id'),
              child: ListTile(
                contentPadding: const EdgeInsets.only(left: 6, right: 10),
                leading: Switch(
                  value: order.contains(id),
                  onChanged: (on) => setHomeBlock(id, on),
                ),
                title: Text(homeBlockLabel(id)),
                subtitle: id == 'evening'
                    ? Text(
                        L.homeBlockEveningSub(eveningHourLabel(eveningHour())),
                      )
                    : id == 'step'
                    ? Text(L.homeBlockStepSub)
                    : null,
                onTap: id == 'evening' ? eveningSettings : null,
                trailing: ReorderableDragStartListener(
                  index: i,
                  child: const Padding(
                    padding: EdgeInsets.all(8),
                    child: Icon(Icons.drag_handle),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
});

Widget crisisButtons() => LayoutBuilder(
  builder: (c, box) {
    final row =
        box.maxWidth >= 320 && MediaQuery.textScalerOf(c).scale(14) <= 16;
    final shape = FilledButton.styleFrom(
      minimumSize: const Size(0, 54),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    );
    final primary = FilledButton(
      style: shape,
      onPressed: () => journal('cr', 'Кризисная', crisis, tips: crisisHints),
      child: Text(L.homeCrisisFill, textAlign: TextAlign.center),
    );
    final secondary = FilledButton.tonal(
      style: shape,
      onPressed: support,
      child: Text(L.homeNeedSupport, textAlign: TextAlign.center),
    );
    return row
        ? Row(
            children: [
              Expanded(child: primary),
              const SizedBox(width: 8),
              Expanded(child: secondary),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [primary, const SizedBox(height: 6), secondary],
          );
  },
);

Widget home(VoidCallback toSteps) {
  final order = homeOrder();
  final out = <Widget>[
    // Not const: the greeting follows the clock on every home rebuild.
    TodayHeader(),
    if (updateCardDue()) const UpdateCard(),
    if (backupReminderDueNow()) const BackupReminderCard(),
  ];
  var tiles = <Widget>[];
  void flush() {
    if (tiles.isEmpty) {
      return;
    }
    out.add(
      Card(
        clipBehavior: Clip.antiAlias,
        child: ListTileTheme(
          data: const ListTileThemeData(
            minLeadingWidth: 24,
            horizontalTitleGap: 14,
            iconColor: null,
          ),
          child: Column(children: tiles),
        ),
      ),
    );
    tiles = [];
  }

  if (!order.contains('day')) {
    out.add(TodayPrompts(onStep: toSteps));
  }
  for (final id in order) {
    switch (id) {
      case 'day':
        flush();
        out
          ..add(dayCard(DateTime.now()))
          ..add(TodayPrompts(onStep: toSteps));
      case 'crisis':
        flush();
        out.add(crisisButtons());
      case 'quick':
        flush();
        out.add(quickAccess());
      case 'step':
        flush();
        out.add(StepTodayCard(onOpen: toSteps));
      case 'ritual':
        tiles.add(ritualTile());
      case 'quiet':
        tiles.add(
          homeTile(Icons.air_rounded, L.homeBlockQuiet, L.homeQuietSub, quiet),
        );
      case 'calm':
        tiles.add(
          homeTile(
            Icons.style_outlined,
            L.homeBlockCalm,
            L.homeCalmSub,
            calmDeck,
          ),
        );
      case 'week':
        tiles.add(
          homeTile(
            Icons.insights_outlined,
            L.homeBlockWeek,
            L.homeWeekSub,
            weekReview,
          ),
        );
      case 'parts':
        tiles.add(
          homeTile(
            Icons.hub_outlined,
            L.homeBlockParts,
            L.practicePartsHint,
            innerMap,
          ),
        );
      case 'tree':
        tiles.add(
          ExpansionTile(
            title: Text(L.homeBlockTree),
            subtitle: Text(L.homeTreeSub),
            leading: blockBadge(Icons.park_outlined),
            shape: const Border(),
            onExpansionChanged: (_) => Haptic.select(),
            children: const [Tree()],
          ),
        );
      case 'evening':
        flush();
        // Not const on purpose: a fresh instance on every home rebuild lets
        // the card pick up new entries and settings from the vault.
        out.add(EveningSummary());
    }
  }
  flush();
  out.add(
    Center(
      child: TextButton.icon(
        onPressed: homeBuilder,
        icon: const Icon(Icons.tune, size: 18),
        label: Text(L.homeCustomize),
      ),
    ),
  );
  return list(out);
}

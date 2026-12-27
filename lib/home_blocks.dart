part of 'main.dart';

const homeBlocks = <String, String>{
  'day': 'Ежедневник',
  'crisis': 'Кризисная и поддержка',
  'quick': 'Быстрые действия',
  'step': 'Текущая работа по шагу',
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

void homeBuilder() => page('Главный экран', () {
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
        header: const Padding(
          padding: EdgeInsets.only(bottom: 6),
          child: Text(
            'Включите нужные блоки. Порядок меняется перетаскиванием за значок справа. Настройка действует только на этом устройстве.',
          ),
        ),
        footer: Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => pref('_home', null),
            child: const Text('Вернуть как было'),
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
                title: Text(homeBlocks[id]!),
                subtitle: id == 'evening'
                    ? Text(
                        'После ${eveningHourLabel(eveningHour())} • изменить время',
                      )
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
      onPressed: () => journal('cr', 'Кризисная', crisis, tips: hints),
      child: const Text('Заполнить кризисную', textAlign: TextAlign.center),
    );
    final secondary = FilledButton.tonal(
      style: shape,
      onPressed: support,
      child: const Text('Мне нужна поддержка', textAlign: TextAlign.center),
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
  final out = <Widget>[];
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
    out.add(const TodayPrompts());
  }
  for (final id in order) {
    switch (id) {
      case 'day':
        flush();
        out
          ..add(dayCard(DateTime.now()))
          ..add(const TodayPrompts());
      case 'crisis':
        flush();
        out.add(crisisButtons());
      case 'quick':
        flush();
        out.add(quickAccess());
      case 'step':
        tiles.add(
          ListTile(
            leading: const Icon(Icons.edit_note_rounded),
            title: const Text('Текущая работа по шагу'),
            subtitle: stepSummary(),
            onTap: toSteps,
          ),
        );
      case 'ritual':
        tiles.add(ritualTile());
      case 'quiet':
        tiles.add(
          const ListTile(
            leading: Icon(Icons.air_rounded),
            title: Text('Тихая пауза'),
            onTap: quiet,
          ),
        );
      case 'calm':
        tiles.add(
          const ListTile(
            leading: Icon(Icons.style_outlined),
            title: Text('Карточки самоуспокоения'),
            onTap: calmDeck,
          ),
        );
      case 'week':
        tiles.add(
          const ListTile(
            leading: Icon(Icons.insights_outlined),
            title: Text('Обзор недели'),
            onTap: weekReview,
          ),
        );
      case 'parts':
        tiles.add(
          const ListTile(
            leading: Icon(Icons.hub_outlined),
            title: Text('Карта внутренних частей'),
            onTap: innerMap,
          ),
        );
      case 'tree':
        tiles.add(
          const ExpansionTile(
            title: Text('Дерево опор'),
            leading: Icon(Icons.park_outlined),
            children: [Tree()],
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
        label: const Text('Настроить главный экран'),
      ),
    ),
  );
  return list(out);
}

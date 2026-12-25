part of 'main.dart';

const partFields = [
  'Когда появляется',
  'Что чувствует',
  'От чего защищает',
  'Что ей нужно от меня',
];
const coreParts = {
  'kid': 'Внутренний ребёнок',
  'teen': 'Внутренний подросток',
  'critic': 'Внутренний Критик',
};
const parentVoice = 'Любящий родитель';
const parentOpeners = [
  'Я рядом. Что ты сейчас чувствуешь?',
  'Чего ты боишься?',
  'Что тебе сейчас нужно?',
  'Спасибо, что бережёшь меня.',
];

/// Части на карте: три основные и добавленные вручную. (id, имя)
List<(String, String)> innerParts() => [
  for (final e in coreParts.entries) (e.key, e.value),
  for (final p in v.get('parts') ?? const [])
    (p['id'] as String, p['name'] as String),
];

/// Реплики диалога: абзацы вида «Кто: текст», разделённые пустой строкой.
List<(String, String)> talkLines(String? text) {
  final out = <(String, String)>[];
  for (final chunk in (text ?? '').split('\n\n')) {
    if (chunk.trim().isEmpty) {
      continue;
    }
    final cut = chunk.indexOf(': ');
    out.add(
      cut < 0
          ? ('', chunk.trim())
          : (chunk.substring(0, cut).trim(), chunk.substring(cut + 2).trim()),
    );
  }
  return out;
}

String? talkToday(String name, [DateTime? now]) {
  final today = DateUtils.dateOnly(now ?? DateTime.now());
  for (final id in v.ids('talk:')) {
    final r = v.get(id);
    if (r is Map && r['Часть'] == name && entryDay(id) == today) {
      return id;
    }
  }
  return null;
}

/// Добавляет реплику в диалог за сегодня. Один диалог с частью на день.
String addTalk(String name, String who, String text, [DateTime? now]) {
  final clean = text.trim().replaceAll(RegExp(r'\n{2,}'), '\n');
  final id =
      talkToday(name, now) ??
      'talk:${(now ?? DateTime.now()).microsecondsSinceEpoch}';
  final old = (v.get(id)?['Диалог'] ?? '') as String;
  v.put(id, {
    'Часть': name,
    'Диалог': '${old.isEmpty ? "" : "$old\n\n"}$who: $clean',
  });
  return id;
}

Future<void> addPart() async {
  final raw = await ask('Название части');
  final name = (raw ?? '').replaceAll(RegExp(r'[:\n]'), ' ').trim();
  if (name.isEmpty) {
    return;
  }
  if (name == parentVoice || innerParts().any((p) => p.$2 == name)) {
    say('Такая часть уже есть');
    return;
  }
  v.put('parts', [
    ...v.get('parts') ?? const [],
    {'id': uid(), 'name': name},
  ]);
}

void innerMap() => page(
  'Внутренние части',
  () => list([
    const Text(
      'Нажмите на часть, чтобы поговорить с ней от лица любящего родителя. Авторская практика, не текст литературы ВДА.',
    ),
    const SizedBox(height: 8),
    PartsMap(innerParts()),
    const SizedBox(height: 8),
    tile(
      'Добавить часть',
      addPart,
      sub: 'Например: Контролёр, Спасатель',
      icon: Icons.add,
    ),
  ]),
);

class PartsMap extends StatelessWidget {
  const PartsMap(this.parts, {super.key});
  final List<(String, String)> parts;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (_, box) {
        final size = math.min(box.maxWidth, 380.0);
        final ring = size / 2 - 48;
        final d = math
            .min(96.0, 2 * ring * math.sin(math.pi / parts.length) - 6)
            .clamp(56.0, 96.0)
            .toDouble();
        Offset at(int i) {
          final a = -math.pi / 2 + 2 * math.pi * i / parts.length;
          return Offset(
            size / 2 + ring * math.cos(a),
            size / 2 + ring * math.sin(a),
          );
        }

        Widget bubble(
          Offset c,
          double w,
          String label,
          Color fill,
          Color ink,
          VoidCallback tap,
          Key key,
        ) => Positioned(
          left: c.dx - w / 2,
          top: c.dy - w / 2,
          width: w,
          height: w,
          child: Material(
            key: key,
            color: fill,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: tap,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(7),
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: w < 80 ? 10.5 : 12,
                      height: 1.15,
                      fontWeight: FontWeight.w600,
                      color: ink,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        return Center(
          child: SizedBox(
            width: size,
            height: size,
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _PartLinks(
                      [for (int i = 0; i < parts.length; i++) at(i)],
                      Offset(size / 2, size / 2),
                      scheme.outlineVariant,
                    ),
                  ),
                ),
                bubble(
                  Offset(size / 2, size / 2),
                  104,
                  parentVoice,
                  scheme.primaryContainer,
                  scheme.onPrimaryContainer,
                  () => journal(
                    'love',
                    practiceNames['love']!,
                    practiceFields['love']!,
                  ),
                  const ValueKey('part-love'),
                ),
                for (final (i, p) in parts.indexed)
                  bubble(
                    at(i),
                    d,
                    p.$2,
                    scheme.tertiaryContainer,
                    scheme.onTertiaryContainer,
                    () => openPart(p.$1, p.$2),
                    ValueKey('part-${p.$1}'),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PartLinks extends CustomPainter {
  _PartLinks(this.points, this.center, this.color);
  final List<Offset> points;
  final Offset center;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    for (final p in points) {
      canvas.drawLine(center, p, paint);
    }
  }

  @override
  bool shouldRepaint(_PartLinks old) =>
      old.points.length != points.length || old.color != color;
}

void openPart(String id, String name) =>
    page(name, () => PartTalk(id, name, key: ValueKey('talk-$id')));

Widget talkBubble(BuildContext context, String who, String text) {
  final scheme = Theme.of(context).colorScheme;
  final mine = who == parentVoice;
  return Align(
    alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
    child: Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 9),
      constraints: const BoxConstraints(maxWidth: 520),
      decoration: BoxDecoration(
        color: mine ? scheme.primaryContainer : scheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (who.isNotEmpty)
            Text(
              who,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: mine
                    ? scheme.onPrimaryContainer
                    : scheme.onTertiaryContainer,
              ),
            ),
          Text(
            text,
            style: TextStyle(
              fontSize: typeSize - 1,
              height: 1.3,
              color: mine
                  ? scheme.onPrimaryContainer
                  : scheme.onTertiaryContainer,
            ),
          ),
        ],
      ),
    ),
  );
}

class PartTalk extends StatefulWidget {
  const PartTalk(this.id, this.name, {super.key});
  final String id, name;
  @override
  State<PartTalk> createState() => _PartTalkState();
}

class _PartTalkState extends State<PartTalk> {
  final input = TextEditingController();
  final scroll = ScrollController();
  late bool parent = () {
    final lines = talkLines(v.get(talkToday(widget.name) ?? '')?['Диалог']);
    return lines.isEmpty || lines.last.$1 != parentVoice;
  }();
  @override
  void dispose() {
    input.dispose();
    scroll.dispose();
    super.dispose();
  }

  void send([String? ready]) {
    final text = (ready ?? input.text).trim();
    if (text.isEmpty) {
      return;
    }
    addTalk(widget.name, parent ? parentVoice : widget.name, text);
    input.clear();
    setState(() => parent = !parent);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scroll.hasClients) {
        scroll.jumpTo(scroll.position.maxScrollExtent);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final today = talkToday(widget.name);
    final lines = talkLines(v.get(today ?? '')?['Диалог']);
    final past = [
      for (final id in v.ids('talk:'))
        if (id != today &&
            v.get(id) is Map &&
            v.get(id)['Часть'] == widget.name)
          id,
    ]..sort((a, b) => entryDay(b).compareTo(entryDay(a)));
    final custom = !coreParts.containsKey(widget.id);
    return Column(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 840),
              child: ListView(
                controller: scroll,
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
                children: [
                  tile(
                    'О части',
                    () => edit('part:${widget.id}', widget.name, partFields),
                    sub: answered(v.get('part:${widget.id}'))
                        ? preview('part:${widget.id}')
                        : 'Когда появляется, что чувствует, от чего защищает',
                    icon: Icons.badge_outlined,
                  ),
                  if (!custom)
                    tile(
                      'Запись по вопросам',
                      () => journal(
                        widget.id,
                        practiceNames[widget.id]!,
                        practiceFields[widget.id]!,
                      ),
                      icon: Icons.edit_note,
                    ),
                  if (past.isNotEmpty)
                    ExpansionTile(
                      title: Text('Прошлые диалоги • ${past.length}'),
                      children: [
                        for (final id in past)
                          ListTile(
                            dense: true,
                            title: Text(dateLabel(entryDay(id))),
                            subtitle: Text(
                              talkLines(v.get(id)['Диалог']).firstOrNull?.$2 ??
                                  '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onTap: () => page(
                              '${widget.name} • ${dateLabel(entryDay(id))}',
                              () => Builder(
                                builder: (c) => list([
                                  for (final (who, text) in talkLines(
                                    v.get(id)?['Диалог'],
                                  ))
                                    talkBubble(c, who, text),
                                ]),
                              ),
                            ),
                          ),
                      ],
                    ),
                  if (custom)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: () async {
                          if (await confirm(
                            'Убрать часть с карты? Диалоги останутся в журнале.',
                          )) {
                            v.put('parts', [
                              for (final p in v.get('parts') ?? const [])
                                if (p['id'] != widget.id) p,
                            ]);
                            nav.currentState!.pop();
                          }
                        },
                        child: const Text('Убрать с карты'),
                      ),
                    ),
                  head('Сегодня'),
                  if (lines.isEmpty)
                    Wrap(
                      spacing: 6,
                      children: [
                        for (final x in parentOpeners)
                          ActionChip(
                            label: Text(x),
                            onPressed: () {
                              setState(() => parent = true);
                              send(x);
                            },
                          ),
                      ],
                    ),
                  for (final (who, text) in lines)
                    talkBubble(context, who, text),
                ],
              ),
            ),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 8, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  children: [
                    for (final who in [false, true])
                      ChoiceChip(
                        showCheckmark: false,
                        visualDensity: VisualDensity.compact,
                        label: Text(who ? parentVoice : widget.name),
                        selected: parent == who,
                        onSelected: (_) => setState(() => parent = who),
                      ),
                  ],
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: TextField(
                        key: const ValueKey('talk-input'),
                        controller: input,
                        minLines: 1,
                        maxLines: 4,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          hintText:
                              'Говорит: ${parent ? parentVoice : widget.name}',
                        ),
                      ),
                    ),
                    IconButton.filled(
                      tooltip: 'Добавить реплику',
                      onPressed: send,
                      icon: const Icon(Icons.send),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

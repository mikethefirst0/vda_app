part of 'main.dart';

const personFields = [
  'Псевдоним',
  'Поколение',
  'Роль',
  'Повторяющиеся модели',
  'Сильные стороны',
  'Наблюдения',
];
void quickPerson() => journal(
  'person',
  'Семейное дерево',
  personFields,
  extra: () => [tile('Открыть схему и связи', family)],
);
void family() {
  String filter = '';
  void person(String id) => edit(
    id,
    'Человек',
    personFields,
    intro: 'Используйте псевдонимы. Поколение: 0 для себя, 1 для родителей, 2 для бабушек и дедушек, −1 для детей.',
  );
  page(
    'Семейное дерево',
    () => StatefulBuilder(
      builder: (c, set) {
        final people = v.ids('person:');
        final levels = <int>{
          for (final id in people)
            int.tryParse(v.get(id)['Поколение'] ?? '') ?? 0,
        }.toList()..sort((a, b) => b.compareTo(a));
        String name(String id) => v.get(id)?['Псевдоним'] ?? 'Без имени';
        final points = <String, Offset>{};
        double width = 300;
        for (final (row, level) in levels.indexed) {
          final group = people
              .where(
                (id) =>
                    (int.tryParse(v.get(id)['Поколение'] ?? '') ?? 0) ==
                        level &&
                    (v.get(id)['Повторяющиеся модели'] ?? '')
                        .toString()
                        .toLowerCase()
                        .contains(filter),
              )
              .toList();
          final w = group.length * 160.0;
          if (w > width) {
            width = w;
          }
          for (final (col, id) in group.indexed) {
            points[id] = Offset(80 + 160.0 * col, 45 + 105.0 * row);
          }
        }
        return list([
          tile('Добавить человека', () => person('person:${uid()}')),
          TextField(
            decoration: const InputDecoration(
              labelText: 'Фильтр по семейной модели',
            ),
            onChanged: (s) => set(() => filter = s.toLowerCase()),
          ),
          if (points.isNotEmpty)
            SizedBox(
              height: 320,
              child: InteractiveViewer(
                constrained: false,
                minScale: 0.25,
                maxScale: 3,
                child: SizedBox(
                  width: width,
                  height: levels.length * 105.0 + 30,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: FamilyLinks(points, [
                            for (final id in v.ids('edge:')) v.get(id),
                          ]),
                        ),
                      ),
                      for (final e in points.entries)
                        Positioned(
                          left: e.value.dx - 70,
                          top: e.value.dy - 22,
                          width: 140,
                          height: 44,
                          child: FilledButton.tonal(
                            onPressed: () => person(e.key),
                            child: Text(
                              name(e.key),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          for (final n in levels) ...[
            head('Поколение $n'),
            Wrap(
              spacing: 8,
              children: [
                for (final id in people)
                  if ((int.tryParse(v.get(id)['Поколение'] ?? '') ?? 0) == n &&
                      (v.get(id)['Повторяющиеся модели'] ?? '')
                          .toString()
                          .toLowerCase()
                          .contains(filter))
                    ActionChip(
                      avatar: const Icon(Icons.person_outline),
                      label: Text(name(id)),
                      onPressed: () => person(id),
                    ),
              ],
            ),
            if (n != levels.last)
              const Center(child: Icon(Icons.account_tree_outlined)),
          ],
          if (people.length >= 2)
            tile('Связать двух людей', () async {
              Future<String?> choose(String title, String? skip) =>
                  page<String>(
                    title,
                    () => list([
                      for (final id in people)
                        if (id != skip)
                          tile(name(id), () => nav.currentState!.pop(id)),
                    ]),
                  );
              final a = await choose('Кто?', null);
              if (a == null) {
                return;
              }
              final b = await choose('С кем?', a);
              if (b == null) {
                return;
              }
              edit(
                'edge:${uid()}',
                '${name(a)} → ${name(b)}',
                ['Родство', 'Близость, конфликт, контакт'],
                seed: {'_a': a, '_b': b},
              );
            }),
          for (final id in v.ids('edge:'))
            tile(
              '${name(v.get(id)["_a"])} → ${name(v.get(id)["_b"])}',
              () =>
                  edit(id, 'Связь', ['Родство', 'Близость, конфликт, контакт']),
              sub:
                  '${v.get(id)["Родство"] ?? ""} • ${v.get(id)["Близость, конфликт, контакт"] ?? ""}',
            ),
        ]);
      },
    ),
  );
}

class FamilyLinks extends CustomPainter {
  const FamilyLinks(this.points, this.edges);
  final Map<String, Offset> points;
  final List<Data> edges;
  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = green
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    for (final edge in edges) {
      final a = points[edge['_a']], b = points[edge['_b']];
      if (a == null || b == null) {
        continue;
      }
      final y = a.dy == b.dy ? a.dy + 38 : (a.dy + b.dy) / 2;
      canvas.drawPath(
        Path()
          ..moveTo(a.dx, a.dy)
          ..lineTo(a.dx, y)
          ..lineTo(b.dx, y)
          ..lineTo(b.dx, b.dy),
        pen,
      );
    }
  }

  @override
  bool shouldRepaint(FamilyLinks oldDelegate) => true;
}

void inventory({bool quick = false}) {
  final prefix = 'hurt:${roundId()}:';
  bool table = false;
  List<String> fields() => List<String>.from(
    v.get('cols:${roundId()}') ??
        [
          'Кто',
          'Ситуация',
          'Мои чувства',
          'Последствия',
          'Что мне было нужно',
          'Мои границы',
        ],
  );
  void row(String id) => edit(id, 'Инвентаризация', fields());
  if (quick) {
    journal(
      'hurt:${roundId()}',
      'Инвентаризация обид',
      fields(),
      extra: () => [tile('Все ситуации и таблица', () => inventory())],
    );
    return;
  }
  page(
    'Шаг 4 • обиды',
    () => StatefulBuilder(
      builder: (c, set) => list([
        tile('Новая ситуация', () => row('$prefix${uid()}')),
        SwitchListTile(
          title: const Text('Таблица'),
          value: table,
          onChanged: (x) => set(() => table = x),
        ),
        tile('Добавить колонку', () async {
          final x = await ask('Название');
          if (x != null && x.isNotEmpty && !fields().contains(x)) {
            v.put('cols:${roundId()}', [...fields(), x]);
          }
        }),
        if (table)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: [for (final f in fields()) DataColumn(label: Text(f))],
              rows: [
                for (final id in v.ids(prefix))
                  DataRow(
                    cells: [
                      for (final f in fields())
                        DataCell(
                          SizedBox(
                            width: 155,
                            child: Text(
                              v.get(id)[f] ?? '',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          onTap: () => row(id),
                        ),
                    ],
                  ),
              ],
            ),
          )
        else
          for (final id in v.ids(prefix))
            tile(preview(id), () => row(id), sub: v.get(id)['Ситуация']),
      ]),
    ),
  );
}

void amends({bool quick = false}) {
  final prefix = 'repair:${roundId()}:';
  const fields = [
    'Кому',
    'Какой ущерб причинил я',
    'Готовность',
    'Риски для меня и других',
    'Безопасный способ или отказ от контакта',
    'Что сделано',
    'Результат',
  ];
  if (quick) {
    edit(
      '$prefix${uid()}',
      'Шаги 8 и 9',
      fields,
      focusFirst: true,
      past: 'repair:${roundId()}',
      intro: 'Если есть риск вреда, можно отложить контакт.',
      extra: () => [tile('Список и выбор имени', () => amends())],
    );
    return;
  }
  void row(String id, [String? name]) => edit(
    id,
    'Шаги 8 и 9',
    fields,
    seed: {'Кому': name ?? ''},
    intro: 'Это не требование связаться с человеком. Если есть риск вреда, можно отложить действие и обсудить альтернативы.',
  );
  page(
    'Ущерб и возмещение',
    () => list([
      tile('С чистого листа', () => row('$prefix${uid()}')),
      tile(
        'Выбрать только имя',
        () => page(
          'Без переноса обиды',
          () => list([
            for (final name in <String>{
              for (final id in v.ids('hurt:${roundId()}:'))
                v.get(id)['Кто'] ?? '',
              for (final id in v.ids('person:')) v.get(id)['Псевдоним'] ?? '',
            })
              if (name.isNotEmpty)
                tile(name, () {
                  nav.currentState!.pop();
                  row('$prefix${uid()}', name);
                }),
          ]),
        ),
      ),
      for (final id in v.ids(prefix))
        tile(preview(id), () => row(id), sub: v.get(id)['Готовность']),
    ]),
  );
}

class Tree extends StatefulWidget {
  const Tree({super.key});
  @override
  State<Tree> createState() => _TreeState();
}

class _TreeState extends State<Tree> {
  final active = <int>{};
  static bool played = false;
  bool touched = false;
  @override
  void initState() {
    super.initState();
    if (!played && motion) {
      played = true;
      for (int i = 0; i < 14; i++) {
        Future.delayed(Duration(milliseconds: 700 + 130 * i), () {
          if (mounted && !touched) {
            setState(() => active.add(i));
          }
        });
      }
    }
  }

  Widget leaf(int i) {
    final positive = active.contains(i);
    final scheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.only(
      topLeft: Radius.circular(i.isEven ? 30 : 9),
      bottomRight: Radius.circular(i.isEven ? 30 : 9),
      bottomLeft: Radius.circular(i.isEven ? 9 : 30),
      topRight: Radius.circular(i.isEven ? 9 : 30),
    );
    return Expanded(
      child: Semantics(
        button: true,
        label: 'Черта ${i + 1}',
        child: GestureDetector(
          key: ValueKey('leaf-$i'),
          onTap: () => setState(() {
            touched = true;
            if (!active.remove(i)) {
              active.add(i);
            }
          }),
          onLongPress: () => openGroup('pairs', start: i),
          child: AnimatedContainer(
            duration: transition,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
            constraints: const BoxConstraints(minHeight: 92),
            decoration: BoxDecoration(
              color: positive
                  ? scheme.primaryContainer
                  : scheme.tertiaryContainer,
              borderRadius: radius,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${i + 1}',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: positive ? scheme.primary : scheme.tertiary,
                  ),
                ),
                AnimatedSwitcher(
                  duration: transition,
                  child: Text(
                    traitRows[i][positive ? 1 : 0],
                    key: ValueKey(positive),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: positive
                          ? scheme.onPrimaryContainer
                          : scheme.onTertiaryContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
    child: Column(
      children: [
        const Text(
          'Нажатие меняет черту на опору. Удержание открывает полный текст.',
          textAlign: TextAlign.center,
        ),
        TextButton(
          onPressed: () => setState(() {
            touched = true;
            if (active.length == 14) {
              active.clear();
            } else {
              active.addAll(List.generate(14, (i) => i));
            }
          }),
          child: Text(
            active.length == 14 ? 'Показать все черты' : 'Показать все опоры',
          ),
        ),
        for (int n = 0; n < 7; n++)
          CustomPaint(
            painter: Branches(n),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  leaf(n * 2),
                  const SizedBox(width: 42),
                  leaf(n * 2 + 1),
                ],
              ),
            ),
          ),
        const SizedBox(
          height: 48,
          width: double.infinity,
          child: CustomPaint(painter: Branches(7)),
        ),
      ],
    ),
  );
}

class Branches extends CustomPainter {
  const Branches(this.row);
  final int row;
  @override
  void paint(Canvas c, Size s) {
    final x = s.width / 2, h = s.height;
    final pen = Paint()
      ..color = const Color(0xff956944)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    c.drawLine(
      Offset(x, row == 0 ? h * .36 : 0),
      Offset(x, row == 7 ? 22 : h),
      pen..strokeWidth = 5 + row * 1.35,
    );
    for (final side in [-1, 1]) {
      if (row == 7) {
        for (int j = 1; j <= 3; j++) {
          c.drawPath(
            Path()
              ..moveTo(x, 9)
              ..quadraticBezierTo(
                x + side * 9,
                27,
                x + side * j * 29,
                47 - j * 6,
              ),
            pen..strokeWidth = 5,
          );
        }
      } else {
        c.drawPath(
          Path()
            ..moveTo(x, h * .78)
            ..quadraticBezierTo(x + side * 10, h * .56, x + side * 32, h * .44),
          pen..strokeWidth = 5,
        );
        c.drawOval(
          Rect.fromCenter(
            center: Offset(x + side * 12, h * .31),
            width: 10,
            height: 17,
          ),
          Paint()..color = const Color(0xff77a878),
        );
      }
    }
  }

  @override
  bool shouldRepaint(Branches oldDelegate) => row != oldDelegate.row;
}

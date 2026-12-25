part of 'main.dart';

const groupTitles = {
  '12steps': '12 Шагов',
  '12traditions': '12 Традиций',
  'promises': '12 Обещаний',
  'the_solution': 'Решение • любящий родитель',
  'laundry_list': '14 характерных особенностей',
  'flip-side-luandry-list': 'Оборотная сторона',
  'other-list': 'Другой список',
  'flip-side-other-list': 'Оборотная сторона Другого списка',
  'the_problem': 'Проблема',
  'aca-serenity-prayer': 'Молитва о душевном покое',
  'sample-meeting-format': 'Пример формата собрания',
};
void groupSource(String id) => link('${base}lit/base/$id/');
const traitSources = [
  'laundry_list',
  'flip-side-luandry-list',
  'other-list',
  'flip-side-other-list',
];
void traitHub({bool public = false}) {
  var parts = public
      ? traitSources.take(2).toList()
      : List<String>.from(v.get('_parts') ?? traitSources.take(2).toList());
  page(
    '14 характерных особенностей',
    () => StatefulBuilder(
      builder: (c, set) => list([
        tile(
          '14 черт попарно',
          () => openGroup('pairs', public: public),
          sub: 'Черта и её оборотная сторона. Вторую пару можно раскрыть.',
          icon: Icons.compare_arrows,
        ),
        for (final key in traitSources)
          tile(groupTitles[key]!, () => openGroup(key, public: public)),
        ExpansionTile(
          title: const Text('Конструктор чтения'),
          subtitle: const Text('Выберите варианты для каждого номера'),
          children: [
            for (final key in traitSources)
              CheckboxListTile(
                title: Text(groupTitles[key]!),
                value: parts.contains(key),
                onChanged: parts.length == 1 && parts.contains(key)
                    ? null
                    : (x) {
                        set(() {
                          parts = [
                            for (final k in traitSources)
                              if (k == key ? x! : parts.contains(k)) k,
                          ];
                        });
                        if (!public) {
                          pref('_parts', parts);
                        }
                      },
              ),
            FilledButton(
              onPressed: () => page(
                'Мой список',
                () => GroupReader('custom', public: public, parts: parts),
                annotations: public ? null : 'group-custom',
              ),
              child: const Text('Читать выбранное'),
            ),
          ],
        ),
        tile('Авторские подсказки', traits),
        tile(
          'Сводная таблица РКО',
          () => link(
            '${base}lit/wso/comline/2019-q2/#:~:text=Сводная%20таблица%20Списков',
          ),
          icon: Icons.open_in_new,
        ),
      ]),
    ),
  );
}

void openGroup(String id, {int start = 0, bool public = false}) => page(
  groupTitles[id] ?? '14 черт попарно',
  () => GroupReader(id, start: start, public: public),
  annotations: public ? null : 'group-$id',
);

class GroupReader extends StatefulWidget {
  const GroupReader(
    this.id, {
    super.key,
    this.start = 0,
    this.public = false,
    this.parts = const [],
  });
  final List<String> parts;
  final bool public;
  final int start;
  final String id;
  @override
  State<GroupReader> createState() => _GroupReaderState();
}

class _GroupReaderState extends State<GroupReader> {
  bool get paired => widget.id == 'pairs';
  List<String> get lines =>
      readings[widget.parts.firstOrNull ??
          (paired ? 'laundry_list' : widget.id)]!;
  late final anchors = List.generate(lines.length, (_) => GlobalKey());
  late int current = widget.start;
  late double size = typeSize;
  late bool focus = widget.start != 0;
  ColorScheme get colors => Theme.of(context).colorScheme;
  final expanded = <int>{};
  final scroll = ScrollController();
  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  void select(int i) {
    setState(() => current = i);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !scroll.hasClients) {
        return;
      }
      if (focus) {
        scroll.jumpTo(0);
        return;
      }
      final target = anchors[current].currentContext;
      if (target != null) {
        Scrollable.ensureVisible(
          target,
          alignment: 0,
          duration: transition,
          curve: Curves.easeOut,
        );
      }
    });
  }

  Widget paragraph(String text, int i, String source) {
    final style = TextStyle(fontSize: size, height: leading);
    if (widget.public) {
      return Text(text, style: style);
    }
    return annotated(
      scope: 'group-${widget.id}',
      chapter: groupTitles.keys.toList().indexOf(source),
      index: i,
      text: text,
      title: '${groupTitles[source]} • ${i + 1}',
      style: style,
      onTap: () => select(i),
    );
  }

  Widget section(String label, String id, int i) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Divider(height: 12),
      Text(
        label,
        style: TextStyle(fontWeight: FontWeight.bold, color: colors.primary),
      ),
      const SizedBox(height: 2),
      paragraph(readings[id]![i], i, id),
    ],
  );
  Widget item(int i) {
    final active = i == current;
    return Card(
      key: anchors[i],
      margin: const EdgeInsets.only(bottom: 4),
      color: active ? colors.primaryContainer : colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: active ? colors.primary : colors.outlineVariant,
          width: active ? 2 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => select(i),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: active ? colors.primary : colors.surface,
                    foregroundColor: active ? colors.onPrimary : colors.primary,
                    child: Text('${i + 1}'),
                  ),
                  if (active)
                    Padding(
                      padding: const EdgeInsets.only(left: 10),
                      child: Text(
                        'Читаем сейчас',
                        style: TextStyle(
                          color: colors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 3),
              if (widget.parts.isEmpty)
                paragraph(lines[i], i, paired ? 'laundry_list' : widget.id)
              else
                for (final source in widget.parts)
                  section(groupTitles[source]!, source, i),
              if (paired) ...[
                section('Оборотная сторона', 'flip-side-luandry-list', i),
                if (expanded.contains(i)) ...[
                  section('Другой список', 'other-list', i),
                  section(
                    'Оборотная сторона Другого списка',
                    'flip-side-other-list',
                    i,
                  ),
                ],
                TextButton(
                  onPressed: () => setState(() {
                    if (!expanded.remove(i)) {
                      expanded.add(i);
                    }
                  }),
                  child: Text(
                    expanded.contains(i)
                        ? 'Скрыть вторую пару'
                        : 'Показать вторую пару',
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sources = widget.parts.isNotEmpty
        ? widget.parts
        : paired
        ? [
            'laundry_list',
            'flip-side-luandry-list',
            'other-list',
            'flip-side-other-list',
          ]
        : [widget.id];
    return SafeArea(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: 'Уменьшить шрифт',
                onPressed: size <= 15
                    ? null
                    : () {
                        size -= 2;
                        select(current);
                      },
                icon: const Icon(Icons.text_decrease),
              ),
              Text('${size.toInt()}'),
              IconButton(
                tooltip: 'Увеличить шрифт',
                onPressed: size >= 35
                    ? null
                    : () {
                        size += 2;
                        select(current);
                      },
                icon: const Icon(Icons.text_increase),
              ),
              Flexible(
                child: TextButton(
                  onPressed: () {
                    focus = !focus;
                    select(current);
                  },
                  child: Text(focus ? 'Весь список' : 'По одному'),
                ),
              ),
              IconButton(
                tooltip: 'В начало',
                onPressed: () => select(0),
                icon: const Icon(Icons.first_page),
              ),
            ],
          ),
          LinearProgressIndicator(value: (current + 1) / lines.length),
          Expanded(
            child: SingleChildScrollView(
              controller: scroll,
              padding: const EdgeInsets.fromLTRB(12, 14, 12, 26),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 790),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (focus)
                        item(current)
                      else
                        for (int i = 0; i < lines.length; i++) item(i),
                      for (final id in sources) ...[
                        for (final note in credits[id] ?? const <String>[])
                          Text(note),
                        TextButton.icon(
                          onPressed: () => groupSource(id),
                          icon: const Icon(Icons.open_in_new, size: 17),
                          label: Text('РКО • ${groupTitles[id]}'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                    ),
                    onPressed: current == 0 ? null : () => select(current - 1),
                    child: const Text('Назад'),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '${current + 1} / ${lines.length}',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                    ),
                    onPressed: current == lines.length - 1
                        ? null
                        : () => select(current + 1),
                    child: const Text('Далее'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

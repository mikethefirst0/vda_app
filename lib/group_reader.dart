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
  'sample-meeting-format': 'Официальная преамбула',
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
    L.kitTraits,
    () => StatefulBuilder(
      builder: (c, set) => list([
        tile(
          L.grPairs,
          () => openGroup('pairs', public: public),
          sub: L.grPairsSub,
          icon: Icons.compare_arrows,
        ),
        for (final key in traitSources)
          tile(groupTitleLabel(key), () => openGroup(key, public: public)),
        ExpansionTile(
          title: Text(L.grBuilder),
          subtitle: Text(L.grBuilderSub),
          children: [
            for (final key in traitSources)
              CheckboxListTile(
                title: Text(groupTitleLabel(key)),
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
                L.grMyList,
                () => GroupReader('custom', public: public, parts: parts),
                annotations: public ? null : 'group-custom',
              ),
              child: Text(L.grReadChosen),
            ),
          ],
        ),
        tile(L.grTraitHints, traits),
        tile(
          L.grSummaryTable,
          () => link(
            '${base}lit/wso/comline/2019-q2/#:~:text=Сводная%20таблица%20Списков',
          ),
          icon: Icons.open_in_new,
        ),
      ]),
    ),
  );
}

/// Order of built-in group texts, matching the «Группы» menu.
const groupTextSequence = <String>[
  'aca-serenity-prayer',
  'the_problem',
  'pairs',
  'laundry_list',
  'flip-side-luandry-list',
  'other-list',
  'flip-side-other-list',
  'the_solution',
  '12steps',
  '12traditions',
  'promises',
  'sample-meeting-format',
];

Route<void> groupRoute(
  String id, {
  int start = 0,
  bool public = false,
  double? size,
  bool? focus,
}) => MaterialPageRoute(
  builder: (c) => Scaffold(
    appBar: AppBar(
      title: Text(groupTitleLabel(id)),
      actions: [
        if (!public)
          IconButton(
            tooltip: L.tooltipBookmarks,
            onPressed: () => openAnnotations('group-$id'),
            icon: const Icon(Icons.bookmarks_outlined),
          ),
      ],
    ),
    body: ListenableBuilder(
      listenable: v,
      builder: (_, _) => GroupReader(
        id,
        start: start,
        public: public,
        initialSize: size,
        initialFocus: focus,
      ),
    ),
  ),
);

void openGroup(String id, {int start = 0, bool public = false}) =>
    nav.currentState!.push(groupRoute(id, start: start, public: public));

class GroupReader extends StatefulWidget {
  const GroupReader(
    this.id, {
    super.key,
    this.start = 0,
    this.public = false,
    this.parts = const [],
    this.initialSize,
    this.initialFocus,
  });
  final List<String> parts;
  final bool public;
  final int start;
  final String id;
  final double? initialSize;
  final bool? initialFocus;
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
  late double size = widget.initialSize ?? typeSize;
  late bool focus = widget.initialFocus ?? widget.start != 0;
  ColorScheme get colors => Theme.of(context).colorScheme;
  final expanded = <int>{};
  final scroll = ScrollController();

  List<String> get sequence => widget.parts.isNotEmpty || widget.id == 'custom'
      ? const <String>[]
      : groupTextSequence;
  String? get previousText {
    final i = sequence.indexOf(widget.id);
    return i > 0 ? sequence[i - 1] : null;
  }

  String? get nextText {
    final i = sequence.indexOf(widget.id);
    return i >= 0 && i < sequence.length - 1 ? sequence[i + 1] : null;
  }

  void openText(String id, {int start = 0}) {
    Navigator.of(context).pushReplacement(
      groupRoute(
        id,
        start: start,
        public: widget.public,
        size: size,
        focus: focus,
      ),
    );
  }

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
      title: '${groupTitleLabel(source)} • ${i + 1}',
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
                        L.grReadingNow,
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
                  section(groupTitleLabel(source), source, i),
              if (paired) ...[
                section(L.grFlipLaundry, 'flip-side-luandry-list', i),
                if (expanded.contains(i)) ...[
                  section(L.grOtherList, 'other-list', i),
                  section(
                    L.grFlipOther,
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
                    expanded.contains(i) ? L.grHidePair : L.grShowPair,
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
    final prev = previousText;
    final next = nextText;
    return SafeArea(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: L.readerFontSmaller,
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
                tooltip: L.readerFontLarger,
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
                  child: Text(focus ? L.grWholeList : L.grOneByOne),
                ),
              ),
              IconButton(
                tooltip: L.grToStart,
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
                          label: Text(L.grSource(groupTitleLabel(id))),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (prev != null || next != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Tooltip(
                      message: prev == null ? L.grNoPrev : groupTitleLabel(prev),
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                        ),
                        onPressed: prev == null ? null : () => openText(prev),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.chevron_left, size: 18),
                            const SizedBox(width: 2),
                            Flexible(
                              child: Text(
                                L.grPrevText,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                softWrap: false,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Tooltip(
                      message: next == null ? L.grNoNext : groupTitleLabel(next),
                      child: FilledButton.tonal(
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                        ),
                        onPressed: next == null ? null : () => openText(next),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                L.grNextText,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                softWrap: false,
                              ),
                            ),
                            const SizedBox(width: 2),
                            const Icon(Icons.chevron_right, size: 18),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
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
                    onPressed: current == 0 && prev == null
                        ? null
                        : () => current == 0
                              ? openText(
                                  prev!,
                                  start: readings[prev]!.length - 1,
                                )
                              : select(current - 1),
                    child: Text(L.backAction),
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
                    onPressed: current == lines.length - 1 && next == null
                        ? null
                        : () => current == lines.length - 1
                              ? openText(next!)
                              : select(current + 1),
                    child: Text(L.nextAction),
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

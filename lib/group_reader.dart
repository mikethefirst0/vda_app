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
              onPressed: () =>
                  openGroup('custom', public: public, parts: parts),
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
  bool? focus,
  List<String> parts = const [],
}) => MaterialPageRoute(
  builder: (_) => ListenableBuilder(
    listenable: v,
    builder: (context, _) {
      final theme = readerTheme(Theme.of(context));
      final dark = theme.colorScheme.brightness == Brightness.dark;
      return Theme(
        data: theme,
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
              .copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: theme.colorScheme.surface,
              ),
          child: Scaffold(
            backgroundColor: theme.colorScheme.surface,
            body: SafeArea(
              child: GroupReader(
                id,
                start: start,
                public: public,
                parts: parts,
                initialFocus: focus,
              ),
            ),
          ),
        ),
      );
    },
  ),
);

void openGroup(
  String id, {
  int start = 0,
  bool public = false,
  List<String> parts = const [],
}) => nav.currentState!.push(
  groupRoute(id, start: start, public: public, parts: parts),
);

class GroupReader extends StatefulWidget {
  const GroupReader(
    this.id, {
    super.key,
    this.start = 0,
    this.public = false,
    this.parts = const [],
    this.initialFocus,
  });
  final List<String> parts;
  final bool public;
  final int start;
  final String id;
  final bool? initialFocus;
  @override
  State<GroupReader> createState() => _GroupReaderState();
}

class _GroupReaderState extends State<GroupReader> {
  bool get paired => widget.id == 'pairs';
  bool get custom => widget.id == 'custom';
  String get title => custom ? L.grMyList : groupTitleLabel(widget.id);
  List<String> get lines =>
      readings[widget.parts.firstOrNull ??
          (paired ? 'laundry_list' : widget.id)]!;
  late final anchors = List.generate(lines.length, (_) => GlobalKey());
  late int current = widget.start;
  late bool focus = widget.initialFocus ?? widget.start != 0;
  ColorScheme get colors => Theme.of(context).colorScheme;
  final expanded = <int>{};
  final scroll = ScrollController();

  List<String> get sequence =>
      widget.parts.isNotEmpty || custom ? const <String>[] : groupTextSequence;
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
      groupRoute(id, start: start, public: widget.public, focus: focus),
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
    final style = TextStyle(
      fontSize: typeSize,
      height: leading,
      color: colors.onSurface,
    );
    final align = readerJustify ? TextAlign.justify : TextAlign.start;
    if (widget.public) {
      return Text(text, style: style, textAlign: align);
    }
    return annotated(
      scope: 'group-${widget.id}',
      chapter: groupTitles.keys.toList().indexOf(source),
      index: i,
      text: text,
      title: '${groupTitleLabel(source)} • ${i + 1}',
      style: style,
      textAlign: align,
      onTap: () => select(i),
    );
  }

  Widget section(String label, String id, int i) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 14),
        Divider(height: 1, color: colors.outlineVariant),
        const SizedBox(height: 8),
        Text(
          label,
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: colors.primary,
          ),
        ),
        const SizedBox(height: 4),
        paragraph(readings[id]![i], i, id),
      ],
    );
  }

  Widget item(int i) {
    final active = i == current;
    final theme = Theme.of(context);
    return Padding(
      key: anchors[i],
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SizedBox(
                width: 48,
                height: 48,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => select(i),
                  child: Center(
                    child: Container(
                      width: 34,
                      height: 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: active ? colors.primary : null,
                        border: active
                            ? null
                            : Border.all(
                                color: colors.outlineVariant,
                                width: 1.5,
                              ),
                      ),
                      child: Text(
                        '${i + 1}',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: active
                              ? colors.onPrimary
                              : colors.onSurfaceVariant,
                          fontWeight: active
                              ? FontWeight.w700
                              : FontWeight.w600,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (active)
                Flexible(
                  child: Text(
                    L.grReadingNow,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (widget.parts.isEmpty)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: widget.public ? () => select(i) : null,
              child: paragraph(
                lines[i],
                i,
                paired ? 'laundry_list' : widget.id,
              ),
            )
          else
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => select(i),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final source in widget.parts)
                    section(groupTitleLabel(source), source, i),
                ],
              ),
            ),
          if (paired) ...[
            section(L.grFlipLaundry, 'flip-side-luandry-list', i),
            if (expanded.contains(i)) ...[
              section(L.grOtherList, 'other-list', i),
              section(L.grFlipOther, 'flip-side-other-list', i),
            ],
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => setState(() {
                  if (!expanded.remove(i)) {
                    expanded.add(i);
                  }
                }),
                child: Text(expanded.contains(i) ? L.grHidePair : L.grShowPair),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget topBar() {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
      child: Row(
        children: [
          const BackButton(),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall?.copyWith(
                height: 1.25,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          if (!widget.public)
            IconButton(
              tooltip: L.readerAppearance,
              onPressed: () => readerAppearance(context),
              icon: const Icon(Icons.format_size),
            ),
          if (!widget.public)
            IconButton(
              tooltip: L.tooltipBookmarks,
              onPressed: () =>
                  openAnnotations('group-${widget.id}', reader: true),
              icon: const Icon(Icons.bookmarks_outlined),
            ),
        ],
      ),
    );
  }

  Widget controls() => Padding(
    padding: const EdgeInsets.fromLTRB(8, 0, 4, 0),
    child: Row(
      children: [
        TextButton(
          style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
          onPressed: () {
            focus = !focus;
            select(current);
          },
          child: Text(focus ? L.grWholeList : L.grOneByOne),
        ),
        const Spacer(),
        IconButton(
          tooltip: L.grToStart,
          onPressed: current == 0 ? null : () => select(0),
          icon: const Icon(Icons.first_page),
        ),
      ],
    ),
  );

  Widget bottomBar() {
    final theme = Theme.of(context);
    final prev = previousText;
    final next = nextText;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 2, 4, 6),
      child: Row(
        children: [
          IconButton(
            tooltip: L.grPrevItem,
            onPressed: current == 0 && prev == null
                ? null
                : () => current == 0
                      ? openText(prev!, start: readings[prev]!.length - 1)
                      : select(current - 1),
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${current + 1} / ${lines.length}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 7),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: (current + 1) / lines.length,
                      minHeight: 3,
                      color: colors.primary,
                      backgroundColor: colors.outlineVariant.withValues(
                        alpha: .6,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: L.grNextItem,
            onPressed: current == lines.length - 1 && next == null
                ? null
                : () => current == lines.length - 1
                      ? openText(next!)
                      : select(current + 1),
            icon: const Icon(Icons.chevron_right),
          ),
        ],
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
    final theme = Theme.of(context);
    final margin = readerMargin;
    return Column(
      children: [
        topBar(),
        controls(),
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 640 + margin * 2),
              child: SingleChildScrollView(
                controller: scroll,
                padding: EdgeInsets.fromLTRB(margin, 8, margin, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (focus)
                      item(current)
                    else
                      for (int i = 0; i < lines.length; i++) item(i),
                    for (final id in sources) ...[
                      for (final note in credits[id] ?? const <String>[])
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            note,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: () => groupSource(id),
                          icon: const Icon(Icons.open_in_new, size: 17),
                          label: Text(L.grSource(groupTitleLabel(id))),
                        ),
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
        bottomBar(),
      ],
    );
  }
}

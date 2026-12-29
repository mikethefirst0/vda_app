part of 'main.dart';

/// Reader page tones, modelled on book-reader paper themes.
/// `null` paper means "follow the app theme".
typedef ReaderTone = ({Color? paper, Color ink, Color muted, Brightness tone});

const readerTones = <String, ReaderTone>{
  'Как в приложении': (
    paper: null,
    ink: Color(0xff000000),
    muted: Color(0xff000000),
    tone: Brightness.light,
  ),
  'Белая': (
    paper: Color(0xffffffff),
    ink: Color(0xff1c1b1a),
    muted: Color(0xff66625c),
    tone: Brightness.light,
  ),
  'Бумага': (
    paper: Color(0xfff8f1e3),
    ink: Color(0xff3b2f25),
    muted: Color(0xff6a5a45),
    tone: Brightness.light,
  ),
  'Серая': (
    paper: Color(0xff48484b),
    ink: Color(0xffeeeeee),
    muted: Color(0xffd4d4d8),
    tone: Brightness.dark,
  ),
  'Ночь': (
    paper: Color(0xff121212),
    ink: Color(0xffd9d4cb),
    muted: Color(0xff9d978e),
    tone: Brightness.dark,
  ),
};

String get readerToneName {
  final name = v.get('_rtheme');
  return readerTones.containsKey(name) ? name : readerTones.keys.first;
}

const readerMargins = {'Узкие': 14.0, 'Обычные': 24.0, 'Широкие': 38.0};
double get readerMargin =>
    readerMargins[v.get('_margins')] ?? readerMargins['Обычные']!;
bool get readerJustify => v.get('_justify') == true;

const readerSpacing = {'Плотно': 1.2, 'Обычно': 1.38, 'Свободно': 1.65};
String get readerSpacingName {
  var best = readerSpacing.keys.first;
  for (final e in readerSpacing.entries) {
    if ((e.value - leading).abs() < (readerSpacing[best]! - leading).abs()) {
      best = e.key;
    }
  }
  return best;
}

/// Theme for the reading surface: the app theme, or a fixed paper tone.
ThemeData readerTheme(ThemeData base) {
  final t = readerTones[readerToneName]!;
  final paper = t.paper;
  if (paper == null) {
    return base;
  }
  final seeded = ColorScheme.fromSeed(
    seedColor: palettes[v.get('_palette')] ?? palettes[defaultPalette]!,
    brightness: t.tone,
  );
  // Dark papers (the grey one above all) are lighter than a Material dark
  // surface, so accents are lifted to stay readable on them.
  Color lift(Color c) => t.tone == Brightness.dark
      ? Color.lerp(c, const Color(0xffffffff), .2)!
      : c;
  final scheme = seeded.copyWith(
    primary: lift(seeded.primary),
    error: lift(seeded.error),
    outline: Color.lerp(paper, t.ink, .6),
    surface: paper,
    onSurface: t.ink,
    onSurfaceVariant: t.muted,
    surfaceContainerLowest: paper,
    surfaceContainerLow: Color.lerp(paper, t.ink, .035),
    surfaceContainer: Color.lerp(paper, t.ink, .055),
    surfaceContainerHigh: Color.lerp(paper, t.ink, .075),
    surfaceContainerHighest: Color.lerp(paper, t.ink, .1),
    outlineVariant: Color.lerp(paper, t.ink, .16),
  );
  return base.copyWith(
    brightness: t.tone,
    colorScheme: scheme,
    scaffoldBackgroundColor: paper,
    canvasColor: paper,
    // Cards, dialogs, menus and fields follow the paper, not the app theme.
    cardTheme: base.cardTheme.copyWith(color: scheme.surfaceContainerLow),
    dialogTheme: base.dialogTheme.copyWith(
      backgroundColor: scheme.surfaceContainerHigh,
    ),
    popupMenuTheme: base.popupMenuTheme.copyWith(
      color: scheme.surfaceContainer,
    ),
    inputDecorationTheme: base.inputDecorationTheme.copyWith(
      fillColor: scheme.surfaceContainerLow,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: paper,
      foregroundColor: t.ink,
      surfaceTintColor: Colors.transparent,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
    ),
    iconTheme: IconThemeData(color: t.ink),
    textTheme: base.textTheme.apply(bodyColor: t.ink, displayColor: t.ink),
  );
}

/// Bottom sheet with live reading settings («Аа»).
void readerAppearance(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: Colors.transparent,
  barrierColor: const Color(0x1f000000),
  elevation: 0,
  // Leave the page visible above the sheet so changes preview live.
  constraints: BoxConstraints(
    maxWidth: 640,
    maxHeight: MediaQuery.sizeOf(context).height * .6,
  ),
  builder: (c) => ListenableBuilder(
    listenable: v,
    builder: (c, _) => Theme(
      data: readerTheme(Theme.of(nav.currentContext ?? c)),
      child: const _ReaderSheet(),
    ),
  ),
);

class _ReaderSheet extends StatelessWidget {
  const _ReaderSheet();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    Widget label(String s) => Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 8),
      child: Text(
        s,
        style: theme.textTheme.labelLarge?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
    );
    Widget segments(
      String key,
      List<String> values,
      String current,
      String Function(String) text,
    ) => SegmentedButton<String>(
      showSelectedIcon: false,
      segments: [
        for (final s in values) ButtonSegment(value: s, label: Text(text(s))),
      ],
      selected: {current},
      onSelectionChanged: (s) => key == '_leading'
          ? pref('_leading', readerSpacing[s.first])
          : pref(key, s.first),
    );
    return Material(
      color: scheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 10, bottom: 6),
                width: 32,
                height: 4,
                decoration: BoxDecoration(
                  color: scheme.onSurfaceVariant.withValues(alpha: .4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.tonal(
                            onPressed: typeSize > 15
                                ? () => pref('_size', typeSize - 1)
                                : null,
                            child: Tooltip(
                              message: L.readerFontSmaller,
                              child: Text(
                                'А',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontFamily: familyName,
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 64,
                          child: Text(
                            '${typeSize.round()}',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                        Expanded(
                          child: FilledButton.tonal(
                            onPressed: typeSize < 35
                                ? () => pref('_size', typeSize + 1)
                                : null,
                            child: Tooltip(
                              message: L.readerFontLarger,
                              child: Text(
                                'А',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontFamily: familyName,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    label(L.readerPageTone),
                    Row(
                      children: [
                        for (final e in readerTones.entries)
                          Expanded(child: _ToneSwatch(e.key, e.value)),
                      ],
                    ),
                    label(L.appearanceFontHead),
                    segments(
                      '_font',
                      const ['Системный', 'Книжный', 'Моно'],
                      v.get('_font') ?? 'Системный',
                      fontOptionLabel,
                    ),
                    label(L.readerLineHeight),
                    segments(
                      '_leading',
                      readerSpacing.keys.toList(),
                      readerSpacingName,
                      spacingOptionLabel,
                    ),
                    label(L.readerMarginsHead),
                    segments(
                      '_margins',
                      readerMargins.keys.toList(),
                      readerMargins.containsKey(v.get('_margins'))
                          ? v.get('_margins')
                          : 'Обычные',
                      marginOptionLabel,
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(L.readerJustifyTitle),
                      value: readerJustify,
                      onChanged: (x) => hapticPref('_justify', x),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(L.readerSwipeSectionTitle),
                      subtitle: Text(L.readerSwipeScreenSub),
                      value: v.get('_swipe') == 'Раздел',
                      onChanged: (x) =>
                          hapticPref('_swipe', x ? 'Раздел' : 'Экран'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToneSwatch extends StatelessWidget {
  const _ToneSwatch(this.name, this.tone);
  final String name;
  final ReaderTone tone;

  @override
  Widget build(BuildContext context) {
    final app = Theme.of(nav.currentContext ?? context).colorScheme;
    final paper = tone.paper ?? app.surface;
    final ink = tone.paper == null ? app.onSurface : tone.ink;
    final selected = readerToneName == name;
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: L.readerToneLabel(readerToneLabel(name)),
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => pref('_rtheme', name),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              AnimatedContainer(
                duration: transition,
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: paper,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: selected ? scheme.primary : scheme.outlineVariant,
                    width: selected ? 2.5 : 1,
                  ),
                ),
                child: Text(
                  'Аа',
                  style: TextStyle(
                    color: ink,
                    fontSize: 18,
                    fontFamily: familyName,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                readerToneLabel(name),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: selected ? scheme.primary : scheme.onSurfaceVariant,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Registers a paragraph's context so the reader can find the first
/// visible paragraph (resume position, position bookmarks).
class _ParaProbe extends StatefulWidget {
  const _ParaProbe(this.index, this.registry, this.child);
  final int index;
  final Map<int, BuildContext> registry;
  final Widget child;
  @override
  State<_ParaProbe> createState() => _ParaProbeState();
}

class _ParaProbeState extends State<_ParaProbe> {
  @override
  Widget build(BuildContext context) {
    widget.registry[widget.index] = context;
    return widget.child;
  }

  @override
  void dispose() {
    if (widget.registry[widget.index] == context) {
      widget.registry.remove(widget.index);
    }
    super.dispose();
  }
}

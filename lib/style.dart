part of 'main.dart';

/// Default palette: warm burgundy, inspired by ACA community sites
/// (see `docs/design/brand.md`). A saved `_palette` always wins.
const defaultPalette = 'Вишня';
const palettes = {
  defaultPalette: Color(0xff7a2e35),
  'Лес': green,
  'Лаванда': Color(0xff75528e),
  'Море': Color(0xff196587),
  'Терракота': Color(0xffa44428),
};
const feeds = ['ВДА', 'Внутренний ребёнок', 'Мой EPUB'];
List<String> feedOrder() => [
  ...{...List<String>.from(v.get('_order') ?? []), ...feeds},
].where(feeds.contains).toList();
List<String> enabledFeeds() => feedOrder()
    .where(
      (f) =>
          v.get('_hide:$f') != true &&
          (f != 'Мой EPUB' || v.get('book:2') != null),
    )
    .toList();
double get typeSize => (v.get('_size') ?? 19).toDouble();
double get leading => (v.get('_leading') ?? 1.38).toDouble();
bool get motion => v.get('_motion') != false;
Duration get transition => Motion.of(const Duration(milliseconds: 280));
String? get familyName => switch (v.get('_font')) {
  'Книжный' =>
    Platform.isWindows
        ? 'Georgia'
        : Platform.isIOS
        ? 'Georgia'
        : 'serif',
  'Моно' =>
    Platform.isWindows
        ? 'Consolas'
        : Platform.isIOS
        ? 'Menlo'
        : 'monospace',
  _ => null,
};

/// Deeper page and lifted containers, so cards read as layers in the dark
/// without borders or shadows.
ColorScheme calmDark(ColorScheme s) => s.copyWith(
  surface: Color.lerp(s.surface, const Color(0xff000000), .2),
  surfaceContainerLow: Color.lerp(
    s.surfaceContainerLow,
    s.surfaceContainerHigh,
    .4,
  ),
  surfaceContainer: Color.lerp(s.surfaceContainer, s.surfaceContainerHigh, .5),
);

ThemeData appTheme(Brightness brightness) {
  final seeded = ColorScheme.fromSeed(
    seedColor: palettes[v.get('_palette')] ?? palettes[defaultPalette]!,
    brightness: brightness,
  );
  final scheme = brightness == Brightness.dark ? calmDark(seeded) : seeded;
  final surface = v.get('_paper') == true && brightness == Brightness.light
      ? const Color(0xfffff5e0)
      : scheme.surface;
  return ThemeData(
    colorScheme: scheme,
    fontFamily: familyName,
    textTheme: appTextTheme,
    scaffoldBackgroundColor: surface,
    appBarTheme: AppBarTheme(backgroundColor: surface),
    navigationBarTheme: navigationTheme(
      scheme,
      // Cream paper keeps its warmth instead of the cooler tonal surface.
      surface == scheme.surface
          ? scheme.surfaceContainer
          : Color.alphaBlend(scheme.primary.withValues(alpha: 0.05), surface),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerLow,
      border: const OutlineInputBorder(borderRadius: Radii.chipR),
    ),
    pageTransitionsTheme: motion
        ? const PageTransitionsTheme(
            builders: {
              TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
              TargetPlatform.iOS: FadeForwardsPageTransitionsBuilder(),
              TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
              TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
              TargetPlatform.macOS: FadeForwardsPageTransitionsBuilder(),
            },
          )
        : PageTransitionsTheme(
            builders: {
              for (final p in TargetPlatform.values)
                p: const _InstantTransitions(),
            },
          ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: const RoundedRectangleBorder(borderRadius: Radii.cardR),
      margin: const EdgeInsets.symmetric(vertical: Space.xs / 2),
    ),
    chipTheme: const ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: Radii.chipR),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      shape: RoundedRectangleBorder(borderRadius: Radii.sheetR),
      showDragHandle: true,
    ),
    dialogTheme: const DialogThemeData(
      shape: RoundedRectangleBorder(borderRadius: Radii.sheetR),
    ),
    listTileTheme: const ListTileThemeData(
      minVerticalPadding: Space.xs,
      contentPadding: EdgeInsets.symmetric(horizontal: Space.md),
    ),
  );
}

/// Low bar with a soft rounded indicator; the selected label is also heavier,
/// so selection never depends on colour alone.
NavigationBarThemeData navigationTheme(ColorScheme scheme, Color background) =>
    NavigationBarThemeData(
      height: 72,
      elevation: 0,
      backgroundColor: background,
      indicatorColor: scheme.secondaryContainer,
      indicatorShape: const RoundedRectangleBorder(borderRadius: Radii.cardR),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: 24,
          color: states.contains(WidgetState.selected)
              ? scheme.onSecondaryContainer
              : scheme.onSurfaceVariant,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 12,
          height: 1.3,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
        );
      }),
    );

void pref(String id, dynamic x) => v.put(id, x, history: false);

/// Stored values (`labels`) never change with the language; `shown` is only
/// the visible text. Without `shown` the stored value is displayed as is.
Widget options(String key, List<String> labels, {List<String>? shown}) => Wrap(
  spacing: Space.xs,
  children: [
    for (final (i, l) in labels.indexed)
      ChoiceChip(
        label: Text(shown?[i] ?? l),
        selected: (v.get(key) ?? labels.first) == l,
        onSelected: (_) {
          Haptic.select();
          pref(key, l);
        },
      ),
  ],
);
void appearance() => page(
  () => L.appearanceTitle,
  () => list([
    head(L.appearanceLanguageHead),
    Wrap(
      spacing: Space.xs,
      children: [
        for (final (value, label) in [
          (null, L.languageSystem),
          ('ru', L.languageRussian),
          ('en', L.languageEnglish),
        ])
          ChoiceChip(
            label: Text(label),
            selected: (v.get('_locale') as String?) == value,
            onSelected: (_) => pref('_locale', value),
          ),
      ],
    ),
    Padding(
      padding: const EdgeInsets.only(top: Space.xs),
      child: Text(L.languageNote),
    ),
    head(L.appearanceThemeHead),
    options(
      '_theme',
      ['Системная', 'Светлая', 'Тёмная'],
      shown: [L.themeSystem, L.themeLight, L.themeDark],
    ),
    head(L.appearancePaletteHead),
    Wrap(
      spacing: Space.xs,
      children: [
        for (final e in palettes.entries)
          ChoiceChip(
            avatar: CircleAvatar(backgroundColor: e.value),
            label: Text(paletteLabel(e.key)),
            selected: (v.get('_palette') ?? defaultPalette) == e.key,
            onSelected: (_) => pref('_palette', e.key),
          ),
      ],
    ),
    SwitchListTile(
      title: Text(L.appearancePaperTitle),
      subtitle: Text(L.appearancePaperSub),
      value: v.get('_paper') == true,
      onChanged: (x) => hapticPref('_paper', x),
    ),
    SwitchListTile(
      title: Text(L.appearanceMotionTitle),
      subtitle: Text(L.appearanceMotionSub),
      value: motion,
      onChanged: (x) => hapticPref('_motion', x),
    ),
    SwitchListTile(
      title: Text(L.appearanceHapticsTitle),
      subtitle: Text(L.appearanceHapticsSub),
      value: Haptic.enabled,
      onChanged: (x) {
        pref('_haptics', x);
        if (x) Haptic.select();
      },
    ),
    head(L.appearanceSwipeHead),
    options(
      '_swipe',
      ['Экран', 'Раздел'],
      shown: [L.swipeScreen, L.swipeSection],
    ),
    head(L.appearanceFontHead),
    options(
      '_font',
      ['Системный', 'Книжный', 'Моно'],
      shown: [L.fontSystem, L.fontBook, L.fontMono],
    ),
    head(L.appearanceScaleHead),
    options('_scale', ['100%', '90%', '110%', '120%']),
    head(L.appearanceReadingHead(typeSize.round())),
    Slider(
      min: 15,
      max: 35,
      divisions: 20,
      value: typeSize,
      onChanged: (n) => hapticPref('_size', n),
    ),
    Text(L.appearanceLeading(leading.toStringAsFixed(2))),
    Slider(
      min: 1.15,
      max: 2.05,
      divisions: 18,
      value: leading,
      onChanged: (n) => hapticPref('_leading', n),
    ),
    Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          L.appearancePreview,
          style: TextStyle(fontSize: typeSize, height: leading),
        ),
      ),
    ),
  ]),
);
void manageFeeds() => page(
  () => L.feedsTitle,
  () => Builder(
    builder: (c) {
      final order = feedOrder();
      return list([
        head(L.feedsOrderHead),
        SwitchListTile(
          title: Text(L.feedsAutoTitle),
          subtitle: Text(L.feedsAutoSub),
          value: v.get('_autoDay') == true,
          onChanged: (x) {
            pref('_autoDay', x);
            if (x) {
              unawaited(refreshFeed());
            }
          },
        ),
        Text(L.feedsDragHint),
        ReorderableListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          itemCount: order.length,
          onReorderItem: (from, to) {
            order.insert(to, order.removeAt(from));
            pref('_order', order);
          },
          itemBuilder: (_, i) {
            final f = order[i];
            return Card(
              key: ValueKey(f),
              child: ListTile(
                leading: ReorderableDragStartListener(
                  index: i,
                  child: const Padding(
                    padding: EdgeInsets.all(6),
                    child: Icon(Icons.drag_handle),
                  ),
                ),
                title: Text(feedLabel(f)),
                subtitle: Text(
                  f == 'Мой EPUB' && v.get('book:2') == null
                      ? L.feedNotLoaded
                      : enabledFeeds().firstOrNull == f
                      ? L.feedPrimary
                      : v.get('_hide:$f') == true
                      ? L.feedHidden
                      : L.feedEnabled,
                ),
                trailing: Switch(
                  value: v.get('_hide:$f') != true,
                  onChanged: (x) => hapticPref('_hide:$f', !x),
                ),
                onTap: () {
                  order.insert(0, order.removeAt(i));
                  pref('_order', order);
                  pref('_hide:$f', false);
                },
              ),
            );
          },
        ),
        Text(L.feedsTapHint),
        if (v.get('book:2') == null) tile(L.feedsLoadOwn, () => load(2)),
      ]);
    },
  ),
);
({String topic, String quote}) excerpt(String raw, {bool epub = false}) {
  final lines = raw
      .split('\n')
      .map((l) => l.trim())
      .where((l) => l.isNotEmpty)
      .toList();
  if (lines.isEmpty) {
    return (topic: '', quote: '');
  }
  final date = RegExp(
    '^0?[0-9]{1,2} (?:${months.join("|")})(?:[.,:]| |\$)',
    caseSensitive: false,
  );
  final at = lines.take(4).toList().indexWhere(date.hasMatch);
  final start = at >= 0
      ? at + 1
      : !epub && lines.length >= 3
      ? 2
      : 0;
  final text = lines.skip(start).toList();
  if (text.isEmpty) {
    return (topic: '', quote: '');
  }
  final first = text.first;
  final hasTopic = first.length <= 68 && !first.startsWith('«');
  final topic = hasTopic ? first.replaceFirst(RegExp(r'\.$'), '') : '';
  final rest = text.skip(hasTopic ? 1 : 0).firstOrNull ?? '';
  final end = rest.startsWith('«')
      ? rest.indexOf('»')
      : rest.indexOf(RegExp(r'[.!?](?:\s|$)'));
  var quote = end >= 0 ? rest.substring(0, end + 1) : rest;
  if (quote.length > 110) {
    final cut = quote.lastIndexOf(' ', 108);
    quote = '${quote.substring(0, cut > 60 ? cut : 108)}…';
  }
  return (topic: topic, quote: quote);
}

bool fetching = false;
Future<void> refreshFeed() async {
  final now = DateTime.now();
  final today = '${now.year}-${now.month}-${now.day}';
  if (fetching ||
      v.get('_autoDay') != true ||
      !enabledFeeds().any((n) => n != 'Мой EPUB') ||
      v.get('_lastDay') == today) {
    return;
  }
  fetching = true;
  try {
    final data = await getDay(now);
    if (data.isNotEmpty) {
      pref('_lastDay', today);
    }
  } catch (_) {
    /* Leave the offline reading in place. */
  } finally {
    fetching = false;
  }
}

void quiet() => page(() => L.homeBlockQuiet, () => const Quiet());

class Quiet extends StatefulWidget {
  const Quiet({super.key});
  @override
  State<Quiet> createState() => _QuietState();
}

class _QuietState extends State<Quiet> with SingleTickerProviderStateMixin {
  late final AnimationController pulse = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 5),
  );
  bool running = true;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (motion && !MediaQuery.disableAnimationsOf(context) && running) {
      pulse.repeat(reverse: true);
    } else {
      pulse.stop();
    }
  }

  @override
  void dispose() {
    pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return list([
      const SizedBox(height: 32),
      Text(
        L.quietBody,
        style: const TextStyle(fontSize: 21, height: 1.5),
        textAlign: TextAlign.center,
      ),
      SizedBox(
        height: 310,
        child: AnimatedBuilder(
          animation: pulse,
          builder: (_, child) {
            final t = Curves.easeInOut.transform(pulse.value);
            return Stack(
              alignment: Alignment.center,
              children: [
                for (final size in [254.0, 208.0, 162.0])
                  Transform.scale(
                    scale: .78 + .3 * t,
                    child: Container(
                      width: size,
                      height: size,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: scheme.primary.withValues(alpha: .09),
                      ),
                    ),
                  ),
                Icon(
                  Icons.spa_rounded,
                  color: scheme.primary,
                  size: 64 + 18 * t,
                ),
              ],
            );
          },
        ),
      ),
      if (motion && !MediaQuery.disableAnimationsOf(context))
        TextButton(
          onPressed: () => setState(() {
            running = !running;
            if (running) {
              pulse.repeat(reverse: true);
            } else {
              pulse.stop();
            }
          }),
          child: Text(running ? L.quietStopMotion : L.quietResumeMotion),
        ),
      FilledButton(
        onPressed: () => Navigator.pop(context),
        child: Text(L.quietFinish),
      ),
    ]);
  }
}

Widget dayCard(DateTime d) => Builder(
  builder: (c) {
    final scheme = Theme.of(c).colorScheme;
    final name = enabledFeeds().firstOrNull;
    final book = v.get('book:2');
    final at = book?['dates'][dateLabel(d)];
    final snippet = name == 'Мой EPUB'
        ? excerpt(
            at == null
                ? ''
                : (book['chapters'][at]['lines'] as List).take(4).join('\n'),
            epub: true,
          )
        : excerpt(v.get('_reading:${dateLabel(d)}')?[name]?['text'] ?? '');
    final hasText = snippet.topic.isNotEmpty || snippet.quote.isNotEmpty;
    void open() => name == 'Мой EPUB' ? readBook(2, at) : dayReading(d);
    if (name == null) {
      return tile(L.dayCardSetup, manageFeeds);
    }
    const radius = BorderRadius.all(Radius.circular(Radii.sheet));
    final text = Theme.of(c).textTheme;
    final ink = scheme.onPrimaryContainer;
    return Pressable(
      scale: 0.98,
      child: AnimatedContainer(
        duration: transition,
        margin: const EdgeInsets.symmetric(vertical: Space.xs),
        decoration: BoxDecoration(
          borderRadius: radius,
          color: scheme.primaryContainer,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radius,
            onTap: withTap(open),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.md,
                Space.sm,
                Space.sm,
                Space.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      blockBadge(
                        Icons.auto_stories_outlined,
                        color: scheme.surface,
                        onColor: scheme.primary,
                      ),
                      const SizedBox(width: Space.sm),
                      Expanded(
                        child: Text(
                          feedLabel(name),
                          style: text.titleSmall?.copyWith(color: ink),
                        ),
                      ),
                      IconButton(
                        tooltip: L.dayCardSetup,
                        onPressed: manageFeeds,
                        icon: Icon(Icons.tune, color: ink),
                      ),
                    ],
                  ),
                  const SizedBox(height: Space.xs),
                  if (snippet.topic.isNotEmpty)
                    Text(
                      snippet.topic,
                      style: text.headlineMedium?.copyWith(color: ink),
                    ),
                  if (snippet.quote.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 7),
                      child: Text(
                        snippet.quote,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 19, height: 1.4, color: ink),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      hasText
                          ? L.dayCardReadFull
                          : name == 'Мой EPUB'
                          ? L.dayCardOpenBook
                          : L.dayCardLoadFeed,
                      style: text.titleSmall?.copyWith(color: ink),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  },
);

/// Used when the in-app motion switch is off: screens swap without animation.
class _InstantTransitions extends PageTransitionsBuilder {
  const _InstantTransitions();
  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => child;
}

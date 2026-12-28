part of 'main.dart';

Future<void> link(String url) async {
  try {
    if (await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication)) {
      return;
    }
  } catch (_) {}
  say(L.linkError);
}

const base = 'https://adultchildren.ru/';
void daily() => page(
  L.dailyTitle,
  () => list([
    tile(L.feedsTitle, manageFeeds, sub: L.dailyManageSub),
    tile(
      L.dailyReadToday(dateText(DateTime.now())),
      () => dayReading(DateTime.now()),
      sub: L.dailyReadTodaySub,
    ),
    tile(L.dailyPickDate, () async {
      final now = DateTime.now();
      final d = await showDatePicker(
        context: nav.currentContext!,
        firstDate: DateTime(2020),
        lastDate: now,
        initialDate: now,
      );
      if (d != null) {
        dayReading(d);
      }
    }),
    Text(L.dailyNote),
    if (v.get('book:2') == null) tile(L.dailyLoadEpub, () => load(2)),
    tile(L.dailyRkoTitle, () => link('${base}lit/'), sub: L.dailyRkoSub),
    tile(
      L.dailyEnglishTitle,
      () => link('https://adultchildren.org/literature/meditation/'),
    ),
  ]),
);
Future<void> load(int slot) async {
  try {
    final file = await FilePicker.pickFile();
    if (file == null) {
      return;
    }
    await afterUnlock();
    if (!file.name.toLowerCase().endsWith('.epub')) {
      say(L.epubChoose);
      return;
    }
    final bytes = await readPickedFile(
      file,
      maxBytes: maxEpubBytes,
      tooLargeMessage: L.epubTooLarge,
    );
    final b = await compute(parseBook, bytes);
    final previous = v.get('book:$slot');
    if (previous != null && !await confirm(L.epubReplaceConfirm)) {
      return;
    }
    await afterUnlock();
    final saved = Map<String, dynamic>.from(b);
    if (slot >= books.length) {
      final oldName = previous is Data
          ? (previous['name'] as String?)?.trim()
          : null;
      saved['name'] = oldName != null && oldName.isNotEmpty
          ? oldName
          : cleanEpubName(file.name, saved);
    }
    v.put('book:$slot', saved, history: false);
    readBook(slot);
  } on FileTooLargeException catch (e) {
    say(e.message);
  } catch (_) {
    say(L.epubReadFailed);
  }
}

Widget library() {
  final extra = extraBookSlots();
  return list([
    tile(
      L.transferTitle,
      bookTransfer,
      sub: L.transferTileSub,
      icon: Icons.upload_file,
    ),
    tile(L.libraryQuotesTile, quoteShelf, icon: Icons.format_quote_rounded),
    tile(L.libraryDailyTile, daily),
    for (final (i, _) in books.indexed)
      Builder(
        builder: (context) {
          final book = v.get('book:$i');
          return Card(
            child: ListTile(
              contentPadding: const EdgeInsets.only(
                left: 16,
                right: 5,
                top: 5,
                bottom: 5,
              ),
              title: Text(
                bookSlotLabel(i),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: book == null
                  ? null
                  : Text(
                      L.libraryContinue(
                        (v.get("pos:${book["id"]}") ?? 0) + 1,
                        book["chapters"].length,
                      ),
                    ),
              onTap: () => book == null ? load(i) : readBook(i),
              trailing: book == null
                  ? TextButton.icon(
                      onPressed: () => load(i),
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('EPUB', style: TextStyle(fontSize: 13)),
                    )
                  : PopupMenuButton<String>(
                      tooltip: L.libraryBookActions,
                      onSelected: (_) => load(i),
                      itemBuilder: (_) => [
                        PopupMenuItem(
                          value: 'replace',
                          child: Text(L.libraryReplaceEpub),
                        ),
                      ],
                    ),
            ),
          );
        },
      ),
    if (extra.isNotEmpty) ...[
      head(L.libraryOtherBooks),
      for (final i in extra)
        Builder(
          builder: (context) {
            final book = v.get('book:$i') as Data?;
            return Card(
              child: ListTile(
                contentPadding: const EdgeInsets.only(
                  left: 16,
                  right: 5,
                  top: 5,
                  bottom: 5,
                ),
                title: Text(
                  bookTitle(i, book),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  L.libraryContinue(
                    (v.get("pos:${book?["id"]}") ?? 0) + 1,
                    (book?["chapters"] as List?)?.length ?? 0,
                  ),
                ),
                onTap: () => readBook(i),
                trailing: PopupMenuButton<String>(
                  tooltip: L.libraryBookActions,
                  onSelected: (action) {
                    if (action == 'replace') {
                      load(i);
                    } else if (action == 'delete') {
                      deleteBook(i);
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'replace',
                      child: Text(L.libraryReplaceEpub),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text(L.libraryDeleteBook),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
    ],
    tile(L.libraryParentMaterials, parentPath),
    Text(L.libraryNote),
  ]);
}

void readBook(int slot, [int? at, int startLine = 0, String highlight = '']) {
  final b = v.get('book:$slot');
  if (b != null) {
    nav.currentState!.push(
      MaterialPageRoute(
        builder: (_) => BookScreen(slot, b, at, startLine, highlight),
      ),
    );
  }
}

/// Экран книги: обычный вид с панелями или чтение во весь экран.
class BookScreen extends StatefulWidget {
  const BookScreen(
    this.slot,
    this.book,
    this.start,
    this.startLine,
    this.highlight, {
    super.key,
  });
  final int slot, startLine;
  final Data book;
  final int? start;
  final String highlight;
  @override
  State<BookScreen> createState() => _BookScreenState();
}

class _BookScreenState extends State<BookScreen> {
  bool full = v.get('_fullread') == true;
  void apply() => SystemChrome.setEnabledSystemUIMode(
    full ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge,
  );
  @override
  void initState() {
    super.initState();
    if (full) {
      apply();
    }
  }

  @override
  void dispose() {
    if (full) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
    super.dispose();
  }

  void toggle() {
    setState(() => full = !full);
    pref('_fullread', full);
    apply();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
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
              child: BookReader(
                widget.slot,
                widget.book,
                widget.start,
                startLine: widget.startLine,
                highlight: widget.highlight,
                full: full,
                onFull: toggle,
                title: bookTitle(widget.slot, widget.book),
              ),
            ),
          ),
        ),
      );
    },
  );
}

TextSpan foundText(String line, String query, ColorScheme scheme) {
  if (query.isEmpty) {
    return TextSpan(text: line);
  }
  final spans = <TextSpan>[];
  int offset = 0;
  for (final m in RegExp(
    RegExp.escape(query),
    caseSensitive: false,
    unicode: true,
  ).allMatches(line)) {
    spans.add(TextSpan(text: line.substring(offset, m.start)));
    spans.add(
      TextSpan(
        text: m[0],
        style: TextStyle(
          backgroundColor: scheme.brightness == Brightness.dark
              ? const Color(0xffffcd64)
              : const Color(0xffffdf72),
          color: const Color(0xff241500),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
    offset = m.end;
  }
  spans.add(TextSpan(text: line.substring(offset)));
  return TextSpan(children: spans);
}

class BookReader extends StatefulWidget {
  const BookReader(
    this.slot,
    this.book,
    this.start, {
    super.key,
    this.startLine = 0,
    this.highlight = '',
    this.full = false,
    this.onFull,
    this.title = '',
  });
  final bool full;
  final VoidCallback? onFull;
  final int startLine;
  final String highlight, title;
  final int slot;
  final Data book;
  final int? start;
  @override
  State<BookReader> createState() => _BookReaderState();
}

class _BookReaderState extends State<BookReader> {
  List get chapters => widget.book['chapters'];
  String get id => widget.book['id'];
  late int pos = (widget.start ?? v.get('pos:$id') ?? 0).clamp(
    0,
    chapters.length - 1,
  );
  late int anchor = widget.start == null && widget.startLine == 0
      ? _savedLine()
      : widget.startLine;
  int serial = 0;
  late String query = widget.highlight;
  final scroll = ScrollController(keepScrollOffset: false);
  final viewport = GlobalKey();
  final shown = <int, BuildContext>{};
  final within = ValueNotifier<double>(0);
  final words = <int, int>{};
  double travel = 0;

  int _savedLine() {
    final saved = v.get('posline:$id');
    final lines = (chapters[pos]['lines'] as List).length;
    return saved is int && saved > 0 && saved < lines ? saved : 0;
  }

  @override
  void dispose() {
    scroll.dispose();
    within.dispose();
    super.dispose();
  }

  void go(int chapter, [int line = 0, String term = '']) {
    if (!mounted || chapter < 0 || chapter >= chapters.length) {
      return;
    }
    setState(() {
      pos = chapter;
      anchor = line;
      query = term;
      serial++;
      within.value = 0;
    });
    v.put('pos:$id', pos, history: false);
    v.put('posline:$id', line, history: false);
  }

  /// Index of the first paragraph whose bottom is below the top edge.
  int? firstVisible() {
    final box = viewport.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.attached) {
      return null;
    }
    final top = box.localToGlobal(Offset.zero).dy;
    int? best;
    for (final e in shown.entries) {
      final r = e.value.findRenderObject() as RenderBox?;
      if (r == null || !r.attached || !r.hasSize) {
        continue;
      }
      final y = r.localToGlobal(Offset.zero).dy;
      if (y + r.size.height > top + 4 && (best == null || e.key < best)) {
        best = e.key;
      }
    }
    return best;
  }

  void rememberPlace() {
    final line = firstVisible();
    if (line != null && line != v.get('posline:$id')) {
      v.put('posline:$id', line, history: false);
    }
  }

  void measure() {
    if (WidgetsBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          measure();
        }
      });
      return;
    }
    if (!scroll.hasClients || scroll.positions.length != 1) {
      return;
    }
    final p = scroll.position;
    final range = p.maxScrollExtent - p.minScrollExtent;
    within.value = range <= 0
        ? 1
        : ((p.pixels - p.minScrollExtent) / range).clamp(0, 1).toDouble();
  }

  int chapterWords(int n) => words[n] ??= [
    for (final l in chapters[n]['lines'] as List)
      RegExp(r'\S+').allMatches('$l').length,
  ].fold(0, (a, b) => a + b);

  String remaining(double fraction) {
    final minutes = (chapterWords(pos) * (1 - fraction) / 180).ceil();
    if (fraction >= .995 || minutes <= 0) {
      return L.readerEndOfSection;
    }
    return minutes < 60
        ? L.readerMinutesLeft(minutes)
        : L.readerHoursLeft(minutes ~/ 60);
  }

  void flip(int delta) {
    if (!scroll.hasClients || scroll.positions.length != 1) {
      return;
    }
    final p = scroll.position;
    if (v.get('_swipe') == 'Раздел' ||
        (delta == 1 ? p.extentAfter : p.extentBefore) < 2) {
      go(pos + delta);
      return;
    }
    final target = (p.pixels + delta * p.viewportDimension * .88)
        .clamp(p.minScrollExtent, p.maxScrollExtent)
        .toDouble();
    if (motion) {
      scroll.animateTo(target, duration: transition, curve: Curves.easeOut);
    } else {
      scroll.jumpTo(target);
    }
  }

  void contents() => page(
    L.readerContents,
    () => Builder(
      builder: (c) {
        final scheme = Theme.of(c).colorScheme;
        return ListView.builder(
          controller: ScrollController(
            initialScrollOffset: math.max(0, (pos - 3) * 64.0),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          itemExtent: 64,
          itemCount: chapters.length,
          itemBuilder: (_, i) {
            final current = i == pos;
            return ListTile(
              selected: current,
              selectedTileColor: scheme.secondaryContainer,
              selectedColor: scheme.onSecondaryContainer,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              leading: SizedBox(
                width: 36,
                child: Text(
                  '${i + 1}',
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontFeatures: const [FontFeature.tabularFigures()],
                    color: current
                        ? scheme.onSecondaryContainer
                        : scheme.onSurfaceVariant,
                  ),
                ),
              ),
              title: Text(
                '${chapters[i]["title"]}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: current ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
              trailing: current
                  ? const Icon(Icons.auto_stories_outlined, size: 20)
                  : null,
              onTap: () {
                nav.currentState!.pop();
                go(i);
              },
            );
          },
        );
      },
    ),
    reader: true,
  );
  void marks() => openAnnotations(
    id,
    chapters: chapters,
    jump: (c, i, text) => go(c, i, text),
    reader: true,
  );
  Future<void> search() async {
    final q = await ask(L.readerSearchTitle, initial: query, reader: true);
    if (!mounted || q == null || q.isEmpty) {
      return;
    }
    final hits = <(int, int, String)>[];
    final pattern = RegExp(
      RegExp.escape(q),
      caseSensitive: false,
      unicode: true,
    );
    for (final (n, ch) in chapters.indexed) {
      for (final (i, line) in (ch['lines'] as List).indexed) {
        final m = pattern.firstMatch(line);
        if (m == null) {
          continue;
        }
        final start = (m.start - 45).clamp(0, m.start);
        hits.add((n, i, (start > 0 ? '…' : '') + line.substring(start)));
      }
    }
    page(
      L.readerSearchFound(hits.length),
      () => hits.isEmpty
          ? Center(child: Text(L.readerSearchEmpty))
          : ListView.builder(
              itemCount: hits.length,
              itemBuilder: (c, i) {
                final (n, a, s) = hits[i];
                return Card(
                  child: ListTile(
                    title: Text(
                      chapters[n]['title'],
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text.rich(
                      foundText(s, q, Theme.of(c).colorScheme),
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () {
                      Navigator.pop(c);
                      go(n, a, q);
                    },
                  ),
                );
              },
            ),
      reader: true,
    );
  }

  Widget para(int i) {
    final line = chapters[pos]['lines'][i] as String;
    final image = widget.book['illustrations']?[line];
    final Widget child;
    if (image != null) {
      child = Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: GestureDetector(
          onTap: () => page(
            L.readerIllustration,
            () => InteractiveViewer(
              maxScale: 6,
              child: Center(child: Image.memory(base64Decode(image))),
            ),
            reader: true,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.memory(
              base64Decode(image),
              errorBuilder: (_, _, _) => Text(line),
            ),
          ),
        ),
      );
    } else if (RegExp(r'^[ _…\.\-]{5,}$').hasMatch(line)) {
      child = const SizedBox.shrink();
    } else {
      final heading = i == 0;
      final scheme = Theme.of(context).colorScheme;
      child = Padding(
        padding: heading
            ? const EdgeInsets.only(top: 28, bottom: 20)
            : const EdgeInsets.only(bottom: 3),
        child: annotated(
          scope: id,
          chapter: pos,
          index: i,
          text: line,
          title: chapters[pos]['title'],
          query: query,
          workbook: widget.slot == 1 || widget.slot == 3,
          textAlign: heading
              ? TextAlign.start
              : readerJustify
              ? TextAlign.justify
              : TextAlign.start,
          style: heading
              ? TextStyle(
                  fontSize: typeSize * 1.42,
                  height: 1.22,
                  letterSpacing: -.2,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface,
                )
              : TextStyle(
                  fontSize: typeSize,
                  height: leading,
                  color: scheme.onSurface,
                ),
        ),
      );
    }
    return _ParaProbe(i, shown, child);
  }

  Widget chapterEnd() {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final last = pos + 1 >= chapters.length;
    return Padding(
      padding: const EdgeInsets.only(top: 36, bottom: 64),
      child: Column(
        children: [
          Container(width: 48, height: 1, color: scheme.outlineVariant),
          const SizedBox(height: 22),
          if (last)
            Text(
              L.readerEndOfBook,
              style: theme.textTheme.titleMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            )
          else
            FilledButton.tonalIcon(
              onPressed: () => go(pos + 1),
              iconAlignment: IconAlignment.end,
              icon: const Icon(Icons.arrow_forward),
              label: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 260),
                child: Text(
                  '${chapters[pos + 1]["title"]}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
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
          Expanded(
            child: Text(
              widget.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall?.copyWith(
                height: 1.25,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          IconButton(
            tooltip: L.tooltipSearch,
            onPressed: search,
            icon: const Icon(Icons.search),
          ),
          IconButton(
            tooltip: L.readerAppearance,
            onPressed: () => readerAppearance(context),
            icon: const Icon(Icons.format_size),
          ),
          IconButton(
            tooltip: L.readerMarks,
            onPressed: marks,
            icon: const Icon(Icons.bookmarks_outlined),
          ),
          if (widget.onFull != null)
            IconButton(
              tooltip: L.readerFullscreen,
              onPressed: widget.onFull,
              icon: const Icon(Icons.fullscreen),
            ),
        ],
      ),
    );
  }

  Widget progress(double fraction, {double height = 3}) {
    final scheme = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: LinearProgressIndicator(
        value: ((pos + fraction) / chapters.length).clamp(0, 1).toDouble(),
        minHeight: height,
        color: scheme.primary,
        backgroundColor: scheme.outlineVariant.withValues(alpha: .6),
      ),
    );
  }

  Widget bottomBar() {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 2, 4, 6),
      child: Row(
        children: [
          IconButton(
            tooltip: L.readerPrevSection,
            onPressed: pos > 0 ? () => go(pos - 1) : null,
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(
            child: Semantics(
              button: true,
              label: L.readerContents,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: contents,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  child: ValueListenableBuilder<double>(
                    valueListenable: within,
                    builder: (_, f, _) => Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.format_list_bulleted,
                              size: 16,
                              color: scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                '${chapters[pos]["title"]}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelLarge,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          L.readerSectionOf(
                            pos + 1,
                            chapters.length,
                            remaining(f),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 7),
                        progress(f),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: L.readerNextSection,
            onPressed: pos + 1 < chapters.length ? () => go(pos + 1) : null,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }

  Widget fullFooter() {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(left: 20),
      child: Row(
        children: [
          Expanded(
            child: ValueListenableBuilder<double>(
              valueListenable: within,
              builder: (_, f, _) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${pos + 1} / ${chapters.length} • ${chapters[pos]["title"]}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 5),
                  progress(f, height: 2),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: L.readerShowBars,
            onPressed: widget.onFull,
            icon: const Icon(Icons.fullscreen_exit, size: 20),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final count = (chapters[pos]['lines'] as List).length;
    const center = ValueKey('anchor');
    final margin = readerMargin;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        measure();
      }
    });
    return Column(
      children: [
        if (!widget.full) topBar(),
        if (query.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: InputChip(
              avatar: const Icon(Icons.search, size: 18),
              label: Text(query, maxLines: 1, overflow: TextOverflow.ellipsis),
              onDeleted: () => setState(() => query = ''),
            ),
          ),
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 640 + margin * 2),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onHorizontalDragStart: (_) => travel = 0,
                onHorizontalDragUpdate: (d) => travel += d.delta.dx,
                onHorizontalDragEnd: (d) {
                  if (travel.abs() > 48 ||
                      d.velocity.pixelsPerSecond.dx.abs() > 280) {
                    flip(travel < 0 ? 1 : -1);
                  }
                },
                child: NotificationListener<ScrollNotification>(
                  onNotification: (n) {
                    if (n.depth == 0) {
                      measure();
                      if (n is ScrollEndNotification) {
                        // Layout of the final scroll offset lands next frame.
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (mounted) {
                            rememberPlace();
                          }
                        });
                      }
                    }
                    return false;
                  },
                  child: Padding(
                    key: viewport,
                    padding: EdgeInsets.symmetric(horizontal: margin),
                    child: CustomScrollView(
                      key: ValueKey(serial),
                      controller: scroll,
                      center: center,
                      slivers: [
                        if (anchor > 0)
                          SliverList.builder(
                            itemCount: anchor,
                            itemBuilder: (_, i) => para(anchor - i - 1),
                          ),
                        SliverList.builder(
                          key: center,
                          itemCount: count - anchor,
                          itemBuilder: (_, i) => para(anchor + i),
                        ),
                        SliverToBoxAdapter(child: chapterEnd()),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (widget.full) fullFooter() else bottomBar(),
      ],
    );
  }
}

Widget meetingText(String key, bool public, {String? label, String? hint}) =>
    Card(
      child: ListTile(
        title: Text(label ?? groupTitles[key]!),
        subtitle: hint == null ? null : Text(hint),
        onTap: () => openGroup(key, public: public),
        trailing: IconButton(
          tooltip: 'Открыть на сайте РКО',
          onPressed: () => groupSource(key),
          icon: const Icon(Icons.open_in_new, size: 18),
        ),
      ),
    );
Widget resources({bool public = false}) =>
    effectiveLocale().languageCode == 'en'
    ? englishResources(public: public)
    : russianResources(public: public);
Widget russianResources({bool public = false}) => list([
  tile(
    L.hostModeTitle,
    () => hostMode(public: public),
    sub: L.hostModeSub,
    icon: Icons.playlist_play_rounded,
  ),
  if (!public)
    tile(
      L.meetingPlanTitle,
      meetingPlanPage,
      sub: meetingPlanSummary(),
      icon: Icons.event_note_outlined,
    ),
  const Divider(height: 28, thickness: 1.5),
  head('В начале собрания'),
  meetingText('aca-serenity-prayer', public, hint: 'После минуты молчания'),
  meetingText('the_problem', public),
  Card(
    child: ListTile(
      title: const Text('14 характерных особенностей'),
      subtitle: const Text('Список черт • отдельный текст'),
      onTap: () => traitHub(public: public),
      trailing: IconButton(
        tooltip: 'Открыть на сайте РКО',
        onPressed: () => groupSource('laundry_list'),
        icon: const Icon(Icons.open_in_new, size: 18),
      ),
    ),
  ),
  meetingText('the_solution', public),
  meetingText('12steps', public),
  const Divider(height: 28, thickness: 1.5),
  head('В конце собрания'),
  meetingText('12traditions', public),
  meetingText('promises', public),
  meetingText(
    'aca-serenity-prayer',
    public,
    label: 'Заключительная молитва',
    hint: 'На выбор группы • здесь молитва о душевном покое',
  ),
  const Divider(height: 28),
  head('Раздел для участников'),
  tile(
    'Таймер',
    openTimer,
    sub: 'Минута молчания и высказывания',
    icon: Icons.timer_outlined,
  ),
  tile(
    'Список чувств',
    () => openFeelings(public: public),
    icon: Icons.donut_large_outlined,
  ),
  if (!public)
    tile(
      'Личный блокнот',
      meetingNotes,
      sub: 'Заметки с групп, теги и мысли в цитаты',
      icon: Icons.edit_note_rounded,
    ),
  const Divider(height: 28),
  head('Преамбулы'),
  meetingText('sample-meeting-format', public),
  tile(
    'Преамбула спикерского собрания',
    () => openSpeakerPreamble(public: public),
    sub: 'Готовая подсказка для ведущего',
    icon: Icons.record_voice_over_outlined,
  ),
  if (!public) ...[
    for (final id in preambleIds(speaker: true)) preambleTile(id),
    tile(
      'Добавить свою спикерскую преамбулу',
      () => addPreamble(speaker: true),
      sub: 'Из DOCX, ODT, буфера обмена или текстом',
      icon: Icons.record_voice_over_outlined,
    ),
    for (final id in preambleIds(speaker: false)) preambleTile(id),
    tile(
      'Добавить свою преамбулу',
      () => addPreamble(speaker: false),
      sub: 'Из DOCX, ODT, буфера обмена или текстом',
      icon: Icons.upload_file_outlined,
    ),
    if (preambleIds(speaker: true).isNotEmpty ||
        preambleIds(speaker: false).isNotEmpty)
      tile(
        'Экспортировать свою преамбулу',
        chooseAndExportPreamble,
        sub: 'Сохранить в файл TXT',
        icon: Icons.ios_share_outlined,
      ),
  ],
  head('Найти группу'),
  for (final e in {
    'Очные собрания': '${base}groups/offline_list/',
    'Карта': '${base}groups/map/',
    'Онлайн': '${base}groups/online_list/',
    'Русскоязычный комитет обслуживания': base,
    'Всемирная организация ACA': 'https://adultchildren.org/',
    'ВДА Екатеринбург • региональный сайт': 'https://vda-ekb.ru/',
    'Детки в сетке • неофициальный форум (HTTP)':
        'http://www.detki-v-setke.ru/',
  }.entries)
    tile(e.key, () => link(e.value), icon: Icons.open_in_new),
  const Text('Независимое приложение. Ссылки открываются во внешнем браузере.'),
]);

/// English Groups tab: the Russian ACA texts are not translated in the app,
/// so this page opens the official adultchildren.org pages instead.
Widget englishResources({bool public = false}) {
  final readings = [
    (L.acaProblemTitle, L.acaProblemSub, 'https://adultchildren.org/problem/'),
    (
      L.acaSolutionTitle,
      L.acaSolutionSub,
      'https://adultchildren.org/solution/',
    ),
    (
      L.acaLaundryTitle,
      L.acaLaundrySub,
      'https://adultchildren.org/laundry-list/',
    ),
    (L.acaStepsTitle, L.acaStepsSub, 'https://adultchildren.org/steps/'),
    (
      L.acaTraditionsTitle,
      L.acaTraditionsSub,
      'https://adultchildren.org/traditions/',
    ),
    (
      L.acaPromisesTitle,
      L.acaPromisesSub,
      'https://adultchildren.org/promises/',
    ),
    (
      L.acaSerenityTitle,
      L.acaSerenitySub,
      'https://adultchildren.org/serenity/',
    ),
    (
      L.acaReadingsTitle,
      L.acaReadingsSub,
      'https://adultchildren.org/aca-readings/',
    ),
  ];
  final meetings = [
    (
      L.groupsMeetingSearch,
      L.groupsMeetingSearchSub,
      'https://adultchildren.org/meeting-search/',
    ),
    (
      L.groupsDailyMeditation,
      L.groupsDailyMeditationSub,
      'https://adultchildren.org/literature/meditation/',
    ),
    (
      L.groupsFreeLiterature,
      L.groupsFreeLiteratureSub,
      'https://adultchildren.org/literature/free-literature/',
    ),
  ];
  Widget linkTile((String, String, String) e) =>
      tile(e.$1, () => link(e.$3), sub: e.$2, icon: Icons.open_in_new);
  return list([
    Padding(
      padding: const EdgeInsets.fromLTRB(6, 8, 6, 4),
      child: Text(L.groupsEnNote),
    ),
    tile(
      L.hostModeTitle,
      () => hostMode(public: public),
      sub: L.hostModeSub,
      icon: Icons.playlist_play_rounded,
    ),
    if (!public)
      tile(
        L.meetingPlanTitle,
        meetingPlanPage,
        sub: meetingPlanSummary(),
        icon: Icons.event_note_outlined,
      ),
    const Divider(height: 28, thickness: 1.5),
    head(L.groupsEnReadingsHead),
    for (final e in readings) linkTile(e),
    const Divider(height: 28, thickness: 1.5),
    head(L.groupsEnMeetingsHead),
    for (final e in meetings) linkTile(e),
    const Divider(height: 28, thickness: 1.5),
    head(L.groupsEnToolsHead),
    tile(
      L.groupsTimer,
      openTimer,
      sub: L.groupsTimerSub,
      icon: Icons.timer_outlined,
    ),
    tile(
      L.groupsFeelings,
      () => openFeelings(public: public),
      icon: Icons.donut_large_outlined,
    ),
    if (!public)
      tile(
        L.groupsNotebook,
        meetingNotes,
        sub: L.groupsNotebookSub,
        icon: Icons.edit_note_rounded,
      ),
    Padding(
      padding: const EdgeInsets.fromLTRB(6, 8, 6, 4),
      child: Text(L.groupsEnToolsNote),
    ),
  ]);
}

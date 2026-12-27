part of 'main.dart';

Future<void> link(String url) async {
  try {
    if (await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication)) {
      return;
    }
  } catch (_) {}
  say('Не удалось открыть ссылку');
}

const base = 'https://adultchildren.ru/';
void daily() => page(
  'Ежедневник',
  () => list([
    tile('Мои ежедневники', manageFeeds, sub: 'Настроить порядок и видимость'),
    tile(
      'Читать сегодня • ${dateLabel(DateTime.now())}',
      () => dayReading(DateTime.now()),
      sub: 'Два текста группы «Весна» • загрузка с t.me по нажатию',
    ),
    tile('Выбрать день', () async {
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
    const Text(
      'Групповые публикации, редакция перевода не подтверждена. Поиск по дню и месяцу, возможны публикации предыдущих лет.',
    ),
    if (v.get('book:2') == null)
      tile('Загрузить своё издание EPUB', () => load(2)),
    tile(
      'Литература РКО',
      () => link('${base}lit/'),
      sub: 'Каталог, не автоматическая проверка редакции',
    ),
    tile(
      'Ежедневное чтение ACA • английский',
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
      say('Выберите EPUB');
      return;
    }
    final bytes = await readPickedFile(
      file,
      maxBytes: maxEpubBytes,
      tooLargeMessage: 'EPUB больше 12 МБ',
    );
    final b = await compute(parseBook, bytes);
    final previous = v.get('book:$slot');
    if (previous != null &&
        !await confirm('Заменить книгу? Заметки привязаны к прежнему файлу.')) {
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
    say('Не удалось прочитать EPUB. Нужен текстовый файл без DRM до 12 МБ.');
  }
}

Widget library() {
  final extra = extraBookSlots();
  return list([
    tile(
      'Перенос книг',
      bookTransfer,
      sub: 'Инструкция, свои EPUB и пакетный импорт',
      icon: Icons.upload_file,
    ),
    tile('Мои цитаты и закладки', quoteShelf, icon: Icons.format_quote_rounded),
    tile('Ежедневники • читать по дате', daily),
    for (final (i, name) in books.indexed)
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
                name,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: book == null
                  ? null
                  : Text(
                      'Продолжить • раздел ${(v.get("pos:${book["id"]}") ?? 0) + 1} из ${book["chapters"].length}',
                    ),
              onTap: () => book == null ? load(i) : readBook(i),
              trailing: book == null
                  ? TextButton.icon(
                      onPressed: () => load(i),
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('EPUB', style: TextStyle(fontSize: 13)),
                    )
                  : PopupMenuButton<String>(
                      tooltip: 'Действия с книгой',
                      onSelected: (_) => load(i),
                      itemBuilder: (_) => [
                        const PopupMenuItem(
                          value: 'replace',
                          child: Text('Заменить EPUB'),
                        ),
                      ],
                    ),
            ),
          );
        },
      ),
    if (extra.isNotEmpty) ...[
      head('Другие книги'),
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
                  'Продолжить • раздел ${(v.get("pos:${book?["id"]}") ?? 0) + 1} из ${(book?["chapters"] as List?)?.length ?? 0}',
                ),
                onTap: () => readBook(i),
                trailing: PopupMenuButton<String>(
                  tooltip: 'Действия с книгой',
                  onSelected: (action) {
                    if (action == 'replace') {
                      load(i);
                    } else if (action == 'delete') {
                      deleteBook(i);
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: 'replace',
                      child: Text('Заменить EPUB'),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text('Удалить книгу'),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
    ],
    tile('Материалы любящего родителя', parentPath),
    const Text(
      'Оригиналы не изменяются. Отметки сохраняются для конкретного файла. Редакция перевода не проверяется автоматически.',
    ),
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

/// Экран книги: обычный вид с заголовком или чтение во весь экран.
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
  Widget build(BuildContext context) => Scaffold(
    appBar: full
        ? null
        : AppBar(title: Text(bookTitle(widget.slot, widget.book))),
    body: SafeArea(
      child: ListenableBuilder(
        listenable: v,
        builder: (_, _) => BookReader(
          widget.slot,
          widget.book,
          widget.start,
          startLine: widget.startLine,
          highlight: widget.highlight,
          full: full,
          onFull: toggle,
        ),
      ),
    ),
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
  });
  final bool full;
  final VoidCallback? onFull;
  final int startLine;
  final String highlight;
  final int slot;
  final Data book;
  final int? start;
  @override
  State<BookReader> createState() => _BookReaderState();
}

class _BookReaderState extends State<BookReader> {
  List get chapters => widget.book['chapters'];
  String get id => widget.book['id'];
  late int pos = widget.start ?? v.get('pos:$id') ?? 0;
  late int anchor = widget.startLine;
  int serial = 0;
  late String query = widget.highlight;
  final scroll = ScrollController(keepScrollOffset: false);
  double travel = 0;
  @override
  void dispose() {
    scroll.dispose();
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
    });
    v.put('pos:$id', pos, history: false);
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
    'Оглавление',
    () => ListView.builder(
      itemCount: chapters.length,
      itemBuilder: (_, i) => tile('${i + 1}. ${chapters[i]["title"]}', () {
        nav.currentState!.pop();
        go(i);
      }),
    ),
  );
  void marks() => openAnnotations(
    id,
    chapters: chapters,
    jump: (c, i, text) => go(c, i, text),
  );
  Future<void> search() async {
    final q = await ask('Найти в книге', initial: query);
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
      'Найдено: ${hits.length}',
      () => hits.isEmpty
          ? const Center(child: Text('В книге нет такой фразы'))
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
    );
  }

  Widget para(int i) {
    final line = chapters[pos]['lines'][i] as String;
    final image = widget.book['illustrations']?[line];
    if (image != null) {
      return GestureDetector(
        onTap: () => page(
          'Иллюстрация',
          () => InteractiveViewer(
            maxScale: 6,
            child: Center(child: Image.memory(base64Decode(image))),
          ),
        ),
        child: Image.memory(
          base64Decode(image),
          errorBuilder: (_, _, _) => Text(line),
        ),
      );
    }
    if (RegExp(r'^[ _…\.\-]{5,}$').hasMatch(line)) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: EdgeInsets.only(bottom: i == 0 ? 6 : 3),
      child: annotated(
        scope: id,
        chapter: pos,
        index: i,
        text: line,
        title: chapters[pos]['title'],
        query: query,
        workbook: widget.slot == 1 || widget.slot == 3,
        style: TextStyle(
          fontSize: typeSize,
          height: leading,
          fontWeight: i == 0 ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final count = (chapters[pos]['lines'] as List).length;
    const center = ValueKey('anchor');
    return Column(
      children: [
        if (!widget.full)
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.center,
            children: [
              IconButton(
                tooltip: 'Предыдущий раздел',
                onPressed: pos > 0 ? () => go(pos - 1) : null,
                icon: const Icon(Icons.arrow_back),
              ),
              TextButton(
                onPressed: contents,
                child: Text('☰  ${pos + 1} / ${chapters.length}'),
              ),
              IconButton(
                tooltip: 'Следующий раздел',
                onPressed: pos + 1 < chapters.length ? () => go(pos + 1) : null,
                icon: const Icon(Icons.arrow_forward),
              ),
              IconButton(
                tooltip: 'Оформление',
                onPressed: appearance,
                icon: const Icon(Icons.text_fields),
              ),
              IconButton(
                tooltip: 'Поиск',
                onPressed: search,
                icon: const Icon(Icons.search),
              ),
              IconButton(
                tooltip: 'Закладки',
                onPressed: marks,
                icon: const Icon(Icons.bookmarks_outlined),
              ),
              if (widget.onFull != null)
                IconButton(
                  tooltip: 'Во весь экран',
                  onPressed: widget.onFull,
                  icon: const Icon(Icons.fullscreen),
                ),
            ],
          ),
        if (query.isNotEmpty)
          InputChip(
            label: Text(query, maxLines: 1, overflow: TextOverflow.ellipsis),
            onDeleted: () => setState(() => query = ''),
          ),
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 780),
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
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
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
                      const SliverToBoxAdapter(child: SizedBox(height: 52)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (widget.full)
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${pos + 1} / ${chapters.length} • ${chapters[pos]["title"]}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: Theme.of(context).hintColor,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Показать панель',
                  visualDensity: VisualDensity.compact,
                  onPressed: widget.onFull,
                  icon: const Icon(Icons.fullscreen_exit, size: 20),
                ),
              ],
            ),
          ),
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
Widget resources({bool public = false}) => list([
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

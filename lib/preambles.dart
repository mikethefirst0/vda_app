part of 'main.dart';

const _speakerPreambleTitle = 'Преамбула спикерского собрания';

// Template script for the host of an ACA speaker meeting. It is a helper,
// not an official WSO/ACA-RSC document.
const _speakerPreamble = <String>[
  'Здравствуйте, меня зовут (имя), я взрослый ребёнок. Добро пожаловать на спикерское собрание группы (название группы) Взрослых Детей Алкоголиков.',
  'Пожалуйста, переведите телефоны в беззвучный режим.',
  'Цель нашего собрания — поделиться опытом, силой и надеждой. Сегодня спикер расскажет, как последствия семейной дисфункции влияли на его жизнь и как Двенадцать Шагов и посещение собраний помогают ему выздоравливать. Спикер говорит о своём опыте и не даёт советов: мы слушаем его, не перебивая, не задавая вопросов и не комментируя.',
  'Всё, что вы услышите на этом собрании, должно здесь и остаться. Мы бережём анонимность каждого участника и не пересказываем чужие истории.',
  'Мы не допускаем перекрёстных высказываний: не перебиваем, не ссылаемся на слова других людей и не оцениваем их. Каждый говорит только о себе, о своих чувствах и своём опыте.',
  'Если вы пришли впервые, пожалуйста, назовите своё имя — мы хотим знать, как к вам обращаться. Мы рады, что вы здесь. Программа ВДА не лёгкая, но если вы посетите шесть собраний подряд, то постепенно начнёте выходить из отрицания. Возвращайтесь! Программа работает!',
  'Предлагаю провести минуту молчания, после которой все желающие могут присоединиться к молитве о душевном покое.',
  'А сейчас слово предоставляется спикеру: (имя). На выступление отведено около (время) минут. После выступления у нас будет время для вопросов по теме и кратких высказываний участников.',
  'Мы просим каждого участника делиться своим опытом в рамках имеющегося у нас времени — не более трёх–пяти минут, чтобы у каждого была возможность высказаться.',
  'Пришло время для Седьмой Традиции (передаём корзинку): каждая группа ВДА должна опираться на собственные средства и отказываться от пожертвований извне. Новичкам не нужно делать пожертвований на первом собрании. Кто-нибудь хочет зачитать Двенадцать Традиций?',
  'Наше собрание подошло к концу. Спасибо вам, что были с нами, приходите ещё. Возвращайтесь! Программа работает!',
];

String preambleId(String uid) => 'preamble:$uid';

/// Splits raw text into readable paragraphs: one non-empty line per paragraph.
List<String> preambleLines(String raw) => raw
    .replaceAll('\u00a0', ' ')
    .replaceAll('\r\n', '\n')
    .replaceAll('\r', '\n')
    .split('\n')
    .map((line) => line.replaceAll(RegExp(r'[ \t]+'), ' ').trim())
    .where((line) => line.isNotEmpty)
    .toList();

List<String> preambleIds({required bool speaker}) =>
    v.ids('preamble:').where((id) {
      final row = v.get(id);
      return row is Map && (row['speaker'] == true) == speaker;
    }).toList();

String preambleSourceLabel(Object? source) => switch (source) {
  'docx' => 'из DOCX',
  'odt' => 'из ODT',
  'clipboard' => 'из буфера обмена',
  _ => 'своя',
};

Widget preambleTile(String id) {
  final row = v.get(id);
  if (row is! Map) {
    return const SizedBox.shrink();
  }
  final key = id.substring('preamble:'.length);
  final speaker = row['speaker'] == true;
  return tile(
    '${row['title'] ?? 'Преамбула'}',
    () => openPreamble(key),
    sub:
        '${speaker ? 'Своя спикерская' : 'Своя'} • '
        '${preambleSourceLabel(row['source'])}',
    icon: Icons.description_outlined,
  );
}

void openSpeakerPreamble({bool public = false}) => page(
  _speakerPreambleTitle,
  () => PreambleReader(
    scope: 'preamble-speaker',
    title: _speakerPreambleTitle,
    lines: _speakerPreamble,
    speaker: true,
    interactive: !public,
    hint:
        'Шаблон ведущего спикерского собрания, а не официальный текст '
        'сообщества. Свою версию можно добавить в разделе «Преамбулы».',
  ),
  annotations: public ? null : 'preamble-speaker',
);

String preambleExportText(Map row) {
  final title = '${row['title'] ?? 'Преамбула'}'.trim();
  final body = preambleLines('${row['text'] ?? ''}').join('\n\n');
  return '$title\n\n$body\n';
}

String preambleFileName(String title) {
  final safe = title
      .replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1f]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  final short = safe.length > 60 ? safe.substring(0, 60).trim() : safe;
  return '${short.isEmpty ? 'Преамбула' : short}.txt';
}

Future<void> exportPreamble(String id) async {
  final row = v.get(id);
  if (row is! Map) {
    say('Преамбула не найдена');
    return;
  }
  try {
    final uri = await FilePicker.saveFile(
      fileName: preambleFileName('${row['title'] ?? ''}'),
      bytes: Uint8List.fromList(utf8.encode(preambleExportText(row))),
    );
    await afterUnlock();
    if (uri != null) {
      say('Преамбула сохранена');
    }
  } catch (_) {
    say('Преамбула не сохранена');
  }
}

Future<void> chooseAndExportPreamble() async {
  final ids = [...preambleIds(speaker: true), ...preambleIds(speaker: false)];
  if (ids.isEmpty) {
    say('Своих преамбул пока нет');
    return;
  }
  final id = ids.length == 1
      ? ids.first
      : await showDialog<String>(
          context: nav.currentContext!,
          builder: (c) => SimpleDialog(
            title: const Text('Какую преамбулу экспортировать?'),
            children: [
              for (final id in ids)
                SimpleDialogOption(
                  onPressed: () => Navigator.of(c).pop(id),
                  child: Text(
                    '${(v.get(id) as Map?)?['title'] ?? 'Преамбула'}',
                  ),
                ),
            ],
          ),
        );
  if (id != null) {
    await exportPreamble(id);
  }
}

void openPreamble(String key) {
  if (key == 'speaker') {
    openSpeakerPreamble();
    return;
  }
  final id = preambleId(key);
  final row = v.get(id);
  if (row is! Map) {
    say('Преамбула не найдена');
    return;
  }
  final scope = 'preamble-$key';
  final speaker = row['speaker'] == true;
  page('${row['title'] ?? 'Преамбула'}', () {
    final live = v.get(id);
    if (live is! Map) {
      return const SizedBox.shrink();
    }
    return PreambleReader(
      scope: scope,
      title: '${live['title'] ?? 'Преамбула'}',
      lines: preambleLines('${live['text'] ?? ''}'),
      speaker: speaker,
      onEdit: () => editPreamble(
        key,
        speaker: speaker,
        title: '${live['title'] ?? ''}',
        text: '${live['text'] ?? ''}',
        source: '${live['source'] ?? 'manual'}',
      ),
      onExport: () => exportPreamble(id),
      onDelete: () async {
        if (!await confirm('Удалить преамбулу?')) {
          return;
        }
        v.put(id, null);
        nav.currentState?.pop();
        say('Преамбула удалена');
      },
    );
  }, annotations: scope);
}

class PreambleReader extends StatefulWidget {
  const PreambleReader({
    super.key,
    required this.scope,
    required this.title,
    required this.lines,
    this.speaker = false,
    this.interactive = true,
    this.hint,
    this.onEdit,
    this.onExport,
    this.onDelete,
  });

  final String scope;
  final String title;
  final List<String> lines;
  final bool speaker;
  final bool interactive;
  final String? hint;
  final VoidCallback? onEdit;
  final VoidCallback? onExport;
  final VoidCallback? onDelete;

  @override
  State<PreambleReader> createState() => _PreambleReaderState();
}

class _PreambleReaderState extends State<PreambleReader> {
  late double size = typeSize;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(fontSize: size, height: leading);
    return SafeArea(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: 'Уменьшить шрифт',
                onPressed: size <= 15 ? null : () => setState(() => size -= 2),
                icon: const Icon(Icons.text_decrease),
              ),
              Text('${size.toInt()}'),
              IconButton(
                tooltip: 'Увеличить шрифт',
                onPressed: size >= 35 ? null : () => setState(() => size += 2),
                icon: const Icon(Icons.text_increase),
              ),
            ],
          ),
          Expanded(
            child: list([
              if (widget.speaker)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    'Спикерское собрание',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              if (widget.lines.isEmpty)
                const Text('Текст преамбулы пока пуст. Нажмите «Изменить».')
              else
                for (final (i, line) in widget.lines.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: widget.interactive
                        ? annotated(
                            scope: widget.scope,
                            chapter: 0,
                            index: i,
                            text: line,
                            title: '${widget.title} • ${i + 1}',
                            style: style,
                          )
                        : SelectableText(line, style: style),
                  ),
              if (widget.onEdit != null || widget.onDelete != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (widget.onEdit != null)
                        FilledButton.tonalIcon(
                          onPressed: widget.onEdit,
                          icon: const Icon(Icons.edit_outlined),
                          label: const Text('Изменить'),
                        ),
                      if (widget.onExport != null)
                        OutlinedButton.icon(
                          onPressed: widget.onExport,
                          icon: const Icon(Icons.ios_share_outlined),
                          label: const Text('Экспортировать'),
                        ),
                      if (widget.onDelete != null)
                        TextButton.icon(
                          onPressed: widget.onDelete,
                          icon: const Icon(Icons.delete_outline),
                          label: const Text('Удалить'),
                        ),
                    ],
                  ),
                ),
              if (widget.hint != null)
                Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: Text(
                    widget.hint!,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
            ]),
          ),
        ],
      ),
    );
  }
}

Future<void> editPreamble(
  String? key, {
  required bool speaker,
  String title = '',
  String text = '',
  String source = 'manual',
  bool focusFirst = true,
}) => page<void>(
  key == null
      ? (speaker ? 'Новая спикерская преамбула' : 'Новая преамбула')
      : 'Изменить преамбулу',
  () => PreambleEditor(
    existingKey: key == null ? null : preambleId(key),
    speaker: speaker,
    initialTitle: title,
    initialText: text,
    source: source,
    focusFirst: focusFirst,
  ),
);

class PreambleEditor extends StatefulWidget {
  const PreambleEditor({
    super.key,
    required this.existingKey,
    required this.speaker,
    required this.initialTitle,
    required this.initialText,
    required this.source,
    required this.focusFirst,
  });

  final String? existingKey;
  final bool speaker;
  final String initialTitle;
  final String initialText;
  final String source;
  final bool focusFirst;

  @override
  State<PreambleEditor> createState() => _PreambleEditorState();
}

class _PreambleEditorState extends State<PreambleEditor> {
  late final String storageKey = widget.existingKey ?? preambleId(uid());
  late final titleCtrl = TextEditingController(text: widget.initialTitle);
  late final textCtrl = TextEditingController(text: widget.initialText);
  bool closed = false;

  @override
  void dispose() {
    titleCtrl.dispose();
    textCtrl.dispose();
    super.dispose();
  }

  bool save() {
    final text = textCtrl.text.trim();
    if (preambleLines(text).isEmpty) {
      say('Добавьте текст преамбулы');
      return false;
    }
    var title = titleCtrl.text.trim();
    if (title.isEmpty) {
      title = widget.speaker ? 'Моя спикерская преамбула' : 'Моя преамбула';
    }
    v.put(storageKey, {
      'title': title,
      'text': text,
      'speaker': widget.speaker,
      'source': widget.source,
    });
    return true;
  }

  void finish() {
    if (!save()) {
      return;
    }
    closed = true;
    Navigator.of(context).pop();
  }

  Future<void> remove() async {
    if (!await confirm('Удалить преамбулу?')) {
      return;
    }
    v.put(storageKey, null);
    closed = true;
    if (!mounted) {
      return;
    }
    Navigator.of(context).pop();
    say('Преамбула удалена');
  }

  @override
  Widget build(BuildContext context) => PopScope(
    onPopInvokedWithResult: (ok, _) {
      if (ok && !closed) {
        save();
      }
    },
    child: list([
      if (widget.speaker)
        const Padding(
          padding: EdgeInsets.only(bottom: 8),
          child: Text('Спикерская преамбула • для собрания со спикером'),
        ),
      TextField(
        controller: titleCtrl,
        autofocus: widget.focusFirst && widget.initialText.isEmpty,
        decoration: const InputDecoration(
          labelText: 'Название',
          hintText: 'Например, преамбула нашей группы',
        ),
      ),
      const SizedBox(height: 12),
      TextField(
        controller: textCtrl,
        autofocus: widget.focusFirst && widget.initialText.isNotEmpty,
        minLines: 10,
        maxLines: null,
        keyboardType: TextInputType.multiline,
        decoration: const InputDecoration(
          labelText: 'Текст преамбулы',
          hintText: 'Каждый абзац — с новой строки',
          alignLabelWithHint: true,
        ),
      ),
      const SizedBox(height: 14),
      FilledButton.icon(
        onPressed: finish,
        icon: const Icon(Icons.check),
        label: const Text('Сохранить'),
      ),
      if (widget.existingKey != null) ...[
        const SizedBox(height: 6),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: remove,
            icon: const Icon(Icons.delete_outline),
            label: const Text('Удалить преамбулу'),
          ),
        ),
      ],
    ]),
  );
}

typedef _PreambleDraft = ({String title, String text, String source});

Future<void> addPreamble({required bool speaker}) => page<void>(
  speaker ? 'Своя спикерская преамбула' : 'Своя преамбула',
  () => _PreambleSourcePage(speaker: speaker),
);

class _PreambleSourcePage extends StatefulWidget {
  const _PreambleSourcePage({required this.speaker});

  final bool speaker;

  @override
  State<_PreambleSourcePage> createState() => _PreambleSourcePageState();
}

class _PreambleSourcePageState extends State<_PreambleSourcePage> {
  bool _busy = false;
  String _busyLabel = 'Подготавливаю текст…';
  String? _error;
  Future<_PreambleDraft?> Function()? _lastPrepare;
  String _lastLabel = 'Подготавливаю текст…';

  Future<void> _start(
    Future<_PreambleDraft?> Function() prepare, {
    required String label,
  }) async {
    if (_busy) {
      return;
    }
    setState(() {
      _busy = true;
      _busyLabel = label;
      _lastLabel = label;
      _lastPrepare = prepare;
      _error = null;
    });
    _PreambleDraft? draft;
    String? failure;
    try {
      draft = await prepare();
    } on FileTooLargeException catch (e) {
      failure = e.message;
    } on FormatException catch (e) {
      failure = e.message;
    } catch (_) {
      failure = 'Не удалось прочитать документ';
    }
    if (failure != null) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = failure;
        });
      }
      return;
    }
    if (draft == null) {
      if (mounted) {
        setState(() => _busy = false);
      }
      return;
    }
    await afterUnlock();
    // The lock screen may have popped this page while the picker was open.
    if (mounted) {
      Navigator.of(context).pop();
    }
    await editPreamble(
      null,
      speaker: widget.speaker,
      title: draft.title,
      text: draft.text,
      source: draft.source,
      focusFirst: false,
    );
  }

  void _retry() {
    final prepare = _lastPrepare;
    if (prepare != null && !_busy) {
      _start(prepare, label: _lastLabel);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return list([
      head('Откуда взять текст'),
      if (_busy)
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 0, 6, 8),
          child: Semantics(
            liveRegion: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LinearProgressIndicator(semanticsLabel: _busyLabel),
                const SizedBox(height: 8),
                Text(
                  _busyLabel,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      if (_error != null)
        Card(
          color: scheme.errorContainer,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _error!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onErrorContainer,
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: _busy ? null : _retry,
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      foregroundColor: scheme.onErrorContainer,
                    ),
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('Повторить'),
                  ),
                ),
              ],
            ),
          ),
        ),
      tile(
        'Из файла DOCX или ODT',
        () => _start(pickPreambleFile, label: 'Читаю документ…'),
        sub: 'Текст документа станет абзацами преамбулы',
        icon: Icons.upload_file_outlined,
        enabled: !_busy,
      ),
      tile(
        'Из буфера обмена',
        () => _start(
          () => preambleClipboardDraft(speaker: widget.speaker),
          label: 'Читаю буфер обмена…',
        ),
        sub: 'Вставьте скопированный текст',
        icon: Icons.content_paste_rounded,
        enabled: !_busy,
      ),
      tile(
        'Написать текстом',
        () => _start(
          () async => (
            title: widget.speaker
                ? 'Моя спикерская преамбула'
                : 'Моя преамбула',
            text: '',
            source: 'manual',
          ),
          label: 'Готовлю текст…',
        ),
        sub: 'Пустая преамбула с нуля',
        icon: Icons.edit_outlined,
        enabled: !_busy,
      ),
      const Padding(
        padding: EdgeInsets.only(top: 8),
        child: Text(
          'Файлы читаются на устройстве. Преамбула хранится только в '
          'зашифрованном журнале и попадает в резервную копию.',
        ),
      ),
    ]);
  }
}

Future<({String title, String text, String source})?> pickPreambleFile() async {
  final f = await FilePicker.pickFile(
    type: FileType.custom,
    allowedExtensions: const ['docx', 'odt'],
  );
  if (f == null) {
    return null;
  }
  await afterUnlock();
  final name = f.name;
  final dot = name.lastIndexOf('.');
  final ext = dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
  if (ext != 'docx' && ext != 'odt') {
    throw const FormatException('Поддерживаются файлы DOCX и ODT');
  }
  final bytes = await readPickedFile(
    f,
    maxBytes: maxPreambleDocumentBytes,
    tooLargeMessage: 'Файл больше 5 МБ',
  );
  final lines = await preambleDocumentParser(ext, bytes);
  if (lines.isEmpty) {
    throw const FormatException('В документе не найден текст');
  }
  final base = (dot < 0 ? name : name.substring(0, dot)).trim();
  return (
    title: base.isEmpty ? 'Моя преамбула' : base,
    text: lines.join('\n'),
    source: ext,
  );
}

Future<({String title, String text, String source})?> preambleClipboardDraft({
  required bool speaker,
}) async {
  final data = await Clipboard.getData(Clipboard.kTextPlain);
  final lines = preambleLines(data?.text ?? '');
  if (lines.isEmpty) {
    throw const FormatException('В буфере обмена нет текста');
  }
  return (
    title: speaker ? 'Моя спикерская преамбула' : 'Моя преамбула',
    text: lines.join('\n'),
    source: 'clipboard',
  );
}

const _wNs = 'http://schemas.openxmlformats.org/wordprocessingml/2006/main';
const _officeNs = 'urn:oasis:names:tc:opendocument:xmlns:office:1.0';
const _textNs = 'urn:oasis:names:tc:opendocument:xmlns:text:1.0';

String _cleanPreambleLine(String s) =>
    s.replaceAll('\u00a0', ' ').replaceAll(RegExp(r'\s+'), ' ').trim();

/// Extracts paragraph lines from a DOCX or ODT file without external services.
const maxPreambleDocumentBytes = 5000000;

typedef PreambleDocumentParser = Future<List<String>> Function(
  String ext,
  Uint8List bytes,
);

/// The parser used by [pickPreambleFile]. The app runs it on a background
/// isolate; tests replace it to control timing and failures.
@visibleForTesting
PreambleDocumentParser preambleDocumentParser =
    parsePreambleDocumentInBackground;

/// Parses a DOCX or ODT preamble on a background isolate so large documents
/// never freeze the interface. Validation and user-facing messages match
/// [parsePreambleDocument].
Future<List<String>> parsePreambleDocumentInBackground(
  String ext,
  Uint8List bytes,
) async {
  final result = await compute(_parsePreambleDocumentTask, [ext, bytes]);
  final error = result[0];
  if (error != null) {
    throw FormatException(error.toString());
  }
  return (result[1] as List).cast<String>();
}

List<Object?> _parsePreambleDocumentTask(List<Object?> input) {
  final ext = input[0] as String;
  final bytes = input[1] as Uint8List;
  try {
    return [null, parsePreambleDocument(ext, bytes)];
  } on FormatException catch (e) {
    return [e.message, null];
  }
}

List<String> parsePreambleDocument(String ext, Uint8List bytes) {
  if (bytes.length > maxPreambleDocumentBytes) {
    throw const FormatException('Файл больше 5 МБ');
  }
  final Archive zip;
  try {
    zip = ZipDecoder().decodeBytes(bytes);
  } catch (_) {
    throw const FormatException('Не удалось открыть файл');
  }
  if (zip.length > 4000 || zip.fold<int>(0, (s, f) => s + f.size) > 40000000) {
    throw const FormatException('Слишком большой архив');
  }
  final path = ext == 'docx' ? 'word/document.xml' : 'content.xml';
  final entry = zip.findFile(path);
  if (entry == null || entry.size > 8000000) {
    throw const FormatException('Не удалось открыть документ');
  }
  final XmlDocument doc;
  try {
    doc = XmlDocument.parse(utf8.decode(entry.content, allowMalformed: true));
  } catch (_) {
    throw const FormatException('Не удалось прочитать документ');
  }
  final lines = ext == 'docx' ? _docxLines(doc) : _odtLines(doc);
  final out = <String>[];
  var total = 0;
  for (final line in lines) {
    final clean = _cleanPreambleLine(line);
    if (clean.isEmpty) {
      continue;
    }
    total += clean.length;
    if (total > 200000) {
      throw const FormatException('Текст документа слишком большой');
    }
    out.add(clean);
  }
  return out;
}

void _docxWalk(XmlElement el, StringBuffer buf) {
  for (final node in el.children) {
    if (node is! XmlElement || node.name.namespaceUri != _wNs) {
      continue;
    }
    final local = node.name.local;
    if (local == 'p') {
      continue;
    }
    if (local == 't') {
      buf.write(node.innerText);
    } else if (local == 'tab' || local == 'br' || local == 'cr') {
      buf.write(' ');
    } else if (local == 'instrText' ||
        local == 'delText' ||
        local == 'delInstrText' ||
        local == 'drawing' ||
        local == 'pict' ||
        local == 'object') {
      continue;
    } else {
      _docxWalk(node, buf);
    }
  }
}

List<String> _docxLines(XmlDocument doc) => [
  for (final p in doc.descendantElements.where(
    (e) => e.name.local == 'p' && e.name.namespaceUri == _wNs,
  ))
    _docxParagraph(p),
];

String _docxParagraph(XmlElement p) {
  final buf = StringBuffer();
  _docxWalk(p, buf);
  return buf.toString();
}

bool _odtSkipped(XmlElement el) {
  for (XmlNode? p = el.parent; p != null; p = p.parent) {
    if (p is XmlElement) {
      final ns = p.name.namespaceUri;
      final local = p.name.local;
      if ((ns == _officeNs && local.startsWith('annotation')) ||
          (ns == _textNs && local == 'note')) {
        return true;
      }
    }
  }
  return false;
}

void _odtWalk(XmlElement el, StringBuffer buf) {
  for (final node in el.children) {
    if (node is XmlText) {
      buf.write(node.value);
    } else if (node is XmlCDATA) {
      buf.write(node.value);
    } else if (node is XmlElement) {
      final ns = node.name.namespaceUri;
      final local = node.name.local;
      if (ns == _textNs) {
        if (local == 's') {
          final n =
              int.tryParse(
                node.getAttribute('c', namespaceUri: _textNs) ?? '',
              ) ??
              1;
          final spaces = n < 1 ? 1 : (n > 50 ? 50 : n);
          buf.write(' ' * spaces);
        } else if (local == 'tab' || local == 'line-break') {
          buf.write(' ');
        } else if (local == 'note' ||
            local == 'annotation' ||
            local == 'annotation-end') {
          continue;
        } else {
          _odtWalk(node, buf);
        }
      } else if (ns == _officeNs && local.startsWith('annotation')) {
        continue;
      } else {
        _odtWalk(node, buf);
      }
    }
  }
}

List<String> _odtLines(XmlDocument doc) => [
  for (final p in doc.descendantElements.where(
    (e) =>
        (e.name.local == 'p' || e.name.local == 'h') &&
        e.name.namespaceUri == _textNs &&
        !_odtSkipped(e),
  ))
    _odtParagraph(p),
];

String _odtParagraph(XmlElement p) {
  final buf = StringBuffer();
  _odtWalk(p, buf);
  return buf.toString();
}

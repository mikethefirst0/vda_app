part of 'main.dart';

Future<void> importPersonalBooks() async {
  if (!Platform.isAndroid) {
    return;
  }
  const hashes = [
    String.fromEnvironment('PERSONAL_RED'),
    String.fromEnvironment('PERSONAL_YELLOW'),
  ];
  if (hashes.first.isEmpty) {
    return;
  }
  final dir = await getExternalStorageDirectory();
  if (dir == null) {
    return;
  }
  final pending = <File>[];
  for (int i = 0; i < 2; i++) {
    final f = File('${dir.path}/opora-$i.epub');
    if (!await f.exists() || await f.length() > 12000000) {
      continue;
    }
    final b = await compute(parseBook, await f.readAsBytes());
    if (b['id'] != hashes[i] ||
        v.get('book:$i') != null && v.get('book:$i')['id'] != hashes[i]) {
      continue;
    }
    v.put('book:$i', b, history: false);
    pending.add(f);
  }
  if (pending.isEmpty) {
    return;
  }
  final day = DateTime.now();
  final feed = File('${dir.path}/opora-day.html');
  if (await feed.exists() && await feed.length() < 300000) {
    final data = parseDaily(await feed.readAsString(), day);
    if (data.isNotEmpty) {
      v.put('_reading:${dateLabel(day)}', data, history: false);
      pending.add(feed);
    }
  }
  await v.queue;
  if (v.failed) {
    return;
  }
  final disk = await v.readJournal();
  for (int i = 0; i < 2; i++) {
    final b = disk['book:$i']?['v'];
    if (b?['id'] != hashes[i]) {
      return;
    }
  }
  await File('${dir.path}/opora-receipt.txt').writeAsString(
    [
      'daily=${disk["_reading:${dateLabel(day)}"]?["v"]?.length ?? 0}',
      for (int i = 0; i < 2; i++)
        'slot=$i sections=${disk["book:$i"]["v"]["chapters"].length} steps=${disk["book:$i"]["v"]["steps"].length} tasks=${disk["book:$i"]["v"]["tasks"].length}',
    ].join('\n'),
    flush: true,
  );
  for (final f in pending) {
    await f.delete();
  }
}

void workbookForms() {
  final b = v.get('book:1');
  final tasks = (b['tasks'] as List).where((q) => q['step'] == 4).toList();
  page(
    'Шаг 4 • упражнения',
    () => list([
      for (final (i, q) in tasks.indexed) ...[
        head(q['text']),
        tile('Открыть в тетради', () => readBook(1, q['c'])),
        for (final (j, row)
            in ((b['tables']?['${i + 1}'] ?? []) as List).indexed)
          tile(
            'Заполнить таблицу ${j + 1}',
            () => journal(
              'grid:${roundId()}:$i:$j',
              q['text'],
              List<String>.from(row),
            ),
            sub: row.join(' • '),
          ),
        tile(
          'Мои записи',
          () => journal('ex:${roundId()}:$i', q['text'], [
            'Что я заметил',
            'Мои чувства',
            'Что мне сейчас нужно',
          ]),
        ),
      ],
    ]),
  );
}

const parentStages = [
  [
    'Безопасное место',
    'Где я могу выдохнуть?',
    'Что я могу изменить вокруг себя прямо сейчас?',
  ],
  [
    'Знакомство с внутренней семьёй',
    'Какая часть меня сейчас говорит?',
    'Что она пытается защитить?',
  ],
  [
    'Внутренний ребёнок',
    'Что меня огорчило или напугало?',
    'Что мне хотелось услышать от взрослого?',
  ],
  [
    'Внутренний подросток',
    'Какого выбора мне не хватает?',
    'Как можно отстоять своё решение без нападения?',
  ],
  [
    'Голос критика',
    'Какая фраза звучит во мне?',
    'Как сказать то же самое с уважением к себе?',
  ],
  [
    'Любящий родитель',
    'Что я хочу сказать себе сейчас?',
    'Каким поступком я могу подтвердить эти слова?',
  ],
  [
    'Мои границы',
    'На что я не готов соглашаться?',
    'Моя короткая фраза для отказа',
  ],
  ['Ежедневная забота', 'Что сегодня помогло?', 'Что я повторю завтра?'],
];
void parentPath() => page(
  'Путь любящего родителя',
  () => list([
    const Text(
      'Авторский маршрут для самостоятельной работы, не текст и не перевод книги ACA. Можно выбрать любую практику, прерваться или вернуться позже.',
    ),
    if (v.get('book:3') != null)
      tile('Открыть мой путеводитель', () => readBook(3))
    else
      tile('Импортировать путеводитель • EPUB', () => load(3)),
    if (guideUnits().isNotEmpty)
      SwitchListTile(
        title: const Text('Вопросы по главам путеводителя'),
        subtitle: const Text(
          'Выключено — авторские темы. Ответы обоих вариантов хранятся отдельно и не пропадают при переключении.',
        ),
        value: useGuide(),
        onChanged: (x) => v.put('_lpguide', x, history: false),
      ),
    tile(
      'Рабочие листы и аудио ACA',
      () =>
          link('https://adultchildren.org/literature/loving-parent-guidebook/'),
      sub: 'Официальные дополнительные материалы на английском',
    ),
    for (final slot in [0, 1])
      if (v.get('book:$slot') != null)
        for (final (i, ch) in (v.get('book:$slot')['chapters'] as List).indexed)
          if (ch['title'].toString().toLowerCase().contains(
                'любящим родителем',
              ) &&
              ch['title'].length < 100)
            tile(ch['title'], () => readBook(slot, i), sub: books[slot]),
  ]),
);

Uri dayUrl(DateTime d) =>
    Uri.https('t.me', '/s/vda_vesna', {'q': dateLabel(d)});
Data parseDaily(String raw, DateTime day) {
  final doc = web.parse(raw);
  final out = <String, dynamic>{};
  for (final node
      in doc.querySelectorAll('.tgme_widget_message[data-post]').reversed) {
    final post = node.attributes['data-post']!;
    if (!RegExp(r'^vda_vesna/\d+$', caseSensitive: false).hasMatch(post)) {
      continue;
    }
    final el = node.querySelector('.tgme_widget_message_text');
    if (el == null) {
      continue;
    }
    final body =
        web
            .parseFragment(
              el.innerHtml.replaceAll(
                RegExp(r'<br\s*/?>', caseSensitive: false),
                '\n',
              ),
            )
            .text
            ?.trim() ??
        '';
    final header = body
        .toLowerCase()
        .replaceAll('ё', 'е')
        .replaceAll(RegExp(r'\s+'), ' ');
    final type = header.startsWith('ежедневник вда')
        ? 'ВДА'
        : header.startsWith('ежедневные утверждения для внутреннего ребенка')
        ? 'Внутренний ребёнок'
        : null;
    if (type == null ||
        body.length < 100 ||
        !RegExp(
          '(?:^|[^0-9])0?${day.day} ${months[day.month - 1]}(?:[.,: ]|\$)',
        ).hasMatch(header.substring(0, header.length.clamp(0, 135)))) {
      continue;
    }
    out.putIfAbsent(
      type,
      () => {
        'text': body,
        'url': 'https://t.me/$post',
        'published':
            node
                .querySelector('time')
                ?.attributes['datetime']
                ?.split('T')
                .first ??
            '',
      },
    );
  }
  return out;
}

Future<Data> getDay(DateTime day) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
  try {
    final req = await client.getUrl(dayUrl(day));
    req.followRedirects = false;
    final response = await req.close().timeout(const Duration(seconds: 12));
    if (response.statusCode != 200) {
      throw const FormatException();
    }
    final bytes = BytesBuilder();
    await for (final chunk in response.timeout(const Duration(seconds: 10))) {
      bytes.add(chunk);
      if (bytes.length > 3000000) {
        throw const FormatException();
      }
    }
    final data = parseDaily(utf8.decode(bytes.takeBytes()), day);
    if (data.isNotEmpty) {
      v.put('_reading:${dateLabel(day)}', data, history: false);
    }
    return data;
  } finally {
    client.close(force: true);
  }
}

void dayReading(DateTime day) {
  final date = dateLabel(day);
  final cached = v.get('_reading:$date');
  Future<Data> result =
      cached == null && enabledFeeds().any((f) => f != 'Мой EPUB')
      ? (getDay(day)..ignore())
      : Future<Data>.value(cached ?? {});
  page(
    'Чтение • $date',
    () => StatefulBuilder(
      builder: (c, set) => FutureBuilder<Data>(
        future: result,
        builder: (_, snapshot) {
          final data = (snapshot.data ?? v.get('_reading:$date') ?? {}) as Map;
          final names = enabledFeeds();
          return list([
            if (snapshot.connectionState == ConnectionState.waiting)
              const LinearProgressIndicator(),
            tile('Мои ежедневники', manageFeeds),
            if (snapshot.connectionState == ConnectionState.done &&
                names.any((n) => n != 'Мой EPUB' && !data.containsKey(n)))
              const Text(
                'Не удалось получить чтение на эту дату. Проверьте подключение или откройте канал.',
              ),
            for (final name in names)
              if (name == 'Мой EPUB')
                tile(
                  'Мой EPUB',
                  () => readBook(2, v.get('book:2')['dates'][date]),
                )
              else if (data.containsKey(name))
                for (final e in [MapEntry(name, data[name])]) ...[
                  head(e.key),
                  annotated(
                    scope: 'daily-$date',
                    chapter: feeds.indexOf(name),
                    index:
                        int.tryParse(
                          e.value['url']?.toString().split('/').last ?? '',
                        ) ??
                        0,
                    text: compactReading(e.value['text']),
                    title: '$date • $name',
                    style: TextStyle(fontSize: typeSize, height: leading),
                  ),
                  tile(
                    'Группа «Весна» • ${e.value["published"]}',
                    () => link(e.value['url']),
                  ),
                  tile(
                    'Мои мысли',
                    () => edit(
                      'reflection-day:${day.year}:$date:${e.key}',
                      date,
                      ['Что откликнулось', 'Что попробую сегодня'],
                    ),
                  ),
                ],
            if (names.any((n) => n != 'Мой EPUB'))
              tile(
                'Обновить с t.me',
                () => set(() {
                  result = getDay(day)..ignore();
                }),
              ),
            tile(
              'Посмотреть публикации в канале',
              () => link(dayUrl(day).toString()),
            ),
            tile(
              'Официальное чтение ACA • английский',
              () => link('https://adultchildren.org/literature/meditation/'),
            ),
          ]);
        },
      ),
    ),
    annotations: 'daily-$date',
  );
}

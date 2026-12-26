part of 'main.dart';

const parentQuestions = [
  [
    'Где и рядом с кем я чувствую себя в безопасности? Что именно даёт мне это ощущение?',
    'По каким сигналам тела я замечаю, что мне небезопасно?',
    'Что помогает мне успокоиться, когда я встревожен, и при этом не вредит мне?',
    'Какое место, настоящее или воображаемое, я могу сделать своим убежищем? Как оно выглядит?',
    'Какие обстоятельства или люди сейчас отнимают у меня ощущение безопасности?',
    'Какой один шаг я могу сделать на этой неделе, чтобы мне стало спокойнее?',
  ],
  [
    'Какие внутренние голоса или части я замечаю в себе чаще всего?',
    'В каких ситуациях во мне включается ребёнок, подросток, критик?',
    'Какая часть обычно принимает решения, когда мне страшно?',
    'Что каждая из этих частей пытается для меня сделать?',
    'К какой части мне труднее всего относиться с теплом? Почему?',
    'Как я могу дать понять своим частям, что готов их слушать?',
  ],
  [
    'Что я помню о себе маленьком: что я любил, чего боялся?',
    'Чего мне больше всего не хватало в детстве?',
    'В каких сегодняшних ситуациях я чувствую себя маленьким и беспомощным?',
    'Что мой внутренний ребёнок хотел бы услышать от взрослого?',
    'Что приносит моему внутреннему ребёнку радость и как давно я это делал?',
    'Какое обещание я могу дать ему и выполнить на этой неделе?',
  ],
  [
    'Что вызывало во мне протест или злость в подростковом возрасте?',
    'Как мой внутренний подросток защищает меня сегодня: сарказмом, бунтом, уходом?',
    'От чего он пытается меня уберечь?',
    'Где мне сейчас не хватает права на собственный выбор?',
    'Как я могу признать его злость, не позволяя ей управлять моими поступками?',
    'О чём я хочу с ним договориться?',
  ],
  [
    'Какие фразы внутреннего критика я слышу чаще всего?',
    'Чей голос или чьи слова они мне напоминают?',
    'В какие моменты критик становится громче?',
    'От чего критик пытается меня защитить?',
    'Что я чувствую в теле, когда верю его словам?',
    'Как сказать себе то же самое по существу, но с уважением?',
  ],
  [
    'Каким я представляю любящего родителя: как он говорит, смотрит, поступает?',
    'Кто в моей жизни относился ко мне так и что я из этого запомнил?',
    'В чём я уже сегодня забочусь о себе по-родительски?',
    'Что мешает мне говорить с собой мягко?',
    'Какие слова поддержки мне важно слышать каждый день?',
    'Каким поступком я подтвержу эти слова на этой неделе?',
  ],
  [
    'В каких ситуациях я соглашаюсь, хотя хочу отказаться?',
    'Что я чувствую, когда мои границы нарушают?',
    'Чего я боюсь, когда говорю «нет»?',
    'Какая граница нужна мне сейчас в первую очередь?',
    'Какими словами я могу спокойно о ней сказать?',
    'Как я позабочусь о себе, если мою границу не примут?',
  ],
  [
    'Как я сейчас забочусь о сне, еде, отдыхе и движении?',
    'Какие мои потребности чаще всего остаются без внимания?',
    'Что помогает мне в течение дня возвращаться к себе?',
    'Как я отмечаю свои успехи, даже небольшие?',
    'С кем я могу делиться тем, что со мной происходит?',
    'Какую одну привычку заботы я хочу закрепить?',
  ],
];

bool get parentTrack => v.get('_track') == 'parent';

String? _guideId;
List<(String, List<Data>)> _guide = [];

/// Главы путеводителя, если в импортированном EPUB есть заголовки «Глава N».
List<(String, List<Data>)> guideUnits() {
  final b = v.get('book:3');
  if (b == null) {
    return const [];
  }
  if (_guideId == b['id'] && _guideId != null) {
    return _guide;
  }
  _guideId = b['id'];
  final chapters = b['chapters'] as List;
  final mark = RegExp(r'^\s*(глава|chapter)\s+\d+', caseSensitive: false);
  final starts = [
    for (final (i, ch) in chapters.indexed)
      if (mark.hasMatch(ch['title'].toString())) i,
  ];
  _guide = starts.length < 3
      ? []
      : [
          for (final (n, c) in starts.indexed)
            (
              chapters[c]['title'].toString(),
              [
                for (final q in b['questions'] as List? ?? [])
                  if (q['c'] >= c &&
                      (n + 1 == starts.length || q['c'] < starts[n + 1]) &&
                      q['text'].toString().length <= 500)
                    {
                      'key': '${b["id"]}:${q["c"]}:${q["i"]}',
                      'text': q['text'],
                    },
              ],
            ),
        ];
  return _guide;
}

/// Путеводитель включается явно: импорт книги сам не переключает темы,
/// иначе ответы по встроенным темам перестают быть видны.
bool useGuide() {
  if (guideUnits().isEmpty) {
    return false;
  }
  final p = v.get('_lpguide');
  if (p is bool) {
    return p;
  }
  return !v.rows.keys.any(
    (k) => k.startsWith('weeks:${roundId()}:lp:') && v.get(k) != null,
  );
}

List<(String, List<Data>)> activeGuide() =>
    useGuide() ? guideUnits() : const [];

List<String> parentUnits() {
  final guide = activeGuide();
  return guide.isNotEmpty
      ? [for (final u in guide) u.$1]
      : [
          for (final (i, x) in parentStages.indexed) '${i + 1}. ${x[0]}',
          for (final x in v.get('lpunits') ?? const []) x.toString(),
        ];
}

int unit() => ((v.get('_unit') ?? 1) as int).clamp(1, parentUnits().length);
String unitShort() => !parentTrack
    ? 'Шаг ${step()}'
    : activeGuide().isNotEmpty
    ? 'Глава ${unit()}'
    : 'Тема ${unit()}';
String prompt() => parentTrack
    ? 'Что сейчас нужно моему внутреннему ребёнку и как я могу о нём позаботиться?'
    : prompts[step() - 1];

/// Вопросы источника по умолчанию, до личных правок.
List sourcePool({int? at}) {
  if (parentTrack) {
    final guide = activeGuide(), n = at ?? unit();
    if (guide.isNotEmpty) {
      return guide[n - 1].$2;
    }
    return n > parentQuestions.length
        ? []
        : [
            for (final (i, q) in parentQuestions[n - 1].indexed)
              {'key': 'lp:$n:$i', 'text': q},
          ];
  }
  final b = v.get('book:1');
  return [
    for (final q in b?['tasks'] ?? [])
      if (q['step'] == (at ?? step()))
        {
          'key': '${b["id"]}:${q["c"]}:${q["i"]}',
          'text': '${q["section"]}\n${q["text"]}',
        },
  ];
}

typedef Week = ({String? id, List items});

List<String> weekIds(String s) {
  final live = v.ids('set:$s:');
  final known = [
    for (final id in v.get('weeks:$s') ?? const [])
      if (live.contains(id)) id as String,
  ];
  return [
    ...known,
    ...live.where((id) => !known.contains(id)).toList()..sort(),
  ];
}

int weekSize(String s) => ((v.get('size:$s') ?? 3) as int).clamp(1, 9);

/// Недели шага: сначала начатые, затем ещё не тронутые вопросы по порядку.
List<Week> weeksOf(String s) {
  final out = <Week>[
    for (final id in weekIds(s)) (id: id, items: v.get(id) as List),
  ];
  final rest = remaining(s), size = weekSize(s);
  for (int i = 0; i < rest.length; i += size) {
    out.add((
      id: null,
      items: rest.sublist(i, math.min(i + size, rest.length)),
    ));
  }
  return out;
}

int weekIndex(String s, List<Week> weeks) {
  if (weeks.isEmpty) {
    return 0;
  }
  final saved = v.get('_week:$s');
  if (saved is int) {
    return saved.clamp(0, weeks.length - 1);
  }
  final cur = v.get('_current:$s');
  final at = weeks.indexWhere((w) => w.id != null && w.id == cur);
  if (at >= 0) {
    return at;
  }
  final fresh = weeks.indexWhere((w) => w.id == null);
  return fresh < 0 ? weeks.length - 1 : fresh;
}

/// Создаёт записи недель до [index] включительно и возвращает id недели.
String materialize(String s, int index) {
  final weeks = weeksOf(s);
  final ids = [
    for (final w in weeks)
      if (w.id != null) w.id!,
  ];
  final before = ids.length;
  for (int i = ids.length; i <= index; i++) {
    final id = 'set:$s:${uid()}$i';
    v.put(id, weeks[i].items);
    ids.add(id);
  }
  if (ids.length != before || v.get('weeks:$s') == null) {
    v.put('weeks:$s', ids, history: false);
  }
  if (v.get('_week:$s') != index) {
    pref('_week:$s', index);
  }
  return ids[index];
}

bool answered(dynamic a) =>
    a is Map && a.values.whereType<String>().any((x) => x.trim().isNotEmpty);

/// План шага: недели с вопросами, ответ хранится рядом с вопросом в `data`.
List<List<Data>> planOf(String s) => [
  for (final w in weeksOf(s))
    [
      for (final (j, q) in w.items.indexed)
        {
          'key': q['key'],
          'text': q['text'],
          if (w.id != null && v.get('a:${w.id}:$j') != null)
            'data': v.get('a:${w.id}:$j'),
        },
    ],
];

/// Сохраняет план: ответы переезжают вместе с вопросами, пустые недели убираются.
void applyPlan(String s, List<List<Data>> plan) {
  final before = weeksOf(s);
  final focus = before.isEmpty
      ? null
      : (before[weekIndex(s, before)].items.firstOrNull as Map?)?['key'];
  final weeks = [
    for (final w in plan)
      if (w.isNotEmpty) w,
  ];
  final old = weekIds(s);
  final home = <dynamic, int>{
    for (final (i, w) in before.indexed)
      for (final q in w.items) (q as Map)['key']: i,
  };
  final notes = [
    for (final w in before) w.id == null ? null : v.get('weeknote:${w.id}'),
  ];
  final ids = [
    for (int i = 0; i < weeks.length; i++)
      i < old.length ? old[i] : 'set:$s:${uid()}$i',
  ];
  for (int i = 0; i < math.max(weeks.length, old.length); i++) {
    final id = i < ids.length ? ids[i] : old[i];
    final was = (v.get(id) as List?)?.length ?? 0;
    final items = i < weeks.length ? weeks[i] : const <Data>[];
    final clean = [
      for (final q in items) {'key': q['key'], 'text': q['text']},
    ];
    if (i >= weeks.length) {
      v.put(id, null);
    } else if (jsonEncode(v.get(id)) != jsonEncode(clean)) {
      v.put(id, clean);
    }
    for (int j = 0; j < math.max(was, items.length); j++) {
      final next = j < items.length ? items[j]['data'] : null;
      if (jsonEncode(v.get('a:$id:$j')) != jsonEncode(next)) {
        v.put('a:$id:$j', next);
      }
    }
  }
  final taken = <int>{};
  final nextNotes = <String, dynamic>{};
  for (int i = 0; i < weeks.length; i++) {
    final votes = <int, int>{};
    for (final q in weeks[i]) {
      final h = home[q['key']];
      if (h != null) {
        votes[h] = (votes[h] ?? 0) + 1;
      }
    }
    final best = (votes.entries.toList()..sort((a, b) => b.value - a.value))
        .map((e) => e.key)
        .where((k) => !taken.contains(k) && k < notes.length && notes[k] != null)
        .firstOrNull;
    if (best != null) {
      taken.add(best);
      nextNotes[ids[i]] = notes[best];
    }
  }
  for (final id in {...old, ...ids}) {
    final next = nextNotes[id];
    if (jsonEncode(v.get('weeknote:$id')) != jsonEncode(next)) {
      v.put('weeknote:$id', next);
    }
  }
  v.put('weeks:$s', ids, history: false);
  v.put('pool:$s', [
    for (final w in weeks)
      for (final q in w) {'key': q['key'], 'text': q['text']},
  ], history: false);
  final at = weeks.indexWhere((w) => w.any((q) => q['key'] == focus));
  pref('_week:$s', at < 0 ? 0 : at);
}

List<List<Data>> chunk(List<Data> flat, int size) => [
  for (int i = 0; i < flat.length; i += size)
    flat.sublist(i, math.min(i + size, flat.length)),
];

/// Перемешивает только вопросы без ответа, размеры недель сохраняются.
List<List<Data>> shuffled(List<List<Data>> plan, [math.Random? random]) {
  final free = [
    for (final w in plan)
      for (final q in w)
        if (!answered(q['data'])) q,
  ]..shuffle(random);
  int n = 0;
  return [
    for (final w in plan)
      [for (final q in w) answered(q['data']) ? q : free[n++]],
  ];
}

const weekNote = ['Что я понял за эту неделю', 'Что беру в следующую'];

/// Практика по времени суток: утро, день, вечер.
(String, String, IconData) ritualNow([DateTime? now]) {
  final hour = (now ?? DateTime.now()).hour;
  return hour < 12
      ? ('morning', 'Утреннее намерение', Icons.wb_twilight)
      : hour < 17
      ? ('thanks', 'Список благодарностей', Icons.favorite_border)
      : ('review', 'Вечерняя инвентаризация', Icons.nightlight_outlined);
}

bool ritualDone(String key, [DateTime? now]) {
  final today = DateUtils.dateOnly(now ?? DateTime.now());
  return v
      .ids('tool:$key:')
      .any((id) => answered(v.get(id)) && entryDay(id) == today);
}

Widget ritualTile() {
  final (key, title, icon) = ritualNow();
  final done = ritualDone(key);
  return ListTile(
    leading: Icon(icon),
    title: Text(title),
    subtitle: Text(
      done ? 'Сегодня записано • можно дополнить' : 'Короткая запись',
    ),
    trailing: done ? const Icon(Icons.check_circle_outline, size: 20) : null,
    onTap: () => startExercise(key),
  );
}

/// Текст всех ответов шага для ручной передачи: копируется только по команде.
String answersText(String s) {
  final out = StringBuffer();
  for (final (i, w) in weeksOf(s).indexed) {
    if (w.id == null) {
      continue;
    }
    out.writeln('Неделя ${i + 1}');
    for (final (j, q) in w.items.indexed) {
      final a = v.get('a:${w.id}:$j');
      if (!answered(a)) {
        continue;
      }
      out.writeln('\n${planLabel(q["text"])}');
      for (final e in (a as Map).entries) {
        if (e.value is String && e.value.trim().isNotEmpty) {
          out.writeln(e.key == 'Ответ' ? e.value : '${e.key}: ${e.value}');
        }
      }
    }
    out.writeln();
  }
  return out.toString().trim();
}

/// Сколько вопросов шага уже с ответом и сколько всего.
(int, int) stepProgress(List<Week> weeks) {
  int filled = 0, total = 0;
  for (final w in weeks) {
    total += w.items.length;
    if (w.id != null) {
      for (int j = 0; j < w.items.length; j++) {
        if (answered(v.get('a:${w.id}:$j'))) {
          filled++;
        }
      }
    }
  }
  return (filled, total);
}

void stepOverview() {
  FocusManager.instance.primaryFocus?.unfocus();
  final s = scope();
  page('Мои ответы • ${unitShort()}', () {
    final weeks = weeksOf(s);
    final body = TextStyle(fontSize: typeSize, height: leading);
    return list([
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: answersText(s)));
            say('Ответы скопированы. Буфер обмена виден другим приложениям.');
          },
          icon: const Icon(Icons.copy_outlined, size: 18),
          label: const Text('Скопировать ответы'),
        ),
      ),
      for (final (i, w) in weeks.indexed)
        if (w.id != null) ...[
          head('Неделя ${i + 1}'),
          for (final (j, q) in w.items.indexed) ...[
            Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 4),
              child: Text(
                planLabel(q['text']),
                style: body.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            if (!answered(v.get('a:${w.id}:$j')))
              Text(
                'Без ответа',
                style: TextStyle(
                  color: Theme.of(nav.currentContext!).hintColor,
                ),
              ),
            for (final e in ((v.get('a:${w.id}:$j') ?? {}) as Map).entries)
              if (e.value is String && e.value.trim().isNotEmpty)
                SelectableText(
                  e.key == 'Ответ' ? e.value : '${e.key}: ${e.value}',
                  style: body,
                ),
          ],
          if (answered(v.get('weeknote:${w.id}'))) ...[
            const Padding(
              padding: EdgeInsets.only(top: 10, bottom: 4),
              child: Text(
                'Итог недели',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            for (final e in (v.get('weeknote:${w.id}') as Map).entries)
              if (e.value is String && e.value.trim().isNotEmpty)
                SelectableText('${e.key}: ${e.value}', style: body),
          ],
          const Divider(height: 24),
        ],
    ]);
  });
}

/// Для списка плана: без строки с названием раздела книги.
String planLabel(String text) {
  final cut = text.indexOf('\n');
  return cut > 0 && cut < 70 && !text.substring(0, cut).contains('?')
      ? text.substring(cut + 1)
      : text;
}

/// Перенос перетаскиванием. Строки списка: заголовок недели, её вопросы,
/// в конце зона новой недели. Заголовки не двигаются. [to] — позиция
/// после изъятия строки, как в onReorderItem.
List<List<Data>> dragMove(List<List<Data>> plan, int from, int to) {
  final rows = <Data?>[
    for (final w in plan) ...[null, ...w],
    null,
  ];
  if (from < 0 || from >= rows.length || rows[from] == null) {
    return plan;
  }
  final target = to.clamp(0, rows.length - 1);
  rows.insert(target, rows.removeAt(from));
  final out = <List<Data>>[[]];
  bool first = true;
  for (final r in rows) {
    if (r != null) {
      out.last.add(r);
    } else if (first) {
      first = false;
    } else {
      out.add([]);
    }
  }
  return out;
}

String scopeAt(int n) => parentTrack
    ? '${roundId()}:${useGuide() ? "lpg" : "lp"}:$n'
    : '${roundId()}:$n';

/// Ответы и всего вопросов для шага или темы с номером [n].
(int, int) progressAt(int n) {
  final s = scopeAt(n);
  final used = <dynamic>{};
  int filled = 0, total = 0;
  for (final id in v.ids('set:$s:')) {
    final items = v.get(id) as List;
    total += items.length;
    for (final (j, q) in items.indexed) {
      used.add(q['key']);
      if (answered(v.get('a:$id:$j'))) {
        filled++;
      }
    }
  }
  final rest = (v.get('pool:$s') ?? sourcePool(at: n)) as List;
  return (filled, total + rest.where((q) => !used.contains(q['key'])).length);
}

String progressLabel(int n) {
  final (filled, total) = progressAt(n);
  return total == 0 || filled == 0
      ? ''
      : filled == total
      ? '✓'
      : '$filled/$total';
}

void weekPlan() {
  FocusManager.instance.primaryFocus?.unfocus();
  final s = scope();
  final label = unitShort();
  List<List<Data>>? undo;
  void update(void Function(List<List<Data>> plan) change) {
    final plan = planOf(s);
    undo = planOf(s);
    change(plan);
    applyPlan(s, plan);
  }

  page('План недель • $label', () {
    final plan = planOf(s);
    final weeks = weeksOf(s);
    final now = weekIndex(s, weeks);
    final size = weekSize(s);
    final starts = <int>[];
    int offset = 0;
    for (final w in plan) {
      starts.add(offset);
      offset += w.length + 1;
    }
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 840),
        child: ReorderableListView(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 70),
          buildDefaultDragHandles: false,
          onReorderItem: (from, to) => update((plan) {
            final moved = dragMove(plan, from, to);
            plan
              ..clear()
              ..addAll(moved);
          }),
          header: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 6,
                children: [
                  if (undo != null)
                    ActionChip(
                      avatar: const Icon(Icons.undo, size: 18),
                      label: const Text('Отменить'),
                      onPressed: () {
                        final back = undo!;
                        undo = null;
                        applyPlan(s, back);
                      },
                    ),
                  ActionChip(
                    avatar: const Icon(Icons.shuffle, size: 18),
                    label: const Text('Перемешать'),
                    onPressed: () {
                      update((plan) {
                        final mixed = shuffled(plan);
                        plan
                          ..clear()
                          ..addAll(mixed);
                      });
                      say('Вопросы без ответа перемешаны');
                    },
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.sort, size: 18),
                    label: const Text('По порядку'),
                    onPressed: () => update((plan) {
                      final order = [for (final q in sourcePool()) q['key']];
                      int rank(Data q) {
                        final at = order.indexOf(q['key']);
                        return at < 0 ? order.length : at;
                      }

                      final flat =
                          [
                            for (final (i, q) in plan.expand((w) => w).indexed)
                              (i, q),
                          ]..sort((a, b) {
                            final byRank = rank(a.$2).compareTo(rank(b.$2));
                            return byRank != 0 ? byRank : a.$1.compareTo(b.$1);
                          });
                      final ordered = chunk([for (final x in flat) x.$2], size);
                      plan
                        ..clear()
                        ..addAll(ordered);
                    }),
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.add, size: 18),
                    label: const Text('Вопрос'),
                    onPressed: () async {
                      final text = await ask('Текст вопроса');
                      if (text == null || text.trim().isEmpty) {
                        return;
                      }
                      update((plan) {
                        final q = <String, dynamic>{
                          'key': uid(),
                          'text': text.trim(),
                        };
                        if (plan.isEmpty || plan.last.length >= size) {
                          plan.add([q]);
                        } else {
                          plan.last.add(q);
                        }
                      });
                    },
                  ),
                  PopupMenuButton<int>(
                    tooltip: 'Вопросов в неделе',
                    onSelected: (n) {
                      v.put('size:$s', n, history: false);
                      update((plan) {
                        final even = chunk(plan.expand((w) => w).toList(), n);
                        plan
                          ..clear()
                          ..addAll(even);
                      });
                    },
                    itemBuilder: (_) => [
                      for (int n = 1; n <= 7; n++)
                        PopupMenuItem(value: n, child: Text('По $n в неделе')),
                    ],
                    child: IgnorePointer(
                      child: Chip(
                        avatar: const Icon(Icons.calendar_view_week, size: 18),
                        label: Text('По $size в неделе'),
                      ),
                    ),
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 6),
                child: Text(
                  'Удерживайте вопрос, чтобы перетащить его в любую неделю. Стрелки сдвигают на одну позицию. Ответ переезжает вместе с вопросом.',
                ),
              ),
              if (plan.isEmpty)
                const Text(
                  'Вопросов пока нет. Добавьте свой или выберите из книги.',
                ),
            ],
          ),
          children: [
            for (final (i, week) in plan.indexed) ...[
              Row(
                key: ValueKey('week-$i'),
                children: [
                  Expanded(
                    child: head(
                      'Неделя ${i + 1}${i == now ? " • текущая" : ""}',
                    ),
                  ),
                  Text(
                    '${week.where((q) => answered(q['data'])).length}/${week.length}',
                  ),
                  const SizedBox(width: 8),
                  if (i != now)
                    TextButton(
                      onPressed: () {
                        pref('_week:$s', i);
                        nav.currentState!.pop();
                      },
                      child: const Text('Открыть'),
                    ),
                ],
              ),
              for (final (j, q) in week.indexed)
                ReorderableDelayedDragStartListener(
                  key: ValueKey('q-$i-$j'),
                  index: starts[i] + 1 + j,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(10, 6, 2, 6),
                      child: Row(
                        children: [
                          Icon(
                            answered(q['data'])
                                ? Icons.check_circle
                                : Icons.circle_outlined,
                            size: 18,
                            semanticLabel: answered(q['data'])
                                ? 'Есть ответ'
                                : 'Без ответа',
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              planLabel(q['text']),
                              maxLines: 4,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          for (final dir in [-1, 1])
                            IconButton(
                              key: ValueKey('${dir < 0 ? "up" : "down"}-$i-$j'),
                              tooltip: dir < 0 ? 'Выше' : 'Ниже',
                              padding: EdgeInsets.zero,
                              style: IconButton.styleFrom(
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              constraints: const BoxConstraints.tightFor(
                                width: 36,
                                height: 44,
                              ),
                              icon: Icon(
                                dir < 0
                                    ? Icons.arrow_upward
                                    : Icons.arrow_downward,
                                size: 19,
                              ),
                              onPressed:
                                  (dir < 0 && i == 0 && j == 0) ||
                                      (dir > 0 &&
                                          i == plan.length - 1 &&
                                          j == week.length - 1 &&
                                          week.length == 1)
                                  ? null
                                  : () => update((plan) {
                                      final w = plan[i], to = j + dir;
                                      if (to >= 0 && to < w.length) {
                                        final x = w[j];
                                        w[j] = w[to];
                                        w[to] = x;
                                      } else if (dir < 0) {
                                        plan[i - 1].add(w.removeAt(j));
                                      } else if (i + 1 < plan.length) {
                                        plan[i + 1].insert(0, w.removeAt(j));
                                      } else {
                                        plan.add([w.removeAt(j)]);
                                      }
                                    }),
                            ),
                          PopupMenuButton<String>(
                            key: ValueKey('menu-$i-$j'),
                            tooltip: 'Действия с вопросом',
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(minWidth: 190),
                            style: IconButton.styleFrom(
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              minimumSize: const Size(36, 44),
                              fixedSize: const Size(36, 44),
                            ),
                            icon: const Icon(Icons.more_vert, size: 19),
                            onSelected: (act) async {
                              if (act == 'text') {
                                final text = await ask(
                                  'Текст вопроса',
                                  initial: q['text'],
                                );
                                if (text != null && text.trim().isNotEmpty) {
                                  update(
                                    (plan) => plan[i][j]['text'] = text.trim(),
                                  );
                                }
                              } else if (act == 'drop') {
                                if (!answered(q['data']) ||
                                    await confirm(
                                      'Убрать вопрос вместе с ответом?',
                                    )) {
                                  update((plan) => plan[i].removeAt(j));
                                }
                              } else {
                                final to = int.parse(act);
                                update((plan) {
                                  final x = plan[i].removeAt(j);
                                  if (to >= plan.length) {
                                    plan.add([x]);
                                  } else {
                                    plan[to].add(x);
                                  }
                                });
                              }
                            },
                            itemBuilder: (_) => [
                              for (int k = 0; k < plan.length; k++)
                                if (k != i)
                                  PopupMenuItem(
                                    value: '$k',
                                    child: Text('В неделю ${k + 1}'),
                                  ),
                              PopupMenuItem(
                                value: '${plan.length}',
                                child: const Text('В новую неделю'),
                              ),
                              const PopupMenuDivider(),
                              const PopupMenuItem(
                                value: 'text',
                                child: Text('Изменить текст'),
                              ),
                              const PopupMenuItem(
                                value: 'drop',
                                child: Text('Убрать'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
            if (plan.isNotEmpty)
              Padding(
                key: const ValueKey('week-new'),
                padding: const EdgeInsets.fromLTRB(6, 14, 6, 6),
                child: Text(
                  'Перетащите вопрос сюда, чтобы начать новую неделю',
                  style: TextStyle(
                    color: Theme.of(nav.currentContext!).hintColor,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  });
}

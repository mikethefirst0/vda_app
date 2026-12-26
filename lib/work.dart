part of 'main.dart';

int step() => v.get('_step') ?? 1;
String roundId() => v.get('_round') ?? 'first';
String roundName() => v.get('round:${roundId()}') ?? 'Первый круг';
String scope() => parentTrack
    ? '${roundId()}:${useGuide() ? "lpg" : "lp"}:${unit()}'
    : '${roundId()}:${step()}';
String? current() {
  final s = scope(), weeks = weeksOf(s);
  return weeks.isEmpty ? null : weeks[weekIndex(s, weeks)].id;
}

List pool() => v.get('pool:${scope()}') ?? sourcePool();

void addQuestion(String text, String key) {
  final items = pool();
  if (items.any((x) => x['key'] == key)) {
    say('Уже добавлено');
    return;
  }
  v.put('pool:${scope()}', [
    ...items,
    {'key': key, 'text': text},
  ], history: false);
  say('Добавлено • ${unitShort()}');
}

void selectQuestions() {
  final slot = parentTrack ? 3 : 1;
  final b = v.get('book:$slot');
  if (b == null) {
    say(
      parentTrack
          ? 'Сначала загрузите путеводитель в разделе «Книги» или добавьте вопросы вручную'
          : 'Сначала загрузите Жёлтую тетрадь или добавьте вопросы вручную',
    );
    return;
  }
  final qs = (b['questions'] as List)
      .where(
        (q) =>
            parentTrack ||
            b['steps']?['${step()}'] == null ||
            b['chapters'][q['c']]['step'] == step(),
      )
      .toList();
  final selected = <int>{};
  page(
    'Пункты • ${unitShort()}',
    () => StatefulBuilder(
      builder: (c, set) => Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              'Проверьте распознавание. Отметьте пункты своего шага по порядку книги. Отдельный абзац можно добавить из читалки.',
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: qs.length,
              itemBuilder: (_, i) {
                final q = qs[i];
                return CheckboxListTile(
                  title: Text(q['text']),
                  subtitle: Text(b['chapters'][q['c']]['title']),
                  value: selected.contains(i),
                  onChanged: (x) => set(() {
                    if (x!) {
                      selected.add(i);
                    } else {
                      selected.remove(i);
                    }
                  }),
                );
              },
            ),
          ),
          SafeArea(
            child: FilledButton(
              onPressed: () {
                final items = [...pool()];
                for (final i in selected.toList()..sort()) {
                  final q = qs[i], key = '${b["id"]}:${q["c"]}:${q["i"]}';
                  if (!items.any((x) => x['key'] == key)) {
                    items.add({'key': key, 'text': q['text']});
                  }
                }
                v.put('pool:${scope()}', items, history: false);
                Navigator.pop(c);
              },
              child: Text('Добавить: ${selected.length}'),
            ),
          ),
        ],
      ),
    ),
  );
}

void meeting() {
  final id = current();
  if (id == null) {
    return;
  }
  final items = v.get(id) as List;
  int index = 0;
  bool all = false, hide = false;
  page(
    'Малая группа • ${unitShort()}',
    () => StatefulBuilder(
      builder: (c, set) => list([
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          children: [
            if (!hide)
              TextButton.icon(
                onPressed: () => prepareReading(id, items.length),
                icon: const Icon(Icons.chrome_reader_mode_outlined),
                label: const Text('Что я готов прочитать'),
              ),
            IconButton(
              tooltip: 'Таймер',
              onPressed: openTimer,
              icon: const Icon(Icons.timer_outlined),
            ),
          ],
        ),
        tile(
          'Личный блокнот',
          meetingNotes,
          sub: 'Записать мысль с группы • теги и цитаты',
          icon: Icons.edit_note_rounded,
        ),
        SwitchListTile(
          title: const Text('Общий лист'),
          value: all,
          onChanged: (x) => set(() => all = x),
        ),
        SwitchListTile(
          title: const Text('Скрыть ответы'),
          value: hide,
          onChanged: (x) => set(() => hide = x),
        ),
        if (!all)
          Wrap(
            spacing: 10,
            children: [
              for (int i = 0; i < items.length; i++)
                ChoiceChip(
                  label: Text('Пункт ${i + 1}'),
                  selected: index == i,
                  onSelected: (_) => set(() => index = i),
                ),
            ],
          ),
        for (final (i, q) in items.indexed)
          if (all || i == index) ...[
            head(q['text']),
            if (!hide)
              for (final e in ((v.get('a:$id:$i') ?? {}) as Map).entries)
                if (e.value is String && e.value != '')
                  SelectableText(
                    '${e.key}\n${e.value}',
                    style: TextStyle(fontSize: typeSize, height: leading),
                  ),
            if (!hide)
              tile(
                'Ответить или дополнить',
                () => edit(
                  'a:$id:$i',
                  'Пункт ${i + 1}',
                  ['Ответ', ...crisis],
                  intro: q['text'],
                  answer: true,
                ),
              ),
          ],
        tile(
          'Заметка после встречи',
          () => edit('after:$id', 'После встречи', [
            'Что откликнулось',
            'Что хочу попробовать',
          ]),
        ),
      ]),
    ),
  );
}

Future<void> manualQuestion() async {
  final x = await ask('Текст пункта');
  if (x != null && x.isNotEmpty) {
    addQuestion(x, uid());
  }
}

List<Widget> questionTools() => [
  tile('План недель', weekPlan, icon: Icons.calendar_view_week),
  tile(
    parentTrack
        ? 'Выбрать вопросы из путеводителя'
        : 'Разобрать пункты Жёлтой тетради',
    selectQuestions,
  ),
  tile('Добавить вопрос вручную', manualQuestion),
  if (parentTrack && !useGuide())
    tile('Добавить свою тему', () async {
      final name = await ask('Название темы');
      if (name != null && name.trim().isNotEmpty) {
        v.put('lpunits', [...v.get('lpunits') ?? const [], name.trim()]);
        pref('_unit', parentUnits().length);
      }
    }, icon: Icons.add),
  if (pool().isNotEmpty)
    tile(
      'Проверить очередь • ${pool().length}',
      () => page(
        'Очередь',
        () => list([
          for (final (i, q) in pool().indexed)
            tile(q['text'], () async {
              final x = await ask(
                'Изменить или очистить для удаления',
                initial: q['text'],
              );
              if (x == null) {
                return;
              }
              final items = [...pool()];
              if (x.isEmpty) {
                items.removeAt(i);
              } else {
                items[i] = {...q as Data, 'text': x};
                for (final w in weekIds(scope())) {
                  final list = v.get(w) as List?;
                  if (list == null) {
                    continue;
                  }
                  final upd = [
                    for (final e in list)
                      (e as Map)['key'] == q['key'] ? {...e, 'text': x} : e,
                  ];
                  if (jsonEncode(upd) != jsonEncode(list)) {
                    v.put(w, upd);
                  }
                }
              }
              v.put('pool:${scope()}', items, history: false);
            }),
        ]),
      ),
    ),
];
const prompts = [
  'Что я больше не могу контролировать?',
  'Где я нахожу поддержку?',
  'Какой выбор я могу сделать сегодня?',
  'Что я замечаю в истории семьи?',
  'С кем мне безопасно поделиться?',
  'Какая защита мне больше не нужна?',
  'О какой помощи я хочу попросить?',
  'Какой ущерб я причинил и к чему готов?',
  'Как исправить последствия, не причиняя нового вреда?',
  'Что сегодня требует внимания?',
  'Что помогает мне остановиться и прислушаться?',
  'Чем я могу поделиться, уважая границы?',
];
void chooseRound() => page(
  'Продолжить или начать заново',
  () => list([
    for (final x in ['round:first', ...v.ids('round:')])
      tile(v.get(x) ?? 'Первый круг', () {
        v.put('_round', x.substring(6));
        nav.currentState!.pop();
      }),
    tile('Новый круг', () async {
      final name = await ask('Название круга');
      if (name != null && name.isNotEmpty) {
        final id = uid();
        v.put('round:$id', name);
        v.put('_round', id);
        v.put('_step', 1);
        pref('_unit', 1);
        nav.currentState!.pop();
      }
    }),
  ]),
);
List remaining(String s) {
  final used = {
    for (final id in v.ids('set:$s:'))
      for (final q in v.get(id)) q['key'],
  };
  return pool().where((q) => !used.contains(q['key'])).toList();
}

Widget steps() {
  final s = scope(), weeks = weeksOf(s);
  final at = weekIndex(s, weeks);
  final week = weeks.isEmpty ? null : weeks[at];
  final existing = week?.id;
  final items = week?.items ?? const [];
  String ensure() => materialize(s, at);
  final done = existing == null
      ? 0
      : List.generate(
          items.length,
          (i) => v.get('a:$existing:$i'),
        ).where(answered).length;
  final (filled, total) = stepProgress(weeks);
  final note = existing == null ? null : v.get('weeknote:$existing');
  final units = parentTrack ? parentUnits() : const <String>[];
  void go(int index) {
    FocusManager.instance.primaryFocus?.unfocus();
    pref('_week:$s', index);
  }

  return KeyedSubtree(
    key: ValueKey('$s:$at:${items.isEmpty ? "empty" : items.first["key"]}'),
    child: list([
      SegmentedButton<bool>(
        showSelectedIcon: false,
        style: const ButtonStyle(visualDensity: VisualDensity.compact),
        segments: [
          for (final (i, name) in [
            'Жёлтая тетрадь',
            'Любящий родитель',
          ].indexed)
            ButtonSegment(
              value: i == 1,
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(name, maxLines: 1, softWrap: false),
              ),
            ),
        ],
        selected: {parentTrack},
        onSelectionChanged: (x) {
          FocusManager.instance.primaryFocus?.unfocus();
          pref('_track', x.first ? 'parent' : 'yellow');
        },
      ),
      Row(
        children: [
          if (parentTrack)
            Expanded(
              flex: 3,
              child: DropdownButton<int>(
                value: unit(),
                isExpanded: true,
                underline: const SizedBox.shrink(),
                selectedItemBuilder: (_) => [
                  for (final name in units)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        name,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
                items: [
                  for (final (i, name) in units.indexed)
                    DropdownMenuItem(
                      value: i + 1,
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              name,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(progressLabel(i + 1)),
                        ],
                      ),
                    ),
                ],
                onChanged: (n) {
                  if (n != null) {
                    FocusManager.instance.primaryFocus?.unfocus();
                    pref('_unit', n);
                  }
                },
              ),
            )
          else ...[
            DropdownButton<int>(
              value: step(),
              underline: const SizedBox.shrink(),
              selectedItemBuilder: (_) => [
                for (int i = 1; i <= 12; i++)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Шаг $i',
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
              items: [
                for (int i = 1; i <= 12; i++)
                  DropdownMenuItem(
                    value: i,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Шаг $i',
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Text(progressLabel(i)),
                      ],
                    ),
                  ),
              ],
              onChanged: (n) {
                if (n != null) {
                  FocusManager.instance.primaryFocus?.unfocus();
                  v.put('_step', n);
                }
              },
            ),
          ],
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: chooseRound,
                child: Text(roundName(), overflow: TextOverflow.ellipsis),
              ),
            ),
          ),
        ],
      ),
      if (items.isNotEmpty) ...[
        Row(
          children: [
            IconButton(
              tooltip: 'Предыдущая неделя',
              visualDensity: VisualDensity.compact,
              onPressed: at == 0 ? null : () => go(at - 1),
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Align(
                alignment: Alignment.center,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Неделя ${at + 1} из ${weeks.length}',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Следующая неделя',
              visualDensity: VisualDensity.compact,
              onPressed: at + 1 >= weeks.length ? null : () => go(at + 1),
              icon: const Icon(Icons.chevron_right),
            ),
            TextButton.icon(
              onPressed: weekPlan,
              icon: const Icon(Icons.calendar_view_week, size: 18),
              label: const Text('План'),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: Text(
                'Ответы: $done из ${items.length}${weeks.length > 1 ? " • всего $filled из $total" : ""}',
              ),
            ),
            if (existing != null)
              TextButton.icon(
                onPressed: () {
                  ensure();
                  meeting();
                },
                icon: const Icon(Icons.groups_outlined),
                label: const Text('Читать на встрече'),
              ),
          ],
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(value: done / items.length),
        for (final (i, q) in items.indexed)
          StepAnswer(
            key: ValueKey('$s:${q["key"]}:$i'),
            question: q['text'],
            record: existing == null ? null : 'a:$existing:$i',
            resolve: () => 'a:${ensure()}:$i',
            index: i,
          ),
        if (existing != null)
          tile(
            'Итог недели',
            () => edit('weeknote:$existing', 'Итог недели ${at + 1}', weekNote),
            sub: answered(note) ? preview('weeknote:$existing') : null,
            icon: Icons.edit_note,
          ),
        if (at + 1 < weeks.length)
          done == items.length
              ? FilledButton.tonal(
                  onPressed: () => go(at + 1),
                  child: Text('Неделя завершена • к неделе ${at + 2}'),
                )
              : TextButton(
                  onPressed: () => go(at + 1),
                  child: Text('Перейти к неделе ${at + 2}'),
                ),
      ] else ...[
        StepAnswer(
          key: ValueKey('reflection:$s'),
          question: prompt(),
          record: 'reflection:$s',
          resolve: () => 'reflection:$s',
          index: 0,
          reflection: true,
        ),
        TextButton.icon(
          onPressed: manualQuestion,
          icon: const Icon(Icons.add),
          label: const Text('Добавить свой вопрос'),
        ),
      ],
      if (parentTrack)
        tile(
          'Практики любящего родителя',
          () => page(
            'Практики любящего родителя',
            () => list([
              for (final (i, p) in parentStages.indexed)
                tile(
                  p.first,
                  () => journal('parent:$i', p.first, p.skip(1).toList()),
                  sub: p[1],
                ),
            ]),
          ),
          icon: Icons.spa_outlined,
        )
      else ...[
        tile(
          'Инструменты шага ${step()}',
          () => stepKit(step()),
          icon: Icons.handyman_outlined,
        ),
        if (step() == 1) tile('Упражнение 1 • семейное дерево', family),
        if (step() == 4) ...[
          if (v.get('book:1')?['tasks'] != null)
            tile('Упражнения и таблицы из тетради', workbookForms),
          tile('Семейное дерево', family),
          tile('Инвентаризация обид', inventory),
        ],
        if (step() == 8 || step() == 9) tile('Ущерб и возмещение', amends),
        if (step() == 10)
          tile(
            'Вечерний обзор',
            () => journal('evening', 'Сегодня', [
              'За что я себе благодарен?',
              'Где мне было трудно?',
              'Что можно исправить завтра?',
            ]),
          ),
      ],
      if (filled > 0)
        tile(
          'Мои ответы • ${unitShort()}',
          stepOverview,
          sub: 'Всё по порядку недель, только чтение',
          icon: Icons.article_outlined,
        ),
      ExpansionTile(
        title: const Text('Настроить вопросы'),
        children: questionTools(),
      ),
      ExpansionTile(
        title: Text(parentTrack ? 'Материалы' : 'Материалы по шагу'),
        leading: const Icon(Icons.menu_book_outlined),
        children: [
          for (final slot in parentTrack ? [3] : [1, 0])
            ListTile(
              dense: true,
              title: Text(books[slot]),
              trailing: Icon(
                v.get('book:$slot') == null
                    ? Icons.file_open_outlined
                    : Icons.chevron_right,
              ),
              onTap: () => v.get('book:$slot') == null
                  ? load(slot)
                  : readBook(
                      slot,
                      parentTrack
                          ? null
                          : v.get('book:$slot')['steps']?['${step()}'],
                    ),
            ),
          if (parentTrack)
            ListTile(
              dense: true,
              title: const Text('Материалы любящего родителя'),
              trailing: const Icon(Icons.chevron_right),
              onTap: parentPath,
            ),
          if (items.isNotEmpty)
            tile(
              prompt(),
              () => edit(
                'reflection:$s',
                'Мои размышления',
                ['Запись'],
                intro: prompt(),
                focusFirst: true,
              ),
              sub: 'Авторская подсказка',
            ),
        ],
      ),
    ]),
  );
}

class StepAnswer extends StatefulWidget {
  const StepAnswer({
    super.key,
    required this.question,
    required this.record,
    required this.resolve,
    required this.index,
    this.reflection = false,
  });
  final String question;
  final String? record;
  final String Function() resolve;
  final int index;
  final bool reflection;
  @override
  State<StepAnswer> createState() => _StepAnswerState();
}

class _StepAnswerState extends State<StepAnswer> {
  String get field => widget.reflection ? 'Запись' : 'Ответ';
  late final controller = TextEditingController(
    text: v.get(widget.record ?? '')?[field] ?? '',
  );
  final node = FocusNode();
  Timer? timer;
  String? pending;
  void commit() {
    timer?.cancel();
    final id = pending;
    if (id == null) {
      return;
    }
    pending = null;
    final data = Map<String, dynamic>.from(v.get(id) ?? {});
    data[field] = controller.text;
    v.put(id, data);
  }

  @override
  void initState() {
    super.initState();
    node.addListener(() {
      if (!node.hasFocus) {
        commit();
      }
    });
  }

  @override
  void didUpdateWidget(StepAnswer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!node.hasFocus && pending == null) {
      final value = v.get(widget.record ?? '')?[field] ?? '';
      if (controller.text != value) {
        controller.text = value;
      }
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    final id = pending, txt = controller.text, k = field;
    if (id != null) {
      scheduleMicrotask(() {
        v.put(id, {...Map<String, dynamic>.from(v.get(id) ?? {}), k: txt});
      });
    }
    controller.dispose();
    node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12, bottom: 6),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.reflection)
          const Text('Для размышления • авторская подсказка'),
        SelectableText(
          widget.question,
          style: TextStyle(
            fontSize: typeSize,
            height: leading,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          focusNode: node,
          minLines: 3,
          maxLines: null,
          decoration: InputDecoration(
            hintText: 'Мой ответ',
            suffixIcon: IconButton(
              tooltip: 'Развернуть ответ',
              icon: const Icon(Icons.open_in_full),
              onPressed: () {
                commit();
                node.unfocus();
                final id = widget.resolve();
                edit(
                  id,
                  widget.reflection
                      ? 'Мои размышления'
                      : 'Пункт ${widget.index + 1}',
                  [field, if (!widget.reflection) ...crisis],
                  intro: widget.question,
                  answer: !widget.reflection,
                  focusFirst: true,
                );
              },
            ),
          ),
          onChanged: (text) {
            pending = widget.resolve();
            timer?.cancel();
            timer = Timer(const Duration(milliseconds: 450), commit);
          },
        ),
        if (!widget.reflection)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () {
                commit();
                node.unfocus();
                final id = widget.resolve();
                edit(
                  id,
                  'Пункт ${widget.index + 1}',
                  ['Ответ', ...crisis],
                  intro: widget.question,
                  answer: true,
                  guidedStart: true,
                );
              },
              child: const Text('Ответ по схеме'),
            ),
          ),
      ],
    ),
  );
}

void journal(
  String prefix,
  String title,
  List<String> fields, {
  List<String>? tips,
  List<Widget> Function()? extra,
}) {
  edit(
    '$prefix:${uid()}',
    title,
    fields,
    tips: tips,
    past: prefix,
    focusFirst: true,
    extra: extra,
  );
}

String preview(String id) {
  final data = v.get(id) as Map;
  final note = data['Заметка'];
  if (note is String && note.trim().isNotEmpty) {
    return note;
  }
  return data.values
          .whereType<String>()
          .where((x) => x.isNotEmpty)
          .firstOrNull ??
      'Без названия';
}

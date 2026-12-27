part of 'main.dart';

// Подсказки для подбора слов, а не диагностическая классификация.
const feelingFamilies = <String, List<String>>{
  'Страх': [
    'Настороженность',
    'Беспокойство',
    'Тревога',
    'Растерянность',
    'Беспомощность',
    'Испуг',
    'Ужас',
    'Паника',
  ],
  'Злость': [
    'Недовольство',
    'Досада',
    'Раздражение',
    'Обида',
    'Зависть',
    'Возмущение',
    'Гнев',
    'Ярость',
  ],
  'Грусть': [
    'Сожаление',
    'Печаль',
    'Разочарование',
    'Одиночество',
    'Тоска',
    'Пустота',
    'Боль',
    'Горе',
  ],
  'Стыд': [
    'Неловкость',
    'Смущение',
    'Замешательство',
    'Уязвимость',
    'Вина',
    'Раскаяние',
    'Унижение',
    'Стыд за себя',
  ],
  'Неприязнь': [
    'Скованность',
    'Сомнение',
    'Недоверие',
    'Отстранённость',
    'Раздосадованность',
    'Отторжение',
    'Брезгливость',
    'Отвращение',
  ],
  'Покой': [
    'Облегчение',
    'Умиротворение',
    'Спокойствие',
    'Расслабленность',
    'Безопасность',
    'Уверенность',
    'Принятие',
    'Безмятежность',
  ],
  'Тепло': [
    'Симпатия',
    'Доверие',
    'Нежность',
    'Сочувствие',
    'Близость',
    'Признательность',
    'Любовь',
    'Благодарность',
  ],
  'Радость': [
    'Интерес',
    'Надежда',
    'Удовольствие',
    'Гордость',
    'Воодушевление',
    'Вдохновение',
    'Восторг',
    'Ликование',
  ],
};
const petalColors = [
  0xffc8c2ef,
  0xffffbba7,
  0xffb5dafa,
  0xffeac1e0,
  0xffe3d2bb,
  0xffa7dece,
  0xffffcfad,
  0xffffe194,
];

Text get _feelingsSelectHint => Text(
  L.feelSelectHint,
  textAlign: TextAlign.center,
  style: const TextStyle(fontSize: 12),
);

Future<List<String>?> openFeelings({bool pick = false, bool public = false}) =>
    page<List<String>>(
      L.groupsFeelings,
      () => FeelingPicker(pick: pick, public: public),
    );

class FeelingPicker extends StatefulWidget {
  final bool pick;
  final bool public;
  const FeelingPicker({super.key, required this.pick, this.public = false});
  @override
  State<FeelingPicker> createState() => _FeelingPickerState();
}

class _FeelingPickerState extends State<FeelingPicker> {
  static const _chosenKey = '_chosenFeelings';
  final chosen = <String>{};
  final _detailsKey = GlobalKey();
  int active = 0, mode = 0;
  String query = '';
  final names = feelingFamilies.keys.toList();

  bool get _persisted => !widget.pick && !widget.public;

  @override
  void initState() {
    super.initState();
    if (!_persisted) {
      return;
    }
    final saved = v.get(_chosenKey);
    if (saved is List) {
      chosen.addAll(saved.whereType<String>());
    }
  }

  void _saveChosen() {
    if (_persisted) {
      pref(_chosenKey, chosen.toList());
    }
  }

  void toggle(String s) {
    setState(() {
      if (!chosen.remove(s)) {
        chosen.add(s);
      }
    });
    _saveChosen();
  }

  void clearChosen() {
    setState(() {
      chosen.clear();
    });
    _saveChosen();
  }

  Future<void> addCustom() async {
    final value = await ask(L.feelOwn);
    if (!mounted || value == null) {
      return;
    }
    final word = value.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (word.isEmpty ||
        chosen.any((s) => s.toLowerCase() == word.toLowerCase())) {
      return;
    }
    setState(() {
      chosen.add(word);
    });
    _saveChosen();
  }

  void _selectPetal(int n) {
    setState(() => active = n);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final ctx = _detailsKey.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(
          ctx,
          alignment: 0.25,
          duration: transition,
          curve: Curves.easeOut,
        );
      }
    });
  }

  Widget chips(Iterable<String> words) => Wrap(
    spacing: 6,
    runSpacing: 2,
    children: [
      for (final s in words)
        FilterChip(
          label: Text(feelingWordLabel(s)),
          selected: chosen.contains(s),
          onSelected: (_) => toggle(s),
        ),
    ],
  );

  Widget details(int n, {bool boxed = false}) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            CircleAvatar(radius: 7, backgroundColor: Color(petalColors[n])),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                L.feelDetails(feelingWordLabel(names[n])),
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        chips([names[n], ...feelingFamilies[names[n]]!]),
      ],
    );
    if (!boxed) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(8, 5, 8, 8),
        child: content,
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
          child: content,
        ),
      ),
    );
  }

  Widget customChip() => ActionChip(
    avatar: const Icon(Icons.add, size: 18),
    label: Text(L.feelOwn),
    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    visualDensity: VisualDensity.compact,
    onPressed: addCustom,
  );

  Widget selectedPanel() {
    final theme = Theme.of(context);
    if (chosen.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
        child: Align(alignment: Alignment.centerLeft, child: customChip()),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      L.feelChosen,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: L.feelClear,
                    icon: const Icon(Icons.clear_all, size: 20),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(
                      width: 32,
                      height: 32,
                    ),
                    visualDensity: VisualDensity.compact,
                    onPressed: clearChosen,
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Align(alignment: Alignment.centerLeft, child: customChip()),
              const SizedBox(height: 4),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 156),
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      for (final s in chosen)
                        InputChip(
                          label: Text(
                            feelingWordLabel(s),
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          visualDensity: VisualDensity.compact,
                          onDeleted: () => toggle(s),
                          deleteButtonTooltipMessage: L.annRemove,
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget circle() => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 356),
      child: AspectRatio(
        aspectRatio: 1,
        child: LayoutBuilder(
          builder: (c, box) {
            final w = box.maxWidth;
            return GestureDetector(
              onTapUp: (d) {
                final p = d.localPosition - Offset(w / 2, w / 2);
                if (p.distance > w / 2 || p.distance < w * .18) {
                  return;
                }
                _selectPetal(
                  ((p.direction + math.pi / 2) / (math.pi / 4)).round() % 8,
                );
              },
              child: CustomPaint(
                painter: FeelingWheel(active),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    for (final (n, name) in names.indexed)
                      Positioned(
                        left:
                            w * (.5 + .355 * math.sin(n * math.pi / 4) - .126),
                        top: w * (.5 - .355 * math.cos(n * math.pi / 4) - .07),
                        width: w * .252,
                        height: w * .14,
                        child: Semantics(
                          button: true,
                          selected: n == active,
                          label: feelingWordLabel(name),
                          onTap: () => _selectPetal(n),
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                feelingWordLabel(name),
                                style: TextStyle(
                                  color: const Color(0xff252738),
                                  fontSize: 15,
                                  fontWeight: n == active
                                      ? FontWeight.w800
                                      : FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    SizedBox(
                      width: w * .30,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          feelingWordLabel(names[active]),
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    ),
  );
  @override
  Widget build(BuildContext context) {
    final words = {
      ...feelingFamilies.keys,
      ...feelingFamilies.values.expand((e) => e),
      ...feelings,
      'Оцепенение',
      'Опустошённость',
      'Не знаю, что чувствую',
    };
    final matches =
        words
            .where(
              (w) => feelingWordLabel(w).toLowerCase().contains(query),
            )
            .toList()
          ..sort((a, b) => feelingWordLabel(a).compareTo(feelingWordLabel(b)));
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
            child: Wrap(
              spacing: 6,
              children: [
                for (final (i, s) in [
                  L.feelTabWheel,
                  L.feelTabBranches,
                  L.feelTabSearch,
                ].indexed)
                  ChoiceChip(
                    label: Text(s),
                    selected: mode == i,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                    onSelected: (_) => setState(() => mode = i),
                  ),
              ],
            ),
          ),
          selectedPanel(),
          Expanded(
            child: KeyedSubtree(
              key: ValueKey(mode),
              child: list([
                if (mode == 0) ...[
                  Text(
                    L.feelWheelHint,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  circle(),
                  AnimatedSize(
                    duration: transition,
                    alignment: Alignment.topCenter,
                    child: KeyedSubtree(
                      key: _detailsKey,
                      child: details(active, boxed: true),
                    ),
                  ),
                ] else if (mode == 1) ...[
                  _feelingsSelectHint,
                  const SizedBox(height: 6),
                  for (final (i, s) in names.indexed)
                    Card(
                      child: ExpansionTile(
                        leading: CircleAvatar(
                          radius: 8,
                          backgroundColor: Color(petalColors[i]),
                        ),
                        title: Text(feelingWordLabel(s)),
                        children: [details(i)],
                      ),
                    ),
                ] else ...[
                  _feelingsSelectHint,
                  const SizedBox(height: 6),
                  TextField(
                    decoration: InputDecoration(
                      hintText: L.feelSearchHint,
                      prefixIcon: const Icon(Icons.search),
                    ),
                    onChanged: (s) =>
                        setState(() => query = s.trim().toLowerCase()),
                  ),
                  if (matches.isEmpty)
                    Text(L.feelNoMatches)
                  else
                    chips(matches),
                ],
                const Divider(),
                chips(['Усталость', 'Оцепенение', 'Не знаю, что чувствую']),
                Text(L.feelTip),
              ]),
            ),
          ),
          if (!widget.pick && !widget.public && chosen.isNotEmpty)
            FilledButton(
              onPressed: () =>
                  composeRequest(chosen.map(feelingWordLabel).toList()),
              child: Text(L.feelCompose),
            ),
          if (widget.pick)
            Padding(
              padding: const EdgeInsets.all(8),
              child: FilledButton(
                onPressed: chosen.isEmpty
                    ? null
                    : () => Navigator.pop(
                        context,
                        chosen.map(feelingWordLabel).toList(),
                      ),
                child: Text(L.feelAddToEntry(chosen.length)),
              ),
            ),
        ],
      ),
    );
  }
}

class FeelingWheel extends CustomPainter {
  final int selected;
  const FeelingWheel(this.selected);
  @override
  void paint(Canvas canvas, Size s) {
    final center = s.center(Offset.zero), r = s.shortestSide / 2;
    for (int i = 0; i < 8; i++) {
      final outer = r * (i == selected ? 1 : .955), inner = r * .18;
      final a = -math.pi / 2 + i * math.pi / 4 - math.pi / 8 + .012;
      const sweep = math.pi / 4 - .024;
      final path = Path()
        ..arcTo(Rect.fromCircle(center: center, radius: outer), a, sweep, true)
        ..arcTo(
          Rect.fromCircle(center: center, radius: inner),
          a + sweep,
          -sweep,
          false,
        )
        ..close();
      canvas.drawPath(path, Paint()..color = Color(petalColors[i]));
      if (i == selected) {
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = const Color(0xff365447),
        );
      }
    }
  }

  @override
  bool shouldRepaint(FeelingWheel oldDelegate) =>
      selected != oldDelegate.selected;
}

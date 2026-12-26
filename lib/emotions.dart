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

Future<List<String>?> openFeelings({bool pick = false, bool public = false}) =>
    page<List<String>>(
      'Список чувств',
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
  final chosen = <String>{};
  int active = 0, mode = 0;
  String query = '';
  final names = feelingFamilies.keys.toList();
  void toggle(String s) => setState(() {
    if (!chosen.remove(s)) {
      chosen.add(s);
    }
  });
  Widget chips(Iterable<String> words) => Wrap(
    spacing: 6,
    runSpacing: 2,
    children: [
      for (final s in words)
        FilterChip(
          label: Text(s),
          selected: chosen.contains(s),
          onSelected: (_) => toggle(s),
        ),
    ],
  );
  Widget details(int n) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 5, 8, 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Что точнее описывает моё состояние?',
          style: Theme.of(context).textTheme.labelLarge,
        ),
        chips([names[n], ...feelingFamilies[names[n]]!]),
      ],
    ),
  );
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
                setState(
                  () => active =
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
                          label: name,
                          onTap: () => setState(() => active = n),
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                name,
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
                          names[active],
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
    final matches = words.where((w) => w.toLowerCase().contains(query)).toList()
      ..sort();
    return SafeArea(
      child: Column(
        children: [
          Wrap(
            spacing: 6,
            children: [
              for (final (i, s) in ['Круг', 'Ветви', 'Поиск'].indexed)
                ChoiceChip(
                  label: Text(s),
                  selected: mode == i,
                  onSelected: (_) => setState(() => mode = i),
                ),
            ],
          ),
          Expanded(
            child: list([
              if (mode == 0) ...[
                const Text(
                  'Выберите сектор, затем одно или несколько слов.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                circle(),
                AnimatedSize(
                  duration: transition,
                  alignment: Alignment.topCenter,
                  child: details(active),
                ),
              ] else if (mode == 1) ...[
                for (final (i, s) in names.indexed)
                  Card(
                    child: ExpansionTile(
                      leading: CircleAvatar(
                        radius: 8,
                        backgroundColor: Color(petalColors[i]),
                      ),
                      title: Text(s),
                      children: [details(i)],
                    ),
                  ),
              ] else ...[
                TextField(
                  decoration: const InputDecoration(
                    hintText: 'Найти чувство',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (s) =>
                      setState(() => query = s.trim().toLowerCase()),
                ),
                if (matches.isEmpty)
                  const Text('Нет совпадений')
                else
                  chips(matches),
              ],
              const Divider(),
              chips(['Усталость', 'Оцепенение', 'Не знаю, что чувствую']),
              const Text(
                'Это подсказки, а не оценка. Можно испытывать несколько чувств одновременно.',
              ),
            ]),
          ),
          if (chosen.isNotEmpty)
            SizedBox(
              height: 50,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final s in chosen)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: InputChip(
                        label: Text(s),
                        onDeleted: () => toggle(s),
                      ),
                    ),
                ],
              ),
            ),
          if (!widget.pick && !widget.public && chosen.isNotEmpty)
            FilledButton(
              onPressed: () => composeRequest(chosen.toList()),
              child: const Text('Подобрать потребность и просьбу'),
            ),
          if (widget.pick)
            Padding(
              padding: const EdgeInsets.all(8),
              child: FilledButton(
                onPressed: chosen.isEmpty
                    ? null
                    : () => Navigator.pop(context, chosen.toList()),
                child: Text('Добавить в запись • ${chosen.length}'),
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

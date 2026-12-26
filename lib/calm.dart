part of 'main.dart';

/// Авторские короткие подсказки для острого момента. Не медицинская помощь.
const calmCards = [
  (
    'Выдох длиннее вдоха',
    'Вдохни носом на четыре счёта. Выдохни ртом на шесть. Повтори пять раз. Плечи можно опустить.',
  ),
  (
    'Пять опор вокруг',
    'Назови про себя пять предметов, которые видишь. Четыре звука. Три ощущения в теле. Два запаха. Один вкус.',
  ),
  (
    'Стопы на полу',
    'Поставь обе стопы на пол. Почувствуй, как пол держит тебя. Слегка надави пятками и отпусти.',
  ),
  (
    'Где я и сколько мне лет',
    'Назови сегодняшнюю дату, место, где находишься, и свой возраст. То, что всплыло, могло случиться давно. Сейчас ты взрослый и можешь выбирать.',
  ),
  (
    'Слова любящего родителя',
    'Я с тобой. Тебе не нужно справляться в одиночку. Это чувство сильное, и оно пройдёт. Чувствовать это не стыдно.',
  ),
  (
    'Прохладная вода',
    'Умойся прохладной водой или подержи руки под струёй полминуты. Заметь температуру и ощущение на коже.',
  ),
  (
    'Не решать сейчас',
    'Важное решение может подождать двадцать минут. Выпей воды, пройдись, подыши. Потом вернись к вопросу.',
  ),
  (
    'Позвать на помощь',
    'Напиши или позвони тому, кому доверяешь. Можно начать с одной фразы: «Мне сейчас трудно, можешь побыть на связи?»',
  ),
];

List<(String, String)> allCalm() => [
  for (final c in v.get('calm') ?? const []) ('Моя карточка', c.toString()),
  ...calmCards,
];

void calmDeck() => page('Самоуспокоение', () => const CalmDeck());

class CalmDeck extends StatefulWidget {
  const CalmDeck({super.key});
  @override
  State<CalmDeck> createState() => _CalmDeckState();
}

class _CalmDeckState extends State<CalmDeck> {
  final pages = PageController(viewportFraction: .92);
  int at = 0;
  @override
  void dispose() {
    pages.dispose();
    super.dispose();
  }

  void go(int index, int count) {
    final to = index.clamp(0, count - 1);
    if (motion) {
      pages.animateToPage(to, duration: transition, curve: Curves.easeOut);
    } else {
      pages.jumpToPage(to);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cards = allCalm();
    final own = (v.get('calm') as List?)?.length ?? 0;
    final shown = at.clamp(0, cards.length - 1);
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Expanded(
          child: PageView.builder(
            controller: pages,
            itemCount: cards.length,
            onPageChanged: (i) => setState(() => at = i),
            itemBuilder: (_, i) => Padding(
              padding: const EdgeInsets.fromLTRB(4, 10, 4, 6),
              child: Material(
                key: ValueKey('calm-$i'),
                color: i < own
                    ? scheme.tertiaryContainer
                    : scheme.primaryContainer,
                borderRadius: BorderRadius.circular(24),
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          cards[i].$1,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: i < own
                                ? scheme.onTertiaryContainer
                                : scheme.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          cards[i].$2,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: typeSize + 1,
                            height: 1.4,
                            color: i < own
                                ? scheme.onTertiaryContainer
                                : scheme.onPrimaryContainer,
                          ),
                        ),
                        if (i < own)
                          TextButton(
                            onPressed: () async {
                              if (await confirm('Убрать эту карточку?')) {
                                v.put('calm', [
                                  for (final (n, c)
                                      in (v.get('calm') as List).indexed)
                                    if (n != i) c,
                                ]);
                              }
                            },
                            child: const Text('Убрать'),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              tooltip: 'Предыдущая карточка',
              onPressed: shown == 0 ? null : () => go(shown - 1, cards.length),
              icon: const Icon(Icons.chevron_left),
            ),
            Text('${shown + 1} из ${cards.length}'),
            IconButton(
              tooltip: 'Следующая карточка',
              onPressed: shown + 1 >= cards.length
                  ? null
                  : () => go(shown + 1, cards.length),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: Column(
              children: [
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 6,
                  children: [
                    ActionChip(
                      avatar: const Icon(Icons.air_rounded, size: 18),
                      label: const Text('Тихая пауза'),
                      onPressed: quiet,
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.people_outline, size: 18),
                      label: const Text('Попутчики'),
                      onPressed: peers,
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.add, size: 18),
                      label: const Text('Своя карточка'),
                      onPressed: () async {
                        final text = await ask('Что помогает именно мне');
                        if (text != null && text.trim().isNotEmpty) {
                          v.put('calm', [
                            text.trim(),
                            ...v.get('calm') ?? const [],
                          ]);
                          go(0, cards.length + 1);
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                emergencyCall(),
                const SizedBox(height: 4),
                Text(
                  'Короткие подсказки, не медицинская помощь.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Theme.of(context).hintColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

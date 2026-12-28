part of 'main.dart';

/// Авторские короткие подсказки для острого момента. Не медицинская помощь.
List<(String, String)> get calmCards => [
  (L.calmBreathTitle, L.calmBreathBody),
  (L.calmFiveTitle, L.calmFiveBody),
  (L.calmFeetTitle, L.calmFeetBody),
  (L.calmHereTitle, L.calmHereBody),
  (L.calmParentTitle, L.calmParentBody),
  (L.calmWaterTitle, L.calmWaterBody),
  (L.calmWaitTitle, L.calmWaitBody),
  (L.calmHelpTitle, L.calmHelpBody),
];

List<(String, String)> allCalm() => [
  for (final c in v.get('calm') ?? const []) (L.calmOwnCard, c.toString()),
  ...calmCards,
];

void calmDeck() => page(L.calmTitle, () => const CalmDeck());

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
                              if (await confirm(L.calmRemoveConfirm)) {
                                v.put('calm', [
                                  for (final (n, c)
                                      in (v.get('calm') as List).indexed)
                                    if (n != i) c,
                                ]);
                                if (mounted) setState(() {});
                              }
                            },
                            child: Text(L.calmRemove),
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
              tooltip: L.calmPrev,
              onPressed: shown == 0 ? null : () => go(shown - 1, cards.length),
              icon: const Icon(Icons.chevron_left),
            ),
            Text(L.calmCounter(shown + 1, cards.length)),
            IconButton(
              tooltip: L.calmNext,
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
                      label: Text(L.homeBlockQuiet),
                      onPressed: quiet,
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.people_outline, size: 18),
                      label: Text(L.calmChipPeers),
                      onPressed: peers,
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.add, size: 18),
                      label: Text(L.calmChipOwn),
                      onPressed: () async {
                        final text = await ask(L.calmOwnPrompt);
                        if (text != null && text.trim().isNotEmpty) {
                          v.put('calm', [
                            text.trim(),
                            ...v.get('calm') ?? const [],
                          ]);
                          if (mounted) setState(() {});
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
                  L.calmFooter,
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

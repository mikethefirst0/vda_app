part of 'main.dart';

void openTimer() => page('Тихий таймер', () => const SharingTimer());

class SharingTimer extends StatefulWidget {
  const SharingTimer({super.key});
  @override
  State<SharingTimer> createState() => _SharingTimerState();
}

class _SharingTimerState extends State<SharingTimer> {
  final watch = Stopwatch();
  int total = ((v.get('_timer') ?? 180) as int).clamp(30, 1800);
  Timer? tick;
  int speaker = 1;
  int get remaining => (total - watch.elapsed.inSeconds).clamp(0, total);
  int get warning => total > 60 ? 30 : 10;
  void reset(int value) {
    tick?.cancel();
    watch
      ..stop()
      ..reset();
    setState(() {
      total = value.clamp(30, 1800);
      speaker = 1;
    });
    if (v.get('_timer') != total) {
      pref('_timer', total);
    }
  }

  void toggle() {
    tick?.cancel();
    if (watch.isRunning) {
      watch.stop();
    } else {
      if (remaining == 0) {
        watch.reset();
      }
      watch.start();
      tick = Timer.periodic(const Duration(milliseconds: 250), (t) {
        if (remaining == 0) {
          watch.stop();
          t.cancel();
        }
        if (mounted) {
          setState(() {});
        }
      });
    }
    setState(() {});
  }

  void next() {
    watch.reset();
    speaker++;
    if (watch.isRunning) {
      setState(() {});
    } else {
      toggle();
    }
  }

  @override
  void dispose() {
    tick?.cancel();
    watch.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final seconds = remaining;
    final scheme = Theme.of(context).colorScheme;
    final color = seconds == 0
        ? scheme.error
        : seconds <= warning
        ? scheme.tertiary
        : scheme.primary;
    return list([
      const Text(
        'Без звука и вибрации. Оставьте экран открытым.',
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 14),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 6,
        children: [
          for (final n in [60, 150, 180, 210, 240, 300])
            ChoiceChip(
              label: Text(durationLabel(n)),
              selected: n == total,
              onSelected: watch.isRunning ? null : (_) => reset(n),
            ),
        ],
      ),
      Wrap(
        alignment: WrapAlignment.center,
        children: [
          for (final d in [-30, -10, 10, 30])
            TextButton(
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 9),
                minimumSize: const Size(0, 40),
              ),
              onPressed: watch.isRunning || total + d < 30 || total + d > 1800
                  ? null
                  : () => reset(total + d),
              child: Text('${d > 0 ? "+" : "−"}${d.abs()} с'),
            ),
        ],
      ),
      const SizedBox(height: 22),
      Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 250),
          child: AspectRatio(
            aspectRatio: 1,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: CircularProgressIndicator(
                    strokeWidth: 9,
                    value: seconds / total,
                    color: color,
                    backgroundColor: scheme.surfaceContainerHighest,
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: .78,
                  child: FittedBox(
                    child: Text(
                      '${(seconds ~/ 60).toString().padLeft(2, "0")}:${(seconds % 60).toString().padLeft(2, "0")}',
                      style: TextStyle(
                        color: color,
                        fontSize: 56,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      const SizedBox(height: 26),
      Text(
        seconds == 0
            ? 'Время вышло'
            : seconds <= warning
            ? 'Осталось не больше $warning секунд'
            : total == 60 && speaker == 1
            ? 'Минута молчания'
            : speaker > 1
            ? 'Высказывание $speaker'
            : 'Время для высказывания',
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 10),
      FilledButton(
        onPressed: toggle,
        child: Text(
          watch.isRunning
              ? 'Пауза'
              : seconds == 0
              ? 'Ещё раз'
              : watch.elapsedMilliseconds > 0
              ? 'Продолжить'
              : 'Начать',
        ),
      ),
      if (watch.isRunning || watch.elapsedMilliseconds > 0)
        OutlinedButton.icon(
          onPressed: next,
          icon: const Icon(Icons.skip_next_outlined),
          label: const Text('Следующий выступающий'),
        ),
      TextButton(onPressed: () => reset(total), child: const Text('Сбросить')),
    ]);
  }
}

String durationLabel(int seconds) => seconds % 60 == 0
    ? '${seconds ~/ 60} мин'
    : '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, "0")}';

List<String> shareFragments(String id, int count) {
  final parts = <String>[];
  for (int i = 0; i < count; i++) {
    final record = v.get('a:$id:$i');
    if (record is! Map) {
      continue;
    }
    for (final e in record.entries) {
      if (e.key != 'Ответ' && !crisis.contains(e.key) || e.value is! String) {
        continue;
      }
      for (final text in (e.value as String).split('\n')) {
        if (text.trim().isNotEmpty) {
          parts.add(text.trim());
        }
      }
    }
  }
  return parts;
}

void prepareReading(String id, int count) {
  final chunks = shareFragments(id, count);
  final selected = <int>{};
  page(
    'Что я готов прочитать',
    () => StatefulBuilder(
      builder: (c, set) => list([
        const Text(
          'Отметьте только нужные абзацы. Ничего не отправляется. Выбор действует до закрытия этого экрана.',
        ),
        if (chunks.isEmpty) head('В подборке пока нет ответов.'),
        for (final (i, text) in chunks.indexed)
          CheckboxListTile(
            value: selected.contains(i),
            onChanged: (on) => set(() {
              if (on == true) {
                selected.add(i);
              } else {
                selected.remove(i);
              }
            }),
            title: Text(text),
          ),
        FilledButton(
          onPressed: selected.isEmpty
              ? null
              : () {
                  final chosen = [
                    for (final (i, text) in chunks.indexed)
                      if (selected.contains(i)) text,
                  ];
                  page(
                    'Для чтения',
                    () => list([
                      for (final text in chosen)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            text,
                            style: TextStyle(
                              fontSize: typeSize + 2,
                              height: leading,
                            ),
                          ),
                        ),
                    ]),
                  );
                },
          child: Text('Читать выбранное • ${selected.length}'),
        ),
      ]),
    ),
  );
}

part of 'main.dart';

void openTimer() => page('Тихий таймер', () => const SharingTimer());

class SharingTimer extends StatefulWidget {
  const SharingTimer({super.key});
  @override
  State<SharingTimer> createState() => _SharingTimerState();
}

class _SharingTimerState extends State<SharingTimer> {
  final watch = Stopwatch();
  int minutes = 3;
  Timer? tick;
  int get remaining =>
      (minutes * 60 - watch.elapsed.inSeconds).clamp(0, minutes * 60);
  void reset(int value) {
    tick?.cancel();
    watch
      ..stop()
      ..reset();
    setState(() => minutes = value);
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
        : seconds <= 30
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
          for (final n in [1, 3, 4, 5])
            ChoiceChip(
              label: Text('$n мин'),
              selected: n == minutes,
              onSelected: watch.isRunning ? null : (_) => reset(n),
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
                    value: seconds / (minutes * 60),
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
            : seconds <= 30
            ? 'Осталось не больше 30 секунд'
            : minutes == 1
            ? 'Минута молчания'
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
      TextButton(
        onPressed: () => reset(minutes),
        child: const Text('Сбросить'),
      ),
    ]);
  }
}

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

part of 'main.dart';

/// The next step question shown on the home screen.
///
/// [record] is null for an unstarted week; the answer editor resolves the
/// week through [materialize] only when the user actually starts writing.
typedef StepFocus = ({
  String scope,
  int week,
  int question,
  String text,
  String? record,
  int done,
  int total,
  bool reflection,
  bool finished,
});

bool _weekAnswered(String? id, int index) =>
    id != null && answered(v.get('a:$id:$index'));

/// Picks the first unanswered question starting from the current week and
/// wrapping around so skipped questions are never lost. When a step has no
/// questions at all, falls back to the author's reflection prompt.
StepFocus stepFocus() {
  final s = scope();
  final weeks = weeksOf(s);
  if (weeks.isEmpty || weeks.every((w) => w.items.isEmpty)) {
    return (
      scope: s,
      week: 0,
      question: 0,
      text: prompt(),
      record: 'reflection:$s',
      done: 0,
      total: 0,
      reflection: true,
      finished: false,
    );
  }
  final at = weekIndex(s, weeks);
  for (int offset = 0; offset < weeks.length; offset++) {
    final wi = (at + offset) % weeks.length;
    final w = weeks[wi];
    for (int qi = 0; qi < w.items.length; qi++) {
      if (_weekAnswered(w.id, qi)) {
        continue;
      }
      final done = w.items.indexed
          .where((x) => _weekAnswered(w.id, x.$1))
          .length;
      return (
        scope: s,
        week: wi,
        question: qi,
        text: (w.items[qi] as Map)['text'] as String? ?? '',
        record: w.id == null ? null : 'a:${w.id}:$qi',
        done: done,
        total: w.items.length,
        reflection: false,
        finished: false,
      );
    }
  }
  final w = weeks[at];
  final done = w.items.indexed.where((x) => _weekAnswered(w.id, x.$1)).length;
  return (
    scope: s,
    week: at,
    question: -1,
    text: '',
    record: null,
    done: done,
    total: w.items.length,
    reflection: false,
    finished: true,
  );
}

/// Opens the next step question in the existing answer editor. [onOpen] is
/// used when there is nothing to answer and the user should land on steps.
void openStepFocus({VoidCallback? onOpen}) {
  final f = stepFocus();
  if (f.finished) {
    if (onOpen != null) {
      onOpen();
      return;
    }
    nav.currentState?.popUntil((route) => route.isFirst);
    return;
  }
  if (f.reflection) {
    edit(
      f.record!,
      'Мои размышления',
      const ['Запись'],
      intro: f.text,
      focusFirst: true,
    );
    return;
  }
  final id = materialize(f.scope, f.week);
  edit(
    'a:$id:${f.question}',
    '${unitShort()} • вопрос ${f.question + 1}',
    ['Ответ', ...crisis],
    intro: f.text,
    answer: true,
    focusFirst: true,
  );
}

class StepTodayCard extends StatelessWidget {
  const StepTodayCard({super.key, required this.onOpen});
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final f = stepFocus();
    final stepContext = f.total > 0
        ? L.stepContextLine(unitShort(), f.week + 1)
        : '${unitShort()} • ${roundName()}';
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.route_outlined, size: 20, color: scheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    L.stepDayTitle,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: scheme.primary,
                    ),
                  ),
                ),
                if (f.total > 0)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Text(L.stepDayProgress(f.done, f.total)),
                  ),
              ],
            ),
            // One tappable row for «open the step»: the chevron is a visual
            // cue only, so screen readers hear a single button.
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: onOpen,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          L.homeBlockStep,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Icon(
                          Icons.chevron_right,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(stepContext),
                  if (f.total > 0) ...[
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: f.done / f.total,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ],
                  const SizedBox(height: 12),
                  if (f.finished)
                    Text(
                      L.stepDayAllAnswered,
                      style: TextStyle(
                        fontSize: typeSize,
                        height: leading,
                        fontWeight: FontWeight.w600,
                      ),
                    )
                  else ...[
                    if (f.reflection)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(L.stepDayForReflection),
                      ),
                    Text(
                      f.text,
                      style: TextStyle(
                        fontSize: typeSize,
                        height: leading,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    onPressed: () {
                      if (f.finished) {
                        onOpen();
                      } else {
                        openStepFocus(onOpen: onOpen);
                      }
                    },
                    child: Text(
                      f.finished
                          ? L.stepDayOpenStep
                          : f.reflection
                          ? L.stepDayWriteReflection
                          : L.stepDayAnswer,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

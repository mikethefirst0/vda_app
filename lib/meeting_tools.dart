part of 'main.dart';

void openTimer() => page(L.groupsTimer, () => const SharingTimer());

class SharingTimer extends StatefulWidget {
  const SharingTimer({super.key});
  @override
  State<SharingTimer> createState() => _SharingTimerState();
}

class _SharingTimerState extends State<SharingTimer> {
  @override
  void initState() {
    super.initState();
    meetingTimer.setPageVisible(true);
    if (Platform.isAndroid) {
      unawaited(meetingTimer.refreshOverlayPermission());
    }
  }

  @override
  void dispose() {
    meetingTimer.setPageVisible(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: meetingTimer,
    builder: (context, _) {
      final t = meetingTimer;
      final seconds = t.remaining;
      final scheme = Theme.of(context).colorScheme;
      final color = seconds == 0
          ? scheme.error
          : seconds <= t.warning
          ? scheme.tertiary
          : scheme.primary;
      return list([
        Text(
          t.vibrateEnabled ? L.tmrSilentVibrate : L.tmrSilent,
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
                selected: n == t.total,
                onSelected: t.running ? null : (_) => t.reset(n),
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
                onPressed: t.running || t.total + d < 30 || t.total + d > 1800
                    ? null
                    : () => t.reset(t.total + d),
                child: Text('${d > 0 ? "+" : "−"}${L.tmrSeconds(d.abs())}'),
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
                      value: seconds / t.total,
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
              ? L.tmrTimeUp
              : seconds <= t.warning
              ? L.tmrRemaining(t.warning)
              : t.total == 60 && t.speaker == 1
              ? L.tmrMinuteSilence
              : t.speaker > 1
              ? L.tmrSharing(t.speaker)
              : L.tmrTimeToShare,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 10),
        FilledButton(
          onPressed: t.toggle,
          child: Text(
            t.running
                ? L.tmrPause
                : seconds == 0
                ? L.tmrAgain
                : t.started
                ? L.tmrResume
                : L.tmrStart,
          ),
        ),
        if (t.running || t.started)
          OutlinedButton.icon(
            onPressed: t.next,
            icon: const Icon(Icons.skip_next_outlined),
            label: Text(L.tmrNextSpeaker),
          ),
        TextButton(onPressed: () => t.reset(t.total), child: Text(L.tmrReset)),
        const Divider(height: 28),
        Card(
          child: SwitchListTile(
            title: Text(L.tmrBubble),
            subtitle: Text(
              Platform.isAndroid
                  ? t.overlayAllowed
                        ? L.tmrBubbleBoth
                        : L.tmrBubbleAllow
                  : L.tmrBubbleInApp,
            ),
            secondary: const Icon(Icons.bubble_chart_outlined),
            value: t.bubbleEnabled,
            onChanged: t.setBubbleEnabled,
          ),
        ),
        Card(
          child: SwitchListTile(
            title: Text(L.tmrVibrate),
            subtitle: Text(L.tmrVibrateSub),
            secondary: const Icon(Icons.vibration),
            value: t.vibrateEnabled,
            onChanged: t.setVibrateEnabled,
          ),
        ),
        if (t.bubbleEnabled)
          Card(
            child: ListTile(
              leading: const Icon(Icons.touch_app_outlined),
              title: Text(L.tmrBubbleControls),
              subtitle: Text(L.tmrBubbleControlsSub),
            ),
          ),
        if (Platform.isAndroid && t.bubbleEnabled && !t.overlayAllowed)
          Card(
            child: ListTile(
              leading: const Icon(Icons.layers_outlined),
              title: Text(L.tmrOverlay),
              subtitle: Text(L.tmrOverlaySub),
              onTap: t.requestOverlayPermission,
            ),
          ),
        if (Platform.isAndroid)
          const Card(
            child: ListTile(
              leading: Icon(Icons.hourglass_bottom),
              title: Text('Отсчёт не останавливается в фоне'),
              subtitle: Text(
                'Пока идёт время, Android держит таймер активным и показывает '
                'тихое уведомление «Таймер» — даже если переключатель '
                '«Уведомления» выключен.',
              ),
            ),
          ),
        if (Platform.isAndroid)
          Card(
            child: SwitchListTile(
              title: Text(L.tmrNotify),
              subtitle: Text(L.tmrNotifySub),
              secondary: const Icon(Icons.notifications_active_outlined),
              value: t.notificationsEnabled,
              onChanged: (on) {
                unawaited(t.setNotificationsEnabled(on));
              },
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(L.tmrDesktopNote),
          ),
      ]);
    },
  );
}

String durationLabel(int seconds) => seconds % 60 == 0
    ? L.tmrMinutes(seconds ~/ 60)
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
    L.meetingReadyToRead,
    () => StatefulBuilder(
      builder: (c, set) => list([
        Text(L.prepIntro),
        if (chunks.isEmpty) emptyState(Icons.inbox_outlined, L.prepEmpty),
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
                    L.prepReadingTitle,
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
          child: Text(L.prepReadChosen(selected.length)),
        ),
      ]),
    ),
  );
}

part of 'main.dart';

const _reminderChannel = MethodChannel('opora/reminders');

/// Labels of daily reminder slots; the index is the slot id stored in
/// `_reminder:<slot>`. Android `DailyReminder` supports the same 0..3 range.
const _slots = ['Чтение дня', 'Вечерняя инвентаризация', 'Итог дня', 'Шаг дня'];

/// Minute of day offered in the time picker when a slot is switched on.
/// Slots 0 and 1 keep their fixed defaults; «Итог дня» starts at the hour
/// configured for the evening card (`_evening_hour`, 19:00 by default).
int reminderDefaultMinute(int slot) => switch (slot) {
  0 => 540,
  1 => 1260,
  2 => eveningHour() * 60,
  3 => 600,
  _ => 540,
};

/// Localized name of a reminder slot; stored _reminder:N keys stay numeric.
String reminderSlotLabel(int slot) => switch (slot) {
  0 => L.reminderSlot0,
  1 => L.reminderSlot1,
  2 => L.reminderSlot2,
  _ => L.reminderSlot3,
};
String timeLabel(int minute) =>
    '${(minute ~/ 60).toString().padLeft(2, "0")}:${(minute % 60).toString().padLeft(2, "0")}';
bool isDue(int slot, DateTime date) {
  final t = v.get('_reminder:$slot');
  return t is int &&
      t >= 0 &&
      date.hour * 60 + date.minute >= t &&
      v.get('_seen:$slot') != dayNumber(date);
}

Future<void> setReminder(int slot, int minute) async {
  try {
    if (Platform.isAndroid) {
      if (minute >= 0 &&
          await _reminderChannel.invokeMethod<bool>('allow') != true) {
        say(L.reminderNeedPermission);
        return;
      }
      await _reminderChannel.invokeMethod<bool>('set', {
        'slot': slot,
        'minute': minute,
      });
    }
    final now = DateTime.now();
    pref(
      '_seen:$slot',
      minute <= now.hour * 60 + now.minute ? dayNumber(now) : null,
    );
    pref('_reminder:$slot', minute);
  } on PlatformException {
    say(L.reminderFailed);
  }
}

Future<void> pickReminder(int slot) async {
  final old = v.get('_reminder:$slot');
  final n = old is int && old >= 0 ? old : reminderDefaultMinute(slot);
  final t = await showTimePicker(
    context: nav.currentContext!,
    initialTime: TimeOfDay(hour: n ~/ 60, minute: n % 60),
    helpText: reminderSlotLabel(slot),
    builder: (c, child) => MediaQuery(
      data: MediaQuery.of(c).copyWith(alwaysUse24HourFormat: true),
      child: child!,
    ),
  );
  if (t != null) {
    await setReminder(slot, t.hour * 60 + t.minute);
  }
}

void reminders() => page(
  () => L.remindersTitle,
  () => list([
    Text(Platform.isAndroid ? L.remindersAndroidNote : L.remindersOtherNote),
    for (var slot = 0; slot < _slots.length; slot++)
      Builder(
        builder: (c) {
          final minute = v.get('_reminder:$slot') ?? -1;
          return Card(
            child: SwitchListTile(
              title: Text(reminderSlotLabel(slot)),
              subtitle: minute < 0
                  ? Text(L.statusOff)
                  : TextButton(
                      onPressed: () => pickReminder(slot),
                      child: Text(L.reminderDailyAt(timeLabel(minute))),
                    ),
              value: minute >= 0,
              onChanged: (on) =>
                  on ? pickReminder(slot) : setReminder(slot, -1),
            ),
          );
        },
      ),
  ]),
);

class TodayPrompts extends StatefulWidget {
  const TodayPrompts({super.key, this.onStep});
  final VoidCallback? onStep;
  @override
  State<TodayPrompts> createState() => _TodayPromptsState();
}

class _TodayPromptsState extends State<TodayPrompts>
    with WidgetsBindingObserver {
  Timer? timer;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: v,
    builder: (_, _) => Column(
      children: [
        for (var i = 0; i < _slots.length; i++)
          if (isDue(i, DateTime.now()))
            Card(
              child: ListTile(
                leading: blockBadge(Icons.notifications_none),
                title: Text(reminderSlotLabel(i)),
                subtitle: Text(L.homeReminderSub),
                trailing: IconButton(
                  tooltip: L.reminderHide,
                  icon: const Icon(Icons.close),
                  onPressed: () => pref('_seen:$i', dayNumber(DateTime.now())),
                ),
                onTap: () {
                  Haptic.tap();
                  final d = DateTime.now();
                  pref('_seen:$i', dayNumber(d));
                  if (i == 1) {
                    startExercise('review');
                  } else if (i == 2) {
                    eveningPage();
                  } else if (i == 3) {
                    openStepFocus(onOpen: widget.onStep);
                  } else if (enabledFeeds().firstOrNull == 'Мой EPUB') {
                    readBook(2, v.get('book:2')?['dates']?[dateLabel(d)]);
                  } else if (enabledFeeds().isEmpty) {
                    manageFeeds();
                  } else {
                    dayReading(d);
                  }
                },
              ),
            ),
      ],
    ),
  );
}

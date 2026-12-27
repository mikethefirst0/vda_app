part of 'main.dart';

/// Personal weekly meeting schedule. Records are stored in the encrypted vault
/// under `meetingplan:<µs>` and travel with backups like any other entry. The
/// prefix is not part of [practiceNames], so journal, search and removed-entry
/// lists ignore it.
const meetingPlanPrefix = 'meetingplan:';
const meetingReminderChannel = MethodChannel('opora/meetings');

/// Short weekday labels; index 0 is Monday (`DateTime.monday` == 1).
const meetingDaysShort = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];

/// Prepositional weekday phrases for labels like «в среду в 19:00».
const meetingWeekdayIn = [
  'в понедельник',
  'во вторник',
  'в среду',
  'в четверг',
  'в пятницу',
  'в субботу',
  'в воскресенье',
];

/// Lead time options in minutes before the meeting; `-1` turns reminders off.
const meetingLeadOptions = [15, 30, 60];
const meetingDefaultLead = 30;

/// How long after the start a meeting still counts as ongoing.
const meetingOngoingSpan = Duration(minutes: 90);

const meetingNoPermissionMessage =
    'Разрешите уведомления в настройках Android. Собрание сохранено без напоминания.';
const meetingReminderFailedMessage =
    'Собрание сохранено, но напоминание не включилось. Попробуйте ещё раз.';

class MeetingPlan {
  const MeetingPlan({
    this.id,
    required this.title,
    required this.day,
    required this.minute,
    this.place = '',
    this.note = '',
    this.lead = -1,
  });

  final String? id;
  final String title;

  /// ISO weekday: 1 = Monday … 7 = Sunday.
  final int day;

  /// Minutes since midnight, 0..1439.
  final int minute;

  /// Address or link to the meeting; may be empty.
  final String place;
  final String note;

  /// Minutes before the start to remind, or -1 when reminders are off.
  final int lead;

  Map<String, dynamic> toMap() => {
    'title': title,
    'day': day,
    'minute': minute,
    'place': place,
    'note': note,
    'lead': lead,
  };

  /// Parses a stored record; returns null for anything that is not a valid
  /// plan so a corrupted entry never breaks the schedule.
  static MeetingPlan? fromRecord(String id, dynamic raw) {
    if (raw is! Map) {
      return null;
    }
    final title = raw['title'];
    final day = raw['day'];
    final minute = raw['minute'];
    if (title is! String ||
        title.trim().isEmpty ||
        day is! int ||
        day < 1 ||
        day > 7 ||
        minute is! int ||
        minute < 0 ||
        minute >= 1440) {
      return null;
    }
    final place = raw['place'];
    final note = raw['note'];
    final lead = raw['lead'];
    return MeetingPlan(
      id: id,
      title: title.trim(),
      day: day,
      minute: minute,
      place: place is String ? place.trim() : '',
      note: note is String ? note.trim() : '',
      lead: lead is int && meetingLeadOptions.contains(lead) ? lead : -1,
    );
  }

  MeetingPlan copyWith({
    String? id,
    String? title,
    int? day,
    int? minute,
    String? place,
    String? note,
    int? lead,
  }) => MeetingPlan(
    id: id ?? this.id,
    title: title ?? this.title,
    day: day ?? this.day,
    minute: minute ?? this.minute,
    place: place ?? this.place,
    note: note ?? this.note,
    lead: lead ?? this.lead,
  );
}

/// Returns the trimmed link when [place] is an http(s) URL.
String? meetingLink(String place) {
  final s = place.trim();
  final uri = Uri.tryParse(s);
  if (uri == null ||
      !uri.hasScheme ||
      (uri.scheme != 'http' && uri.scheme != 'https') ||
      uri.host.isEmpty) {
    return null;
  }
  return s;
}

/// All valid plans ordered by weekday, then time, then title.
List<MeetingPlan> meetingPlans() {
  final out = <MeetingPlan>[];
  for (final id in v.ids(meetingPlanPrefix)) {
    final plan = MeetingPlan.fromRecord(id, v.get(id));
    if (plan != null) {
      out.add(plan);
    }
  }
  out.sort((a, b) {
    final byDay = a.day.compareTo(b.day);
    if (byDay != 0) {
      return byDay;
    }
    final byMinute = a.minute.compareTo(b.minute);
    if (byMinute != 0) {
      return byMinute;
    }
    final byTitle = a.title.toLowerCase().compareTo(b.title.toLowerCase());
    return byTitle != 0 ? byTitle : (a.id ?? '').compareTo(b.id ?? '');
  });
  return out;
}

/// Nearest occurrence of [plan] at or after `now - meetingOngoingSpan`.
/// A meeting that started less than 90 minutes ago is still current; a meeting
/// that finished earlier rolls over to next week.
DateTime nextMeetingAt(MeetingPlan plan, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final delta = (plan.day - today.weekday + 7) % 7;
  final hour = plan.minute ~/ 60;
  final minute = plan.minute % 60;
  final at = DateTime(today.year, today.month, today.day + delta, hour, minute);
  if (at.isAfter(now)) {
    return at;
  }
  if (now.difference(at) < meetingOngoingSpan) {
    return at;
  }
  return DateTime(today.year, today.month, today.day + delta + 7, hour, minute);
}

/// True when [at] has started and is still within [meetingOngoingSpan].
bool meetingStarted(DateTime at, DateTime now) =>
    !at.isAfter(now) && now.difference(at) < meetingOngoingSpan;

/// The earliest meeting among all plans (ongoing meetings count as current).
({MeetingPlan plan, DateTime at})? nextMeeting([DateTime? now]) {
  final current = now ?? DateTime.now();
  ({MeetingPlan plan, DateTime at})? best;
  for (final plan in meetingPlans()) {
    final at = nextMeetingAt(plan, current);
    if (best == null || at.isBefore(best.at)) {
      best = (plan: plan, at: at);
    }
  }
  return best;
}

/// Human label for the next occurrence relative to [now], e.g.
/// «сейчас идёт», «сегодня в 19:00», «в среду в 19:00», «04.01 в 19:00».
String meetingWhenLabel(DateTime at, DateTime now) {
  if (meetingStarted(at, now)) {
    return 'сейчас идёт';
  }
  final today = DateTime.utc(now.year, now.month, now.day);
  final day = DateTime.utc(at.year, at.month, at.day);
  final diff = day.difference(today).inDays;
  final clock = timeLabel(at.hour * 60 + at.minute);
  if (diff == 0) {
    return 'сегодня в $clock';
  }
  if (diff == 1) {
    return 'завтра в $clock';
  }
  if (diff > 1 && diff < 7) {
    return '${meetingWeekdayIn[at.weekday - 1]} в $clock';
  }
  final dd = at.day.toString().padLeft(2, '0');
  final mm = at.month.toString().padLeft(2, '0');
  return '$dd.$mm в $clock';
}

/// Subtitle for the «Мои собрания» tile on the Groups tab.
String meetingPlanSummary([DateTime? now]) {
  final current = now ?? DateTime.now();
  final next = nextMeeting(current);
  if (next == null) {
    return 'Добавьте день, время и ссылку своей группы';
  }
  return 'Ближайшее: ${meetingWhenLabel(next.at, current)} • ${next.plan.title}';
}

/// Whether the platform provides weekly meeting reminders (Android only).
Future<bool> meetingRemindersAvailable() async {
  try {
    return await meetingReminderChannel.invokeMethod<bool>('available') == true;
  } catch (_) {
    return false;
  }
}

/// Mirrors [plan] to the system alarm. Returns a user-facing message when the
/// schedule could not be armed, or null when it is armed or not supported.
Future<String?> syncMeetingReminder(String id, MeetingPlan plan) async {
  try {
    if (plan.lead < 0) {
      await meetingReminderChannel.invokeMethod<bool>('cancel', {'id': id});
      return null;
    }
    if (await meetingReminderChannel.invokeMethod<bool>('allow') != true) {
      return meetingNoPermissionMessage;
    }
    await meetingReminderChannel.invokeMethod<bool>('set', {
      'id': id,
      'day': plan.day,
      'minute': plan.minute,
      'lead': plan.lead,
      'title': plan.title,
    });
    return null;
  } on MissingPluginException {
    // No system reminders on this platform.
    return null;
  } catch (_) {
    return meetingReminderFailedMessage;
  }
}

/// Saves [plan] and mirrors its reminder. Returns a message for the snackbar
/// when the schedule was saved but the reminder could not be turned on; in
/// that case the stored plan keeps reminders off so the UI stays honest.
Future<String?> saveMeetingPlan(MeetingPlan plan) async {
  final id = plan.id ?? '$meetingPlanPrefix${uid()}';
  v.put(id, plan.toMap());
  final error = await syncMeetingReminder(id, plan);
  if (error != null) {
    v.put(id, plan.copyWith(lead: -1).toMap());
  }
  return error;
}

Future<void> removeMeetingPlan(String id) async {
  v.put(id, null);
  try {
    await meetingReminderChannel.invokeMethod<bool>('cancel', {'id': id});
  } catch (_) {
    // Missing channel on this platform or a stale alarm: the record is gone.
  }
}

/// Shows [message] with a «Повторить» action that retries arming the reminder
/// for the already saved [plan], keeping the same record id so no duplicate
/// meeting appears in the schedule.
void meetingReminderNotice(String message, MeetingPlan plan) {
  msg.currentState
    ?..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        action: SnackBarAction(
          label: 'Повторить',
          onPressed: () => retryMeetingReminder(plan),
        ),
      ),
    );
}

/// Retries the reminder that failed to arm after the plan itself was saved.
Future<void> retryMeetingReminder(MeetingPlan plan) async {
  if (plan.id == null || plan.lead < 0) {
    return;
  }
  final error = await saveMeetingPlan(plan);
  if (error != null) {
    meetingReminderNotice(error, plan);
  } else {
    say('Напоминание включено');
  }
}

String meetingLeadLabel(int minutes) =>
    minutes == 60 ? '1 час' : '$minutes минут';

void meetingPlanPage() => page(
  'Мои собрания',
  // Not const on purpose: a fresh instance on every vault change rebuilds the
  // list after the editor saves or deletes a meeting.
  () => MeetingPlanList(),
);

void meetingPlanEdit([String? id]) {
  final existing = id == null ? null : MeetingPlan.fromRecord(id, v.get(id));
  page<void>(
    existing == null ? 'Новое собрание' : 'Собрание',
    () => MeetingPlanEditor(initial: existing),
  );
}

class MeetingPlanList extends StatefulWidget {
  const MeetingPlanList({super.key});

  @override
  State<MeetingPlanList> createState() => _MeetingPlanListState();
}

class _MeetingPlanListState extends State<MeetingPlanList> {
  bool? reminders;

  @override
  void initState() {
    super.initState();
    meetingRemindersAvailable().then((ok) {
      if (mounted) {
        setState(() => reminders = ok);
      }
    });
  }

  Widget _nextCard(MeetingPlan plan, DateTime at, DateTime now) {
    final scheme = Theme.of(context).colorScheme;
    final started = meetingStarted(at, now);
    final url = meetingLink(plan.place);
    return Card(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.event_available_outlined,
                  color: scheme.onPrimaryContainer,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Ближайшее собрание',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              plan.title,
              style: TextStyle(
                fontSize: 22,
                height: 1.2,
                fontWeight: FontWeight.w700,
                color: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              started ? 'Сейчас идёт' : meetingWhenLabel(at, now),
              style: TextStyle(color: scheme.onPrimaryContainer),
            ),
            const SizedBox(height: 2),
            Text(
              '${meetingDaysShort[plan.day - 1]}, ${timeLabel(plan.minute)}',
              style: TextStyle(color: scheme.onPrimaryContainer),
            ),
            if (plan.place.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    url != null ? Icons.link_outlined : Icons.place_outlined,
                    size: 20,
                    color: scheme.onPrimaryContainer,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      plan.place,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: scheme.onPrimaryContainer),
                    ),
                  ),
                ],
              ),
            ],
            if (plan.note.isNotEmpty) ...[
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.notes_outlined,
                    size: 20,
                    color: scheme.onPrimaryContainer,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      plan.note,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: scheme.onPrimaryContainer),
                    ),
                  ),
                ],
              ),
            ],
            if (url != null) ...[
              const SizedBox(height: 12),
              FilledButton.icon(
                key: const ValueKey('meeting-open-link'),
                style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
                onPressed: () => link(url),
                icon: const Icon(Icons.open_in_new),
                label: const Text('Открыть ссылку'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final plans = meetingPlans();
    final now = DateTime.now();
    final next = nextMeeting(now);
    final info = switch (reminders) {
      true => 'Расписание хранится только на этом устройстве и попадает в резервную копию. Напоминания о собраниях будут приходить на Android.',
      false => 'Расписание хранится только на этом устройстве и попадает в резервную копию. Системных напоминаний на этой платформе нет.',
      null => 'Расписание хранится только на этом устройстве и попадает в резервную копию.',
    };
    final addButton = plans.isEmpty
        ? FilledButton.icon(
            key: const ValueKey('meeting-add-empty'),
            style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
            onPressed: meetingPlanEdit,
            icon: const Icon(Icons.add),
            label: const Text('Добавить собрание'),
          )
        : OutlinedButton.icon(
            key: const ValueKey('meeting-add-bottom'),
            style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
            onPressed: meetingPlanEdit,
            icon: const Icon(Icons.add),
            label: const Text('Добавить собрание'),
          );
    return list([
      Text(info),
      const SizedBox(height: 8),
      if (next != null) _nextCard(next.plan, next.at, now),
      if (plans.isEmpty)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Icon(
                  Icons.event_note_outlined,
                  size: 40,
                  color: scheme.primary,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Пока нет собраний',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Добавьте свою группу: день недели, время и место или ссылку. Ближайшее собрание появится здесь, а на Android придёт напоминание до начала.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      if (plans.isNotEmpty) ...[
        head('Все собрания'),
        for (final plan in plans)
          Card(
            child: ListTile(
              key: ValueKey('meeting-${plan.id}'),
              leading: const Icon(Icons.event_outlined),
              title: Text(plan.title),
              subtitle: Text(
                [
                  '${meetingDaysShort[plan.day - 1]}, ${timeLabel(plan.minute)}',
                  if (plan.place.isNotEmpty) plan.place,
                ].join(' • '),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (reminders == true && plan.lead >= 0) ...[
                    Icon(
                      Icons.notifications_active_outlined,
                      size: 20,
                      color: scheme.primary,
                      semanticLabel:
                          'Напоминание за ${meetingLeadLabel(plan.lead)}',
                    ),
                    const SizedBox(width: 4),
                  ],
                  const Icon(Icons.chevron_right),
                ],
              ),
              onTap: () => meetingPlanEdit(plan.id),
            ),
          ),
      ],
      const SizedBox(height: 8),
      addButton,
    ]);
  }
}

class MeetingPlanEditor extends StatefulWidget {
  const MeetingPlanEditor({super.key, this.initial});

  final MeetingPlan? initial;

  @override
  State<MeetingPlanEditor> createState() => _MeetingPlanEditorState();
}

class _MeetingPlanEditorState extends State<MeetingPlanEditor> {
  late final TextEditingController title;
  late final TextEditingController place;
  late final TextEditingController note;
  late int day;
  late int minute;
  late int lead;
  bool? reminders;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final p = widget.initial;
    title = TextEditingController(text: p?.title ?? '');
    place = TextEditingController(text: p?.place ?? '');
    note = TextEditingController(text: p?.note ?? '');
    day = p?.day ?? now.weekday;
    minute = p?.minute ?? 19 * 60;
    lead = p?.lead ?? -1;
    meetingRemindersAvailable().then((ok) {
      if (mounted) {
        setState(() => reminders = ok);
      }
    });
  }

  @override
  void dispose() {
    title.dispose();
    place.dispose();
    note.dispose();
    super.dispose();
  }

  Future<void> pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minute ~/ 60, minute: minute % 60),
      helpText: 'Время начала',
      builder: (c, child) => MediaQuery(
        data: MediaQuery.of(c).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (t != null && mounted) {
      setState(() => minute = t.hour * 60 + t.minute);
    }
  }

  Future<void> save() async {
    if (saving) {
      return;
    }
    final name = title.text.trim();
    if (name.isEmpty) {
      say('Укажите название собрания');
      return;
    }
    final plan = MeetingPlan(
      // The id is fixed before the first save so a «Повторить» retry updates
      // the same record instead of adding a duplicate meeting.
      id: widget.initial?.id ?? '$meetingPlanPrefix${uid()}',
      title: name,
      day: day,
      minute: minute,
      place: place.text.trim(),
      note: note.text.trim(),
      // Reminders can be changed only where the platform supports them; an
      // existing value survives edits on other platforms untouched.
      lead: reminders == true ? lead : (widget.initial?.lead ?? -1),
    );
    setState(() => saving = true);
    final error = await saveMeetingPlan(plan);
    if (!mounted) {
      return;
    }
    setState(() => saving = false);
    Navigator.pop(context);
    if (error != null) {
      meetingReminderNotice(error, plan);
    }
  }

  Future<void> remove() async {
    final id = widget.initial?.id;
    if (id == null || saving) {
      return;
    }
    if (!await confirm('Удалить собрание из расписания?')) {
      return;
    }
    await removeMeetingPlan(id);
    if (!mounted) {
      return;
    }
    Navigator.pop(context);
    say('Собрание удалено');
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final leadOn = lead >= 0;
    return list([
      Text(
        reminders == false
            ? 'Расписание хранится только на этом устройстве. Системные напоминания о собраниях доступны на Android.'
            : 'Расписание хранится только на этом устройстве и попадает в резервную копию.',
      ),
      const SizedBox(height: 8),
      TextField(
        key: const ValueKey('meeting-title'),
        controller: title,
        textCapitalization: TextCapitalization.sentences,
        maxLength: 60,
        decoration: const InputDecoration(
          labelText: 'Название',
          hintText: 'Например, «Вечерняя группа»',
        ),
      ),
      const SizedBox(height: 4),
      head('День недели'),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (var d = 1; d <= 7; d++)
            ChoiceChip(
              key: ValueKey('meeting-day-$d'),
              label: Text(meetingDaysShort[d - 1]),
              selected: day == d,
              onSelected: (_) => setState(() => day = d),
            ),
        ],
      ),
      const SizedBox(height: 12),
      Card(
        child: ListTile(
          key: const ValueKey('meeting-time'),
          leading: const Icon(Icons.schedule_outlined),
          title: const Text('Время начала'),
          subtitle: Text(timeLabel(minute)),
          trailing: const Icon(Icons.edit_outlined),
          onTap: pickTime,
        ),
      ),
      const SizedBox(height: 8),
      TextField(
        key: const ValueKey('meeting-place'),
        controller: place,
        decoration: const InputDecoration(
          labelText: 'Место или ссылка',
          hintText: 'Адрес или https://…',
        ),
      ),
      const SizedBox(height: 8),
      TextField(
        key: const ValueKey('meeting-note'),
        controller: note,
        minLines: 1,
        maxLines: 3,
        decoration: const InputDecoration(
          labelText: 'Заметка',
          hintText: 'Код входа, телефон, что взять',
        ),
      ),
      if (reminders == true) ...[
        const SizedBox(height: 8),
        Card(
          child: SwitchListTile(
            key: const ValueKey('meeting-remind'),
            title: const Text('Напоминать о собрании'),
            subtitle: Text(
              leadOn ? 'За ${meetingLeadLabel(lead)} до начала' : 'Выключено',
            ),
            value: leadOn,
            onChanged: (on) => setState(
              () => lead = on
                  ? (meetingLeadOptions.contains(lead)
                        ? lead
                        : meetingDefaultLead)
                  : -1,
            ),
          ),
        ),
        if (leadOn)
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final m in meetingLeadOptions)
                ChoiceChip(
                  key: ValueKey('meeting-lead-$m'),
                  label: Text('за ${meetingLeadLabel(m)}'),
                  selected: lead == m,
                  onSelected: (_) => setState(() => lead = m),
                ),
            ],
          ),
      ] else if (reminders == false && leadOn) ...[
        const SizedBox(height: 8),
        const Text(
          'Напоминание об этом собрании настроено на Android; на этом устройстве оно не сработает.',
        ),
      ],
      const SizedBox(height: 16),
      FilledButton(
        key: const ValueKey('meeting-save'),
        style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
        onPressed: saving ? null : save,
        child: Text(saving ? 'Сохраняю…' : 'Сохранить собрание'),
      ),
      if (widget.initial != null) ...[
        const SizedBox(height: 8),
        TextButton(
          key: const ValueKey('meeting-delete'),
          style: TextButton.styleFrom(
            foregroundColor: scheme.error,
            minimumSize: const Size(0, 48),
          ),
          onPressed: saving ? null : remove,
          child: const Text('Удалить собрание'),
        ),
      ],
    ]);
  }
}

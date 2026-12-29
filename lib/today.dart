part of 'main.dart';

// «Сегодня»: a calm header (date and greeting) and the shared card anatomy of
// the home blocks: tonal icon badge, title, subtitle, action.

/// Greeting by local hour: night 23–5, morning 5–12, day 12–17, evening 17–23.
String greeting(DateTime now) => switch (now.hour) {
  >= 5 && < 12 => L.greetingMorning,
  >= 12 && < 17 => L.greetingDay,
  >= 17 && < 23 => L.greetingEvening,
  _ => L.greetingNight,
};

/// Date over a greeting. Refreshes when the app is resumed, so a morning
/// greeting never survives into the evening.
class TodayHeader extends StatefulWidget {
  // Not const at the call site on purpose: home rebuilds refresh the clock.
  const TodayHeader({super.key, this.now});

  /// Fixed time for tests; the current time otherwise.
  final DateTime? now;

  @override
  State<TodayHeader> createState() => _TodayHeaderState();
}

class _TodayHeaderState extends State<TodayHeader> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) setState(() {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = widget.now ?? DateTime.now();
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Space.xxs,
        Space.xs,
        Space.xxs,
        Space.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            weekdayDateText(now),
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Space.xxs),
          Semantics(
            header: true,
            child: Text(greeting(now), style: theme.textTheme.headlineMedium),
          ),
        ],
      ),
    );
  }
}

/// Tonal icon square that opens every home block.
Widget blockBadge(IconData icon, {Color? color, Color? onColor}) => Builder(
  builder: (context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color ?? scheme.secondaryContainer,
          borderRadius: const BorderRadius.all(Radius.circular(Space.sm)),
        ),
        child: Icon(
          icon,
          size: 22,
          color: onColor ?? scheme.onSecondaryContainer,
        ),
      ),
    );
  },
);

/// Card heading: badge, title, optional subtitle and trailing action.
Widget blockHeader(
  IconData icon,
  String title, {
  String? subtitle,
  Widget? trailing,
}) => Builder(
  builder: (context) {
    final theme = Theme.of(context);
    // Very large text takes the whole width: the decorative badge yields.
    final roomy = MediaQuery.textScalerOf(context).scale(14) <= 20;
    return Row(
      children: [
        if (roomy) ...[blockBadge(icon), const SizedBox(width: Space.sm)],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(title, style: theme.textTheme.titleMedium),
              ),
              if (subtitle != null)
                Text(
                  subtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  },
);

/// Row of the grouped home card: same anatomy as [blockHeader].
Widget homeTile(
  IconData icon,
  String title,
  String subtitle,
  VoidCallback onTap, {
  Widget trailing = const Icon(Icons.chevron_right),
}) => Pressable(
  child: ListTile(
    leading: blockBadge(icon),
    title: Text(title),
    subtitle: Text(subtitle),
    trailing: trailing,
    onTap: withTap(onTap),
  ),
);

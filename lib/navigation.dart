part of 'main.dart';

/// Bottom navigation: outlined icons at rest, filled when selected, and one
/// selection haptic when the tab actually changes.
Widget appNavigationBar({
  required int index,
  required ValueChanged<int> onSelect,
}) => NavigationBar(
  selectedIndex: index,
  onDestinationSelected: (i) {
    if (i == index) return;
    Haptic.select();
    onSelect(i);
  },
  destinations: [
    for (final (icon, selected, label) in [
      (Icons.spa_outlined, Icons.spa, L.navToday),
      (Icons.menu_book_outlined, Icons.menu_book, L.navBooks),
      (Icons.route_outlined, Icons.route, L.navSteps),
      (Icons.groups_outlined, Icons.groups, L.navGroups),
      (Icons.note_alt_outlined, Icons.note_alt, L.navPractices),
    ])
      NavigationDestination(
        icon: Icon(icon),
        selectedIcon: Icon(selected),
        label: label,
      ),
  ],
);

/// Calm fade-through between tabs. The leaving tab fades out quickly and no
/// longer takes taps or screen-reader focus. Each tab keeps its own element,
/// so a scroll offset never carries over to another tab.
class TabFade extends StatelessWidget {
  const TabFade({super.key, required this.index, required this.child});
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Motion.of(Motion.state),
    switchInCurve: const Interval(0.3, 1, curve: Motion.enter),
    // Runs in reverse: the old tab is gone within the first 30%.
    switchOutCurve: const Interval(0.7, 1),
    layoutBuilder: (current, previous) => Stack(
      fit: StackFit.expand,
      children: [
        for (final old in previous) _layer(old, leaving: true),
        if (current != null) _layer(current, leaving: false),
      ],
    ),
    child: KeyedSubtree(key: ValueKey(index), child: child),
  );

  // Same wrappers for both states, so a leaving tab keeps its element.
  Widget _layer(Widget tab, {required bool leaving}) => IgnorePointer(
    key: tab.key,
    ignoring: leaving,
    child: ExcludeSemantics(
      excluding: leaving,
      // A leaving tab must not take part in a Hero flight.
      child: HeroMode(enabled: !leaving, child: tab),
    ),
  );
}

part of 'main.dart';

/// Short accent rule above a chapter heading.
Widget chapterOrnament() => Builder(
  builder: (context) => ExcludeSemantics(
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        width: Space.xl,
        height: Space.xxs,
        margin: const EdgeInsets.only(bottom: Space.sm),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary,
          borderRadius: Radii.chipR,
        ),
      ),
    ),
  ),
);

/// The first line of a section reads as its heading.
Widget chapterHeading(bool heading, Widget text) => !heading
    ? text
    : Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          chapterOrnament(),
          Semantics(header: true, child: text),
        ],
      );

/// Rounded reading progress that glides to a new position.
Widget readingProgress(double value, {double height = 4}) => Builder(
  builder: (context) {
    final scheme = Theme.of(context).colorScheme;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: value.clamp(0, 1).toDouble()),
      duration: MediaQuery.maybeDisableAnimationsOf(context) == true
          ? Duration.zero
          : Motion.of(Motion.state),
      curve: Motion.enter,
      builder: (_, x, _) => LinearProgressIndicator(
        value: x,
        minHeight: height,
        borderRadius: Radii.chipR,
        color: scheme.primary,
        backgroundColor: scheme.outlineVariant.withValues(alpha: .6),
      ),
    );
  },
);

/// Card with a coloured leading edge for quotes and highlights.
Widget accentCard({required Widget child, Color? accent}) => Builder(
  builder: (context) => Card(
    clipBehavior: Clip.antiAlias,
    child: Stack(
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: Space.xxs),
          child: child,
        ),
        PositionedDirectional(
          start: 0,
          top: 0,
          bottom: 0,
          width: Space.xxs,
          child: ColoredBox(
            color: accent ?? Theme.of(context).colorScheme.primary,
          ),
        ),
      ],
    ),
  ),
);

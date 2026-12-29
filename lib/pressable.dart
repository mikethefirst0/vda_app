part of 'main.dart';

/// Gives any tappable surface a physical "press": shrinks slightly while the
/// finger is down and springs back on release. Does not consume gestures,
/// so the child's own InkWell / ListTile keeps handling taps and ripples.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.enabled = true,
    this.scale = 0.97,
  });

  final Widget child;
  final bool enabled;
  final double scale;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool down) {
    if (!widget.enabled || _down == down) return;
    setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    final reduce =
        !motion || MediaQuery.maybeDisableAnimationsOf(context) == true;
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _down && !reduce ? widget.scale : 1,
        duration: _down ? const Duration(milliseconds: 90) : Motion.tap,
        curve: _down ? Curves.easeOut : Curves.easeOutBack,
        child: widget.child,
      ),
    );
  }
}

/// Wraps a tap callback with a light haptic.
VoidCallback withTap(VoidCallback f) => () {
  Haptic.tap();
  f();
};

/// Progress bar that glides to its new value; when progress grows it gives
/// a soft scale pulse and the two-beat success haptic.
class ProgressPulse extends StatefulWidget {
  const ProgressPulse({super.key, required this.value});
  final double value;

  @override
  State<ProgressPulse> createState() => _ProgressPulseState();
}

class _ProgressPulseState extends State<ProgressPulse> {
  bool _pulse = false;

  @override
  void didUpdateWidget(ProgressPulse old) {
    super.didUpdateWidget(old);
    if (widget.value > old.value) {
      unawaited(Haptic.success());
      if (motion) {
        _pulse = true;
        Future<void>.delayed(Motion.tap, () {
          if (mounted) setState(() => _pulse = false);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedScale(
    scale: _pulse ? 1.03 : 1,
    duration: Motion.tap,
    curve: Curves.easeOutBack,
    child: TweenAnimationBuilder<double>(
      tween: Tween(end: widget.value),
      duration: Motion.of(Motion.state),
      curve: Motion.enter,
      builder: (_, x, _) => LinearProgressIndicator(
        value: x,
        minHeight: 6,
        borderRadius: Radii.chipR,
      ),
    ),
  );
}

/// Fades and slides list items in, staggered; only the first 8 items animate
/// and only on first build, so long lists stay instant.
class Entrance extends StatefulWidget {
  const Entrance({super.key, required this.index, required this.child});
  final int index;
  final Widget child;

  @override
  State<Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<Entrance> {
  bool _shown = false;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  bool get _animate =>
      motion &&
      widget.index < 8 &&
      !(MediaQuery.maybeDisableAnimationsOf(context) ?? false);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_shown) return;
    if (!_animate) {
      _shown = true;
      return;
    }
    _timer = Timer(Duration(milliseconds: 35 * widget.index), () {
      if (mounted) setState(() => _shown = true);
    });
  }

  @override
  Widget build(BuildContext context) => AnimatedSlide(
    offset: _shown ? Offset.zero : const Offset(0, 0.08),
    duration: Motion.state,
    curve: Motion.enter,
    child: AnimatedOpacity(
      opacity: _shown ? 1 : 0,
      duration: Motion.state,
      curve: Motion.enter,
      child: widget.child,
    ),
  );
}

/// Swipe left to remove. Resistance comes from Dismissible's threshold; a
/// selection haptic marks the point of no return, a heavy one confirms.
class SwipeToRemove extends StatefulWidget {
  const SwipeToRemove({
    required super.key,
    required this.child,
    required this.onRemove,
    required this.label,
  });
  final Widget child;
  final VoidCallback onRemove;
  final String label;

  @override
  State<SwipeToRemove> createState() => _SwipeToRemoveState();
}

class _SwipeToRemoveState extends State<SwipeToRemove> {
  bool _armed = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Dismissible(
      key: widget.key!,
      direction: DismissDirection.endToStart,
      dismissThresholds: const {DismissDirection.endToStart: 0.4},
      onUpdate: (d) {
        final armed = d.reached;
        if (armed != _armed) {
          _armed = armed;
          Haptic.select();
        }
      },
      onDismissed: (_) {
        Haptic.heavy();
        widget.onRemove();
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: Space.lg),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: Radii.cardR,
        ),
        child: Icon(Icons.delete_outline, color: scheme.onErrorContainer),
      ),
      child: widget.child,
    );
  }
}

/// Calm empty state: a soft tonal icon and one line of guidance.
Widget emptyState(IconData icon, String text) => Builder(
  builder: (context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: Space.xl,
        horizontal: Space.md,
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              shape: BoxShape.circle,
            ),
            child: ExcludeSemantics(
              child: Icon(icon, size: 32, color: scheme.onSecondaryContainer),
            ),
          ),
          const SizedBox(height: Space.md),
          Text(
            text,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
          ),
        ],
      ),
    );
  },
);

/// Calm change between screen states (loading, content, error): the old state
/// fades out first, the new one fades in while the height glides. Give every
/// state its own key. Instant when motion is off.
class StateSwitch extends StatelessWidget {
  const StateSwitch({
    super.key,
    required this.child,
    this.alignment = Alignment.topCenter,
  });
  final Widget child;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    if (!motion || (MediaQuery.maybeDisableAnimationsOf(context) ?? false)) {
      return child;
    }
    return AnimatedSize(
      duration: Motion.state,
      curve: Motion.standard,
      alignment: alignment,
      child: AnimatedSwitcher(
        duration: Motion.state,
        switchInCurve: const Interval(0.3, 1, curve: Motion.enter),
        // Runs in reverse: the old state is gone within the first 30%.
        switchOutCurve: const Interval(0.7, 1),
        // Only the new state sizes the box; the leaving one is painted over it
        // and takes no taps or screen-reader focus.
        layoutBuilder: (current, previous) => Stack(
          alignment: alignment,
          fit: StackFit.passthrough,
          children: [
            for (final old in previous)
              Positioned(
                key: old.key,
                top: 0,
                left: 0,
                right: 0,
                child: IgnorePointer(child: ExcludeSemantics(child: old)),
              ),
            ?current,
          ],
        ),
        child: child,
      ),
    );
  }
}

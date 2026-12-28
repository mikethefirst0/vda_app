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

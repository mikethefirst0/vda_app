part of 'main.dart';

const _timerChannel = MethodChannel('opora/timer');

/// Shared state for the quiet sharing timer: lives outside the timer page so
/// the countdown keeps running in the floating bubble, notification and
/// system overlay after leaving the page.
class MeetingTimer extends ChangeNotifier {
  final Stopwatch _watch = Stopwatch();
  Timer? _tick;
  bool _foreground = true;
  bool _pageVisible = false;
  bool _started = false;
  bool _overlayAllowed = false;
  bool _overlayShown = false;
  bool _channelBound = false;

  /// Whether the Android foreground service is expected to be running. The
  /// service keeps the process alive and holds a wake lock while the timer
  /// counts down, so the countdown and the "time is up" alert fire on time
  /// with the screen off (`opora/timer`: timerForegroundStart/Update/Stop).
  bool _foregroundActive = false;

  int total = ((v.get('_timer') ?? 180) as int).clamp(30, 1800);
  int speaker = 1;

  bool get running => _watch.isRunning;
  bool get started => _started || _watch.elapsedMilliseconds > 0;
  bool get active => running || started;
  int get remainingMs =>
      (total * 1000 - _watch.elapsedMilliseconds).clamp(0, total * 1000);
  int get remaining => (total - _watch.elapsed.inSeconds).clamp(0, total);
  int get warning => total > 60 ? 30 : 10;
  bool get bubbleEnabled => v.get('_timer_bubble') != false;
  bool get notificationsEnabled => v.get('_timer_notify') == true;
  bool get vibrateEnabled => v.get('_timer_vibrate') == true;

  void setVibrateEnabled(bool on) {
    pref('_timer_vibrate', on);
    notifyListeners();
  }

  Future<void> _buzz() async {
    for (var i = 0; i < 3; i++) {
      await HapticFeedback.heavyImpact();
      await Future<void>.delayed(const Duration(milliseconds: 350));
    }
  }

  bool get overlayAllowed => _overlayAllowed;
  bool get showInAppBubble =>
      bubbleEnabled && active && !_pageVisible && _foreground;

  void init() {
    _bindChannel();
    _invoke('timerOverlayHide');
    if (!active) {
      _invoke('timerNotifyClear');
      _invoke('timerForegroundStop');
    }
    unawaited(refreshOverlayPermission());
  }

  void _bindChannel() {
    if (!Platform.isAndroid || _channelBound) {
      return;
    }
    _channelBound = true;
    _timerChannel.setMethodCallHandler((call) async {
      if (call.method == 'overlayTap') {
        toggle();
      } else if (call.method == 'overlayDoubleTap') {
        next();
      }
      return null;
    });
  }

  void handleLifecycle(AppLifecycleState state) {
    final background =
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached;
    final foreground = state == AppLifecycleState.resumed;
    if (background && _foreground) {
      _foreground = false;
      notifyListeners();
      _syncOverlay();
    } else if (foreground) {
      if (!_foreground) {
        _foreground = true;
        notifyListeners();
        _syncOverlay();
      }
      unawaited(refreshOverlayPermission());
    }
  }

  void setPageVisible(bool visible) {
    if (_pageVisible == visible) {
      return;
    }
    _pageVisible = visible;
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
  }

  void reset(int value) {
    _tick?.cancel();
    _tick = null;
    _watch
      ..stop()
      ..reset();
    total = value.clamp(30, 1800);
    speaker = 1;
    _started = false;
    if (v.get('_timer') != total) {
      pref('_timer', total);
    }
    _afterChange();
  }

  void toggle() {
    _tick?.cancel();
    _tick = null;
    if (_watch.isRunning) {
      _watch.stop();
    } else {
      if (remainingMs <= 0) {
        _watch.reset();
      }
      _started = true;
      _watch.start();
      _startTicker();
    }
    _afterChange();
  }

  void next() {
    _watch.reset();
    speaker++;
    if (_watch.isRunning) {
      // Continue the current ticker with the full duration.
    } else {
      _tick?.cancel();
      _tick = null;
      _started = true;
      _watch.start();
      _startTicker();
    }
    _afterChange();
  }

  void _startTicker() {
    _tick?.cancel();
    _tick = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (remaining <= 0) {
        _finish();
        return;
      }
      notifyListeners();
    });
  }

  @visibleForTesting
  void finishNow() => _finish();

  void _finish() {
    _tick?.cancel();
    _tick = null;
    _watch.stop();
    if (vibrateEnabled) {
      unawaited(_buzz());
    }
    _afterChange(finished: true);
  }

  void _afterChange({bool finished = false}) {
    notifyListeners();
    _syncOverlay();
    _syncNotification(finished: finished);
  }

  void setBubbleEnabled(bool on) {
    pref('_timer_bubble', on);
    notifyListeners();
    _syncOverlay();
  }

  Future<void> setNotificationsEnabled(bool on) async {
    if (on && Platform.isAndroid) {
      var ok = false;
      try {
        ok = await _timerChannel.invokeMethod<bool>('notifyAllowed') == true;
      } catch (_) {
        ok = false;
      }
      if (!ok) {
        say('Разрешите уведомления в настройках Android');
        return;
      }
    }
    pref('_timer_notify', on);
    notifyListeners();
    _syncNotification();
  }

  Future<void> refreshOverlayPermission() async {
    if (!Platform.isAndroid) {
      return;
    }
    var ok = false;
    try {
      ok = await _timerChannel.invokeMethod<bool>('overlayAllowed') == true;
    } catch (_) {
      ok = false;
    }
    if (ok != _overlayAllowed) {
      _overlayAllowed = ok;
      notifyListeners();
    }
    _syncOverlay();
  }

  Future<void> requestOverlayPermission() async {
    if (!Platform.isAndroid) {
      return;
    }
    try {
      await _timerChannel.invokeMethod('requestOverlay');
    } catch (_) {}
  }

  void _syncOverlay() {
    if (!Platform.isAndroid) {
      return;
    }
    final want = bubbleEnabled && active && !_foreground && _overlayAllowed;
    if (want) {
      final args = {
        'remainingMs': remainingMs,
        'totalMs': total * 1000,
        'running': running,
        'speaker': speaker,
      };
      final show = !_overlayShown;
      _overlayShown = true;
      _invoke(show ? 'timerOverlayShow' : 'timerOverlayUpdate', args);
    } else if (_overlayShown) {
      _overlayShown = false;
      _invoke('timerOverlayHide');
    }
  }

  /// Keeps the Android foreground service in sync with the countdown: starts
  /// it when the timer starts running, refreshes the notification on every
  /// change while running (new speaker, new duration), stops it on pause,
  /// reset or finish.
  void _syncForeground() {
    if (!Platform.isAndroid) {
      return;
    }
    final args = {
      'remainingMs': remainingMs,
      'totalMs': total * 1000,
      'speaker': speaker,
    };
    if (running) {
      _invoke(
        _foregroundActive ? 'timerForegroundUpdate' : 'timerForegroundStart',
        args,
      );
      _foregroundActive = true;
    } else if (_foregroundActive) {
      _foregroundActive = false;
      _invoke('timerForegroundStop');
    }
  }

  void _syncNotification({bool finished = false}) {
    if (!Platform.isAndroid) {
      return;
    }
    _syncForeground();
    // While the timer runs, the foreground service owns the status
    // notification: Android requires it to stay visible for as long as the
    // service lives, even when the "Уведомления" switch is off.
    if (running) {
      return;
    }
    if (!notificationsEnabled || !active) {
      _invoke('timerNotifyClear');
      return;
    }
    if (finished) {
      _invoke('timerNotifyFinish', {'speaker': speaker});
      return;
    }
    _invoke('timerNotify', {
      'remainingMs': remainingMs,
      'totalMs': total * 1000,
      'running': running,
      'speaker': speaker,
    });
  }

  void _invoke(String method, [Object? args]) {
    if (!Platform.isAndroid) {
      return;
    }
    unawaited(_send(method, args));
  }

  Future<void> _send(String method, Object? args) async {
    try {
      await _timerChannel.invokeMethod(method, args);
    } catch (_) {}
  }
}

final meetingTimer = MeetingTimer();

/// In-app floating bubble drawn above the navigator on every screen.
class TimerBubbleLayer extends StatefulWidget {
  const TimerBubbleLayer({super.key});

  @override
  State<TimerBubbleLayer> createState() => _TimerBubbleLayerState();
}

class _TimerBubbleLayerState extends State<TimerBubbleLayer> {
  Offset? position;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: meetingTimer,
    builder: (c, _) {
      if (!meetingTimer.showInAppBubble) {
        return const SizedBox.shrink();
      }
      final mq = MediaQuery.of(c);
      const size = 72.0;
      final maxX = math.max(8.0, mq.size.width - size - 8);
      final minY = 8.0 + mq.padding.top;
      final maxY = math.max(
        minY,
        mq.size.height - size - 8 - mq.padding.bottom,
      );
      final raw = position ?? Offset(maxX, mq.size.height * 0.62);
      final pos = Offset(raw.dx.clamp(8.0, maxX), raw.dy.clamp(minY, maxY));
      return Stack(
        children: [
          Positioned(
            left: pos.dx,
            top: pos.dy,
            child: TimerBubble(
              key: const ValueKey('timer-bubble'),
              onPanStart: (_) => position = pos,
              onPanUpdate: (d) {
                final base = position ?? pos;
                setState(() {
                  position = Offset(
                    (base.dx + d.delta.dx).clamp(8.0, maxX),
                    (base.dy + d.delta.dy).clamp(minY, maxY),
                  );
                });
              },
            ),
          ),
        ],
      );
    },
  );
}

class TimerBubble extends StatelessWidget {
  const TimerBubble({
    super.key,
    required this.onPanStart,
    required this.onPanUpdate,
  });

  final GestureDragStartCallback onPanStart;
  final GestureDragUpdateCallback onPanUpdate;

  @override
  Widget build(BuildContext context) {
    final t = meetingTimer;
    final scheme = Theme.of(context).colorScheme;
    final seconds = t.remaining;
    final color = seconds == 0
        ? scheme.error
        : seconds <= t.warning
        ? scheme.tertiary
        : scheme.primary;
    final onColor = seconds == 0
        ? scheme.onError
        : seconds <= t.warning
        ? scheme.onTertiary
        : scheme.onPrimary;
    final label =
        '${(seconds ~/ 60).toString().padLeft(2, "0")}:'
        '${(seconds % 60).toString().padLeft(2, "0")}';
    return Semantics(
      button: true,
      label:
          'Таймер $label, высказывание ${t.speaker}. '
          '${t.running ? 'Нажмите, чтобы поставить на паузу.' : 'Нажмите, чтобы возобновить.'} '
          'Двойное нажатие сбрасывает время и переключает на следующего '
          'выступающего. Долгое нажатие открывает таймер.',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: t.toggle,
        onDoubleTap: t.next,
        onLongPress: openTimer,
        onPanStart: onPanStart,
        onPanUpdate: onPanUpdate,
        child: Material(
          color: scheme.surfaceContainerHigh,
          elevation: 8,
          shape: const CircleBorder(),
          child: SizedBox(
            width: 72,
            height: 72,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.all(3),
                    child: CircularProgressIndicator(
                      value: t.total <= 0 ? 0 : seconds / t.total,
                      strokeWidth: 5,
                      strokeCap: StrokeCap.round,
                      color: color,
                      backgroundColor: scheme.surfaceContainerHighest,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: seconds == 0 ? color : scheme.onSurface,
                    ),
                  ),
                ),
                Positioned(
                  right: 1,
                  bottom: 1,
                  child: Container(
                    width: 22,
                    height: 22,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${t.speaker}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: onColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

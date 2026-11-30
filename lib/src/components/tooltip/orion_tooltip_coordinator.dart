part of 'orion_tooltip.dart';

class _WarmWindowNotifier extends ValueNotifier<bool> {
  _WarmWindowNotifier(super.value, {required this.onNoListeners});

  final VoidCallback onNoListeners;

  bool get isObserved => hasListeners;

  @override
  void removeListener(VoidCallback listener) {
    super.removeListener(listener);
    if (!hasListeners) {
      onNoListeners();
    }
  }
}

/// Global warm window coordinator shared across all [OrionTooltip] instances.
///
/// Tracks active tooltips so gliding across sibling triggers in a toolbar
/// immediately hands off from the previous tooltip to the next with zero
/// overlap and 0 ms wait delay within [warmWindow].
abstract final class OrionTooltipWarmCoordinator {
  /// Duration in milliseconds after the last tooltip closes during which
  /// sibling tooltips open immediately without waiting for `waitDuration`.
  static const int warmWindowMs = 300;

  /// Warm window cooldown duration.
  static const Duration warmWindow = Duration(milliseconds: warmWindowMs);

  static final Stopwatch _stopwatch = Stopwatch()..start();
  static final Set<Object> _activeTokens = <Object>{};
  static final Map<Object, VoidCallback> _dismissCallbacks =
      <Object, VoidCallback>{};
  static final List<Object> _legacyTokens = <Object>[];

  static int? _lastHiddenStopwatchUs;
  static Duration? _lastHiddenFrameTs;
  static Timer? _uiCooldownTimer;

  static final _WarmWindowNotifier _warmNotifier = _WarmWindowNotifier(
    false,
    onNoListeners: _cancelUiTimer,
  );

  /// Reactive listenable reflecting whether the global warm window is active.
  ///
  /// Only schedules a UI cooldown timer while at least one listener is attached.
  static ValueListenable<bool> get listenable => _warmNotifier;

  static Duration? _currentFrameTimeStamp() {
    try {
      return SchedulerBinding.instance.currentSystemFrameTimeStamp;
    } catch (_) {
      return null;
    }
  }

  static void _cancelUiTimer() {
    _uiCooldownTimer?.cancel();
    _uiCooldownTimer = null;
  }

  static void _scheduleUiCooldownIfObserved() {
    _cancelUiTimer();
    if (!_warmNotifier.isObserved) return;
    _uiCooldownTimer = Timer(warmWindow, () {
      _uiCooldownTimer = null;
      if (_activeTokens.isEmpty && !isWarm) {
        _warmNotifier.value = false;
      }
    });
  }

  /// Whether a tooltip is currently open or closed within [warmWindow].
  static bool get isWarm {
    if (_activeTokens.isNotEmpty) return true;
    final int? hiddenUs = _lastHiddenStopwatchUs;
    if (hiddenUs == null) return false;

    int elapsedMs = (_stopwatch.elapsedMicroseconds - hiddenUs) ~/ 1000;
    final Duration? lastFrame = _lastHiddenFrameTs;
    final Duration? nowFrame = _currentFrameTimeStamp();
    if (lastFrame != null && nowFrame != null) {
      final int frameMs = (nowFrame - lastFrame).inMilliseconds;
      if (frameMs < 0) {
        // Test binding restarted between test cases.
        _lastHiddenStopwatchUs = null;
        _lastHiddenFrameTs = null;
        _warmNotifier.value = false;
        return false;
      }
      if (frameMs > elapsedMs) {
        elapsedMs = frameMs;
      }
    }

    final bool warm = elapsedMs < warmWindowMs;
    if (!warm && _warmNotifier.value) {
      _warmNotifier.value = false;
    }
    return warm;
  }

  /// Registers [token] as an active tooltip, optionally dismissing any other
  /// coordinated tooltip immediately so siblings never overlap.
  static void registerActive(
    Object token, {
    required VoidCallback onForceDismiss,
    bool dismissOthers = true,
  }) {
    _cancelUiTimer();

    if (dismissOthers && _dismissCallbacks.isNotEmpty) {
      final List<MapEntry<Object, VoidCallback>> others = _dismissCallbacks
          .entries
          .where((MapEntry<Object, VoidCallback> e) => !identical(e.key, token))
          .toList(growable: false);
      for (final MapEntry<Object, VoidCallback> entry in others) {
        entry.value();
      }
    }

    _activeTokens.add(token);
    _dismissCallbacks[token] = onForceDismiss;
    _warmNotifier.value = true;
  }

  /// Unregisters [token] when the tooltip closes or disposes, starting the
  /// [warmWindow] cooldown once no tooltips remain active.
  static void unregisterActive(Object token) {
    final bool removed = _activeTokens.remove(token);
    _dismissCallbacks.remove(token);
    if (!removed) return;

    if (_activeTokens.isEmpty) {
      _lastHiddenStopwatchUs = _stopwatch.elapsedMicroseconds;
      _lastHiddenFrameTs = _currentFrameTimeStamp();
      _scheduleUiCooldownIfObserved();
    }
  }

  /// Marks an anonymous tooltip as opened (legacy helper).
  static void markOpened() {
    _cancelUiTimer();
    final Object token = Object();
    _legacyTokens.add(token);
    _activeTokens.add(token);
    _warmNotifier.value = true;
  }

  /// Marks the most recent anonymous tooltip as hidden (legacy helper).
  static void markHidden() {
    if (_legacyTokens.isNotEmpty) {
      final Object token = _legacyTokens.removeLast();
      unregisterActive(token);
    } else if (_activeTokens.isEmpty) {
      _lastHiddenStopwatchUs = _stopwatch.elapsedMicroseconds;
      _lastHiddenFrameTs = _currentFrameTimeStamp();
      _scheduleUiCooldownIfObserved();
    }
  }

  /// Resets the warm window coordinator state (primarily for automated testing).
  @visibleForTesting
  static void reset() {
    _cancelUiTimer();
    _activeTokens.clear();
    _dismissCallbacks.clear();
    _legacyTokens.clear();
    _lastHiddenStopwatchUs = null;
    _lastHiddenFrameTs = null;
    _warmNotifier.value = false;
  }
}

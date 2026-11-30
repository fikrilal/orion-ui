import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show FlutterView, ImageFilter;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import 'package:orion_ui/src/components/tooltip/orion_tooltip_controller.dart';
import 'package:orion_ui/src/components/tooltip/orion_tooltip_geometry.dart';
import 'package:orion_ui/src/components/tooltip/orion_tooltip_presets.dart';
import 'package:orion_ui/src/components/tooltip/orion_tooltip_style.dart';
import 'package:orion_ui/src/components/tooltip/orion_tooltip_theme.dart';
import 'package:orion_ui/src/core/orion_haptics.dart';
import 'package:orion_ui/src/motion/orion_spring_driver.dart';
import 'package:orion_ui/src/motion/orion_spring_spec.dart';
import 'package:orion_ui/src/theme/orion_theme.dart';
import 'package:orion_ui/src/theme/orion_theme_data.dart';
import 'package:orion_ui/src/theme/orion_tokens.dart';

part 'orion_tooltip_coordinator.dart';
part 'orion_tooltip_overlay.dart';

/// Supported trigger gesture modes for an [OrionTooltip].
enum OrionTooltipTriggerMode {
  /// Pointer hover and keyboard focus on desktop/web, and long-press on touch
  /// devices (default).
  hoverAndLongPress,

  /// Desktop/web pointer hover and keyboard focus only.
  hoverOnly,

  /// Long-press on touch devices (plus keyboard focus).
  longPress,

  /// Immediate tap toggle (works even when wrapping interactive buttons, plus
  /// keyboard focus).
  tap,

  /// Manual control strictly via [OrionTooltipController].
  manual,
}

/// A physics-driven micro-contextual tooltip surface.
///
/// Features:
/// - Directional emergence anchored to the trigger edge with crisp spring
///   motion (`0.94 -> 1.0` scale, `4 pt` directional glide, smooth close fade).
/// - Global Warm Window Engine with single-active-tooltip handoff: sibling
///   tooltips entered within `300 ms` dismiss the prior tooltip and open at
///   `0 ms` with zero visual overlap.
/// - Safe-area, soft-keyboard, RTL (`start`/`end`), and narrow-screen
///   cross-axis fallback positioning.
/// - Seamless rounded-tip caret arrow with border-seam bridging and soft shadow.
/// - Works reliably over interactive buttons (`OrionButton`, `IconButton`),
///   keyboard focus (`Tab` + `Escape`), hover-over-tooltip inspection, and
///   rich custom content with automatic foreground `DefaultTextStyle`/`IconTheme`.
class OrionTooltip extends StatefulWidget {
  const OrionTooltip({
    super.key,
    required this.message,
    required this.child,
    this.richMessage,
    this.placement = OrionTooltipPlacement.top,
    this.triggerMode = OrionTooltipTriggerMode.hoverAndLongPress,
    this.tone = OrionTooltipTone.inverted,
    this.waitDuration = const Duration(milliseconds: 250),
    this.showDuration,
    this.autoFlip = true,
    this.showArrow,
    this.enabled = true,
    this.dismissOnTapOutside = true,
    this.dismissOnScroll = true,
    this.excludeFromSemantics = false,
    this.onOpen,
    this.onClose,
    this.controller,
    this.style,
  });

  /// Plain text message displayed inside the tooltip bubble (and exposed to
  /// screen readers unless [excludeFromSemantics] is `true`).
  final String message;

  /// Optional rich text or custom widget subtree rendered instead of [message].
  ///
  /// Automatically wrapped in [DefaultTextStyle] and [IconTheme] matching the
  /// resolved tooltip foreground color.
  final Widget? richMessage;

  /// The anchor target widget that triggers the tooltip.
  final Widget child;

  /// Preferred placement relative to the trigger (`top`, `bottom`, `left`,
  /// `right`, `start`, or `end`).
  final OrionTooltipPlacement placement;

  /// Interaction mode driving tooltip emergence.
  final OrionTooltipTriggerMode triggerMode;

  /// Visual surface tone (`inverted` dark/light pill or `surface` elevated card).
  final OrionTooltipTone tone;

  /// Delay duration before showing on cold pointer hover.
  final Duration waitDuration;

  /// Optional auto-dismiss duration when triggered by touch.
  ///
  /// When `null`:
  /// - Long-press triggers auto-dismiss after `1800 ms`.
  /// - Tap triggers stay open until toggled, tapped outside, scrolled, or
  ///   dismissed with `Escape`.
  ///
  /// Passing [Duration.zero] explicitly disables auto-dismiss for all touch
  /// triggers.
  final Duration? showDuration;

  /// Whether to auto-flip opposite (or fall back across axes on narrow screens)
  /// when colliding with viewport, safe-area, or keyboard boundaries.
  final bool autoFlip;

  /// Overrides [OrionTooltipStyle.showArrow] for this tooltip instance.
  final bool? showArrow;

  /// Whether the tooltip can open. When `false`, gestures and controller calls
  /// are ignored and any open tooltip closes.
  final bool enabled;

  /// Whether tapping outside the tooltip and trigger dismisses it.
  final bool dismissOnTapOutside;

  /// Whether scrolling an ancestor scrollable dismisses the tooltip.
  final bool dismissOnScroll;

  /// Whether to omit the tooltip from the trigger's semantics node.
  final bool excludeFromSemantics;

  /// Called when the tooltip transitions from closed to open.
  final VoidCallback? onOpen;

  /// Called when the tooltip finishes closing.
  final VoidCallback? onClose;

  /// Optional programmatic controller.
  final OrionTooltipController? controller;

  /// Instance style overrides.
  final OrionTooltipStyle? style;

  @override
  State<OrionTooltip> createState() => OrionTooltipState();
}

class OrionTooltipState extends State<OrionTooltip>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  static const Duration _defaultLongPressShowDuration = Duration(
    milliseconds: 1800,
  );
  static const Duration _hoverLeaveBridgeDuration = Duration(milliseconds: 140);

  final GlobalKey _triggerKey = GlobalKey();
  final GlobalKey _panelKey = GlobalKey();
  final OverlayPortalController _portalController = OverlayPortalController();

  late final OrionSpringDriver _driver;
  OrionTooltipController? _internalController;
  OrionTooltipController get _effectiveController =>
      widget.controller ?? (_internalController ??= OrionTooltipController());

  OrionTooltipResolvedLayout? _resolvedLayout;
  Rect? _lastTriggerRect;
  bool _isShowing = false;
  bool _isClosing = false;
  bool _openedByHover = false;
  bool _openedByFocus = false;

  // Passive tap tracking so triggerMode.tap works even over OrionButton/IconButton.
  int? _tapPointer;
  Offset? _tapDownGlobal;
  bool _tapCancelled = false;
  bool _suppressNextFocus = false;

  Timer? _waitTimer;
  Timer? _autoDismissTimer;
  Timer? _leaveTimer;
  ScrollNotificationObserverState? _scrollNotificationObserver;

  bool get _canShow =>
      widget.enabled &&
      (widget.richMessage != null || widget.message.isNotEmpty);

  bool get _enableHover =>
      widget.triggerMode == OrionTooltipTriggerMode.hoverAndLongPress ||
      widget.triggerMode == OrionTooltipTriggerMode.hoverOnly;

  bool get _enableLongPress =>
      widget.triggerMode == OrionTooltipTriggerMode.hoverAndLongPress ||
      widget.triggerMode == OrionTooltipTriggerMode.longPress;

  bool get _enableTap => widget.triggerMode == OrionTooltipTriggerMode.tap;

  bool get _enableFocus => widget.triggerMode != OrionTooltipTriggerMode.manual;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _driver = OrionSpringDriver(
      vsync: this,
      initialValue: 0.0,
      springSpec: const OrionSpringSpec(stiffness: 480.0, dampingRatio: 0.85),
    );
    _driver.addStatusListener(_onDriverStatus);
    HardwareKeyboard.instance.addHandler(_handleKeyEvent);
    _attachController(_effectiveController);
  }

  @override
  void didChangeMetrics() {
    if (!mounted || !_isShowing) return;
    _resolvedLayout = null;
    setState(() {});
  }

  bool _handleKeyEvent(KeyEvent event) {
    if (_isShowing &&
        !_isClosing &&
        event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape) {
      hide();
      return true;
    }
    return false;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _driver.reducedMotion = reduced;

    _scrollNotificationObserver?.removeListener(_handleScrollNotification);
    _scrollNotificationObserver = ScrollNotificationObserver.maybeOf(context);
    _scrollNotificationObserver?.addListener(_handleScrollNotification);
  }

  @override
  void didUpdateWidget(OrionTooltip oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.controller != oldWidget.controller) {
      final OrionTooltipController? previous =
          oldWidget.controller ?? _internalController;
      previous?.updateOpenState(false, notify: false);
      previous?.detach();
      if (oldWidget.controller == null && widget.controller != null) {
        _internalController?.dispose();
        _internalController = null;
      }
      _attachController(_effectiveController);
      _effectiveController.updateOpenState(
        _isShowing && !_isClosing,
        notify: false,
      );
    }

    if (widget.triggerMode != oldWidget.triggerMode) {
      _waitTimer?.cancel();
      _leaveTimer?.cancel();
      _autoDismissTimer?.cancel();
      _tapPointer = null;
      _tapDownGlobal = null;
      _tapCancelled = false;
    }

    if (widget.placement != oldWidget.placement ||
        widget.autoFlip != oldWidget.autoFlip ||
        widget.showArrow != oldWidget.showArrow ||
        widget.tone != oldWidget.tone ||
        widget.style != oldWidget.style ||
        widget.message != oldWidget.message) {
      _resolvedLayout = null;
    }

    if (!_canShow && _isShowing) {
      _waitTimer?.cancel();
      _leaveTimer?.cancel();
      _autoDismissTimer?.cancel();
      _isClosing = false;
      _isShowing = false;
      _openedByHover = false;
      _openedByFocus = false;
      _driver.jumpTo(0.0);
      _effectiveController.updateOpenState(false, notify: false);
      OrionTooltipWarmCoordinator.unregisterActive(this);
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_isShowing && _portalController.isShowing) {
          _portalController.hide();
        }
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
    _waitTimer?.cancel();
    _autoDismissTimer?.cancel();
    _leaveTimer?.cancel();
    _scrollNotificationObserver?.removeListener(_handleScrollNotification);
    _scrollNotificationObserver = null;
    OrionTooltipWarmCoordinator.unregisterActive(this);
    _effectiveController.updateOpenState(false, notify: false);
    _effectiveController.detach();
    _internalController?.dispose();
    _driver.removeStatusListener(_onDriverStatus);
    _driver.dispose();
    super.dispose();
  }

  void _attachController(OrionTooltipController controller) {
    controller.attach(
      onShow: () {
        _openedByHover = false;
        _openedByFocus = false;
        show(immediate: true);
      },
      onHide: hide,
    );
  }

  void _onDriverStatus(AnimationStatus status) {
    if (!mounted) return;
    if (status == AnimationStatus.completed &&
        _isClosing &&
        _driver.value <= 0.01) {
      _isClosing = false;
      _isShowing = false;
      if (_portalController.isShowing) {
        _portalController.hide();
      }
      widget.onClose?.call();
    }
  }

  RenderBox? _findOverlayBox() {
    final OverlayState? overlay = Overlay.maybeOf(context);
    final RenderObject? ro = overlay?.context.findRenderObject();
    return ro is RenderBox && ro.hasSize ? ro : null;
  }

  Rect? _measureTriggerRect([RenderBox? overlayBox]) {
    final BuildContext? currentContext = _triggerKey.currentContext;
    if (currentContext == null || !currentContext.mounted) return null;
    final RenderBox? box = currentContext.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    final Offset offset = box.localToGlobal(Offset.zero, ancestor: overlayBox);
    return offset & box.size;
  }

  EdgeInsets _resolveViewportPadding(
    BuildContext overlayContext,
    RenderBox? overlayBox,
  ) {
    final OverlayState? overlay = Overlay.maybeOf(context);
    final FlutterView? view = View.maybeOf(overlayContext);
    final double dpr = view != null && view.devicePixelRatio > 0
        ? view.devicePixelRatio
        : 1.0;

    final MediaQueryData localMedia = MediaQuery.of(overlayContext);
    final MediaQueryData? overlayMedia = overlay != null
        ? MediaQuery.maybeOf(overlay.context)
        : null;

    // Only apply raw FlutterView safe-area/IME insets along edges where the
    // enclosing Overlay actually touches the physical screen boundary.
    final Offset overlayOrigin =
        overlayBox?.localToGlobal(Offset.zero) ?? Offset.zero;
    final Size overlaySize = overlayBox?.size ?? localMedia.size;
    final Size viewLogicalSize = view != null
        ? view.physicalSize / dpr
        : localMedia.size;

    final bool touchesLeft = overlayOrigin.dx <= 1.0;
    final bool touchesTop = overlayOrigin.dy <= 1.0;
    final bool touchesRight =
        (overlayOrigin.dx + overlaySize.width) >= (viewLogicalSize.width - 1.0);
    final bool touchesBottom =
        (overlayOrigin.dy + overlaySize.height) >=
        (viewLogicalSize.height - 1.0);

    final double viewLeft = view != null && touchesLeft
        ? view.padding.left / dpr
        : 0.0;
    final double viewTop = view != null && touchesTop
        ? view.padding.top / dpr
        : 0.0;
    final double viewRight = view != null && touchesRight
        ? view.padding.right / dpr
        : 0.0;
    final double viewBottom = view != null && touchesBottom
        ? view.padding.bottom / dpr
        : 0.0;
    final double viewInsetBottom = view != null && touchesBottom
        ? view.viewInsets.bottom / dpr
        : 0.0;

    final double safeLeft = math.max(
      localMedia.padding.left,
      math.max(overlayMedia?.padding.left ?? 0.0, viewLeft),
    );
    final double safeTop = math.max(
      localMedia.padding.top,
      math.max(overlayMedia?.padding.top ?? 0.0, viewTop),
    );
    final double safeRight = math.max(
      localMedia.padding.right,
      math.max(overlayMedia?.padding.right ?? 0.0, viewRight),
    );
    final double safeBottom = math.max(
      math.max(localMedia.padding.bottom, overlayMedia?.padding.bottom ?? 0.0),
      math.max(
        viewBottom,
        math.max(
          localMedia.viewInsets.bottom,
          math.max(overlayMedia?.viewInsets.bottom ?? 0.0, viewInsetBottom),
        ),
      ),
    );

    return EdgeInsets.fromLTRB(
      safeLeft + 8.0,
      safeTop + 8.0,
      safeRight + 8.0,
      safeBottom + 8.0,
    );
  }

  bool _isInsideTooltip(BuildContext notifContext) {
    if (!notifContext.mounted) return false;
    final BuildContext? panelContext = _panelKey.currentContext;
    if (panelContext == null || !panelContext.mounted) return false;
    final RenderObject? panelRenderObject = panelContext.findRenderObject();
    if (panelRenderObject == null) return false;
    final RenderObject? notifRenderObject = notifContext.findRenderObject();
    if (notifRenderObject == null) return false;

    RenderObject? current = notifRenderObject;
    while (current != null) {
      if (current == panelRenderObject) return true;
      current = current.parent;
    }
    return false;
  }

  void _handleScrollNotification(ScrollNotification notification) {
    if (!widget.dismissOnScroll) return;
    if (!_isShowing || _isClosing) return;

    final BuildContext? notifContext = notification.context;
    if (notifContext != null && _isInsideTooltip(notifContext)) {
      return;
    }

    if (notification is ScrollUpdateNotification &&
        notification.scrollDelta != null &&
        notification.scrollDelta != 0.0) {
      hide();
    } else if (notification is ScrollStartNotification &&
        notification.dragDetails != null) {
      hide();
    }
  }

  void _handleCoordinatorDismiss() {
    if (!mounted) return;
    hide(immediate: true);
  }

  /// Opens the tooltip.
  void show({bool immediate = false}) {
    if (!_canShow) return;
    _leaveTimer?.cancel();
    if (_isShowing && !_isClosing) return;

    final bool isWarm = OrionTooltipWarmCoordinator.isWarm;
    if (immediate || isWarm || widget.waitDuration == Duration.zero) {
      _waitTimer?.cancel();
      _displayTooltip();
    } else {
      _waitTimer?.cancel();
      _waitTimer = Timer(widget.waitDuration, _displayTooltip);
    }
  }

  void _displayTooltip() {
    if (!mounted || !_canShow) return;
    final RenderBox? overlayBox = _findOverlayBox();
    final Rect? rect = _measureTriggerRect(overlayBox);
    if (rect == null) return;

    final bool wasOpen = _isShowing && !_isClosing;
    _lastTriggerRect = rect;
    _resolvedLayout = null;
    _isShowing = true;
    _isClosing = false;

    final bool participateInWarmHandoff =
        widget.triggerMode != OrionTooltipTriggerMode.manual;
    OrionTooltipWarmCoordinator.registerActive(
      this,
      onForceDismiss: _handleCoordinatorDismiss,
      dismissOthers: participateInWarmHandoff,
    );

    _effectiveController.updateOpenState(true);
    if (!_portalController.isShowing) {
      _portalController.show();
    }
    if (!wasOpen) {
      widget.onOpen?.call();
    }

    final ThemeData theme = Theme.of(context);
    final OrionTooltipStyle style = _resolveStyle(theme);

    if (_driver.reducedMotion) {
      _driver.jumpTo(1.0);
      return;
    }

    _driver.springSpec =
        style.springSpec ??
        const OrionSpringSpec(stiffness: 480.0, dampingRatio: 0.85);
    _driver.retarget(1.0);
  }

  /// Closes the tooltip.
  ///
  /// Pass `immediate: true` to snap closed on the current frame (used for
  /// warm-window sibling handoffs and reduced motion).
  void hide({bool immediate = false}) {
    _waitTimer?.cancel();
    _autoDismissTimer?.cancel();
    _leaveTimer?.cancel();

    if (!_isShowing || (_isClosing && !immediate)) return;

    _openedByHover = false;
    _openedByFocus = false;
    _effectiveController.updateOpenState(false);
    OrionTooltipWarmCoordinator.unregisterActive(this);

    if (!mounted || immediate || _driver.reducedMotion) {
      _isClosing = false;
      _isShowing = false;
      _driver.jumpTo(0.0);
      if (mounted && _portalController.isShowing) {
        _portalController.hide();
      }
      if (mounted) {
        widget.onClose?.call();
      }
      return;
    }

    _isClosing = true;
    final ThemeData theme = Theme.of(context);
    final OrionTooltipStyle style = _resolveStyle(theme);

    _driver.springSpec =
        style.dismissSpringSpec ??
        const OrionSpringSpec(
          stiffness: 520.0,
          dampingRatio: 1.0,
          clampOvershoot: true,
        );
    _driver.retarget(0.0);
  }

  void _scheduleHide() {
    _waitTimer?.cancel();
    _leaveTimer?.cancel();
    if (!_isShowing || _isClosing) return;
    _leaveTimer = Timer(_hoverLeaveBridgeDuration, hide);
  }

  void _handleHoverEnter() {
    if (!_canShow) return;
    _openedByHover = true;
    show();
  }

  void _handleHoverExit() {
    _waitTimer?.cancel();
    if (_openedByHover) {
      _scheduleHide();
    }
  }

  void _handleLongPressTrigger() {
    if (!_canShow) return;
    _openedByHover = false;
    _openedByFocus = false;
    OrionHaptics.trigger(OrionHapticType.selectionClick);
    show(immediate: true);

    final Duration autoHide =
        widget.showDuration ?? _defaultLongPressShowDuration;
    _autoDismissTimer?.cancel();
    if (autoHide > Duration.zero) {
      _autoDismissTimer = Timer(autoHide, hide);
    }
  }

  void _handleTapTrigger() {
    if (!_canShow) return;
    if (_isShowing && !_isClosing) {
      hide();
      return;
    }
    _openedByHover = false;
    _openedByFocus = false;
    OrionHaptics.trigger(OrionHapticType.selectionClick);
    show(immediate: true);

    final Duration? autoHide = widget.showDuration;
    _autoDismissTimer?.cancel();
    if (autoHide != null && autoHide > Duration.zero) {
      _autoDismissTimer = Timer(autoHide, hide);
    }
  }

  void _handleFocusChange(bool hasFocus) {
    if (!_enableFocus || !_canShow) return;
    if (hasFocus) {
      if (_suppressNextFocus) return;
      if (FocusManager.instance.highlightMode !=
          FocusHighlightMode.traditional) {
        return;
      }
      _openedByHover = false;
      _openedByFocus = true;
      show(immediate: true);
    } else if (_openedByFocus) {
      hide();
    }
  }

  void _onTriggerPointerDown(PointerDownEvent event) {
    _suppressNextFocus = true;
    if (!_canShow) return;

    if (_enableHover &&
        !_enableTap &&
        event.kind == PointerDeviceKind.mouse &&
        _isShowing &&
        !_isClosing) {
      hide();
      return;
    }

    if (!_enableTap) return;
    if (event.kind == PointerDeviceKind.mouse &&
        (event.buttons & kPrimaryMouseButton) == 0) {
      return;
    }
    _tapPointer = event.pointer;
    _tapDownGlobal = event.position;
    _tapCancelled = false;
  }

  void _onTriggerPointerMove(PointerMoveEvent event) {
    if (_tapPointer != event.pointer || _tapCancelled) return;
    if (_tapDownGlobal != null &&
        (event.position - _tapDownGlobal!).distance > kTouchSlop) {
      _tapCancelled = true;
    }
  }

  void _onTriggerPointerUp(PointerUpEvent event) {
    Future<void>.microtask(() => _suppressNextFocus = false);
    if (_tapPointer != event.pointer) return;
    final bool cancelled = _tapCancelled;
    _tapPointer = null;
    _tapDownGlobal = null;
    _tapCancelled = false;
    if (cancelled || !_enableTap || !_canShow) return;

    final RenderBox? overlayBox = _findOverlayBox();
    final Rect? triggerRect = _measureTriggerRect(overlayBox);
    if (triggerRect != null) {
      final Offset releaseLocal = overlayBox != null
          ? overlayBox.globalToLocal(event.position)
          : event.position;
      if (!triggerRect.inflate(8.0).contains(releaseLocal)) {
        return;
      }
    }
    _handleTapTrigger();
  }

  void _onTriggerPointerCancel(PointerCancelEvent event) {
    Future<void>.microtask(() => _suppressNextFocus = false);
    if (_tapPointer != event.pointer) return;
    _tapPointer = null;
    _tapDownGlobal = null;
    _tapCancelled = false;
  }

  OrionTooltipStyle _resolveStyle(ThemeData theme) {
    final OrionTooltipTheme tooltipTheme =
        theme.extension<OrionTooltipTheme>() ?? OrionTooltipTheme.fallback;
    return OrionTooltipPresets.resolve(
      scheme: theme.colorScheme,
      tone: widget.tone,
    ).merge(tooltipTheme.defaultStyle).merge(widget.style);
  }

  Alignment _inferredOrigin(OrionTooltipPlacement physicalPlacement) {
    return switch (physicalPlacement) {
      OrionTooltipPlacement.top => Alignment.bottomCenter,
      OrionTooltipPlacement.bottom => Alignment.topCenter,
      OrionTooltipPlacement.left => Alignment.centerRight,
      OrionTooltipPlacement.right => Alignment.centerLeft,
      OrionTooltipPlacement.start ||
      OrionTooltipPlacement.end => Alignment.bottomCenter,
    };
  }

  @override
  Widget build(BuildContext context) {
    Widget trigger = KeyedSubtree(key: _triggerKey, child: widget.child);

    if (_enableLongPress) {
      trigger = GestureDetector(
        behavior: HitTestBehavior.translucent,
        onLongPress: _handleLongPressTrigger,
        child: trigger,
      );
    }

    if (_enableTap || _enableHover || _enableFocus) {
      trigger = Listener(
        behavior: _enableTap
            ? HitTestBehavior.opaque
            : HitTestBehavior.translucent,
        onPointerDown: _onTriggerPointerDown,
        onPointerMove: _onTriggerPointerMove,
        onPointerUp: _onTriggerPointerUp,
        onPointerCancel: _onTriggerPointerCancel,
        child: trigger,
      );
    }

    if (_enableHover) {
      trigger = MouseRegion(
        onEnter: (_) => _handleHoverEnter(),
        onExit: (_) => _handleHoverExit(),
        child: trigger,
      );
    }

    if (_enableFocus) {
      trigger = Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onFocusChange: _handleFocusChange,
        child: trigger,
      );
    }

    if (!widget.excludeFromSemantics && _canShow && widget.message.isNotEmpty) {
      trigger = Semantics(tooltip: widget.message, child: trigger);
    }

    return OverlayPortal(
      controller: _portalController,
      overlayChildBuilder: _buildOverlay,
      child: trigger,
    );
  }
}

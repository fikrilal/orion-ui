import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'package:orion_ui/src/components/skeleton/orion_skeleton_presets.dart';
import 'package:orion_ui/src/components/skeleton/orion_skeleton_style.dart';
import 'package:orion_ui/src/components/skeleton/orion_skeleton_theme.dart';
import 'package:orion_ui/src/theme/orion_tokens.dart';

const double _kFallbackBoxWidth = 120.0;
const double _kFallbackTextWidth = 160.0;

Duration _safeDuration(Duration? candidate) {
  if (candidate == null || candidate <= Duration.zero) {
    return OrionSkeletonPresets.defaultDuration;
  }
  return candidate;
}

Duration _resolveValidDuration(Duration? candidate) {
  assert(
    candidate == null || candidate > Duration.zero,
    'OrionSkeleton shimmer duration must be greater than Duration.zero.',
  );
  return _safeDuration(candidate);
}

/// Synchronizes shimmer phase across all descendant [OrionSkeleton] widgets
/// with a single demand-driven [AnimationController].
///
/// The shared ticker runs only while [animate] is true, reduced motion is off,
/// and at least one descendant [OrionSkeleton] is actively painting. As soon as
/// all descendants finish loading (`isLoading: false`), the ticker halts
/// automatically with zero idle CPU usage.
class OrionSkeletonScope extends StatefulWidget {
  /// Creates a shared shimmer clock scope.
  const OrionSkeletonScope({
    super.key,
    required this.child,
    this.animate = true,
    this.duration,
  });

  /// Subtree containing one or more [OrionSkeleton] placeholders.
  final Widget child;

  /// Whether descendants should sweep their shimmer highlight. Set to `false`
  /// to freeze all scoped skeletons on their static surface fill.
  final bool animate;

  /// Optional override for the sweep duration. Falls back to the ambient
  /// [OrionSkeletonTheme] or [OrionSkeletonPresets.defaultDuration].
  final Duration? duration;

  static _OrionSkeletonScopeData? _maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_OrionSkeletonScopeData>();

  @override
  State<OrionSkeletonScope> createState() => _OrionSkeletonScopeState();
}

class _OrionSkeletonScopeState extends State<OrionSkeletonScope>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  final Set<Object> _consumers = <Object>{};
  bool _running = false;
  bool _enabled = false;
  bool _disposed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: _safeDuration(widget.duration),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(OrionSkeletonScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncAnimation();
  }

  void _registerConsumer(Object token) {
    if (_disposed) {
      return;
    }
    final bool wasEmpty = _consumers.isEmpty;
    _consumers.add(token);
    if (wasEmpty) {
      _applyTickerState(restartForDurationChange: false);
    }
  }

  void _unregisterConsumer(Object token) {
    if (_disposed) {
      return;
    }
    if (_consumers.remove(token) && _consumers.isEmpty) {
      _applyTickerState(restartForDurationChange: false);
    }
  }

  void _syncAnimation() {
    final OrionSkeletonTheme? theme = Theme.of(
      context,
    ).extension<OrionSkeletonTheme>();
    final Duration resolvedDuration = _resolveValidDuration(
      widget.duration ?? theme?.defaultStyle?.duration,
    );
    final bool durationChanged = _controller.duration != resolvedDuration;
    if (durationChanged) {
      _controller.duration = resolvedDuration;
    }

    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _enabled = widget.animate && !reduceMotion;
    _applyTickerState(restartForDurationChange: durationChanged);
  }

  void _applyTickerState({required bool restartForDurationChange}) {
    final bool shouldRun = _enabled && _consumers.isNotEmpty;
    if (shouldRun) {
      if (!_running || restartForDurationChange) {
        _running = true;
        _controller.repeat();
      }
    } else if (_running) {
      _running = false;
      _controller.stop();
      _controller.value = 0.0;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _consumers.clear();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _OrionSkeletonScopeData(
      scope: this,
      animation: _controller,
      enabled: _enabled,
      child: widget.child,
    );
  }
}

class _OrionSkeletonScopeData extends InheritedWidget {
  const _OrionSkeletonScopeData({
    required this.scope,
    required this.animation,
    required this.enabled,
    required super.child,
  });

  final _OrionSkeletonScopeState scope;
  final Animation<double> animation;
  final bool enabled;

  @override
  bool updateShouldNotify(_OrionSkeletonScopeData oldWidget) =>
      oldWidget.scope != scope ||
      oldWidget.animation != animation ||
      oldWidget.enabled != enabled;
}

/// A surface-token loading placeholder with rebuild-isolated shimmer paint and
/// automatic `MediaQuery.disableAnimations` reduced-motion fallback.
///
/// Shimmer ticks repaint only the internal [CustomPainter] layer without
/// rebuilding the widget tree. When `MediaQuery.disableAnimations` is enabled
/// (or [animate] is `false`), the placeholder renders a calm static fill and
/// keeps no running animation ticker.
///
/// Pass [child] and toggle [isLoading] to crossfade cleanly from the skeleton
/// placeholder into loaded content without shifting alignment.
class OrionSkeleton extends StatelessWidget {
  /// Creates a rectangular/rounded skeleton placeholder.
  const OrionSkeleton({
    super.key,
    this.width,
    this.height = 16.0,
    this.borderRadius,
    this.animate = true,
    this.isLoading = true,
    this.child,
    this.semanticLabel,
    this.style,
  }) : _lines = null,
       _lineSpacing = 0.0,
       _lastLineWidthFactor = 1.0;

  /// Creates a circular skeleton placeholder (ideal for avatars and icons).
  const OrionSkeleton.circle({
    super.key,
    double size = 40.0,
    this.animate = true,
    this.isLoading = true,
    this.child,
    this.semanticLabel,
    this.style,
  }) : width = size,
       height = size,
       borderRadius = const BorderRadius.all(
         Radius.circular(OrionRadii.radiusPill),
       ),
       _lines = null,
       _lineSpacing = 0.0,
       _lastLineWidthFactor = 1.0;

  /// Creates a multi-line text skeleton block whose final line tapers to
  /// [lastLineWidthFactor] when [lines] > 1.
  const OrionSkeleton.text({
    super.key,
    int lines = 3,
    double lineHeight = 14.0,
    double spacing = OrionSpacing.space8,
    double lastLineWidthFactor = 0.65,
    this.width,
    this.borderRadius,
    this.animate = true,
    this.isLoading = true,
    this.child,
    this.semanticLabel,
    this.style,
  }) : assert(lines > 0, 'lines must be at least 1.'),
       assert(
         lastLineWidthFactor > 0.0 && lastLineWidthFactor <= 1.0,
         'lastLineWidthFactor must be in (0.0, 1.0].',
       ),
       height = lineHeight,
       _lines = lines,
       _lineSpacing = spacing,
       _lastLineWidthFactor = lastLineWidthFactor;

  /// Placeholder width. When null, fills bounded parent width or falls back to
  /// a finite width inside unbounded horizontal layouts (such as `Row`).
  final double? width;

  /// Placeholder height (or per-line height for [OrionSkeleton.text]).
  final double height;

  /// Corner radius override. Falls back to resolved style radius.
  final BorderRadius? borderRadius;

  /// Whether to run the shimmer highlight sweep. Ignored when
  /// `MediaQuery.disableAnimations` is true.
  final bool animate;

  /// When `false` and [child] is provided, crossfades to reveal [child].
  final bool isLoading;

  /// Optional loaded content shown when [isLoading] is `false`.
  final Widget? child;

  /// Optional screen-reader label while loading. When null, placeholders are
  /// excluded from the semantics tree to avoid verbose announcements.
  final String? semanticLabel;

  /// Instance-level style overrides merged above presets and
  /// [OrionSkeletonTheme].
  final OrionSkeletonStyle? style;

  final int? _lines;
  final double _lineSpacing;
  final double _lastLineWidthFactor;

  Widget _wrapPlaceholderSemantics(Widget placeholder) {
    if (semanticLabel != null) {
      return Semantics(
        container: true,
        label: semanticLabel,
        child: ExcludeSemantics(child: placeholder),
      );
    }
    return ExcludeSemantics(child: placeholder);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final OrionSkeletonTheme? skeletonTheme = theme
        .extension<OrionSkeletonTheme>();
    final OrionSkeletonStyle resolved = OrionSkeletonPresets.resolve(
      scheme: theme.colorScheme,
    ).merge(skeletonTheme?.defaultStyle).merge(style);

    final bool disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final Duration crossfade = disableAnimations
        ? Duration.zero
        : (resolved.crossfadeDuration ??
              OrionSkeletonPresets.defaultCrossfadeDuration);

    final Widget semanticPlaceholder = _wrapPlaceholderSemantics(
      _buildPlaceholder(resolved),
    );

    if (child == null) {
      return semanticPlaceholder;
    }

    // Keep AnimatedSwitcher at a stable tree position so toggling `isLoading`
    // crossfades smoothly instead of unmounting the switcher, and anchor both
    // branches to `centerStart` so start-aligned content never center-snaps.
    return AnimatedSwitcher(
      duration: crossfade,
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      layoutBuilder: (Widget? currentChild, List<Widget> previousChildren) {
        return Stack(
          alignment: AlignmentDirectional.centerStart,
          children: <Widget>[...previousChildren, ?currentChild],
        );
      },
      child: isLoading
          ? KeyedSubtree(
              key: const ValueKey<bool>(true),
              child: semanticPlaceholder,
            )
          : KeyedSubtree(key: const ValueKey<bool>(false), child: child!),
    );
  }

  Widget _buildPlaceholder(OrionSkeletonStyle resolved) {
    final BorderRadius effectiveRadius =
        borderRadius ??
        resolved.borderRadius ??
        BorderRadius.circular(OrionRadii.radius8);

    if (_lines == null) {
      return _OrionSkeletonBox(
        width: width,
        height: height,
        borderRadius: effectiveRadius,
        animate: animate,
        style: resolved,
      );
    }

    Widget buildColumn(double resolvedWidth) {
      return SizedBox(
        width: resolvedWidth,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (int i = 0; i < _lines; i++) ...<Widget>[
              if (i > 0) SizedBox(height: _lineSpacing),
              if (_lines > 1 && i == _lines - 1 && _lastLineWidthFactor < 1.0)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FractionallySizedBox(
                    widthFactor: _lastLineWidthFactor,
                    child: _OrionSkeletonBox(
                      height: height,
                      borderRadius: effectiveRadius,
                      animate: animate,
                      style: resolved,
                    ),
                  ),
                )
              else
                _OrionSkeletonBox(
                  height: height,
                  borderRadius: effectiveRadius,
                  animate: animate,
                  style: resolved,
                ),
            ],
          ],
        ),
      );
    }

    if (width != null) {
      return buildColumn(width!);
    }

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double targetWidth = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : _kFallbackTextWidth;
        return buildColumn(targetWidth);
      },
    );
  }
}

class _OrionSkeletonBox extends StatefulWidget {
  const _OrionSkeletonBox({
    this.width,
    required this.height,
    required this.borderRadius,
    required this.animate,
    required this.style,
  });

  final double? width;
  final double height;
  final BorderRadius borderRadius;
  final bool animate;
  final OrionSkeletonStyle style;

  @override
  State<_OrionSkeletonBox> createState() => _OrionSkeletonBoxState();
}

class _OrionSkeletonBoxState extends State<_OrionSkeletonBox>
    with SingleTickerProviderStateMixin {
  AnimationController? _localController;
  _OrionSkeletonScopeState? _attachedScope;
  bool _localRunning = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncControllers();
  }

  @override
  void didUpdateWidget(_OrionSkeletonBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncControllers();
  }

  void _syncControllers() {
    final _OrionSkeletonScopeData? scope = OrionSkeletonScope._maybeOf(context);
    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    final _OrionSkeletonScopeState? targetScope =
        (widget.animate && !reduceMotion) ? scope?.scope : null;
    if (_attachedScope != targetScope) {
      _attachedScope?._unregisterConsumer(this);
      _attachedScope = targetScope;
      _attachedScope?._registerConsumer(this);
    }

    final bool needsLocal = scope == null && widget.animate && !reduceMotion;

    if (!needsLocal) {
      if (_localRunning) {
        _localRunning = false;
        _localController?.stop();
        _localController?.value = 0.0;
      }
      return;
    }

    final Duration duration = _resolveValidDuration(widget.style.duration);
    _localController ??= AnimationController(vsync: this, duration: duration);
    final bool durationChanged = _localController!.duration != duration;
    if (durationChanged) {
      _localController!.duration = duration;
    }
    if (!_localRunning || durationChanged) {
      _localRunning = true;
      _localController!.repeat();
    }
  }

  @override
  void dispose() {
    _attachedScope?._unregisterConsumer(this);
    _attachedScope = null;
    _localController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final _OrionSkeletonScopeData? scope = OrionSkeletonScope._maybeOf(context);
    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final bool active =
        widget.animate &&
        !reduceMotion &&
        (scope != null ? scope.enabled : _localRunning);
    final Animation<double>? animation = active
        ? (scope?.animation ?? _localController)
        : null;
    final TextDirection textDirection = Directionality.of(context);

    final Color baseColor =
        widget.style.baseColor ??
        Theme.of(context).colorScheme.surfaceContainerHighest;
    final Color highlightColor =
        widget.style.highlightColor ?? Theme.of(context).colorScheme.surface;

    Widget buildCanvas(double resolvedWidth) {
      return SizedBox(
        width: resolvedWidth,
        height: widget.height,
        child: RepaintBoundary(
          child: CustomPaint(
            painter: _OrionSkeletonPainter(
              animation: animation,
              baseColor: baseColor,
              highlightColor: highlightColor,
              borderRadius: widget.borderRadius,
              shimmerWidthFraction: (widget.style.shimmerWidthFraction ?? 0.55)
                  .clamp(0.2, 1.0),
              isRtl: textDirection == TextDirection.rtl,
            ),
          ),
        ),
      );
    }

    if (widget.width != null) {
      return buildCanvas(widget.width!);
    }

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double resolvedWidth = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : _kFallbackBoxWidth;
        return buildCanvas(resolvedWidth);
      },
    );
  }
}

class _OrionSkeletonPainter extends CustomPainter {
  _OrionSkeletonPainter({
    required this.animation,
    required this.baseColor,
    required this.highlightColor,
    required this.borderRadius,
    required this.shimmerWidthFraction,
    required this.isRtl,
  }) : super(repaint: animation);

  final Animation<double>? animation;
  final Color baseColor;
  final Color highlightColor;
  final BorderRadius borderRadius;
  final double shimmerWidthFraction;
  final bool isRtl;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) {
      return;
    }
    final Rect rect = Offset.zero & size;
    final RRect rrect = borderRadius.toRRect(rect);

    final Paint basePaint = Paint()..color = baseColor;
    canvas.drawRRect(rrect, basePaint);

    final Animation<double>? activeAnim = animation;
    if (activeAnim == null) {
      return;
    }

    final double progress = activeAnim.value;
    final double directed = isRtl ? 1.0 - progress : progress;
    final double halfBand = shimmerWidthFraction / 2.0;
    // Sweep smoothly from completely off-leading edge to completely off-trailing.
    final double center = -halfBand + directed * (1.0 + shimmerWidthFraction);
    final double startX = (center - halfBand) * size.width;
    final double endX = (center + halfBand) * size.width;

    final Color transparentHighlight = highlightColor.withValues(alpha: 0.0);
    final Paint shimmerPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(startX, 0.0),
        Offset(endX, 0.0),
        <Color>[transparentHighlight, highlightColor, transparentHighlight],
        const <double>[0.0, 0.5, 1.0],
      );

    canvas.drawRRect(rrect, shimmerPaint);
  }

  @override
  bool shouldRepaint(_OrionSkeletonPainter oldDelegate) {
    return oldDelegate.animation != animation ||
        oldDelegate.baseColor != baseColor ||
        oldDelegate.highlightColor != highlightColor ||
        oldDelegate.borderRadius != borderRadius ||
        oldDelegate.shimmerWidthFraction != shimmerWidthFraction ||
        oldDelegate.isRtl != isRtl;
  }
}

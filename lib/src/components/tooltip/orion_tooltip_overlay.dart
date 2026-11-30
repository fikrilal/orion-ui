part of 'orion_tooltip.dart';

extension _OrionTooltipOverlayBuilder on OrionTooltipState {
  Widget _buildOverlay(BuildContext overlayContext) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isDark = scheme.brightness == Brightness.dark;
    final OrionThemeData orionTheme = OrionTheme.of(context);
    final OrionTooltipTheme tooltipTheme =
        theme.extension<OrionTooltipTheme>() ?? OrionTooltipTheme.fallback;
    final OrionTooltipStyle style = _resolveStyle(theme);
    final TextDirection textDirection = Directionality.of(context);

    final RenderBox? overlayBox = _findOverlayBox();
    final Rect? measuredRect = _measureTriggerRect(overlayBox);
    if (measuredRect != null) {
      _lastTriggerRect = measuredRect;
    }
    final Rect triggerRect =
        measuredRect ?? _lastTriggerRect ?? const Rect.fromLTWH(0, 0, 0, 0);

    final bool showArrow = widget.showArrow ?? style.showArrow ?? true;
    final Size arrowSize = style.arrowSize ?? const Size(10.0, 5.0);
    final double gap = style.gap ?? 6.0;

    final Size viewportSize = overlayBox?.size ?? MediaQuery.sizeOf(context);
    final EdgeInsets viewportPadding = _resolveViewportPadding(
      overlayContext,
      overlayBox,
    );

    final BorderRadius radius =
        style.borderRadius ?? BorderRadius.circular(OrionRadii.radius8);
    final double maxCornerRadius = math.max(
      math.max(radius.topLeft.x, radius.topRight.x),
      math.max(radius.bottomLeft.x, radius.bottomRight.x),
    );
    final double arrowEdgeInset = math.max(6.0, maxCornerRadius);

    final Color bg = style.backgroundColor ?? scheme.inverseSurface;
    final bool frosted = style.frosted ?? false;
    final Color effectiveFill = frosted
        ? bg.withValues(alpha: isDark ? 0.80 : 0.84)
        : bg;

    final bool callerSetBorderWidth =
        widget.style?.borderWidth != null ||
        tooltipTheme.defaultStyle?.borderWidth != null;
    final double effectiveBorderWidth =
        (frosted && !callerSetBorderWidth && (style.borderWidth ?? 0.0) == 0.0)
        ? 0.75
        : (style.borderWidth ?? 0.0);
    final Color effectiveBorderColor =
        (frosted &&
            widget.style?.borderColor == null &&
            tooltipTheme.defaultStyle?.borderColor == null &&
            widget.tone == OrionTooltipTone.inverted)
        ? (isDark ? const Color(0x24000000) : const Color(0x2EFFFFFF))
        : (style.borderColor ?? Colors.transparent);

    final List<BoxShadow> shadows = style.shadow ?? const <BoxShadow>[];

    final double availableWidth = math.max(
      40.0,
      viewportSize.width - viewportPadding.horizontal,
    );
    final double effectiveMaxWidth = math.min(
      style.maxWidth ?? 260.0,
      availableWidth,
    );

    final TextStyle effectiveTextStyle =
        style.textStyle ??
        TextStyle(
          fontSize: 12.0,
          fontWeight: FontWeight.w500,
          height: 1.35,
          letterSpacing: -0.1,
          color: widget.tone == OrionTooltipTone.surface
              ? scheme.onSurface
              : scheme.onInverseSurface,
        );

    final Widget surfaceBackdrop = frosted
        ? BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: orionTheme.blurSigma,
              sigmaY: orionTheme.blurSigma,
            ),
            child: ColoredBox(color: effectiveFill),
          )
        : ColoredBox(color: effectiveFill);

    final Widget rawContent =
        widget.richMessage ?? Text(widget.message, style: effectiveTextStyle);

    final Widget styledContent = DefaultTextStyle.merge(
      style: effectiveTextStyle,
      child: IconTheme.merge(
        data: IconThemeData(
          color: effectiveTextStyle.color,
          size: (effectiveTextStyle.fontSize ?? 12.0) + 2.0,
        ),
        child: rawContent,
      ),
    );

    final Widget cardSurface = Container(
      key: _panelKey,
      constraints: BoxConstraints(maxWidth: effectiveMaxWidth),
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: shadows.isEmpty ? null : shadows,
      ),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: radius,
          border: effectiveBorderWidth > 0 && effectiveBorderColor.a > 0
              ? Border.all(
                  color: effectiveBorderColor,
                  width: effectiveBorderWidth,
                )
              : null,
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Material(
            type: MaterialType.transparency,
            child: Stack(
              children: <Widget>[
                Positioned.fill(child: surfaceBackdrop),
                Padding(
                  padding:
                      style.padding ??
                      const EdgeInsets.symmetric(
                        horizontal: 10.0,
                        vertical: 6.0,
                      ),
                  child: styledContent,
                ),
              ],
            ),
          ),
        ),
      ),
    );

    final Widget panel;
    if (showArrow) {
      final OrionTooltipArrowPainter arrowPainter = OrionTooltipArrowPainter(
        color: effectiveFill,
        borderColor: effectiveBorderColor,
        borderWidth: effectiveBorderWidth,
        arrowSize: arrowSize,
        arrowEdgeInset: arrowEdgeInset,
        triggerRect: triggerRect,
        viewportSize: viewportSize,
        viewportPadding: viewportPadding,
        preferredPlacement: widget.placement,
        autoFlip: widget.autoFlip,
        gap: gap,
        textDirection: textDirection,
        isDark: isDark,
        hasShadow: shadows.isNotEmpty,
      );
      panel = CustomPaint(
        painter: arrowPainter,
        foregroundPainter: _OrionTooltipArrowForegroundPainter(arrowPainter),
        child: cardSurface,
      );
    } else {
      panel = cardSurface;
    }

    final Widget hoverablePanel = _enableHover
        ? MouseRegion(
            onEnter: (_) {
              if (_openedByHover) {
                _leaveTimer?.cancel();
              }
            },
            onExit: (_) {
              if (_openedByHover) {
                _scheduleHide();
              }
            },
            child: panel,
          )
        : panel;

    final OrionTooltipPlacement fallbackPhysical =
        OrionTooltipGeometry.resolvePhysicalPlacement(
          widget.placement,
          textDirection: textDirection,
        );

    return Stack(
      children: <Widget>[
        // Passive non-blocking click-away barrier
        if (widget.dismissOnTapOutside)
          Positioned.fill(
            child: Listener(
              behavior: HitTestBehavior.translucent,
              onPointerDown: (PointerDownEvent event) {
                final Rect? currentTrigger =
                    _measureTriggerRect(_findOverlayBox()) ?? _lastTriggerRect;
                if (currentTrigger != null &&
                    currentTrigger.contains(event.localPosition)) {
                  return;
                }
                hide();
              },
            ),
          ),

        // Positioned Tooltip Bubble
        Positioned.fill(
          child: CustomSingleChildLayout(
            delegate: OrionTooltipLayoutDelegate(
              triggerRect: triggerRect,
              viewportPadding: viewportPadding,
              preferredPlacement: widget.placement,
              gap: gap,
              autoFlip: widget.autoFlip,
              showArrow: showArrow,
              arrowSize: arrowSize,
              arrowEdgeInset: arrowEdgeInset,
              textDirection: textDirection,
              onLayoutResolved: (OrionTooltipResolvedLayout layout) {
                if (_resolvedLayout != layout) {
                  _resolvedLayout = layout;
                }
              },
            ),
            child: AnimatedBuilder(
              animation: _driver,
              builder: (BuildContext context, Widget? child) {
                final double progress = _driver.value;
                final double scale = 0.94 + (0.06 * progress);
                final double opacity = _isClosing
                    ? progress.clamp(0.0, 1.0)
                    : (progress * 2.2).clamp(0.0, 1.0);
                final OrionTooltipPlacement activePlacement =
                    _resolvedLayout?.placement ?? fallbackPhysical;
                final Alignment origin =
                    _resolvedLayout?.transformOrigin ??
                    _inferredOrigin(activePlacement);
                final double travel = (1.0 - progress.clamp(0.0, 1.0)) * 4.0;

                final Offset translation = switch (activePlacement) {
                  OrionTooltipPlacement.top => Offset(0.0, travel),
                  OrionTooltipPlacement.bottom => Offset(0.0, -travel),
                  OrionTooltipPlacement.left => Offset(travel, 0.0),
                  OrionTooltipPlacement.right => Offset(-travel, 0.0),
                  OrionTooltipPlacement.start ||
                  OrionTooltipPlacement.end => Offset(0.0, travel),
                };

                final Widget contentWidget = opacity < 1.0
                    ? Opacity(opacity: opacity, child: child)
                    : child!;

                return Transform.translate(
                  offset: translation,
                  child: Transform.scale(
                    scale: scale,
                    alignment: origin,
                    child: contentWidget,
                  ),
                );
              },
              child: hoverablePanel,
            ),
          ),
        ),
      ],
    );
  }
}

class OrionTooltipLayoutDelegate extends SingleChildLayoutDelegate {
  const OrionTooltipLayoutDelegate({
    required this.triggerRect,
    required this.viewportPadding,
    required this.preferredPlacement,
    required this.gap,
    required this.autoFlip,
    required this.showArrow,
    required this.arrowSize,
    required this.onLayoutResolved,
    this.arrowEdgeInset = 8.0,
    this.textDirection = TextDirection.ltr,
  });

  final Rect triggerRect;
  final EdgeInsets viewportPadding;
  final OrionTooltipPlacement preferredPlacement;
  final double gap;
  final bool autoFlip;
  final bool showArrow;
  final Size arrowSize;
  final double arrowEdgeInset;
  final TextDirection textDirection;
  final ValueChanged<OrionTooltipResolvedLayout> onLayoutResolved;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    return constraints.loosen();
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final OrionTooltipResolvedLayout layout = OrionTooltipGeometry.resolve(
      triggerRect: triggerRect,
      tooltipSize: childSize,
      viewportSize: size,
      viewportPadding: viewportPadding,
      preferredPlacement: preferredPlacement,
      gap: gap,
      autoFlip: autoFlip,
      showArrow: showArrow,
      arrowSize: arrowSize,
      arrowEdgeInset: arrowEdgeInset,
      textDirection: textDirection,
    );

    onLayoutResolved(layout);
    return layout.offset;
  }

  @override
  bool shouldRelayout(OrionTooltipLayoutDelegate oldDelegate) {
    return triggerRect != oldDelegate.triggerRect ||
        viewportPadding != oldDelegate.viewportPadding ||
        preferredPlacement != oldDelegate.preferredPlacement ||
        gap != oldDelegate.gap ||
        autoFlip != oldDelegate.autoFlip ||
        showArrow != oldDelegate.showArrow ||
        arrowSize != oldDelegate.arrowSize ||
        arrowEdgeInset != oldDelegate.arrowEdgeInset ||
        textDirection != oldDelegate.textDirection;
  }
}

/// Paints the directional pointing caret arrow for [OrionTooltip], including a
/// soft elevation shadow behind the card and a seamless rounded-tip foreground
/// fill + hairline border bridge.
class OrionTooltipArrowPainter extends CustomPainter {
  const OrionTooltipArrowPainter({
    required this.color,
    required this.arrowSize,
    required this.triggerRect,
    required this.viewportSize,
    required this.viewportPadding,
    required this.preferredPlacement,
    required this.autoFlip,
    required this.gap,
    this.borderColor = Colors.transparent,
    this.borderWidth = 0.0,
    this.arrowEdgeInset = 8.0,
    this.textDirection = TextDirection.ltr,
    this.isDark = false,
    this.hasShadow = true,
  });

  final Color color;
  final Color borderColor;
  final double borderWidth;
  final Size arrowSize;
  final double arrowEdgeInset;
  final Rect triggerRect;
  final Size viewportSize;
  final EdgeInsets viewportPadding;
  final OrionTooltipPlacement preferredPlacement;
  final bool autoFlip;
  final double gap;
  final TextDirection textDirection;
  final bool isDark;
  final bool hasShadow;

  OrionTooltipResolvedLayout _resolveLayout(Size size) {
    return OrionTooltipGeometry.resolve(
      triggerRect: triggerRect,
      tooltipSize: size,
      viewportSize: viewportSize,
      viewportPadding: viewportPadding,
      preferredPlacement: preferredPlacement,
      gap: gap,
      autoFlip: autoFlip,
      showArrow: true,
      arrowSize: arrowSize,
      arrowEdgeInset: arrowEdgeInset,
      textDirection: textDirection,
    );
  }

  Path _buildFillPath(
    OrionTooltipResolvedLayout layout,
    Size size, {
    required double overlap,
  }) {
    final Offset arrowOffset = layout.arrowOffset!;
    final double x = arrowOffset.dx;
    final double y = arrowOffset.dy;
    final double w = arrowSize.width;
    final double h = arrowSize.height;
    final double tipCurve = math.min(1.25, math.min(w * 0.2, h * 0.35));

    final Path path = Path();
    switch (layout.placement) {
      case OrionTooltipPlacement.top:
        // Bottom edge of tooltip, pointing down toward trigger.
        final double baseY = size.height;
        final double tipY = baseY + h;
        final double midX = x + (w / 2.0);
        path
          ..moveTo(x, baseY - overlap)
          ..lineTo(x, baseY)
          ..lineTo(midX - tipCurve, tipY - tipCurve)
          ..quadraticBezierTo(midX, tipY, midX + tipCurve, tipY - tipCurve)
          ..lineTo(x + w, baseY)
          ..lineTo(x + w, baseY - overlap)
          ..close();

      case OrionTooltipPlacement.bottom:
        // Top edge of tooltip, pointing up toward trigger.
        final double tipY = -h;
        final double midX = x + (w / 2.0);
        path
          ..moveTo(x, overlap)
          ..lineTo(x, 0.0)
          ..lineTo(midX - tipCurve, tipY + tipCurve)
          ..quadraticBezierTo(midX, tipY, midX + tipCurve, tipY + tipCurve)
          ..lineTo(x + w, 0.0)
          ..lineTo(x + w, overlap)
          ..close();

      case OrionTooltipPlacement.left:
        // Right edge of tooltip, pointing right toward trigger.
        final double baseX = size.width;
        final double tipX = baseX + h;
        final double midY = y + (w / 2.0);
        path
          ..moveTo(baseX - overlap, y)
          ..lineTo(baseX, y)
          ..lineTo(tipX - tipCurve, midY - tipCurve)
          ..quadraticBezierTo(tipX, midY, tipX - tipCurve, midY + tipCurve)
          ..lineTo(baseX, y + w)
          ..lineTo(baseX - overlap, y + w)
          ..close();

      case OrionTooltipPlacement.right:
        // Left edge of tooltip, pointing left toward trigger.
        final double tipX = -h;
        final double midY = y + (w / 2.0);
        path
          ..moveTo(overlap, y)
          ..lineTo(0.0, y)
          ..lineTo(tipX + tipCurve, midY - tipCurve)
          ..quadraticBezierTo(tipX, midY, tipX + tipCurve, midY + tipCurve)
          ..lineTo(0.0, y + w)
          ..lineTo(overlap, y + w)
          ..close();

      case OrionTooltipPlacement.start:
      case OrionTooltipPlacement.end:
        break;
    }
    return path;
  }

  Path _buildBorderPath(OrionTooltipResolvedLayout layout, Size size) {
    final Offset arrowOffset = layout.arrowOffset!;
    final double x = arrowOffset.dx;
    final double y = arrowOffset.dy;
    final double w = arrowSize.width;
    final double h = arrowSize.height;
    final double tipCurve = math.min(1.25, math.min(w * 0.2, h * 0.35));

    final Path path = Path();
    switch (layout.placement) {
      case OrionTooltipPlacement.top:
        final double baseY = size.height;
        final double tipY = baseY + h;
        final double midX = x + (w / 2.0);
        path
          ..moveTo(x, baseY)
          ..lineTo(midX - tipCurve, tipY - tipCurve)
          ..quadraticBezierTo(midX, tipY, midX + tipCurve, tipY - tipCurve)
          ..lineTo(x + w, baseY);

      case OrionTooltipPlacement.bottom:
        final double tipY = -h;
        final double midX = x + (w / 2.0);
        path
          ..moveTo(x, 0.0)
          ..lineTo(midX - tipCurve, tipY + tipCurve)
          ..quadraticBezierTo(midX, tipY, midX + tipCurve, tipY + tipCurve)
          ..lineTo(x + w, 0.0);

      case OrionTooltipPlacement.left:
        final double baseX = size.width;
        final double tipX = baseX + h;
        final double midY = y + (w / 2.0);
        path
          ..moveTo(baseX, y)
          ..lineTo(tipX - tipCurve, midY - tipCurve)
          ..quadraticBezierTo(tipX, midY, tipX - tipCurve, midY + tipCurve)
          ..lineTo(baseX, y + w);

      case OrionTooltipPlacement.right:
        final double tipX = -h;
        final double midY = y + (w / 2.0);
        path
          ..moveTo(0.0, y)
          ..lineTo(tipX + tipCurve, midY - tipCurve)
          ..quadraticBezierTo(tipX, midY, tipX + tipCurve, midY + tipCurve)
          ..lineTo(0.0, y + w);

      case OrionTooltipPlacement.start:
      case OrionTooltipPlacement.end:
        break;
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (!hasShadow) return;
    final OrionTooltipResolvedLayout layout = _resolveLayout(size);
    if (layout.arrowOffset == null) return;

    final Path shadowPath = _buildFillPath(layout, size, overlap: 1.0);
    canvas.drawPath(
      shadowPath.shift(const Offset(0, 2)),
      Paint()
        ..color = Color(isDark ? 0x38000000 : 0x14000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0),
    );
  }

  void paintForeground(Canvas canvas, Size size) {
    final OrionTooltipResolvedLayout layout = _resolveLayout(size);
    if (layout.arrowOffset == null) return;

    // For opaque fills, overlap slightly inside the card edge to cover any
    // subpixel seam or card border stroke. For translucent frosted fills, stay
    // flush so alpha does not double-blend over the blurred interior.
    final double overlap = color.a < 1.0
        ? 0.0
        : math.max(1.5, borderWidth + 0.75);

    final Path fillPath = _buildFillPath(layout, size, overlap: overlap);
    canvas.drawPath(fillPath, Paint()..color = color);

    if (borderWidth > 0 && borderColor.a > 0) {
      final Path borderPath = _buildBorderPath(layout, size);
      canvas.drawPath(
        borderPath,
        Paint()
          ..color = borderColor
          ..strokeWidth = borderWidth
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(OrionTooltipArrowPainter oldDelegate) {
    return color != oldDelegate.color ||
        borderColor != oldDelegate.borderColor ||
        borderWidth != oldDelegate.borderWidth ||
        arrowSize != oldDelegate.arrowSize ||
        arrowEdgeInset != oldDelegate.arrowEdgeInset ||
        triggerRect != oldDelegate.triggerRect ||
        viewportSize != oldDelegate.viewportSize ||
        viewportPadding != oldDelegate.viewportPadding ||
        preferredPlacement != oldDelegate.preferredPlacement ||
        autoFlip != oldDelegate.autoFlip ||
        gap != oldDelegate.gap ||
        textDirection != oldDelegate.textDirection ||
        isDark != oldDelegate.isDark ||
        hasShadow != oldDelegate.hasShadow;
  }
}

class _OrionTooltipArrowForegroundPainter extends CustomPainter {
  const _OrionTooltipArrowForegroundPainter(this.arrowPainter);

  final OrionTooltipArrowPainter arrowPainter;

  @override
  void paint(Canvas canvas, Size size) {
    arrowPainter.paintForeground(canvas, size);
  }

  @override
  bool shouldRepaint(_OrionTooltipArrowForegroundPainter oldDelegate) =>
      arrowPainter.shouldRepaint(oldDelegate.arrowPainter);
}

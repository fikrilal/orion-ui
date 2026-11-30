part of 'orion_navigation_bar.dart';

class _DestinationButton extends StatefulWidget {
  const _DestinationButton({
    required this.destination,
    required this.factor,
    required this.selected,
    required this.enabled,
    required this.visuallyEnabled,
    required this.labelStyle,
    required this.iconSize,
    required this.scheme,
    required this.destinationColor,
    required this.badgeStyle,
    required this.surfaceBase,
    required this.selectColor,
    required this.hoverColor,
    required this.itemPadding,
    required this.iconLabelGap,
    required this.labelMode,
    required this.labelScale,
    required this.pillColor,
    required this.pillRadius,
    required this.reduced,
    required this.onTap,
    required this.onLongPress,
  });

  final OrionNavigationDestination destination;
  final double factor;
  final bool selected;
  final bool enabled;
  final bool visuallyEnabled;
  final TextStyle labelStyle;
  final double iconSize;
  final ColorScheme scheme;
  final WidgetStateProperty<Color?>? destinationColor;
  final OrionNavigationBadgeStyle badgeStyle;
  final Color surfaceBase;
  final Color selectColor;
  final Color hoverColor;
  final EdgeInsets itemPadding;
  final double iconLabelGap;
  final OrionNavigationLabelMode labelMode;
  final double labelScale;
  final Color? pillColor;
  final BorderRadius pillRadius;
  final bool reduced;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  State<_DestinationButton> createState() => _DestinationButtonState();
}

class _DestinationButtonState extends State<_DestinationButton> {
  bool _hovered = false;
  bool _lastBadgeWasDot = false;

  void _setHovered(bool value) {
    if (_hovered == value) {
      return;
    }
    setState(() => _hovered = value);
  }

  Widget _buildIcon(Color foreground) {
    final OrionNavigationDestination destination = widget.destination;
    final double shown = widget.factor.clamp(0.0, 1.0);
    final Widget iconWidget;
    if (destination.selectedIcon == null || shown <= 0.001) {
      iconWidget = destination.icon;
    } else if (shown >= 0.999) {
      iconWidget = destination.selectedIcon!;
    } else {
      iconWidget = Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Opacity(
            opacity: 1 - shown,
            child: ExcludeSemantics(
              excluding: shown >= 0.5,
              child: destination.icon,
            ),
          ),
          Opacity(
            opacity: shown,
            child: ExcludeSemantics(
              excluding: shown < 0.5,
              child: destination.selectedIcon!,
            ),
          ),
        ],
      );
    }

    return IconTheme.merge(
      data: IconThemeData(color: foreground, size: widget.iconSize),
      child: iconWidget,
    );
  }

  (Widget?, bool) _resolveBadgeContent() {
    final OrionNavigationDestination destination = widget.destination;
    if (destination.badge != null) {
      return (destination.badge, false);
    }
    final int? count = destination.badgeCount;
    if (count != null && count > 0) {
      final int? maxCount = destination.maxBadgeCount;
      final String display = (maxCount != null && count > maxCount)
          ? '$maxCount+'
          : '$count';
      return (
        Text(
          display,
          semanticsLabel: '$count',
          style: const TextStyle(
            fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
          ),
        ),
        false,
      );
    }
    if (destination.badgeDot) {
      return (const SizedBox.shrink(), true);
    }
    return (null, false);
  }

  @override
  Widget build(BuildContext context) {
    final OrionThemeData orion = OrionTheme.of(context);
    final OrionNavigationDestination destination = widget.destination;
    final bool hovered = _hovered && widget.enabled;

    // The layout follows the selection factor whatever the interactivity: a
    // disabled bar mutes through the resolved colours, it does not drop its
    // labels, its pill, or its slot widths.
    final double shown = widget.factor.clamp(0.0, 1.0);

    final Set<WidgetState> statesOff = <WidgetState>{
      if (!widget.visuallyEnabled) WidgetState.disabled,
      if (hovered) WidgetState.hovered,
    };
    final Set<WidgetState> statesOn = <WidgetState>{
      WidgetState.selected,
      if (!widget.visuallyEnabled) WidgetState.disabled,
      if (hovered) WidgetState.hovered,
    };
    final Color colorOff =
        widget.destinationColor?.resolve(statesOff) ??
        widget.scheme.onSurfaceVariant;
    final Color colorOn =
        widget.destinationColor?.resolve(statesOn) ?? widget.scheme.primary;

    final Color foreground = Color.lerp(colorOff, colorOn, shown) ?? colorOff;
    final FontWeight baseWeight =
        widget.labelStyle.fontWeight ?? FontWeight.w500;
    final FontWeight weight =
        FontWeight.lerp(baseWeight, _activeWeight(widget.labelStyle), shown) ??
        baseWeight;

    final Set<WidgetState> badgeStates = <WidgetState>{
      if (!widget.visuallyEnabled) WidgetState.disabled,
      if (widget.selected) WidgetState.selected,
      if (hovered) WidgetState.hovered,
    };

    final bool alwaysLabels = widget.labelMode == OrionNavigationLabelMode.all;
    final bool expands = widget.labelMode == OrionNavigationLabelMode.selected;
    final bool labelVisible = alwaysLabels || (expands && shown > 0);
    final bool hasCustomSemantics = destination.semanticLabel != null;

    final (Widget? badgeContent, bool badgeIsDot) = _resolveBadgeContent();
    if (badgeContent != null) {
      _lastBadgeWasDot = badgeIsDot;
    }
    final bool anchorDot = badgeContent != null ? badgeIsDot : _lastBadgeWasDot;

    // Match the cut-out ring to the live surface behind this destination so it
    // stays seamless over both the bar surface and the active selection pill.
    final Color activeSlotSurface = Color.alphaBlend(
      Color.lerp(Colors.transparent, widget.selectColor, shown) ??
          Colors.transparent,
      widget.surfaceBase,
    );
    final Color badgeRing = widget.badgeStyle.ringColor ?? activeSlotSurface;

    final Widget badgeWidget = IgnorePointer(
      child: _NavigationBadge(
        badge: badgeContent,
        isDot: badgeIsDot,
        reduced: widget.reduced,
        fill:
            widget.badgeStyle.fill?.resolve(badgeStates) ??
            widget.scheme.primary,
        ink:
            widget.badgeStyle.ink?.resolve(badgeStates) ??
            widget.scheme.onPrimary,
        textStyle: widget.badgeStyle.textStyle ?? widget.labelStyle,
        height: widget.badgeStyle.height ?? 16,
        minWidth: widget.badgeStyle.minWidth ?? 16,
        dotSize: widget.badgeStyle.dotSize ?? 8,
        padding:
            widget.badgeStyle.padding ??
            const EdgeInsets.symmetric(horizontal: OrionSpacing.space4),
        ring: badgeRing,
        ringWidth: widget.badgeStyle.ringWidth ?? 1.33,
      ),
    );

    final Widget iconStack = ExcludeSemantics(
      excluding: hasCustomSemantics,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          _buildIcon(foreground),
          PositionedDirectional(
            top: anchorDot ? -2 : -6,
            start: anchorDot ? null : widget.iconSize * 0.54,
            end: anchorDot ? -3 : null,
            child: badgeWidget,
          ),
        ],
      ),
    );

    final Widget label = ExcludeSemantics(
      excluding: hasCustomSemantics,
      child: Text(
        destination.label,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.fade,
        textAlign: TextAlign.center,
        style: widget.labelStyle.copyWith(
          color: foreground,
          fontWeight: weight,
        ),
      ),
    );

    final Widget content;
    if (alwaysLabels) {
      content = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          iconStack,
          SizedBox(height: widget.iconLabelGap),
          label,
        ],
      );
    } else if (expands) {
      content = SizedBox(
        height: widget.iconSize,
        child: CustomMultiChildLayout(
          delegate: _ExpandingDestinationLayoutDelegate(
            shown: shown,
            labelScale: widget.labelScale,
            isDot: anchorDot,
            hasBadge: badgeContent != null,
            textDirection: Directionality.of(context),
            badgeGap: _OrionNavigationBarState._expandingBadgeGap,
          ),
          children: <Widget>[
            LayoutId(
              id: _ExpandingSlot.icon,
              child: ExcludeSemantics(
                excluding: hasCustomSemantics,
                child: _buildIcon(foreground),
              ),
            ),
            if (shown > 0)
              LayoutId(
                id: _ExpandingSlot.label,
                child: ClipRect(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: shown * widget.labelScale,
                    heightFactor: 1,
                    child: Opacity(
                      opacity: shown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          SizedBox(width: widget.iconLabelGap),
                          label,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            LayoutId(
              id: _ExpandingSlot.badge,
              child: ExcludeSemantics(
                excluding: hasCustomSemantics,
                child: badgeWidget,
              ),
            ),
          ],
        ),
      );
    } else {
      content = iconStack;
    }

    final Widget body = Padding(
      padding: widget.itemPadding,
      child: Transform.scale(scale: 0.98 + (0.02 * shown), child: content),
    );

    final Color? slotBackground;
    if (widget.pillColor != null) {
      final Color pillFill =
          Color.lerp(Colors.transparent, widget.pillColor, shown) ??
          Colors.transparent;
      slotBackground = hovered && shown < 0.5
          ? Color.alphaBlend(widget.hoverColor, pillFill)
          : pillFill;
    } else {
      slotBackground = hovered && !widget.selected ? widget.hoverColor : null;
    }

    // The expanding mode gives each slot its own pill, fading with the
    // selection factor; the other modes leave the pill to the bar and only
    // paint a subtle hover tint on unselected hovered slots.
    final Widget slot = slotBackground == null
        ? body
        : DecoratedBox(
            decoration: BoxDecoration(
              color: slotBackground,
              borderRadius: widget.pillRadius,
            ),
            child: body,
          );

    final String? effectiveTooltip =
        destination.tooltip ??
        (widget.labelMode == OrionNavigationLabelMode.none
            ? destination.label
            : null);

    Widget interactive = MouseRegion(
      onEnter: (_) => _setHovered(true),
      onExit: (_) => _setHovered(false),
      child: OrionPressable(
        onTap: widget.onTap,
        onLongPress: widget.onLongPress,
        pressedScale: orion.pressScale,
        springSpec: orion.pressSpring,
        releaseSpringSpec: orion.releaseSpring,
        hapticType: OrionHapticType.none,
        // The reference's tab bar fires no haptic on a long press, so the
        // pressable's impact default is silenced too.
        impactHapticType: OrionHapticType.none,
        child: slot,
      ),
    );

    if (effectiveTooltip != null && effectiveTooltip.isNotEmpty) {
      interactive = Tooltip(
        message: effectiveTooltip,
        excludeFromSemantics: true,
        triggerMode: widget.onLongPress != null
            ? TooltipTriggerMode.manual
            : TooltipTriggerMode.longPress,
        child: interactive,
      );
    }

    return Semantics(
      container: true,
      button: true,
      selected: widget.selected,
      enabled: widget.enabled,
      inMutuallyExclusiveGroup: true,
      // A destination with an explicit semanticLabel owns its spoken name;
      // otherwise a hidden label keeps its spoken name while a shown label
      // speaks directly through its Text child to avoid double announcements.
      label: hasCustomSemantics
          ? destination.semanticLabel
          : (labelVisible ? null : destination.label),
      child: interactive,
    );
  }
}

/// The destination badge: a chip or compact dot at the icon's top-right, ringed
/// in the live slot surface so it reads as cut out of the icon beneath it. It
/// scales in when it appears, keeps its shape mounted while it scales out, and
/// lands instantly under reduced motion.
class _NavigationBadge extends StatefulWidget {
  const _NavigationBadge({
    required this.badge,
    required this.isDot,
    required this.reduced,
    required this.fill,
    required this.ink,
    required this.textStyle,
    required this.height,
    required this.minWidth,
    required this.dotSize,
    required this.padding,
    required this.ring,
    required this.ringWidth,
  });

  final Widget? badge;
  final bool isDot;
  final bool reduced;
  final Color fill;
  final Color ink;
  final TextStyle textStyle;
  final double height;
  final double minWidth;
  final double dotSize;
  final EdgeInsetsGeometry padding;
  final Color ring;
  final double ringWidth;

  @override
  State<_NavigationBadge> createState() => _NavigationBadgeState();
}

class _NavigationBadgeState extends State<_NavigationBadge> {
  /// The last presented badge content, kept mounted while the chip scales out
  /// so a dismissal animates instead of vanishing.
  Widget? _last;
  bool _lastIsDot = false;

  @override
  void initState() {
    super.initState();
    _last = widget.badge;
    _lastIsDot = widget.isDot;
  }

  @override
  void didUpdateWidget(_NavigationBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.badge != null) {
      _last = widget.badge;
      _lastIsDot = widget.isDot;
    }
  }

  Widget _chip(Widget content, {required bool isDot}) {
    final Border? ringBorder = widget.ringWidth > 0
        ? Border.all(color: widget.ring, width: widget.ringWidth)
        : null;
    if (isDot) {
      return Container(
        width: widget.dotSize,
        height: widget.dotSize,
        decoration: BoxDecoration(
          color: widget.fill,
          shape: BoxShape.circle,
          border: ringBorder,
        ),
      );
    }
    return Container(
      constraints: BoxConstraints(
        minWidth: widget.minWidth,
        minHeight: widget.height,
      ),
      padding: widget.padding,
      decoration: BoxDecoration(
        color: widget.fill,
        borderRadius: BorderRadius.circular(OrionRadii.radiusPill),
        border: ringBorder,
      ),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: DefaultTextStyle(
          style: widget.textStyle.copyWith(color: widget.ink),
          child: content,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool present = widget.badge != null;
    final Widget? content = widget.badge ?? _last;
    final bool isDot = present ? widget.isDot : _lastIsDot;

    if (widget.reduced) {
      return present && content != null
          ? _chip(content, isDot: isDot)
          : const SizedBox.shrink();
    }
    final Widget chip = content == null
        ? const SizedBox.shrink()
        : _chip(content, isDot: isDot);
    // An implicit scale cannot animate a badge that is not there, so the
    // wrapper stays mounted and the chip rides the scale in and out. Exclude
    // departing badges from semantics immediately so screen readers never
    // announce a cleared badge mid-exit.
    return ExcludeSemantics(
      excluding: !present,
      child: AnimatedScale(
        scale: present ? 1 : 0,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        onEnd: () {
          if (!present && _last != null) {
            setState(() {
              _last = null;
              _lastIsDot = false;
            });
          }
        },
        child: chip,
      ),
    );
  }
}

enum _ExpandingSlot { icon, label, badge }

/// Lays out an expanding-mode destination (`OrionNavigationLabelMode.selected`)
/// so non-dot count badges anchor outward from the icon shoulder when collapsed
/// and glide cleanly into an inline trailing slot beside the label when
/// expanded—preventing overlap with either the icon or the revealed label.
class _ExpandingDestinationLayoutDelegate extends MultiChildLayoutDelegate {
  _ExpandingDestinationLayoutDelegate({
    required this.shown,
    required this.labelScale,
    required this.isDot,
    required this.hasBadge,
    required this.textDirection,
    required this.badgeGap,
  });

  final double shown;
  final double labelScale;
  final bool isDot;
  final bool hasBadge;
  final TextDirection textDirection;
  final double badgeGap;

  @override
  void performLayout(Size size) {
    final Size iconSize = layoutChild(
      _ExpandingSlot.icon,
      BoxConstraints.loose(size),
    );
    final Size badgeSize = layoutChild(
      _ExpandingSlot.badge,
      const BoxConstraints(),
    );

    final bool inlineBadge = !isDot && hasBadge;
    final double inlineAdd = inlineBadge
        ? (badgeGap + badgeSize.width) * shown * labelScale
        : 0.0;

    Size labelSize = Size.zero;
    if (hasChild(_ExpandingSlot.label)) {
      labelSize = layoutChild(
        _ExpandingSlot.label,
        BoxConstraints(maxHeight: size.height),
      );
    }

    final double groupWidth = iconSize.width + labelSize.width + inlineAdd;
    final double startX = (size.width - groupWidth) / 2;
    final double iconY = (size.height - iconSize.height) / 2;

    void place(Object id, double logicalX, double y, Size childSize) {
      final double dx = textDirection == TextDirection.rtl
          ? size.width - logicalX - childSize.width
          : logicalX;
      positionChild(id, Offset(dx, y));
    }

    place(_ExpandingSlot.icon, startX, iconY, iconSize);
    if (hasChild(_ExpandingSlot.label)) {
      place(
        _ExpandingSlot.label,
        startX + iconSize.width,
        (size.height - labelSize.height) / 2,
        labelSize,
      );
    }

    if (isDot) {
      place(
        _ExpandingSlot.badge,
        startX + iconSize.width - badgeSize.width + 3.0,
        iconY - 2.0,
        badgeSize,
      );
    } else {
      final double collapsedX = startX + iconSize.width * 0.54;
      final double collapsedY = iconY - 6.0;
      final double expandedX =
          startX + iconSize.width + labelSize.width + badgeGap;
      final double expandedY = (size.height - badgeSize.height) / 2;
      place(
        _ExpandingSlot.badge,
        lerpDouble(collapsedX, expandedX, shown) ?? collapsedX,
        lerpDouble(collapsedY, expandedY, shown) ?? collapsedY,
        badgeSize,
      );
    }
  }

  @override
  bool shouldRelayout(_ExpandingDestinationLayoutDelegate oldDelegate) {
    return shown != oldDelegate.shown ||
        labelScale != oldDelegate.labelScale ||
        isDot != oldDelegate.isDot ||
        hasBadge != oldDelegate.hasBadge ||
        textDirection != oldDelegate.textDirection ||
        badgeGap != oldDelegate.badgeGap;
  }
}

part of 'orion_dropdown.dart';

List<Widget> _buildGroupedItems<T>({
  required BuildContext context,
  required List<OrionDropdownOption<T>> options,
  required List<int> rowIndices,
  required bool isMulti,
  required bool isLoading,
  required String emptyText,
  required Widget? emptyState,
  required OrionDropdownStyle style,
  required OrionDropdownOptionBuilder<T>? optionBuilder,
  required bool Function(T value) isSelected,
  required Key Function(int visiblePosition)? rowKeyFor,
  required ValueChanged<int> onSelect,
  required ValueChanged<int>? onHover,
}) {
  final ColorScheme scheme = Theme.of(context).colorScheme;

  if (rowIndices.isEmpty) {
    if (isLoading) {
      return <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 20.0),
          child: Center(
            child: SizedBox.square(
              dimension: 20.0,
              child: CircularProgressIndicator(
                strokeWidth: 2.0,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ];
    }
    return <Widget>[
      emptyState ??
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 12.0,
              vertical: 16.0,
            ),
            child: Text(
              emptyText,
              textAlign: TextAlign.center,
              style: (style.rowTitleStyle ?? const TextStyle()).copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
    ];
  }

  final List<Widget> widgets = <Widget>[];
  String? currentGroup;
  for (int i = 0; i < rowIndices.length; i++) {
    final int optionIndex = rowIndices[i];
    final OrionDropdownOption<T> option = options[optionIndex];
    final String? group = option.group;
    bool addedHeader = false;
    if (group != null && group.isNotEmpty && group != currentGroup) {
      currentGroup = group;
      addedHeader = true;
      widgets.add(
        Padding(
          padding: EdgeInsets.fromLTRB(12.0, i == 0 ? 4.0 : 12.0, 12.0, 4.0),
          child: Text(
            group,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style:
                style.groupHeaderStyle ??
                (Theme.of(context).textTheme.labelSmall ??
                        const TextStyle(fontSize: 11.0))
                    .copyWith(
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.4,
                      color: scheme.onSurfaceVariant,
                    ),
          ),
        ),
      );
    }
    if (widgets.isNotEmpty && !addedHeader) {
      widgets.add(const SizedBox(height: 2.0));
    }
    widgets.add(
      _OrionDropdownRow<T>(
        key: rowKeyFor?.call(i),
        option: option,
        style: style,
        isMulti: isMulti,
        isSelected: isSelected(option.value),
        optionBuilder: optionBuilder,
        onSelect: () => onSelect(optionIndex),
        onHover: onHover == null ? null : () => onHover(optionIndex),
      ),
    );
  }
  return widgets;
}

class _OrionDropdownPanel<T> extends StatefulWidget {
  const _OrionDropdownPanel({
    super.key,
    required this.options,
    required this.rowIndices,
    required this.activeIndex,
    required this.showActiveHighlight,
    required this.isMulti,
    required this.isLoading,
    required this.emptyText,
    required this.emptyState,
    required this.style,
    required this.isSelected,
    required this.optionBuilder,
    required this.highlightDriver,
    required this.scrollController,
    required this.onSelect,
    required this.onHover,
    required this.onHoverExit,
  });

  final List<OrionDropdownOption<T>> options;
  final List<int> rowIndices;
  final int? activeIndex;
  final bool showActiveHighlight;
  final bool isMulti;
  final bool isLoading;
  final String emptyText;
  final Widget? emptyState;
  final OrionDropdownStyle style;
  final bool Function(T value) isSelected;
  final OrionDropdownOptionBuilder<T>? optionBuilder;
  final OrionSpringDriver highlightDriver;
  final ScrollController scrollController;
  final ValueChanged<int> onSelect;
  final ValueChanged<int> onHover;
  final VoidCallback onHoverExit;

  @override
  State<_OrionDropdownPanel<T>> createState() => _OrionDropdownPanelState<T>();
}

class _OrionDropdownPanelState<T> extends State<_OrionDropdownPanel<T>> {
  final List<GlobalKey> _rowKeys = <GlobalKey>[];
  final GlobalKey _gliderHostKey = GlobalKey();
  List<Rect> _rowRects = const <Rect>[];
  bool _measureScheduled = false;
  bool _needsMeasure = true;

  @override
  void didUpdateWidget(covariant _OrionDropdownPanel<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_sameIndices(oldWidget.rowIndices, widget.rowIndices) ||
        !identical(oldWidget.options, widget.options)) {
      _rowRects = const <Rect>[];
      _needsMeasure = true;
    }
  }

  bool _sameIndices(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  /// Jumps the smallest scroll that brings [index] fully into view.
  void ensureRowVisible(int? index) {
    if (index == null ||
        !widget.scrollController.hasClients ||
        index < 0 ||
        index >= _rowRects.length) {
      return;
    }
    final ScrollPosition position = widget.scrollController.position;
    final Rect rect = _rowRects[index];
    final double viewportTop = position.pixels;
    final double viewportBottom = viewportTop + position.viewportDimension;
    double target = position.pixels;
    if (rect.top < viewportTop) {
      target = rect.top;
    } else if (rect.bottom > viewportBottom) {
      target = rect.bottom - position.viewportDimension;
    }
    final double clamped = target.clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if (clamped != position.pixels) {
      position.jumpTo(clamped);
    }
  }

  bool _sameRects(List<Rect> a, List<Rect> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  void _scheduleMeasure() {
    if (!_needsMeasure || _measureScheduled) return;
    _measureScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _measureScheduled = false;
      if (!mounted) return;
      final RenderBox? host =
          _gliderHostKey.currentContext?.findRenderObject() as RenderBox?;
      if (host == null) return;
      final List<Rect> rects = <Rect>[];
      final int count = widget.rowIndices.length;
      for (int i = 0; i < count && i < _rowKeys.length; i++) {
        final GlobalKey key = _rowKeys[i];
        final RenderBox? box =
            key.currentContext?.findRenderObject() as RenderBox?;
        if (box == null || !box.attached) return;
        rects.add(box.localToGlobal(Offset.zero, ancestor: host) & box.size);
      }
      _needsMeasure = false;
      final bool wasEmpty = _rowRects.isEmpty;
      if (rects.isEmpty || _sameRects(rects, _rowRects)) return;
      setState(() => _rowRects = rects);
      if (wasEmpty) {
        ensureRowVisible(widget.highlightDriver.target.round());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<int> indices = widget.rowIndices;
    final int count = indices.length;
    while (_rowKeys.length < count) {
      _rowKeys.add(GlobalKey());
    }
    while (_rowKeys.length > count) {
      _rowKeys.removeLast();
    }

    final List<Widget> rows = _buildGroupedItems<T>(
      context: context,
      options: widget.options,
      rowIndices: indices,
      isMulti: widget.isMulti,
      isLoading: widget.isLoading,
      emptyText: widget.emptyText,
      emptyState: widget.emptyState,
      style: widget.style,
      optionBuilder: widget.optionBuilder,
      isSelected: widget.isSelected,
      rowKeyFor: (int visiblePosition) => _rowKeys[visiblePosition],
      onSelect: widget.onSelect,
      onHover: widget.onHover,
    );

    _scheduleMeasure();

    final EdgeInsets panelPadding =
        (widget.style.panelPadding ?? const EdgeInsets.all(8.0)).resolve(
          Directionality.of(context),
        );

    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: MouseRegion(
        onExit: (_) => widget.onHoverExit(),
        child: SingleChildScrollView(
          controller: widget.scrollController,
          physics: const BouncingScrollPhysics(),
          child: CustomPaint(
            key: _gliderHostKey,
            painter: _OrionDropdownGliderPainter(
              driver: widget.highlightDriver,
              rects: _rowRects,
              activeIndex: widget.showActiveHighlight
                  ? widget.activeIndex
                  : null,
              color: widget.style.activeRowColor ?? Colors.transparent,
              radius:
                  widget.style.activeRowRadius ??
                  BorderRadius.circular(OrionRadii.radius8),
            ),
            child: Padding(
              padding: panelPadding,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: rows,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OrionDropdownRow<T> extends StatefulWidget {
  const _OrionDropdownRow({
    super.key,
    required this.option,
    required this.style,
    required this.isMulti,
    required this.isSelected,
    required this.optionBuilder,
    required this.onSelect,
    required this.onHover,
  });

  final OrionDropdownOption<T> option;
  final OrionDropdownStyle style;
  final bool isMulti;
  final bool isSelected;
  final OrionDropdownOptionBuilder<T>? optionBuilder;
  final VoidCallback onSelect;
  final VoidCallback? onHover;

  @override
  State<_OrionDropdownRow<T>> createState() => _OrionDropdownRowState<T>();
}

class _OrionDropdownRowState<T> extends State<_OrionDropdownRow<T>> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final OrionDropdownOption<T> option = widget.option;
    final OrionDropdownStyle style = widget.style;
    final bool enabled = option.enabled;
    final bool isSelected = widget.isSelected;
    final double iconSize = style.iconSize ?? 18.0;
    final BorderRadius rowRadius =
        style.activeRowRadius ?? BorderRadius.circular(OrionRadii.radius8);

    final Color titleColor = !enabled
        ? scheme.onSurface.withValues(alpha: 0.38)
        : (isSelected
              ? (style.selectedLabelColor ?? scheme.onSurface)
              : (style.labelColor ?? scheme.onSurface));
    final Color descriptionColor = !enabled
        ? scheme.onSurface.withValues(alpha: 0.38)
        : (style.descriptionColor ?? scheme.onSurfaceVariant);

    final Color? rowBackground;
    if (_pressed && enabled) {
      rowBackground = scheme.onSurface.withValues(alpha: 0.08);
    } else if (!widget.isMulti && isSelected && enabled) {
      rowBackground =
          style.selectedRowColor ?? scheme.primary.withValues(alpha: 0.07);
    } else {
      rowBackground = null;
    }

    final Widget body = widget.optionBuilder != null
        ? widget.optionBuilder!(context, option, isSelected)
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                option.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: (style.rowTitleStyle ?? const TextStyle()).copyWith(
                  color: titleColor,
                  fontWeight: isSelected ? FontWeight.w600 : null,
                ),
              ),
              if (option.description != null) ...<Widget>[
                const SizedBox(height: 2.0),
                Text(
                  option.description!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: (style.rowDescriptionStyle ?? const TextStyle())
                      .copyWith(color: descriptionColor),
                ),
              ],
            ],
          );

    final Widget content = DecoratedBox(
      decoration: BoxDecoration(color: rowBackground, borderRadius: rowRadius),
      child: Container(
        constraints: BoxConstraints(minHeight: style.rowMinHeight ?? 44.0),
        alignment: AlignmentDirectional.centerStart,
        child: Padding(
          padding:
              (style.rowPadding ??
                      const EdgeInsets.symmetric(
                        horizontal: 12.0,
                        vertical: 8.0,
                      ))
                  .resolve(Directionality.of(context)),
          child: Row(
            children: <Widget>[
              if (widget.isMulti) ...<Widget>[
                ExcludeSemantics(
                  child: _DropdownCheckBoxIndicator(
                    selected: isSelected,
                    enabled: enabled,
                    accentColor: style.checkColor ?? scheme.primary,
                  ),
                ),
                const SizedBox(width: 10.0),
              ],
              if (option.leading != null) ...<Widget>[
                IconTheme.merge(
                  data: IconThemeData(color: titleColor, size: iconSize),
                  child: option.leading!,
                ),
                const SizedBox(width: 12.0),
              ],
              Expanded(child: body),
              if (option.trailing != null) ...<Widget>[
                const SizedBox(width: 8.0),
                IconTheme.merge(
                  data: IconThemeData(color: descriptionColor, size: iconSize),
                  child: option.trailing!,
                ),
              ],
              if (!widget.isMulti && isSelected) ...<Widget>[
                const SizedBox(width: 8.0),
                Icon(
                  Icons.check_rounded,
                  size: iconSize,
                  color: style.checkColor ?? scheme.primary,
                ),
              ],
            ],
          ),
        ),
      ),
    );

    return Semantics(
      container: true,
      button: true,
      selected: isSelected,
      enabled: enabled,
      inMutuallyExclusiveGroup: !widget.isMulti,
      child: MouseRegion(
        onEnter: enabled && widget.onHover != null
            ? (PointerEnterEvent _) => widget.onHover!()
            : null,
        child: OrionPressable(
          pressedScale: style.pressScale ?? 0.99,
          springSpec: style.pressSpring ?? OrionSpringSpec.snappy,
          releaseSpringSpec: style.releaseSpring,
          hapticType: OrionHapticType.none,
          onPressedChanged: enabled
              ? (bool p) {
                  if (_pressed != p) setState(() => _pressed = p);
                }
              : null,
          onTap: enabled ? widget.onSelect : null,
          child: content,
        ),
      ),
    );
  }
}

/// Compact 18x18 visual checkbox indicator aligned with `OrionCheckbox` for
/// multi-select rows (the parent row already provides the >= 44 pt hit target).
class _DropdownCheckBoxIndicator extends StatelessWidget {
  const _DropdownCheckBoxIndicator({
    required this.selected,
    required this.enabled,
    required this.accentColor,
  });

  final bool selected;
  final bool enabled;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isDark = scheme.brightness == Brightness.dark;
    final bool reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final Color fillColor = !enabled
        ? scheme.onSurface.withValues(alpha: 0.12)
        : (selected
              ? accentColor
              : (isDark
                    ? OrionColors.darkInputFill(scheme)
                    : Colors.transparent));
    final Color borderColor = !enabled
        ? scheme.onSurface.withValues(alpha: 0.24)
        : (selected ? accentColor : scheme.outline);

    return AnimatedContainer(
      duration: reduced ? Duration.zero : const Duration(milliseconds: 140),
      curve: Curves.easeOutCubic,
      width: 18.0,
      height: 18.0,
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: BorderRadius.circular(OrionRadii.radius4),
        border: Border.all(color: borderColor, width: 1.5),
      ),
      child: AnimatedScale(
        duration: reduced ? Duration.zero : const Duration(milliseconds: 140),
        curve: Curves.easeOutBack,
        scale: selected ? 1.0 : 0.0,
        child: Icon(
          Icons.check_rounded,
          size: 13.0,
          color: enabled
              ? scheme.onPrimary
              : scheme.onSurface.withValues(alpha: 0.38),
        ),
      ),
    );
  }
}

/// Paints the gliding highlight behind the rows, in list-content coordinates so
/// scrolling translates it rigidly and only an active-index change retargets
/// the spring.
class _OrionDropdownGliderPainter extends CustomPainter {
  _OrionDropdownGliderPainter({
    required this.driver,
    required this.rects,
    required this.activeIndex,
    required this.color,
    required this.radius,
  }) : super(repaint: driver);

  final Animation<double> driver;
  final List<Rect> rects;
  final int? activeIndex;
  final Color color;
  final BorderRadius radius;

  @override
  void paint(Canvas canvas, Size size) {
    if (activeIndex == null || rects.isEmpty || color.a == 0) return;
    final double position = driver.value.clamp(
      0.0,
      (rects.length - 1).toDouble(),
    );
    final int base = position.floor();
    final int next = math.min(rects.length - 1, base + 1);
    final double t = position - base;
    final Rect rect = Rect.lerp(rects[base], rects[next], t)!;
    canvas.drawRRect(radius.toRRect(rect), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_OrionDropdownGliderPainter oldDelegate) =>
      oldDelegate.rects != rects ||
      oldDelegate.activeIndex != activeIndex ||
      oldDelegate.color != color ||
      oldDelegate.radius != radius;
}

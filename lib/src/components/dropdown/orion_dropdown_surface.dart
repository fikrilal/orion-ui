part of 'orion_dropdown.dart';

extension _OrionDropdownSurfaceBuilder<T> on OrionDropdownState<T> {
  Widget _buildFace(
    BuildContext context,
    OrionDropdownStyle style,
    ColorScheme scheme, {
    required bool enabled,
    required bool hasError,
    required List<OrionDropdownOption<T>> selected,
    required String? singleLabel,
    required Widget? singleLeading,
  }) {
    final Set<WidgetState> restingStates = <WidgetState>{
      if (!enabled) WidgetState.disabled,
      if (hasError) WidgetState.error,
    };
    final Set<WidgetState> focusedStates = <WidgetState>{
      WidgetState.focused,
      ...restingStates,
    };
    final Color baseFill =
        style.fillColor?.resolve(restingStates) ?? scheme.surface;
    final Color? hoverOverlay = style.hoverFillColor;
    final Color fill = _hovered && enabled && hoverOverlay != null
        ? Color.alphaBlend(hoverOverlay, baseFill)
        : baseFill;
    final Color borderRest =
        style.borderColor?.resolve(restingStates) ?? scheme.outline;
    final Color borderFocused =
        style.borderColor?.resolve(focusedStates) ?? scheme.primary;
    final double borderWidth = style.borderWidth ?? 1.0;
    final Color textColor =
        style.textColor?.resolve(restingStates) ?? scheme.onSurface;
    final Color hintColor =
        style.hintColor?.resolve(restingStates) ?? scheme.onSurfaceVariant;
    final TextStyle textStyle = style.textStyle ?? const TextStyle();
    final EdgeInsets padding =
        (style.padding ?? const EdgeInsets.symmetric(horizontal: 12.0)).resolve(
          Directionality.of(context),
        );
    final bool underline = widget.variant == OrionDropdownVariant.underline;
    final bool hasValue = widget._isMulti
        ? selected.isNotEmpty
        : singleLabel != null;

    final bool searchMark =
        widget.searchable &&
        widget.prefix == null &&
        (!hasValue || widget._isMulti);
    final Widget? effectiveLeading =
        widget.prefix ??
        (searchMark
            ? const Icon(Icons.search_rounded)
            : (!widget._isMulti && hasValue ? singleLeading : null));

    final Widget valueArea;
    if (widget.selectedBuilder != null && hasValue) {
      valueArea = widget.selectedBuilder!(context, selected);
    } else if (widget._isMulti && selected.isNotEmpty) {
      valueArea = _buildMultiValueTags(
        context,
        scheme: scheme,
        selected: selected,
        enabled: enabled,
      );
    } else {
      valueArea = Text(
        singleLabel ?? widget.placeholder ?? '',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: textStyle.copyWith(color: hasValue ? textColor : hintColor),
      );
    }

    final double iconSize = style.iconSize ?? 18.0;

    final Widget content = Padding(
      padding: EdgeInsets.only(
        left: padding.left,
        right: padding.right,
        top: widget._isMulti && selected.isNotEmpty ? 6.0 : padding.top,
        bottom: widget._isMulti && selected.isNotEmpty ? 6.0 : padding.bottom,
      ),
      child: Row(
        children: <Widget>[
          if (effectiveLeading != null) ...<Widget>[
            IconTheme.merge(
              data: IconThemeData(
                color: searchMark || !hasValue ? hintColor : textColor,
                size: iconSize,
              ),
              child: effectiveLeading,
            ),
            const SizedBox(width: 8.0),
          ],
          Expanded(child: valueArea),
          const SizedBox(width: 8.0),
          if (widget.isLoading)
            SizedBox.square(
              dimension: 16.0,
              child: CircularProgressIndicator(
                strokeWidth: 2.0,
                color: scheme.onSurfaceVariant,
              ),
            )
          else
            AnimatedBuilder(
              animation: _openDriver,
              child: Icon(
                Icons.keyboard_arrow_down_rounded,
                size: iconSize,
                color: enabled
                    ? (style.chevronColor ?? scheme.onSurfaceVariant)
                    : hintColor,
              ),
              builder: (BuildContext context, Widget? child) =>
                  Transform.rotate(
                    angle: math.pi * _openDriver.value.clamp(0.0, 1.0),
                    child: child,
                  ),
            ),
        ],
      ),
    );

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: style.height ?? 48.0),
      child: AnimatedBuilder(
        animation: _faceFocusDriver,
        child: content,
        builder: (BuildContext context, Widget? child) {
          final double progress = _faceFocusDriver.value.clamp(0.0, 1.0);
          final Color borderColor = Color.lerp(
            borderRest,
            borderFocused,
            progress,
          )!;
          final double width = borderWidth <= 0
              ? 0.0
              : borderWidth + 0.5 * progress;
          final BorderRadius radius =
              style.radius ?? BorderRadius.circular(OrionRadii.radius8);

          return DecoratedBox(
            decoration: BoxDecoration(
              color: fill,
              borderRadius: radius,
              border: width <= 0
                  ? null
                  : (underline
                        ? Border(
                            bottom: BorderSide(
                              color: borderColor,
                              width: width,
                            ),
                          )
                        : Border.all(color: borderColor, width: width)),
            ),
            child: child,
          );
        },
      ),
    );
  }

  Widget _buildMultiValueTags(
    BuildContext context, {
    required ColorScheme scheme,
    required List<OrionDropdownOption<T>> selected,
    required bool enabled,
  }) {
    final int maxTags = math.max(1, widget.maxVisibleTags);
    final List<OrionDropdownOption<T>> visible = selected
        .take(maxTags)
        .toList();
    final int overflow = selected.length - visible.length;
    final TextStyle tagStyle =
        (Theme.of(context).textTheme.labelSmall ??
                const TextStyle(fontSize: 12.0))
            .copyWith(
              fontWeight: FontWeight.w500,
              color: enabled
                  ? scheme.onSecondary
                  : scheme.onSurface.withValues(alpha: 0.38),
            );

    return Wrap(
      spacing: 6.0,
      runSpacing: 6.0,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        for (final OrionDropdownOption<T> option in visible)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 3.0),
            decoration: BoxDecoration(
              color: scheme.secondary,
              borderRadius: BorderRadius.circular(OrionRadii.radius6),
              border: Border.all(color: scheme.outlineVariant, width: 1.0),
            ),
            child: Text(
              option.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tagStyle,
            ),
          ),
        if (overflow > 0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7.0, vertical: 3.0),
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(OrionRadii.radius6),
            ),
            child: Text(
              '+$overflow',
              style: tagStyle.copyWith(
                fontWeight: FontWeight.w600,
                color: scheme.primary,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildOverlay(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final OrionDropdownStyle style = _resolveStyle(theme);
    final MediaQueryData mq = MediaQuery.of(context);
    final Rect? measuredTrigger = _measureTriggerRect() ?? _lastTriggerRect;
    final Rect triggerRect = measuredTrigger ?? Rect.zero;
    final double panelWidth = _resolvePanelWidth(context, triggerRect);
    final double gap = style.panelGap ?? 6.0;
    final double topInset = mq.padding.top + 12.0;
    final double bottomInset =
        math.max(mq.padding.bottom, _effectiveKeyboardBottom(context, mq)) +
        12.0;
    final EdgeInsets viewportPadding = EdgeInsets.fromLTRB(
      12.0,
      topInset,
      12.0,
      bottomInset,
    );

    final Size viewportSize = _overlayViewportSize(context);
    final double spaceBelow = math.max(
      0.0,
      viewportSize.height - bottomInset - triggerRect.bottom - gap,
    );
    final double spaceAbove = math.max(0.0, triggerRect.top - topInset - gap);
    final double maxAvailable = widget.autoFlip
        ? math.max(spaceBelow, spaceAbove)
        : (_panelIsAbove ? spaceAbove : spaceBelow);
    final double effectivePanelMaxHeight = math.min(
      style.panelMaxHeight ?? 320.0,
      math.max(120.0, maxAvailable),
    );

    final Widget panel = SizedBox(
      width: panelWidth,
      child: _buildPanelSurface(
        context,
        style,
        ConstrainedBox(
          constraints: BoxConstraints(maxHeight: effectivePanelMaxHeight),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (widget.searchable)
                _DropdownSearchHeader(
                  controller: _queryController,
                  focusNode: _queryFocus,
                  placeholder: widget.searchPlaceholder,
                  hasQuery: _query.isNotEmpty,
                  onChanged: _onQueryChanged,
                  onClear: _clearQuery,
                ),
              Flexible(
                child: _OrionDropdownPanel<T>(
                  key: _panelStateKey,
                  options: widget.options,
                  rowIndices: _visibleIndices(),
                  activeIndex: _activeIndex,
                  showActiveHighlight: _showActiveHighlight,
                  isMulti: widget._isMulti,
                  isLoading: widget.isLoading,
                  emptyText: widget.emptyText,
                  emptyState: widget.emptyState,
                  style: style,
                  isSelected: _isValueSelected,
                  optionBuilder: widget.optionBuilder,
                  highlightDriver: _highlightDriver,
                  scrollController: _panelScrollController,
                  onSelect: _commitOrToggle,
                  onHover: (int idx) => _setActive(idx, showHighlight: true),
                  onHoverExit: _clearHoverHighlight,
                ),
              ),
              if (widget._isMulti)
                _DropdownMultiFooter(
                  selectedCount: _liveMultiValues.length,
                  compact: true,
                  showClear: widget.clearable,
                  onClear: _liveMultiValues.isNotEmpty ? _clearAll : null,
                  onDone: () => hide(restoreFocus: true),
                )
              else if (widget.clearable && widget.value != null)
                _DropdownSingleClearFooter(
                  compact: true,
                  onClear: _clearSingle,
                ),
            ],
          ),
        ),
      ),
    );

    return Focus(
      focusNode: _panelFocusNode,
      onKeyEvent: _onPanelKey,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (bool didPop, Object? result) {
          if (!didPop) hide();
        },
        child: Stack(
          children: <Widget>[
            Positioned.fill(
              child: IgnorePointer(
                ignoring: _isClosing,
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  excludeFromSemantics: true,
                  onTap: () => hide(),
                  onPanStart: widget.dismissOnScroll
                      ? (DragStartDetails _) => hide()
                      : null,
                ),
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                ignoring: _isClosing,
                child: CustomSingleChildLayout(
                  delegate: OrionPopoverLayoutDelegate(
                    triggerRect: triggerRect,
                    viewportPadding: viewportPadding,
                    preferredPlacement: _effectivePlacement(context),
                    gap: gap,
                    autoFlip: widget.autoFlip,
                    showArrow: false,
                    arrowSize: Size.zero,
                    onLayoutResolved: (OrionPopoverResolvedLayout layout) {
                      _resolvedLayout = layout;
                    },
                  ),
                  child: AnimatedBuilder(
                    animation: _openDriver,
                    child: panel,
                    builder: (BuildContext context, Widget? child) {
                      final double progress = _openDriver.value.clamp(0.0, 1.0);
                      final double scale = 0.94 + (0.06 * progress);
                      final double opacity = _isClosing
                          ? progress
                          : (progress * 2.0).clamp(0.0, 1.0);
                      final Alignment origin =
                          _resolvedLayout?.transformOrigin ??
                          (_panelIsAbove
                              ? Alignment.bottomCenter
                              : Alignment.topCenter);
                      final double translateY =
                          (1.0 - progress) * (_panelIsAbove ? 6.0 : -6.0);

                      final Widget contentWidget = opacity < 1.0
                          ? Opacity(opacity: opacity, child: child)
                          : child!;

                      return Transform.translate(
                        offset: Offset(0, translateY),
                        child: Transform.scale(
                          scale: scale,
                          alignment: origin,
                          child: contentWidget,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPanelSurface(
    BuildContext context,
    OrionDropdownStyle style,
    Widget content,
  ) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final BorderRadius radius =
        style.panelBorderRadius ?? BorderRadius.circular(OrionRadii.radius12);
    final double panelBorderWidth = style.panelBorderWidth ?? 1.0;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {},
      child: DecoratedBox(
        key: _panelSurfaceKey,
        decoration: BoxDecoration(
          color: style.panelColor ?? scheme.surfaceContainer,
          borderRadius: radius,
          boxShadow: style.panelShadow ?? OrionThemeData.defaultShadow,
        ),
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: radius,
            border: panelBorderWidth <= 0
                ? null
                : Border.all(
                    color: style.panelBorderColor ?? scheme.outlineVariant,
                    width: panelBorderWidth,
                  ),
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: Material(type: MaterialType.transparency, child: content),
          ),
        ),
      ),
    );
  }
}

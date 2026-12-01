part of 'orion_calendar.dart';

extension _OrionCalendarViews on _OrionCalendarState {
  Widget _buildMonthPicker({
    required ThemeData theme,
    required ColorScheme scheme,
    required MaterialLocalizations localizations,
    required double totalHeight,
  }) {
    const List<String> shortMonths = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final DateTime now = DateTime.now();

    return SizedBox(
      height: totalHeight,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: OrionSpacing.space8,
          crossAxisSpacing: OrionSpacing.space8,
          childAspectRatio: 2.1,
        ),
        itemCount: 12,
        itemBuilder: (BuildContext context, int index) {
          final int month = index + 1;
          final bool allowed = _isMonthAllowed(_pickerYear, month);
          final bool isSelected =
              _destination.year == _pickerYear && _destination.month == month;
          final bool isCurrent = now.year == _pickerYear && now.month == month;

          return OrionPressable(
            key: ValueKey<String>('orion_calendar_month_$month'),
            onTap: allowed
                ? () {
                    OrionHaptics.trigger(OrionHapticType.selectionClick);
                    final DateTime target = _clampMonth(
                      DateTime(_pickerYear, month),
                    );
                    _updateState(() {
                      _shown = target;
                      _incoming = null;
                      _view = _CalendarView.days;
                    });
                    _monthDriver.jumpTo(0);
                  }
                : null,
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected
                    ? scheme.primary
                    : scheme.surfaceContainerHighest.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(OrionRadii.radius12),
                border: isCurrent && !isSelected
                    ? Border.all(color: scheme.primary, width: 1.5)
                    : null,
              ),
              child: Text(
                shortMonths[index],
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: isSelected || isCurrent
                      ? FontWeight.w700
                      : FontWeight.w500,
                  color: !allowed
                      ? scheme.onSurface.withValues(alpha: 0.30)
                      : isSelected
                      ? scheme.onPrimary
                      : scheme.onSurface,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildYearPicker({
    required ThemeData theme,
    required ColorScheme scheme,
    required double totalHeight,
  }) {
    final int currentYear = DateTime.now().year;

    return SizedBox(
      height: totalHeight,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: OrionSpacing.space8,
          crossAxisSpacing: OrionSpacing.space8,
          childAspectRatio: 2.1,
        ),
        itemCount: 12,
        itemBuilder: (BuildContext context, int index) {
          final int year = _yearPageStart + index;
          final bool allowed = _isYearAllowed(year);
          final bool isSelected = _pickerYear == year;
          final bool isCurrent = currentYear == year;

          return OrionPressable(
            key: ValueKey<String>('orion_calendar_year_$year'),
            onTap: allowed
                ? () {
                    OrionHaptics.trigger(OrionHapticType.selectionClick);
                    _updateState(() {
                      _pickerYear = year;
                      _view = _CalendarView.months;
                    });
                  }
                : null,
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected
                    ? scheme.primary
                    : scheme.surfaceContainerHighest.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(OrionRadii.radius12),
                border: isCurrent && !isSelected
                    ? Border.all(color: scheme.primary, width: 1.5)
                    : null,
              ),
              child: Text(
                '$year',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: isSelected || isCurrent
                      ? FontWeight.w700
                      : FontWeight.w500,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                  color: !allowed
                      ? scheme.onSurface.withValues(alpha: 0.30)
                      : isSelected
                      ? scheme.onPrimary
                      : scheme.onSurface,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _slide({
    required Widget child,
    required double dx,
    required double opacity,
  }) {
    return IgnorePointer(
      ignoring: _incoming != null,
      child: Opacity(
        opacity: opacity,
        child: Transform.translate(offset: Offset(dx, 0), child: child),
      ),
    );
  }

  Widget _monthGrid({
    required DateTime month,
    required ColorScheme scheme,
    required ThemeData theme,
    required double dayExtent,
    required double selectedExtent,
    required double dotSize,
    required double ringWidth,
    required Color rangeFill,
    required Color rangeText,
    required bool strikethroughDisabled,
    required MaterialLocalizations localizations,
  }) {
    final List<DateTime?> cells = _cells(month);
    final DateTime today = _civil(DateTime.now());
    final DateTime? selected = widget.mode == OrionCalendarSelectionMode.single
        ? (widget.value == null ? null : _civil(widget.value!))
        : null;
    final DateTime? rangeStart = _effectiveRangeStart;
    final DateTime? rangeEnd = _effectiveRangeEnd;
    final TextStyle dayStyle =
        theme.textTheme.bodyMedium ?? const TextStyle(fontSize: 14);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;

    return Column(
      children: <Widget>[
        for (var row = 0; row < 6; row++)
          Row(
            key: orionCalendarRowKey(month, row),
            children: <Widget>[
              for (var column = 0; column < DateTime.daysPerWeek; column++)
                Expanded(
                  child: _day(
                    day: cells[row * DateTime.daysPerWeek + column],
                    column: column,
                    rtl: rtl,
                    today: today,
                    selected: selected,
                    rangeStart: rangeStart,
                    rangeEnd: rangeEnd,
                    dayExtent: dayExtent,
                    selectedExtent: selectedExtent,
                    dotSize: dotSize,
                    ringWidth: ringWidth,
                    rangeFill: rangeFill,
                    rangeText: rangeText,
                    strikethroughDisabled: strikethroughDisabled,
                    scheme: scheme,
                    dayStyle: dayStyle,
                    localizations: localizations,
                  ),
                ),
            ],
          ),
      ],
    );
  }

  Widget _day({
    required DateTime? day,
    required int column,
    required bool rtl,
    required DateTime today,
    required DateTime? selected,
    required DateTime? rangeStart,
    required DateTime? rangeEnd,
    required double dayExtent,
    required double selectedExtent,
    required double dotSize,
    required double ringWidth,
    required Color rangeFill,
    required Color rangeText,
    required bool strikethroughDisabled,
    required ColorScheme scheme,
    required TextStyle dayStyle,
    required MaterialLocalizations localizations,
  }) {
    if (day == null) {
      return SizedBox(height: dayExtent);
    }

    final bool isSingleSelected = _sameDay(day, selected);
    final bool isRangeStart = _sameDay(day, rangeStart);
    final bool isRangeEnd = _sameDay(day, rangeEnd);
    final bool hasCompletedRange =
        rangeStart != null &&
        rangeEnd != null &&
        !_sameDay(rangeStart, rangeEnd);
    final bool isInRangeMiddle =
        hasCompletedRange && day.isAfter(rangeStart) && day.isBefore(rangeEnd);
    final bool isEndpoint = isSingleSelected || isRangeStart || isRangeEnd;

    final bool isToday = _sameDay(day, today);
    final bool canSelect = _canSelect(day);
    final bool focused =
        _gridFocused && _cursor != null && _sameDay(day, _cursor);

    final Color textColor = isEndpoint
        ? scheme.onPrimary
        : !canSelect
        ? scheme.onSurface.withValues(alpha: 0.30)
        : isInRangeMiddle
        ? rangeText
        : isToday
        ? scheme.primary
        : scheme.onSurface;

    // Seamless Airbnb/Wise continuous range connector behind the day circle.
    Widget? rangeBand;
    if (hasCompletedRange) {
      final double radius = selectedExtent / 2;
      if (isInRangeMiddle) {
        final bool roundStart = column == 0 || day.day == 1;
        final bool roundEnd =
            column == DateTime.daysPerWeek - 1 ||
            day.day == DateUtils.getDaysInMonth(day.year, day.month);
        rangeBand = SizedBox(
          height: selectedExtent,
          width: double.infinity,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: rangeFill,
              borderRadius: BorderRadiusDirectional.horizontal(
                start: roundStart ? Radius.circular(radius) : Radius.zero,
                end: roundEnd ? Radius.circular(radius) : Radius.zero,
              ).resolve(rtl ? TextDirection.rtl : TextDirection.ltr),
            ),
          ),
        );
      } else if (isRangeStart) {
        rangeBand = SizedBox(
          height: selectedExtent,
          width: double.infinity,
          child: Row(
            children: <Widget>[
              const Expanded(child: SizedBox.shrink()),
              Expanded(
                child: ColoredBox(
                  color: rangeFill,
                  child: const SizedBox.expand(),
                ),
              ),
            ],
          ),
        );
      } else if (isRangeEnd) {
        rangeBand = SizedBox(
          height: selectedExtent,
          width: double.infinity,
          child: Row(
            children: <Widget>[
              Expanded(
                child: ColoredBox(
                  color: rangeFill,
                  child: const SizedBox.expand(),
                ),
              ),
              const Expanded(child: SizedBox.shrink()),
            ],
          ),
        );
      }
    }

    final Widget face = SizedBox(
      height: dayExtent,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          ?rangeBand,
          Container(
            width: selectedExtent,
            height: selectedExtent,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isEndpoint ? scheme.primary : null,
              border: focused && !isEndpoint
                  ? Border.all(
                      color: scheme.onSurface.withValues(alpha: 0.45),
                      width: ringWidth,
                    )
                  : null,
            ),
            child: Text(
              '${day.day}',
              style: dayStyle.copyWith(
                color: textColor,
                fontWeight: isEndpoint || isToday
                    ? FontWeight.w700
                    : FontWeight.w500,
                decoration: (!canSelect && strikethroughDisabled && _isEnabled)
                    ? TextDecoration.lineThrough
                    : null,
                decorationColor: scheme.onSurface.withValues(alpha: 0.25),
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
          ),
          if (isToday && !isEndpoint)
            Positioned(
              bottom: 5,
              child: Container(
                key: orionCalendarTodayDotKey,
                width: dotSize,
                height: dotSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.primary,
                ),
              ),
            ),
        ],
      ),
    );

    return Semantics(
      container: true,
      button: true,
      selected: isEndpoint,
      enabled: canSelect,
      label: localizations.formatFullDate(day),
      child: canSelect
          ? OrionPressable(
              key: orionCalendarDayKey(day),
              onTap: () => _select(day),
              child: face,
            )
          : KeyedSubtree(key: orionCalendarDayKey(day), child: face),
    );
  }
}

class _Chevron extends StatelessWidget {
  const _Chevron({
    super.key,
    required this.icon,
    required this.label,
    required this.enabled,
    required this.scheme,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool enabled;
  final ColorScheme scheme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: OrionPressable(
        onTap: enabled ? onTap : null,
        child: SizedBox(
          width: OrionSizing.minHitTarget,
          height: OrionSizing.minHitTarget,
          child: Center(
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: enabled
                    ? scheme.surfaceContainerHighest.withValues(alpha: 0.5)
                    : Colors.transparent,
                border: Border.all(
                  color: enabled
                      ? scheme.outlineVariant
                      : scheme.outlineVariant.withValues(
                          alpha: scheme.outlineVariant.a * 0.5,
                        ),
                ),
              ),
              child: Icon(
                icon,
                size: 20,
                color: enabled
                    ? scheme.onSurface
                    : scheme.onSurface.withValues(alpha: 0.30),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Weekdays extends StatelessWidget {
  const _Weekdays({
    required this.localizations,
    required this.style,
    required this.color,
  });

  final MaterialLocalizations localizations;
  final TextStyle? style;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final int first = localizations.firstDayOfWeekIndex;
    final List<String> names = localizations.narrowWeekdays;
    return Row(
      children: <Widget>[
        for (var index = 0; index < DateTime.daysPerWeek; index++)
          Expanded(
            child: Text(
              names[(first + index) % DateTime.daysPerWeek],
              key: ValueKey<String>('orion_calendar_weekday_$index'),
              textAlign: TextAlign.center,
              style: style?.copyWith(color: color),
            ),
          ),
      ],
    );
  }
}

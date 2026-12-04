import 'package:flutter/material.dart';
import 'package:orion_ui/orion_ui.dart';

/// Airbnb-inspired floating rounded-pill search bar paired with a quiet
/// circular Filters button showing an active `OrionBadge.count`.
class StaysSearchPill extends StatelessWidget {
  const StaysSearchPill({
    super.key,
    required this.summaryText,
    required this.activeFilterCount,
    required this.onSearchTap,
    required this.onFilterTap,
  });

  /// Empty when using default Explore state (`Start your search`); otherwise
  /// displays the active query, dates, and guest count.
  final String summaryText;
  final int activeFilterCount;
  final VoidCallback onSearchTap;
  final VoidCallback onFilterTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final bool hasSummary = summaryText.isNotEmpty;

    final Color pillFill = isDark
        ? scheme.surfaceContainerHigh
        : scheme.surface;
    final List<BoxShadow> pillShadows = isDark
        ? const <BoxShadow>[]
        : const <BoxShadow>[
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 16,
              offset: Offset(0, 4),
            ),
            BoxShadow(
              color: Color(0x0A000000),
              blurRadius: 4,
              offset: Offset(0, 1),
            ),
          ];

    return Row(
      children: <Widget>[
        Expanded(
          child: Semantics(
            button: true,
            label: hasSummary
                ? 'Search stays: $summaryText'
                : 'Start your search',
            child: OrionPressable(
              key: const ValueKey<String>('stays-search-bar'),
              onTap: onSearchTap,
              pressedScale: 0.985,
              child: Container(
                constraints: const BoxConstraints(minHeight: 48.0),
                padding: const EdgeInsets.symmetric(
                  horizontal: OrionSpacing.space16,
                  vertical: 12.0,
                ),
                decoration: BoxDecoration(
                  color: pillFill,
                  borderRadius: BorderRadius.circular(OrionRadii.radiusPill),
                  border: Border.all(color: scheme.outlineVariant),
                  boxShadow: pillShadows,
                ),
                child: Row(
                  mainAxisAlignment: hasSummary
                      ? MainAxisAlignment.start
                      : MainAxisAlignment.center,
                  children: <Widget>[
                    Icon(
                      Icons.search_rounded,
                      size: 18.0,
                      color: scheme.onSurface,
                    ),
                    const SizedBox(width: OrionSpacing.space8),
                    Flexible(
                      child: Text(
                        hasSummary ? summaryText : 'Start your search',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14.0,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.15,
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: OrionSpacing.space12),
        Semantics(
          button: true,
          label: activeFilterCount > 0
              ? 'Filters, $activeFilterCount active'
              : 'Filters',
          child: Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              OrionPressable(
                key: const ValueKey<String>('stays-filter-button'),
                onTap: onFilterTap,
                pressedScale: 0.94,
                child: SizedBox(
                  width: 48.0,
                  height: 48.0,
                  child: Center(
                    child: Container(
                      width: 44.0,
                      height: 44.0,
                      decoration: BoxDecoration(
                        color: pillFill,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: activeFilterCount > 0
                              ? scheme.primary
                              : scheme.outlineVariant,
                        ),
                        boxShadow: pillShadows,
                      ),
                      child: Icon(
                        Icons.tune_rounded,
                        size: 18.0,
                        color: activeFilterCount > 0
                            ? scheme.primary
                            : scheme.onSurface,
                      ),
                    ),
                  ),
                ),
              ),
              if (activeFilterCount > 0)
                PositionedDirectional(
                  top: -2.0,
                  end: -2.0,
                  child: IgnorePointer(
                    child: OrionBadge.count(
                      value: activeFilterCount,
                      variant: OrionBadgeVariant.primary,
                      size: OrionBadgeSize.small,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

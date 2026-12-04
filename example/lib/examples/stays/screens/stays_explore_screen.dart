import 'package:flutter/material.dart';
import 'package:orion_ui/orion_ui.dart';

import 'package:orion_ui_example/examples/stays/sheets/stays_filters_sheet.dart';
import 'package:orion_ui_example/examples/stays/sheets/stays_search_sheet.dart';
import 'package:orion_ui_example/examples/stays/state/stays_controller.dart';
import 'package:orion_ui_example/examples/stays/state/stays_models.dart';
import 'package:orion_ui_example/examples/stays/state/stays_seed_data.dart';
import 'package:orion_ui_example/examples/stays/widgets/stay_card.dart';
import 'package:orion_ui_example/examples/stays/widgets/stays_search_pill.dart';
import 'package:orion_ui_example/site/orion_docs_pages.dart';

/// Airbnb-inspired Explore feed: floating search pill, single horizontal
/// category pill strip, peeking Destinations carousel, calm editorial banner,
/// borderless 2-line stay cards, and floating "Prices include all fees" pill.
class StaysExploreScreen extends StatelessWidget {
  const StaysExploreScreen({
    super.key,
    required this.controller,
    required this.toastController,
    required this.onOpenStay,
  });

  final StaysController controller;
  final OrionToastController toastController;
  final ValueChanged<StayListing> onOpenStay;

  IconData _categoryIcon(String category) => switch (category) {
    'Beachfront' => Icons.beach_access_outlined,
    'Cabins' => Icons.cabin_outlined,
    'Design' => Icons.architecture_rounded,
    'City' => Icons.location_city_rounded,
    _ => Icons.public_rounded,
  };

  Future<void> _pickDates(BuildContext context) async {
    final DateTime now = DateTime.now();
    final DateTime firstDate = DateTime(now.year, now.month, now.day);
    final DateTimeRange? picked = await showOrionDateRangePickerSheet(
      context: context,
      initialRange: controller.dateRange,
      firstDate: firstDate,
      lastDate: firstDate.add(const Duration(days: 365)),
      minRangeDays: 2,
      title: 'Pick dates',
      startLabel: 'Check-in',
      endLabel: 'Checkout',
      confirmLabel: 'Apply dates',
      useRootNavigator: false,
    );
    if (!context.mounted || picked == null) return;
    controller.setDateRange(picked);
  }

  void _toggleSaved(StayListing stay) {
    final bool saved = controller.toggleSaved(stay.id);
    OrionToast.info(
      saved ? 'Saved to Wishlists' : 'Removed from Wishlists',
      description: stay.title,
      controller: toastController,
    );
  }

  void _toggleFees() {
    final bool includesFees = controller.toggleIncludeFees();
    OrionToast.info(
      includesFees ? 'Prices include all fees' : 'Showing nightly base rates',
      description: includesFees
          ? 'Showing total for ${controller.nights} nights before taxes'
          : 'Cleaning and service fees shown at checkout',
      controller: toastController,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    final bool isWide = MediaQuery.sizeOf(context).width >= 760.0;
    final double hPad = isWide ? 24.0 : 16.0;
    final List<StayListing> stays = controller.filteredStays;
    final bool showEditorial = !controller.hasActiveExploreFilter;
    final String placesHeading = controller.selectedDestination != null
        ? 'Places to stay in ${controller.selectedDestination}'
        : 'Places to stay';

    return Stack(
      children: <Widget>[
        SingleChildScrollView(
          padding: EdgeInsets.only(
            top: safe.top + 12.0,
            bottom: safe.bottom + 148.0,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: hPad),
                    child: StaysSearchPill(
                      summaryText: controller.searchPillSummary,
                      activeFilterCount: controller.filter.activeCount,
                      onSearchTap: () => showStaysSearchSheet(
                        context: context,
                        controller: controller,
                      ),
                      onFilterTap: () => showStaysFiltersSheet(
                        context: context,
                        controller: controller,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14.0),
                  OrionChipGroup<String>(
                    layout: OrionChipGroupLayout.horizontal,
                    selectionMode: OrionChipSelectionMode.single,
                    allowDeselect: false,
                    showCheckmark: false,
                    size: OrionChipSize.small,
                    padding: EdgeInsets.symmetric(horizontal: hPad),
                    selectedValues: <String>{controller.selectedCategory},
                    items: <OrionChipItem<String>>[
                      for (final String cat in kStayCategories)
                        OrionChipItem<String>(
                          value: cat,
                          label: cat,
                          leading: Icon(_categoryIcon(cat), size: 15.0),
                        ),
                    ],
                    onSelectionChanged: (Set<String> s) {
                      if (s.isNotEmpty) controller.setCategory(s.first);
                    },
                  ),
                  if (showEditorial) ...<Widget>[
                    const SizedBox(height: 24.0),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: hPad),
                      child: _heading(scheme, 'Destinations for you'),
                    ),
                    const SizedBox(height: OrionSpacing.space12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.symmetric(horizontal: hPad),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          for (
                            int i = 0;
                            i < kSeedDestinations.length;
                            i++
                          ) ...[
                            if (i > 0) const SizedBox(width: 12.0),
                            SizedBox(
                              width: isWide ? 168.0 : 118.0,
                              child: DestinationCard(
                                spot: kSeedDestinations[i],
                                selected:
                                    controller.selectedDestination ==
                                    kSeedDestinations[i].city,
                                onTap: () => controller.toggleDestination(
                                  kSeedDestinations[i].city,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 28.0),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: hPad),
                      child: _buildFlexibleBanner(context, scheme, isDark),
                    ),
                    const SizedBox(height: 28.0),
                  ] else ...<Widget>[
                    const SizedBox(height: 18.0),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: hPad),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              '${stays.length} stay${stays.length == 1 ? '' : 's'} matching filters',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13.0,
                                fontWeight: FontWeight.w500,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          OrionButton(
                            label: 'Clear filters',
                            variant: OrionButtonVariant.flat,
                            size: OrionButtonSize.small,
                            onPressed: controller.resetAllFilters,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: OrionSpacing.space12),
                  ],
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: hPad),
                    child: Row(
                      children: <Widget>[
                        Expanded(child: _heading(scheme, placesHeading)),
                        const SizedBox(width: OrionSpacing.space8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10.0,
                            vertical: 4.0,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(
                              OrionRadii.radiusPill,
                            ),
                          ),
                          child: Text(
                            '${stays.length}',
                            style: TextStyle(
                              fontSize: 12.0,
                              fontWeight: FontWeight.w600,
                              color: scheme.onSurface,
                              fontFeatures: const <FontFeature>[
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: OrionSpacing.space12),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: hPad),
                    child: stays.isEmpty
                        ? _buildEmptyState(scheme)
                        : OrionEqualHeightGrid(
                            columns: isWide ? 3 : 2,
                            spacing: isWide ? 20.0 : 12.0,
                            runSpacing: isWide ? 28.0 : 20.0,
                            children: <Widget>[
                              for (final StayListing stay in stays)
                                StayCard(
                                  stay: stay,
                                  priceRatingLine: controller.cardPriceLine(
                                    stay,
                                  ),
                                  isSaved: controller.isSaved(stay.id),
                                  onTap: () => onOpenStay(stay),
                                  onToggleSaved: () => _toggleSaved(stay),
                                ),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          left: 16.0,
          right: 16.0,
          bottom: safe.bottom + 88.0,
          child: Center(child: _buildFeesPill(scheme, isDark)),
        ),
      ],
    );
  }

  Widget _heading(ColorScheme scheme, String text) => Text(
    text,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: TextStyle(
      fontSize: 20.0,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.4,
      color: scheme.onSurface,
    ),
  );

  Widget _buildFlexibleBanner(
    BuildContext context,
    ColorScheme scheme,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.all(OrionSpacing.space16),
      decoration: BoxDecoration(
        color: isDark ? scheme.surfaceContainer : scheme.surface,
        borderRadius: BorderRadius.circular(OrionRadii.radius16),
        border: Border.all(color: scheme.outlineVariant),
        boxShadow: isDark
            ? const <BoxShadow>[]
            : const <BoxShadow>[
                BoxShadow(
                  color: Color(0x0E000000),
                  blurRadius: 18,
                  offset: Offset(0, 6),
                ),
              ],
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  'Flexible stays with free cancellation',
                  style: TextStyle(
                    fontSize: 15.0,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4.0),
                Text(
                  'Cancel up to 48 hours before check-in on most stays.',
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.35,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: OrionSpacing.space12),
                OrionButton(
                  key: const ValueKey<String>('stays-banner-pick-dates'),
                  label: 'Pick dates',
                  variant: OrionButtonVariant.bordered,
                  size: OrionButtonSize.small,
                  onPressed: () => _pickDates(context),
                ),
              ],
            ),
          ),
          const SizedBox(width: OrionSpacing.space16),
          Container(
            width: 52.0,
            height: 52.0,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(OrionRadii.radius12),
            ),
            child: Icon(
              Icons.event_available_rounded,
              size: 26.0,
              color: scheme.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeesPill(ColorScheme scheme, bool isDark) {
    final bool includeFees = controller.includeFeesInTotal;
    return Semantics(
      button: true,
      toggled: includeFees,
      label: includeFees
          ? 'Prices include all fees. Tap to show nightly base rates.'
          : 'Showing nightly base rates. Tap to include all fees.',
      child: OrionPressable(
        key: const ValueKey<String>('stays-fees-pill'),
        onTap: _toggleFees,
        pressedScale: 0.96,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
          decoration: BoxDecoration(
            color: isDark ? scheme.surfaceContainerHigh : scheme.surface,
            borderRadius: BorderRadius.circular(OrionRadii.radiusPill),
            border: Border.all(color: scheme.outlineVariant),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: isDark
                    ? const Color(0x4D000000)
                    : const Color(0x18000000),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.local_offer_rounded,
                size: 15.0,
                color: scheme.primary,
              ),
              const SizedBox(width: OrionSpacing.space8),
              Flexible(
                child: Text(
                  includeFees
                      ? 'Prices include all fees'
                      : 'Showing nightly base rates',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(ColorScheme scheme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40.0),
      child: Column(
        children: <Widget>[
          Icon(
            Icons.search_off_rounded,
            size: 36.0,
            color: scheme.onSurfaceVariant,
          ),
          const SizedBox(height: OrionSpacing.space12),
          Text(
            'No matching stays',
            style: TextStyle(
              fontSize: 16.0,
              fontWeight: FontWeight.w600,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 4.0),
          Text(
            'Try widening your price range or clearing filters.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13.0, color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: OrionSpacing.space16),
          OrionButton(
            label: 'Reset filters',
            variant: OrionButtonVariant.bordered,
            size: OrionButtonSize.small,
            onPressed: controller.resetAllFilters,
          ),
        ],
      ),
    );
  }
}

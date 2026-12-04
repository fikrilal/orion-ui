import 'package:flutter/material.dart';
import 'package:orion_ui/orion_ui.dart';

import 'package:orion_ui_example/examples/stays/state/stays_controller.dart';
import 'package:orion_ui_example/examples/stays/state/stays_models.dart';
import 'package:orion_ui_example/examples/stays/state/stays_seed_data.dart';

/// Opens the multi-detent (`[0.65, 0.92]`) Filters sheet scoped locally.
Future<void> showStaysFiltersSheet({
  required BuildContext context,
  required StaysController controller,
}) {
  return showOrionBottomSheet<void>(
    context: context,
    useRootNavigator: false,
    detents: const <double>[0.65, 0.92],
    initialDetentIndex: 0,
    title: 'Filters',
    showCloseButton: true,
    builder: (BuildContext sheetContext, ScrollController scrollController) {
      return _StaysFiltersSheetBody(
        controller: controller,
        scrollController: scrollController,
      );
    },
  );
}

class _StaysFiltersSheetBody extends StatefulWidget {
  const _StaysFiltersSheetBody({
    required this.controller,
    required this.scrollController,
  });

  final StaysController controller;
  final ScrollController scrollController;

  @override
  State<_StaysFiltersSheetBody> createState() => _StaysFiltersSheetBodyState();
}

class _StaysFiltersSheetBodyState extends State<_StaysFiltersSheetBody> {
  late StaysFilter _draft;

  @override
  void initState() {
    super.initState();
    _draft = widget.controller.filter;
  }

  void _apply() {
    widget.controller.setFilter(_draft);
    OrionBottomSheet.dismissOf<void>(context);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final int matchCount = widget.controller.countMatching(_draft);

    return Column(
      children: <Widget>[
        Expanded(
          child: ListView(
            controller: widget.scrollController,
            padding: const EdgeInsets.fromLTRB(
              OrionSpacing.space20,
              OrionSpacing.space8,
              OrionSpacing.space20,
              OrionSpacing.space24,
            ),
            children: <Widget>[
              Text(
                'Price range',
                style: TextStyle(
                  fontSize: 16.0,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.25,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 2.0),
              Text(
                'Nightly rates before fees and taxes',
                style: TextStyle(
                  fontSize: 13.0,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: OrionSpacing.space12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _PriceReadoutBox(
                      label: 'Minimum',
                      value: _draft.minPrice.round(),
                    ),
                  ),
                  const SizedBox(width: OrionSpacing.space12),
                  Expanded(
                    child: _PriceReadoutBox(
                      label: 'Maximum',
                      value: _draft.maxPrice.round(),
                    ),
                  ),
                ],
              ),
              // 34px top bubble clearance so floating slider indicators never clip.
              const SizedBox(height: 34.0),
              OrionRangeSlider(
                values: RangeValues(_draft.minPrice, _draft.maxPrice),
                min: StaysFilter.kMinNightlyPrice,
                max: StaysFilter.kMaxNightlyPrice,
                step: 10.0,
                minSpan: 30.0,
                showValueIndicator: OrionSliderValueIndicator.onDrag,
                valueLabelBuilder: (double v) => '\$${v.round()}',
                semanticLabel: 'Nightly price range',
                onChanged: (RangeValues next) {
                  setState(() {
                    _draft = _draft.copyWith(
                      minPrice: next.start,
                      maxPrice: next.end,
                    );
                  });
                },
              ),
              const SizedBox(height: OrionSpacing.space20),
              Container(height: 1.0, color: scheme.outlineVariant),
              const SizedBox(height: OrionSpacing.space20),
              Text(
                'Property type',
                style: TextStyle(
                  fontSize: 16.0,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.25,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: OrionSpacing.space12),
              OrionSegmentedControl<String>(
                value: _draft.propertyType,
                size: OrionSegmentedControlSize.small,
                segments: <OrionSegment<String>>[
                  for (final String type in kStayPropertyTypes)
                    OrionSegment<String>(value: type, label: Text(type)),
                ],
                onChanged: (String next) {
                  setState(() => _draft = _draft.copyWith(propertyType: next));
                },
              ),
              const SizedBox(height: OrionSpacing.space20),
              Container(height: 1.0, color: scheme.outlineVariant),
              const SizedBox(height: OrionSpacing.space20),
              Text(
                'Booking options',
                style: TextStyle(
                  fontSize: 16.0,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.25,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: OrionSpacing.space12),
              OrionSwitch(
                value: _draft.instantBookOnly,
                label: 'Instant Book',
                subtitle: 'Reserve immediately without waiting for approval',
                onChanged: (bool value) {
                  setState(
                    () => _draft = _draft.copyWith(instantBookOnly: value),
                  );
                },
              ),
              const SizedBox(height: OrionSpacing.space12),
              OrionSwitch(
                value: _draft.freeCancellationOnly,
                label: 'Free cancellation',
                subtitle: 'Full refund up to 48 hours before check-in',
                onChanged: (bool value) {
                  setState(
                    () => _draft = _draft.copyWith(freeCancellationOnly: value),
                  );
                },
              ),
              const SizedBox(height: OrionSpacing.space12),
              OrionSwitch(
                value: _draft.superhostOnly,
                label: 'Superhost only',
                subtitle: 'Stay with top-rated, experienced hosts',
                onChanged: (bool value) {
                  setState(
                    () => _draft = _draft.copyWith(superhostOnly: value),
                  );
                },
              ),
              const SizedBox(height: OrionSpacing.space20),
              Container(height: 1.0, color: scheme.outlineVariant),
              const SizedBox(height: OrionSpacing.space20),
              Text(
                'Amenities',
                style: TextStyle(
                  fontSize: 16.0,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.25,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: OrionSpacing.space12),
              OrionChipGroup<String>(
                selectionMode: OrionChipSelectionMode.multiple,
                layout: OrionChipGroupLayout.wrap,
                size: OrionChipSize.small,
                selectedValues: _draft.amenities,
                items: <OrionChipItem<String>>[
                  for (final String amenity in kFilterAmenities)
                    OrionChipItem<String>(value: amenity, label: amenity),
                ],
                onSelectionChanged: (Set<String> next) {
                  setState(() => _draft = _draft.copyWith(amenities: next));
                },
              ),
            ],
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: scheme.surface,
            border: Border(top: BorderSide(color: scheme.outlineVariant)),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              OrionSpacing.space20,
              OrionSpacing.space12,
              OrionSpacing.space20,
              OrionSpacing.space16,
            ),
            child: Row(
              children: <Widget>[
                OrionButton(
                  label: 'Clear all',
                  variant: OrionButtonVariant.flat,
                  size: OrionButtonSize.medium,
                  onPressed: () => setState(() => _draft = const StaysFilter()),
                ),
                const Spacer(),
                OrionButton(
                  key: const ValueKey<String>('stays-filters-apply'),
                  label: 'Show $matchCount stay${matchCount == 1 ? '' : 's'}',
                  size: OrionButtonSize.medium,
                  onPressed: _apply,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PriceReadoutBox extends StatelessWidget {
  const _PriceReadoutBox({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: OrionSpacing.space12,
        vertical: 10.0,
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(OrionRadii.radius12),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            label,
            style: TextStyle(fontSize: 11.5, color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 2.0),
          OrionCounter(
            value: value,
            prefix: '\$',
            textStyle: TextStyle(
              fontSize: 15.0,
              fontWeight: FontWeight.w600,
              color: scheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

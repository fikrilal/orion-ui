import 'package:flutter/material.dart';
import 'package:orion_ui/orion_ui.dart';

import 'package:orion_ui_example/examples/stays/state/stays_controller.dart';
import 'package:orion_ui_example/examples/stays/state/stays_models.dart';
import 'package:orion_ui_example/examples/stays/state/stays_seed_data.dart';
import 'package:orion_ui_example/examples/stays/widgets/stay_guest_stepper.dart';

/// Opens the Where / When / Who search sheet scoped to the local [Navigator].
Future<void> showStaysSearchSheet({
  required BuildContext context,
  required StaysController controller,
}) {
  return showOrionBottomSheet<void>(
    context: context,
    useRootNavigator: false,
    detents: const <double>[0.78, 0.94],
    initialDetentIndex: 0,
    title: 'Where to?',
    showCloseButton: true,
    builder: (BuildContext sheetContext, ScrollController scrollController) {
      return _StaysSearchSheetBody(
        controller: controller,
        scrollController: scrollController,
      );
    },
  );
}

class _StaysSearchSheetBody extends StatefulWidget {
  const _StaysSearchSheetBody({
    required this.controller,
    required this.scrollController,
  });

  final StaysController controller;
  final ScrollController scrollController;

  @override
  State<_StaysSearchSheetBody> createState() => _StaysSearchSheetBodyState();
}

class _StaysSearchSheetBodyState extends State<_StaysSearchSheetBody> {
  late final TextEditingController _queryController;
  late String? _destination;
  late DateTimeRange _range;
  late int _guests;

  @override
  void initState() {
    super.initState();
    _queryController = TextEditingController(
      text: widget.controller.searchQuery,
    );
    _destination = widget.controller.selectedDestination;
    _range = widget.controller.dateRange;
    _guests = widget.controller.guests;
  }

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  Future<void> _pickDates() async {
    final DateTime today = DateTime.now();
    final DateTime firstDate = DateTime(today.year, today.month, today.day);
    final DateTimeRange? picked = await showOrionDateRangePickerSheet(
      context: context,
      initialRange: _range,
      firstDate: firstDate,
      lastDate: firstDate.add(const Duration(days: 365)),
      minRangeDays: 2,
      title: 'Select dates',
      startLabel: 'Check-in',
      endLabel: 'Checkout',
      confirmLabel: 'Apply dates',
      useRootNavigator: false,
    );
    if (!mounted || picked == null) return;
    setState(() => _range = picked);
  }

  void _clearAll() {
    _queryController.clear();
    setState(() {
      _destination = null;
      _range = defaultStayDateRange();
      _guests = 2;
    });
  }

  void _applySearch() {
    widget.controller.updateSearch(
      query: _queryController.text,
      destination: _destination,
      range: _range,
      guests: _guests,
    );
    OrionBottomSheet.dismissOf<void>(context);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final int nights = stayNights(_range);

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
              _sectionTitle(scheme, 'Where'),
              const SizedBox(height: OrionSpacing.space12),
              OrionTextField(
                key: const ValueKey<String>('stays-search-input'),
                controller: _queryController,
                type: OrionTextFieldType.search,
                hint: 'Search destinations or architectural stays',
                prefix: const Icon(Icons.search_rounded, size: 18),
                onChanged: (String value) {
                  if (value.trim().isNotEmpty && _destination != null) {
                    setState(() => _destination = null);
                  }
                },
                onSubmitted: (_) => _applySearch(),
              ),
              const SizedBox(height: OrionSpacing.space12),
              OrionChipGroup<String>(
                selectionMode: OrionChipSelectionMode.single,
                layout: OrionChipGroupLayout.wrap,
                allowDeselect: true,
                size: OrionChipSize.small,
                selectedValues: _destination == null
                    ? const <String>{}
                    : <String>{_destination!},
                items: <OrionChipItem<String>>[
                  for (final DestinationSpot spot in kSeedDestinations)
                    OrionChipItem<String>(value: spot.city, label: spot.city),
                ],
                onSelectionChanged: (Set<String> selected) {
                  setState(() {
                    _destination = selected.isEmpty ? null : selected.first;
                    if (_destination != null) _queryController.clear();
                  });
                },
              ),
              const SizedBox(height: OrionSpacing.space24),
              _sectionTitle(scheme, 'When'),
              const SizedBox(height: OrionSpacing.space12),
              OrionPressable(
                key: const ValueKey<String>('stays-search-dates-row'),
                onTap: _pickDates,
                pressedScale: 0.99,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: OrionSpacing.space16,
                    vertical: 14.0,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(OrionRadii.radius12),
                    border: Border.all(color: scheme.outlineVariant),
                  ),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 18.0,
                        color: scheme.onSurface,
                      ),
                      const SizedBox(width: OrionSpacing.space12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              formatStayDateRange(_range),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                                color: scheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 2.0),
                            Text(
                              '$nights night${nights == 1 ? '' : 's'} · Tap to edit',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 20.0,
                        color: scheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: OrionSpacing.space24),
              _sectionTitle(scheme, 'Who'),
              const SizedBox(height: OrionSpacing.space12),
              StayGuestStepper(
                guests: _guests,
                maxGuests: 6,
                subtitle: 'Ages 13 or above',
                framed: true,
                onChanged: (int value) => setState(() => _guests = value),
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
                  onPressed: _clearAll,
                ),
                const Spacer(),
                OrionButton(
                  key: const ValueKey<String>('stays-search-submit'),
                  label: 'Search',
                  leading: const Icon(Icons.search_rounded, size: 17.0),
                  size: OrionButtonSize.medium,
                  onPressed: _applySearch,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(ColorScheme scheme, String label) => Text(
    label,
    style: TextStyle(
      fontSize: 16.0,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.25,
      color: scheme.onSurface,
    ),
  );
}

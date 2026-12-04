import 'package:flutter/material.dart';
import 'package:orion_ui/orion_ui.dart';

import 'package:orion_ui_example/examples/transfers/state/transfers_controller.dart';
import 'package:orion_ui_example/examples/transfers/state/transfers_models.dart';
import 'package:orion_ui_example/examples/transfers/state/transfers_seed_data.dart';
import 'package:orion_ui_example/examples/transfers/widgets/currency_flag.dart';
import 'package:orion_ui_example/examples/transfers/widgets/wise_surface_card.dart';

/// Wise-grammar recurring Schedule tab featuring a centered 3-column 3D
/// `OrionWheelPicker<String>`, balance-protection toggle, and swipe-to-delete
/// active schedules list with Undo toast.
class TransfersScheduleScreen extends StatefulWidget {
  const TransfersScheduleScreen({
    super.key,
    required this.controller,
    required this.toastController,
  });

  final TransfersController controller;
  final OrionToastController toastController;

  @override
  State<TransfersScheduleScreen> createState() =>
      _TransfersScheduleScreenState();
}

class _TransfersScheduleScreenState extends State<TransfersScheduleScreen> {
  static const List<String> _frequencies = <String>[
    'Weekly',
    'Biweekly',
    'Monthly',
  ];
  static const List<String> _days = <String>[
    '1st',
    '5th',
    '15th',
    'Mon',
    'Fri',
  ];
  static final List<String> _currencyCodes = TransfersSeedData.currencies
      .map((CurrencySpec c) => c.code)
      .toList(growable: false);

  String _frequency = 'Monthly';
  String _day = '1st';
  String _currency = 'EUR';
  bool _pauseOnLowBalance = true;

  void _saveSchedule() {
    final ScheduledTransfer created = widget.controller.addSchedule(
      frequency: _frequency,
      dayLabel: _day,
      currencyCode: _currency,
      pauseOnLowBalance: _pauseOnLowBalance,
    );
    OrionToast.success(
      'Scheduled ${created.frequency.toLowerCase()} ${created.currencyCode} transfer',
      description: 'Runs on ${created.dayLabel} to ${created.recipientName}',
      controller: widget.toastController,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color loupeColor = scheme.primary.withValues(
      alpha: isDark ? 0.16 : 0.09,
    );

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (BuildContext context, Widget? _) {
        final List<ScheduledTransfer> schedules = widget.controller.schedules;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            OrionSpacing.space20,
            OrionSpacing.space16,
            OrionSpacing.space20,
            OrionSpacing.space32,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    'Schedule',
                    style: TextStyle(
                      fontSize: 28.0,
                      height: 1.15,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: OrionSpacing.space4),
                  Text(
                    'Automate recurring transfers at the live mid-market rate',
                    style: TextStyle(
                      fontSize: 14.0,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: OrionSpacing.space20),

                  WiseSurfaceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Text(
                          'Cadence & currency',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                            color: scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: OrionSpacing.space12),
                        Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 320.0),
                            child: Row(
                              children: <Widget>[
                                Expanded(
                                  flex: 4,
                                  child: OrionWheelPicker<String>(
                                    semanticLabel: 'Frequency',
                                    visibleItemCount: 3,
                                    value: _frequency,
                                    items: <OrionWheelItem<String>>[
                                      for (final String item in _frequencies)
                                        OrionWheelItem<String>(
                                          value: item,
                                          label: Text(item),
                                        ),
                                    ],
                                    style: OrionWheelPickerStyle(
                                      offAxisFraction: -0.16,
                                      selectionStyle:
                                          OrionWheelSelectionStyle.pill,
                                      selectionColor: loupeColor,
                                      selectionRadius:
                                          const BorderRadius.horizontal(
                                            left: Radius.circular(
                                              OrionRadii.radius12,
                                            ),
                                          ),
                                      horizontalPadding: 6.0,
                                    ),
                                    onChanged: (String v) =>
                                        setState(() => _frequency = v),
                                  ),
                                ),
                                Expanded(
                                  flex: 3,
                                  child: OrionWheelPicker<String>(
                                    semanticLabel: 'Day',
                                    visibleItemCount: 3,
                                    looping: true,
                                    value: _day,
                                    items: <OrionWheelItem<String>>[
                                      for (final String item in _days)
                                        OrionWheelItem<String>(
                                          value: item,
                                          label: Text(item),
                                        ),
                                    ],
                                    style: OrionWheelPickerStyle(
                                      offAxisFraction: 0.0,
                                      selectionStyle:
                                          OrionWheelSelectionStyle.pill,
                                      selectionColor: loupeColor,
                                      selectionRadius: BorderRadius.zero,
                                      horizontalPadding: 4.0,
                                    ),
                                    onChanged: (String v) =>
                                        setState(() => _day = v),
                                  ),
                                ),
                                Expanded(
                                  flex: 3,
                                  child: OrionWheelPicker<String>(
                                    semanticLabel: 'Currency',
                                    visibleItemCount: 3,
                                    looping: true,
                                    value: _currency,
                                    items: <OrionWheelItem<String>>[
                                      for (final String code in _currencyCodes)
                                        OrionWheelItem<String>(
                                          value: code,
                                          label: Text(code),
                                        ),
                                    ],
                                    style: OrionWheelPickerStyle(
                                      offAxisFraction: 0.16,
                                      selectionStyle:
                                          OrionWheelSelectionStyle.pill,
                                      selectionColor: loupeColor,
                                      selectionRadius:
                                          const BorderRadius.horizontal(
                                            right: Radius.circular(
                                              OrionRadii.radius12,
                                            ),
                                          ),
                                      horizontalPadding: 6.0,
                                    ),
                                    onChanged: (String v) =>
                                        setState(() => _currency = v),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: OrionSpacing.space16),
                        OrionSwitch(
                          label: 'Pause if balance is low',
                          subtitle:
                              'Skip automatically when wallet funds are insufficient',
                          value: _pauseOnLowBalance,
                          onChanged: (bool v) =>
                              setState(() => _pauseOnLowBalance = v),
                        ),
                        const SizedBox(height: OrionSpacing.space20),
                        OrionButton(
                          label: 'Save schedule',
                          isExpanded: true,
                          size: OrionButtonSize.large,
                          style: OrionButtonStyle(
                            borderRadius: BorderRadius.circular(
                              OrionRadii.radiusPill,
                            ),
                          ),
                          onPressed: _saveSchedule,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28.0),

                  Text(
                    'Active schedules',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: OrionSpacing.space8),
                  Divider(
                    height: 1.0,
                    thickness: 1.0,
                    color: scheme.outlineVariant,
                  ),
                  if (schedules.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: OrionSpacing.space24,
                      ),
                      child: Text(
                        'No recurring transfers yet.',
                        style: TextStyle(
                          fontSize: 14.0,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    )
                  else
                    for (final ScheduledTransfer item in schedules)
                      OrionSwipeActionRow(
                        key: ValueKey<String>('schedule-row-${item.id}'),
                        trailingFullSwipe: true,
                        style: OrionSwipeStyle(
                          borderRadius: BorderRadius.circular(
                            OrionRadii.radius12,
                          ),
                        ),
                        trailing: <OrionSwipeAction>[
                          OrionSwipeAction(
                            icon: const Icon(Icons.delete_outline_rounded),
                            label: 'Delete',
                            onPressed: () {
                              final (ScheduledTransfer, int)? removed = widget
                                  .controller
                                  .removeSchedule(item.id);
                              if (removed == null) return;
                              OrionToast.show(
                                'Deleted ${removed.$1.frequency.toLowerCase()} transfer',
                                controller: widget.toastController,
                                action: OrionToastAction(
                                  label: 'Undo',
                                  onPressed: () => widget.controller
                                      .restoreSchedule(removed.$1, removed.$2),
                                ),
                              );
                            },
                          ),
                        ],
                        child: ColoredBox(
                          color: isDark
                              ? scheme.surface
                              : scheme.surfaceContainerLow,
                          child: _ScheduleListRow(schedule: item),
                        ),
                      ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ScheduleListRow extends StatelessWidget {
  const _ScheduleListRow({required this.schedule});

  final ScheduledTransfer schedule;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final CurrencySpec spec = TransfersSeedData.currency(schedule.currencyCode);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14.0),
      child: Row(
        children: <Widget>[
          CurrencyFlag(code: schedule.currencyCode, size: 36.0),
          const SizedBox(width: 14.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  schedule.recipientName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2.0),
                Text(
                  '${schedule.frequency} · ${schedule.dayLabel}${schedule.pauseOnLowBalance ? ' · Auto-pause' : ''}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.0,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: OrionSpacing.space8),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerEnd,
              child: Text(
                spec.format(schedule.amount),
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

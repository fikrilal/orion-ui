import 'package:flutter/material.dart';
import 'package:orion_ui/orion_ui.dart';

import 'package:orion_ui_example/examples/transfers/screens/transfers_send_screen.dart';
import 'package:orion_ui_example/examples/transfers/state/transfers_controller.dart';
import 'package:orion_ui_example/examples/transfers/state/transfers_models.dart';
import 'package:orion_ui_example/examples/transfers/state/transfers_seed_data.dart';
import 'package:orion_ui_example/examples/transfers/widgets/wise_surface_card.dart';

/// Wise-inspired Transfer Detail screen featuring a calm tinted top summary,
/// `Updates | Details` segmented control, vertical checkmark timeline with
/// `OrionSegmentedProgress`, and a pill Repeat CTA.
class TransferDetailScreen extends StatefulWidget {
  const TransferDetailScreen({
    super.key,
    required this.record,
    required this.controller,
    required this.toastController,
  });

  final TransferRecord record;
  final TransfersController controller;
  final OrionToastController toastController;

  @override
  State<TransferDetailScreen> createState() => _TransferDetailScreenState();
}

class _TransferDetailScreenState extends State<TransferDetailScreen> {
  int _segment = 0;

  void _repeatTransfer() {
    widget.controller.loadRepeatTransfer(widget.record);
    Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute<void>(
        builder: (BuildContext _) => TransfersSendScreen(
          controller: widget.controller,
          toastController: widget.toastController,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final TransferRecord r = widget.record;
    final CurrencySpec src = TransfersSeedData.currency(r.sourceCurrency);
    final CurrencySpec dst = TransfersSeedData.currency(r.targetCurrency);
    final IconData dirIcon = switch (r.kind) {
      TransferKind.sent => Icons.arrow_upward_rounded,
      TransferKind.received => Icons.arrow_downward_rounded,
      TransferKind.converted => Icons.swap_vert_rounded,
    };

    return Scaffold(
      backgroundColor: scheme.surface,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600.0),
            child: ListView(
              padding: const EdgeInsets.only(bottom: OrionSpacing.space32),
              children: <Widget>[
                // Tinted calm top header
                ColoredBox(
                  color: isDark
                      ? scheme.surfaceContainer
                      : scheme.surfaceContainerLow,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      OrionSpacing.space20,
                      OrionSpacing.space12,
                      OrionSpacing.space20,
                      OrionSpacing.space24,
                    ),
                    child: Column(
                      children: <Widget>[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            WiseCircleIconButton(
                              icon: Icons.close_rounded,
                              semanticLabel: 'Close transfer details',
                              onTap: () => Navigator.of(context).pop(),
                            ),
                            WiseCircleIconButton(
                              icon: Icons.receipt_long_outlined,
                              semanticLabel: 'Share receipt',
                              onTap: () => OrionToast.info(
                                'Receipt ${r.referenceCode} ready',
                                description:
                                    '${r.counterparty} · ${dst.format(r.targetAmount)}',
                                controller: widget.toastController,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: OrionSpacing.space12),
                        Container(
                          width: 56.0,
                          height: 56.0,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: scheme.surface,
                            border: Border.all(color: scheme.outlineVariant),
                          ),
                          child: Icon(
                            dirIcon,
                            size: 24.0,
                            color: scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: OrionSpacing.space12),
                        Text(
                          r.kindVerb,
                          style: TextStyle(
                            fontSize: 14.0,
                            fontWeight: FontWeight.w500,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4.0),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            dst.format(r.targetAmount),
                            style: TextStyle(
                              fontSize: 28.0,
                              height: 1.15,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.6,
                              color: scheme.onSurface,
                              fontFeatures: const <FontFeature>[
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 4.0),
                        Text(
                          r.counterparty,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15.0,
                            fontWeight: FontWeight.w500,
                            color: scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: OrionSpacing.space12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12.0,
                            vertical: 6.0,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.surface,
                            borderRadius: BorderRadius.circular(
                              OrionRadii.radiusPill,
                            ),
                            border: Border.all(color: scheme.outlineVariant),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Icon(
                                Icons.grid_view_rounded,
                                size: 14.0,
                                color: scheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 6.0),
                              Text(
                                r.category,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: scheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Segmented switcher
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    OrionSpacing.space20,
                    OrionSpacing.space20,
                    OrionSpacing.space20,
                    OrionSpacing.space24,
                  ),
                  child: OrionSegmentedControl<int>(
                    value: _segment,
                    segments: const <OrionSegment<int>>[
                      OrionSegment<int>(value: 0, label: Text('Updates')),
                      OrionSegment<int>(value: 1, label: Text('Details')),
                    ],
                    onChanged: (int next) => setState(() => _segment = next),
                  ),
                ),

                // Active view
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: OrionSpacing.space20,
                  ),
                  child: _segment == 0
                      ? _UpdatesTab(record: r, onRepeat: _repeatTransfer)
                      : _DetailsTab(record: r, src: src, dst: dst),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _UpdatesTab extends StatelessWidget {
  const _UpdatesTab({required this.record, required this.onRepeat});

  final TransferRecord record;
  final VoidCallback onRepeat;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          'Transfer timeline',
          style: TextStyle(
            fontSize: 20.0,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
            color: scheme.onSurface,
          ),
        ),
        const SizedBox(height: OrionSpacing.space12),
        OrionSegmentedProgress(
          count: 4,
          value: record.completedSteps.toDouble(),
          semanticLabel: 'Transfer delivery progress',
          semanticValue: '${record.completedSteps} of 4 milestones complete',
        ),
        const SizedBox(height: OrionSpacing.space20),
        for (int i = 0; i < record.timeline.length; i++)
          _TimelineRow(
            event: record.timeline[i],
            isLast: i == record.timeline.length - 1,
          ),
        const SizedBox(height: OrionSpacing.space24),
        OrionButton(
          label: 'Repeat this transfer',
          isExpanded: true,
          size: OrionButtonSize.large,
          style: OrionButtonStyle(
            background: WidgetStatePropertyAll<Color?>(scheme.primaryContainer),
            foreground: WidgetStatePropertyAll<Color?>(
              scheme.onPrimaryContainer,
            ),
            borderRadius: BorderRadius.circular(OrionRadii.radiusPill),
          ),
          onPressed: onRepeat,
        ),
      ],
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({required this.event, required this.isLast});

  final TransferTimelineEvent event;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0.0 : OrionSpacing.space8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 26.0,
            child: Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(top: 2.0),
                  child: Icon(
                    event.completed
                        ? Icons.check_rounded
                        : Icons.schedule_rounded,
                    size: 18.0,
                    color: event.completed
                        ? scheme.primary
                        : scheme.onSurfaceVariant,
                  ),
                ),
                if (!isLast) ...<Widget>[
                  const SizedBox(height: 6.0),
                  Container(
                    width: 1.5,
                    height: 30.0,
                    color: scheme.outlineVariant,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: OrionSpacing.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  event.timestamp,
                  style: TextStyle(
                    fontSize: 13.0,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2.0),
                Text(
                  event.title,
                  style: TextStyle(
                    fontSize: 15.0,
                    fontWeight: isLast ? FontWeight.w700 : FontWeight.w500,
                    color: scheme.onSurface,
                  ),
                ),
                if (event.note != null) ...<Widget>[
                  const SizedBox(height: 6.0),
                  Text(
                    event.note!,
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.4,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailsTab extends StatelessWidget {
  const _DetailsTab({
    required this.record,
    required this.src,
    required this.dst,
  });

  final TransferRecord record;
  final CurrencySpec src;
  final CurrencySpec dst;

  @override
  Widget build(BuildContext context) {
    final int rateDec = record.exchangeRate >= 100 ? 2 : 4;
    final List<(String, String)> rows = <(String, String)>[
      ('Reference ID', record.referenceCode),
      ('You sent', src.format(record.sourceAmount)),
      ('Our fee', src.format(record.feeAmount)),
      (
        'Exchange rate',
        '1 ${src.code} = ${formatGroupedNumber(record.exchangeRate, decimals: rateDec)} ${dst.code}',
      ),
      ('Recipient gets', dst.format(record.targetAmount)),
      ('Payment rail', record.rail),
      ('Date', record.dateLabel),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (int i = 0; i < rows.length; i++) ...<Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12.0),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    rows[i].$1,
                    style: TextStyle(
                      fontSize: 14.0,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: OrionSpacing.space12),
                Flexible(
                  child: Text(
                    rows[i].$2,
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onSurface,
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (i < rows.length - 1)
            Divider(
              height: 1.0,
              thickness: 1.0,
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
        ],
      ],
    );
  }
}

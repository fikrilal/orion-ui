import 'package:flutter/material.dart';
import 'package:orion_ui/orion_ui.dart';

import 'package:orion_ui_example/examples/transfers/state/transfers_controller.dart';
import 'package:orion_ui_example/examples/transfers/state/transfers_models.dart';
import 'package:orion_ui_example/examples/transfers/state/transfers_seed_data.dart';
import 'package:orion_ui_example/examples/transfers/widgets/currency_flag.dart';
import 'package:orion_ui_example/examples/transfers/widgets/transaction_row.dart';

/// Opens the multi-currency Wallet Balances drawer (`useRootNavigator: false`).
Future<void> showBalancesSheet({
  required BuildContext context,
  required TransfersController controller,
}) {
  return showOrionBottomSheet<void>(
    context: context,
    useRootNavigator: false,
    detents: const <double>[0.68, 0.92],
    title: 'Wallet balances',
    subtitle: 'Tap any balance to fund your next transfer',
    builder: (BuildContext sheetContext, ScrollController scrollController) {
      return ListenableBuilder(
        listenable: controller,
        builder: (BuildContext ctx, Widget? _) {
          final ColorScheme scheme = Theme.of(ctx).colorScheme;
          return ListView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(
              OrionSpacing.space20,
              OrionSpacing.space8,
              OrionSpacing.space20,
              OrionSpacing.space24,
            ),
            children: <Widget>[
              Text(
                'Total value (USD)',
                style: TextStyle(
                  fontSize: 12.5,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4.0),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: OrionCounter(
                    value: controller.totalBalanceUsd,
                    fractionDigits: 2,
                    thousandSeparator: ',',
                    prefix: r'$',
                    textStyle: TextStyle(
                      fontSize: 28.0,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                      color: scheme.onSurface,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: OrionSpacing.space16),
              for (final CurrencySpec spec in TransfersSeedData.currencies)
                OrionPressable(
                  onTap: () {
                    controller.setSourceCurrency(spec.code);
                    OrionBottomSheet.dismissOf<void>(sheetContext);
                  },
                  pressedScale: 0.99,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 11.0),
                    child: Row(
                      children: <Widget>[
                        CurrencyFlag(code: spec.code, size: 32.0),
                        const SizedBox(width: OrionSpacing.space12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                spec.code,
                                style: TextStyle(
                                  fontSize: 15.0,
                                  fontWeight: FontWeight.w700,
                                  color: scheme.onSurface,
                                ),
                              ),
                              Text(
                                spec.name,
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
                        const SizedBox(width: OrionSpacing.space8),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerEnd,
                            child: OrionCounter(
                              value: controller.balanceOf(spec.code),
                              fractionDigits: spec.decimals,
                              thousandSeparator: ',',
                              prefix: spec.symbol,
                              textStyle: TextStyle(
                                fontSize: 15.0,
                                fontWeight: FontWeight.w700,
                                color: scheme.onSurface,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      );
    },
  );
}

/// Opens the full swipe-to-archive Transactions sheet (`useRootNavigator: false`).
Future<void> showAllTransactionsSheet({
  required BuildContext context,
  required TransfersController controller,
  required OrionToastController toastController,
  required ValueChanged<TransferRecord> onSelectRecord,
}) {
  return showOrionBottomSheet<void>(
    context: context,
    useRootNavigator: false,
    detents: const <double>[0.65, 0.92],
    title: 'Transactions',
    subtitle: 'Swipe left to archive · Tap any row for timeline',
    builder: (BuildContext sheetContext, ScrollController scrollController) {
      return ListenableBuilder(
        listenable: controller,
        builder: (BuildContext ctx, Widget? _) {
          final ColorScheme scheme = Theme.of(ctx).colorScheme;
          final bool isDark = Theme.of(ctx).brightness == Brightness.dark;
          final Color sheetBg = isDark
              ? scheme.surfaceContainer
              : scheme.surface;
          final List<TransferRecord> list = controller.transfers;
          if (list.isEmpty) {
            return Padding(
              padding: const EdgeInsets.all(OrionSpacing.space32),
              child: Center(
                child: Text(
                  'No recent transactions',
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
              ),
            );
          }
          return ListView.builder(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(
              OrionSpacing.space20,
              OrionSpacing.space8,
              OrionSpacing.space20,
              OrionSpacing.space24,
            ),
            itemCount: list.length,
            itemBuilder: (BuildContext _, int index) {
              final TransferRecord item = list[index];
              return OrionSwipeActionRow(
                key: ValueKey<String>('swipe-tx-${item.id}'),
                trailingFullSwipe: true,
                style: OrionSwipeStyle(
                  borderRadius: BorderRadius.circular(OrionRadii.radius12),
                ),
                trailing: <OrionSwipeAction>[
                  OrionSwipeAction(
                    icon: const Icon(Icons.archive_outlined),
                    label: 'Archive',
                    onPressed: () {
                      final (TransferRecord, int)? archived = controller
                          .archiveTransfer(item.id);
                      if (archived == null) return;
                      OrionToast.show(
                        'Archived transfer to ${archived.$1.counterparty}',
                        controller: toastController,
                        action: OrionToastAction(
                          label: 'Undo',
                          onPressed: () => controller.restoreTransfer(
                            archived.$1,
                            archived.$2,
                          ),
                        ),
                      );
                    },
                  ),
                ],
                child: ColoredBox(
                  color: sheetBg,
                  child: TransactionRow(
                    record: item,
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      onSelectRecord(item);
                    },
                  ),
                ),
              );
            },
          );
        },
      );
    },
  );
}

/// Opens the delivery speed `OrionRadioGroup` sheet (`useRootNavigator: false`).
Future<void> showDeliverySpeedSheet({
  required BuildContext context,
  required TransfersController controller,
}) {
  return showOrionBottomSheet<void>(
    context: context,
    useRootNavigator: false,
    fitContent: true,
    title: 'Delivery speed',
    subtitle: 'All rails lock in the live mid-market rate',
    builder: (BuildContext sheetContext, ScrollController scrollController) {
      return ListenableBuilder(
        listenable: controller,
        builder: (BuildContext ctx, Widget? _) {
          final CurrencySpec src = controller.sourceSpec;
          return SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(
              OrionSpacing.space20,
              OrionSpacing.space8,
              OrionSpacing.space20,
              OrionSpacing.space24,
            ),
            child: OrionRadioGroup<TransferSpeed>(
              value: controller.speed,
              variant: OrionRadioGroupVariant.card,
              options: <OrionRadioOption<TransferSpeed>>[
                for (final TransferSpeed option in TransferSpeed.values)
                  OrionRadioOption<TransferSpeed>(
                    value: option,
                    label: option.label,
                    subtitle:
                        '${option.arrivalLabel} · '
                        '${(option.feePercent * 100).toStringAsFixed(2)}% + '
                        '${src.format(option.flatFeeUsd * src.ratePerUsd, includeSymbol: true)}',
                  ),
              ],
              onChanged: (TransferSpeed next) {
                controller.setSpeed(next);
                OrionBottomSheet.dismissOf<void>(sheetContext);
              },
            ),
          );
        },
      );
    },
  );
}

/// Opens the exchange rate alert sheet (`OrionSwitch` + `OrionSlider`).
Future<void> showRateAlertSheet({
  required BuildContext context,
  required TransfersController controller,
  required OrionToastController toastController,
}) {
  return showOrionBottomSheet<void>(
    context: context,
    useRootNavigator: false,
    fitContent: true,
    title: 'Exchange rate alerts',
    subtitle:
        'Notify when ${controller.sourceCurrency}/${controller.targetCurrency} reaches target',
    builder: (BuildContext sheetContext, ScrollController scrollController) {
      return ListenableBuilder(
        listenable: controller,
        builder: (BuildContext ctx, Widget? _) {
          final ColorScheme scheme = Theme.of(ctx).colorScheme;
          final double targetRate =
              controller.currentRate *
              (1.0 + controller.rateAlertDeltaPercent / 100.0);
          final int dec = controller.currentRate >= 100 ? 2 : 4;
          return SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(
              OrionSpacing.space20,
              OrionSpacing.space8,
              OrionSpacing.space20,
              OrionSpacing.space24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OrionSwitch(
                  label: 'Alert when rate improves',
                  subtitle: 'Instant push when mid-market crosses target',
                  value: controller.rateAlertEnabled,
                  onChanged: (bool v) => controller.updateRateAlert(enabled: v),
                ),
                const SizedBox(height: OrionSpacing.space20),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Target boost',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14.0,
                          fontWeight: FontWeight.w600,
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: OrionSpacing.space8),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerEnd,
                        child: Text(
                          '+${controller.rateAlertDeltaPercent.toStringAsFixed(1)}% (${formatGroupedNumber(targetRate, decimals: dec)})',
                          style: TextStyle(
                            fontSize: 13.5,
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
                const SizedBox(height: OrionSpacing.space8),
                OrionSlider(
                  min: 0.5,
                  max: 3.0,
                  step: 0.5,
                  allowTrackTap: true,
                  value: controller.rateAlertDeltaPercent,
                  onChanged: controller.rateAlertEnabled
                      ? (double v) =>
                            controller.updateRateAlert(deltaPercent: v)
                      : null,
                ),
                const SizedBox(height: OrionSpacing.space20),
                OrionButton(
                  label: 'Save alert',
                  isExpanded: true,
                  style: OrionButtonStyle(
                    borderRadius: BorderRadius.circular(OrionRadii.radiusPill),
                  ),
                  onPressed: () {
                    OrionBottomSheet.dismissOf<void>(sheetContext);
                    OrionToast.success(
                      controller.rateAlertEnabled
                          ? 'Rate alert set for ${controller.sourceCurrency} → ${controller.targetCurrency}'
                          : 'Rate alerts paused',
                      controller: toastController,
                    );
                  },
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

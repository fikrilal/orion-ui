import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:orion_ui/orion_ui.dart';

import 'package:orion_ui_example/examples/transfers/state/transfers_controller.dart';
import 'package:orion_ui_example/examples/transfers/state/transfers_models.dart';
import 'package:orion_ui_example/examples/transfers/widgets/currency_flag.dart';
import 'package:orion_ui_example/examples/transfers/widgets/fx_sparkline_chart.dart';
import 'package:orion_ui_example/examples/transfers/widgets/wise_surface_card.dart';

/// Elevated Wise-style Transfer calculator card with 30-day FX sparkline,
/// live rolling rate counter, borderless amount pills with overlapping circular
/// swap button, 2-column fees/arrival capsule, Send CTA, and rate-alert row.
class TransferCalculatorCard extends StatelessWidget {
  const TransferCalculatorCard({
    super.key,
    required this.controller,
    required this.amountController,
    required this.onPickSourceCurrency,
    required this.onPickTargetCurrency,
    required this.onOpenSpeedSheet,
    required this.onOpenSendScreen,
    required this.onOpenRateAlertSheet,
  });

  final TransfersController controller;
  final TextEditingController amountController;
  final VoidCallback onPickSourceCurrency;
  final VoidCallback onPickTargetCurrency;
  final VoidCallback onOpenSpeedSheet;
  final VoidCallback onOpenSendScreen;
  final VoidCallback onOpenRateAlertSheet;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final CurrencySpec src = controller.sourceSpec;
    final CurrencySpec dst = controller.targetSpec;
    final int rateDec = controller.currentRate >= 100 ? 2 : 4;
    final Color pillBg = isDark
        ? scheme.surfaceContainerHighest
        : scheme.surfaceContainerHigh;
    final Color cardSurface = isDark ? scheme.surfaceContainer : scheme.surface;

    return WiseSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'Transfer calculator',
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w500,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: OrionSpacing.space16),
          FxSparklineChart(
            points: controller.sparklinePoints(src.code, dst.code),
            rateDecimals: rateDec,
            isLoading: controller.isRefreshingFx,
          ),
          const SizedBox(height: OrionSpacing.space16),
          OrionSkeleton(
            isLoading: controller.isRefreshingFx,
            width: 190.0,
            height: 22.0,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    '1 ${src.code} = ',
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      color: scheme.onSurface,
                    ),
                  ),
                  OrionCounter(
                    value: controller.currentRate,
                    fractionDigits: rateDec,
                    thousandSeparator: ',',
                    textStyle: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      color: scheme.onSurface,
                    ),
                  ),
                  Text(
                    ' ${dst.code}',
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      color: scheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: OrionSpacing.space16),
          _AmountPillsStack(
            controller: controller,
            amountController: amountController,
            pillBg: pillBg,
            cardSurface: cardSurface,
            onPickSource: onPickSourceCurrency,
            onPickTarget: onPickTargetCurrency,
          ),
          if (controller.amountError != null) ...<Widget>[
            const SizedBox(height: OrionSpacing.space8),
            Text(
              controller.amountError!,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: scheme.error,
              ),
            ),
          ],
          const SizedBox(height: OrionSpacing.space12),
          _FeesSummaryCapsule(
            feeLabel: src.format(controller.feeAmount),
            arrivalLabel: controller.speed.arrivalLabel,
            onTap: onOpenSpeedSheet,
          ),
          const SizedBox(height: OrionSpacing.space16),
          OrionButton(
            key: const ValueKey<String>('transfers-send-cta'),
            label: 'Send',
            isExpanded: true,
            size: OrionButtonSize.large,
            style: OrionButtonStyle(
              borderRadius: BorderRadius.circular(OrionRadii.radiusPill),
            ),
            onPressed: controller.canProceed ? onOpenSendScreen : null,
          ),
          const SizedBox(height: OrionSpacing.space16),
          OrionPressable(
            onTap: onOpenRateAlertSheet,
            pressedScale: 0.99,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4.0),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 40.0,
                    height: 40.0,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: Icon(
                      Icons.notifications_none_rounded,
                      size: 19.0,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(width: OrionSpacing.space12),
                  Expanded(
                    child: Text(
                      'Get exchange rate alerts',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface,
                      ),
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
        ],
      ),
    );
  }
}

class _AmountPillsStack extends StatelessWidget {
  const _AmountPillsStack({
    required this.controller,
    required this.amountController,
    required this.pillBg,
    required this.cardSurface,
    required this.onPickSource,
    required this.onPickTarget,
  });

  final TransfersController controller;
  final TextEditingController amountController;
  final Color pillBg;
  final Color cardSurface;
  final VoidCallback onPickSource;
  final VoidCallback onPickTarget;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final CurrencySpec src = controller.sourceSpec;
    final CurrencySpec dst = controller.targetSpec;

    return Stack(
      alignment: Alignment.center,
      children: <Widget>[
        Column(
          children: <Widget>[
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: OrionSpacing.space16,
                vertical: 12.0,
              ),
              decoration: BoxDecoration(
                color: pillBg,
                borderRadius: BorderRadius.circular(16.0),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: TextField(
                      key: const ValueKey<String>('transfers-amount-input'),
                      controller: amountController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: <TextInputFormatter>[
                        LengthLimitingTextInputFormatter(14),
                      ],
                      style: TextStyle(
                        fontSize: 20.0,
                        fontWeight: FontWeight.w800,
                        color: scheme.onSurface,
                        fontFeatures: const <FontFeature>[
                          FontFeature.tabularFigures(),
                        ],
                      ),
                      decoration: InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                        hintText: '0',
                        hintStyle: TextStyle(
                          fontSize: 20.0,
                          fontWeight: FontWeight.w800,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      onChanged: controller.setAmountText,
                    ),
                  ),
                  const SizedBox(width: OrionSpacing.space8),
                  _CurrencyPillTrigger(
                    key: const ValueKey<String>('transfers-source-currency'),
                    code: src.code,
                    onTap: onPickSource,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10.0),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: OrionSpacing.space16,
                vertical: 14.0,
              ),
              decoration: BoxDecoration(
                color: pillBg,
                borderRadius: BorderRadius.circular(16.0),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: OrionSkeleton(
                          isLoading: controller.isRefreshingFx,
                          width: 110.0,
                          height: 24.0,
                          child: OrionCounter(
                            value: controller.recipientReceives,
                            fractionDigits: dst.decimals,
                            thousandSeparator: ',',
                            textStyle: TextStyle(
                              fontSize: 20.0,
                              fontWeight: FontWeight.w800,
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: OrionSpacing.space8),
                  _CurrencyPillTrigger(
                    key: const ValueKey<String>('transfers-target-currency'),
                    code: dst.code,
                    onTap: onPickTarget,
                  ),
                ],
              ),
            ),
          ],
        ),
        Semantics(
          button: true,
          label: 'Swap currencies',
          child: OrionPressable(
            key: const ValueKey<String>('transfers-swap-currencies'),
            onTap: controller.swapCurrencies,
            pressedScale: 0.90,
            child: SizedBox(
              width: OrionSizing.minHitTarget,
              height: OrionSizing.minHitTarget,
              child: Center(
                child: Container(
                  width: 38.0,
                  height: 38.0,
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: cardSurface, width: 3.0),
                  ),
                  child: Icon(
                    Icons.swap_vert_rounded,
                    size: 18.0,
                    color: scheme.onPrimary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FeesSummaryCapsule extends StatelessWidget {
  const _FeesSummaryCapsule({
    required this.feeLabel,
    required this.arrivalLabel,
    required this.onTap,
  });

  final String feeLabel;
  final String arrivalLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return OrionPressable(
      onTap: onTap,
      pressedScale: 0.99,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: OrionSpacing.space12,
          vertical: 12.0,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14.0),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                children: <Widget>[
                  Text(
                    'Includes fees',
                    style: TextStyle(
                      fontSize: 12.0,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2.0),
                  Text(
                    feeLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(width: 1.0, height: 30.0, color: scheme.outlineVariant),
            Expanded(
              child: Column(
                children: <Widget>[
                  Text(
                    'Should arrive',
                    style: TextStyle(
                      fontSize: 12.0,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2.0),
                  Text(
                    arrivalLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CurrencyPillTrigger extends StatelessWidget {
  const _CurrencyPillTrigger({
    super.key,
    required this.code,
    required this.onTap,
  });

  final String code;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return OrionPressable(
      onTap: onTap,
      pressedScale: 0.95,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 2.0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            CurrencyFlag(code: code, size: 24.0),
            const SizedBox(width: 7.0),
            Text(
              code,
              style: TextStyle(
                fontSize: 16.0,
                fontWeight: FontWeight.w800,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(width: 2.0),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 18.0,
              color: scheme.onSurface,
            ),
          ],
        ),
      ),
    );
  }
}

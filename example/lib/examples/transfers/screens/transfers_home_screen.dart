import 'package:flutter/material.dart';
import 'package:orion_ui/orion_ui.dart';

import 'package:orion_ui_example/examples/transfers/screens/currency_picker_screen.dart';
import 'package:orion_ui_example/examples/transfers/screens/transfer_detail_screen.dart';
import 'package:orion_ui_example/examples/transfers/screens/transfers_send_screen.dart';
import 'package:orion_ui_example/examples/transfers/state/transfers_controller.dart';
import 'package:orion_ui_example/examples/transfers/state/transfers_models.dart';
import 'package:orion_ui_example/examples/transfers/state/transfers_seed_data.dart';
import 'package:orion_ui_example/examples/transfers/widgets/currency_flag.dart';
import 'package:orion_ui_example/examples/transfers/widgets/transaction_row.dart';
import 'package:orion_ui_example/examples/transfers/widgets/transfer_calculator_card.dart';
import 'package:orion_ui_example/examples/transfers/widgets/transfers_sheets.dart';
import 'package:orion_ui_example/examples/transfers/widgets/wise_surface_card.dart';

/// Wise-inspired Transfers Home screen with calm spatial rhythm, elevated
/// Transactions and Transfer calculator cards, and responsive desktop split.
class TransfersHomeScreen extends StatefulWidget {
  const TransfersHomeScreen({
    super.key,
    required this.controller,
    required this.toastController,
  });

  final TransfersController controller;
  final OrionToastController toastController;

  @override
  State<TransfersHomeScreen> createState() => _TransfersHomeScreenState();
}

class _TransfersHomeScreenState extends State<TransfersHomeScreen> {
  late final TextEditingController _amountController;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: widget.controller.amountText,
    );
    widget.controller.addListener(_syncAmountText);
  }

  void _syncAmountText() {
    if (_amountController.text != widget.controller.amountText) {
      _amountController.value = TextEditingValue(
        text: widget.controller.amountText,
        selection: TextSelection.collapsed(
          offset: widget.controller.amountText.length,
        ),
      );
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_syncAmountText);
    _amountController.dispose();
    super.dispose();
  }

  void _openSendScreen() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (BuildContext _) => TransfersSendScreen(
          controller: widget.controller,
          toastController: widget.toastController,
        ),
      ),
    );
  }

  void _openTransferDetail(TransferRecord record) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (BuildContext _) => TransferDetailScreen(
          record: record,
          controller: widget.controller,
          toastController: widget.toastController,
        ),
      ),
    );
  }

  Future<void> _pickCurrency({required bool isSource}) async {
    final TransfersController c = widget.controller;
    final String? code = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (BuildContext _) => CurrencyPickerScreen(
          title: isSource ? 'Select currency to send' : 'Select their currency',
          selectedCode: isSource ? c.sourceCurrency : c.targetCurrency,
          recentCodes: c.recentCurrencies,
        ),
      ),
    );
    if (code == null || !mounted) return;
    if (isSource) {
      c.setSourceCurrency(code);
    } else {
      c.setTargetCurrency(code);
    }
  }

  Widget _buildHeader(BuildContext context, TransfersController c) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final OrionButtonStyle pillRadius = OrionButtonStyle(
      borderRadius: BorderRadius.circular(OrionRadii.radiusPill),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            OrionAvatar(
              initials: 'AF',
              size: OrionAvatarSize.medium,
              status: OrionAvatarStatus.online,
              semanticLabel: 'Account profile AF',
              onTap: () => showBalancesSheet(context: context, controller: c),
            ),
            OrionButton(
              key: const ValueKey<String>('transfers-refresh-fx'),
              label: 'Refresh FX',
              variant: OrionButtonVariant.bordered,
              size: OrionButtonSize.small,
              isLoading: c.isRefreshingFx,
              leading: const Icon(Icons.refresh_rounded, size: 15.0),
              style: pillRadius,
              onPressed: c.refreshFx,
            ),
          ],
        ),
        const SizedBox(height: OrionSpacing.space16),
        Text(
          'Home',
          style: TextStyle(
            fontSize: 28.0,
            height: 1.15,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
            color: scheme.onSurface,
          ),
        ),
        const SizedBox(height: OrionSpacing.space12),
        Wrap(
          spacing: 10.0,
          runSpacing: 8.0,
          children: <Widget>[
            OrionButton(
              key: const ValueKey<String>('transfers-home-send'),
              label: 'Send',
              size: OrionButtonSize.medium,
              style: pillRadius.copyWith(
                padding: const EdgeInsets.symmetric(horizontal: 22.0),
              ),
              onPressed: _openSendScreen,
            ),
            OrionButton(
              label: 'Balances',
              size: OrionButtonSize.medium,
              leading: const Icon(
                Icons.account_balance_wallet_outlined,
                size: 16.0,
              ),
              style: OrionButtonStyle(
                background: WidgetStatePropertyAll<Color?>(
                  scheme.primaryContainer,
                ),
                foreground: WidgetStatePropertyAll<Color?>(
                  scheme.onPrimaryContainer,
                ),
                borderRadius: BorderRadius.circular(OrionRadii.radiusPill),
                padding: const EdgeInsets.symmetric(horizontal: 18.0),
              ),
              onPressed: () {
                showBalancesSheet(context: context, controller: c);
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTransactionsCard(BuildContext context, TransfersController c) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final List<TransferRecord> recent = c.transfers.take(3).toList();
    return WiseSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          OrionPressable(
            onTap: () => showAllTransactionsSheet(
              context: context,
              controller: c,
              toastController: widget.toastController,
              onSelectRecord: _openTransferDetail,
            ),
            pressedScale: 0.99,
            child: Row(
              children: <Widget>[
                Text(
                  'Transactions',
                  style: TextStyle(
                    fontSize: 15.0,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(width: 4.0),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 18.0,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
          const SizedBox(height: OrionSpacing.space12),
          if (recent.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(
                vertical: OrionSpacing.space12,
              ),
              child: Text(
                'No transfers yet. Tap Send to start.',
                style: TextStyle(
                  fontSize: 13.5,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            )
          else
            for (final TransferRecord record in recent)
              TransactionRow(
                key: ValueKey<String>('transfers-tx-${record.id}'),
                record: record,
                onTap: () => _openTransferDetail(record),
              ),
        ],
      ),
    );
  }

  Widget _buildQuickBalancesCard(BuildContext context, TransfersController c) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final List<CurrencySpec> featured = TransfersSeedData.currencies
        .take(4)
        .toList();
    return WiseSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          OrionPressable(
            onTap: () => showBalancesSheet(context: context, controller: c),
            pressedScale: 0.99,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  'Balances',
                  style: TextStyle(
                    fontSize: 15.0,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurface,
                  ),
                ),
                Text(
                  'View all',
                  style: TextStyle(
                    fontSize: 13.0,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
                    decorationColor: scheme.onSurface,
                    color: scheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: OrionSpacing.space12),
          for (final CurrencySpec spec in featured)
            OrionPressable(
              onTap: () => c.setSourceCurrency(spec.code),
              pressedScale: 0.99,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 9.0),
                child: Row(
                  children: <Widget>[
                    CurrencyFlag(code: spec.code, size: 28.0),
                    const SizedBox(width: OrionSpacing.space12),
                    Expanded(
                      child: Text(
                        spec.code,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                    OrionCounter(
                      value: c.balanceOf(spec.code),
                      fractionDigits: spec.decimals,
                      thousandSeparator: ',',
                      prefix: spec.symbol,
                      textStyle: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (BuildContext context, Widget? _) {
        final TransfersController c = widget.controller;
        final Widget calculator = TransferCalculatorCard(
          controller: c,
          amountController: _amountController,
          onPickSourceCurrency: () => _pickCurrency(isSource: true),
          onPickTargetCurrency: () => _pickCurrency(isSource: false),
          onOpenSpeedSheet: () =>
              showDeliverySpeedSheet(context: context, controller: c),
          onOpenSendScreen: _openSendScreen,
          onOpenRateAlertSheet: () => showRateAlertSheet(
            context: context,
            controller: c,
            toastController: widget.toastController,
          ),
        );

        return LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final bool isWide = constraints.maxWidth >= 760.0;
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                isWide ? OrionSpacing.space32 : OrionSpacing.space20,
                OrionSpacing.space16,
                isWide ? OrionSpacing.space32 : OrionSpacing.space20,
                OrionSpacing.space32,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1040.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      _buildHeader(context, c),
                      const SizedBox(height: OrionSpacing.space20),
                      if (isWide)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Expanded(flex: 6, child: calculator),
                            const SizedBox(width: OrionSpacing.space24),
                            Expanded(
                              flex: 5,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  _buildTransactionsCard(context, c),
                                  const SizedBox(height: OrionSpacing.space20),
                                  _buildQuickBalancesCard(context, c),
                                ],
                              ),
                            ),
                          ],
                        )
                      else ...<Widget>[
                        _buildTransactionsCard(context, c),
                        const SizedBox(height: OrionSpacing.space20),
                        calculator,
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

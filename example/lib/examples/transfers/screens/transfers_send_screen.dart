import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:orion_ui/orion_ui.dart';

import 'package:orion_ui_example/examples/transfers/screens/currency_picker_screen.dart';
import 'package:orion_ui_example/examples/transfers/state/transfers_controller.dart';
import 'package:orion_ui_example/examples/transfers/state/transfers_models.dart';
import 'package:orion_ui_example/examples/transfers/widgets/currency_flag.dart';
import 'package:orion_ui_example/examples/transfers/widgets/transfers_sheets.dart';
import 'package:orion_ui_example/examples/transfers/widgets/wise_surface_card.dart';

/// Wise-inspired Send flow featuring an open vertical From/To canvas, huge
/// right-aligned tabular amounts, calm bottom Continue dock, and 2FA OTP
/// authorization dialog.
class TransfersSendScreen extends StatefulWidget {
  const TransfersSendScreen({
    super.key,
    required this.controller,
    required this.toastController,
  });

  final TransfersController controller;
  final OrionToastController toastController;

  @override
  State<TransfersSendScreen> createState() => _TransfersSendScreenState();
}

class _TransfersSendScreenState extends State<TransfersSendScreen> {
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

  Future<void> _pickCurrency({required bool isSource}) async {
    final TransfersController c = widget.controller;
    final String? chosen = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (BuildContext _) => CurrencyPickerScreen(
          title: isSource ? 'Select currency to send' : 'Select their currency',
          selectedCode: isSource ? c.sourceCurrency : c.targetCurrency,
          recentCodes: c.recentCurrencies,
        ),
      ),
    );
    if (chosen == null || !mounted) return;
    if (isSource) {
      c.setSourceCurrency(chosen);
    } else {
      c.setTargetCurrency(chosen);
    }
  }

  Future<void> _pickRecipientSheet() async {
    final bool? pickAnother = await showOrionBottomSheet<bool>(
      context: context,
      useRootNavigator: false,
      detents: const <double>[0.68, 0.92],
      title: 'Send to',
      subtitle: 'Pick a verified recipient or change target currency',
      builder: (BuildContext sheetContext, ScrollController scrollController) {
        final ColorScheme scheme = Theme.of(sheetContext).colorScheme;
        return ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(
            OrionSpacing.space20,
            OrionSpacing.space4,
            OrionSpacing.space20,
            OrionSpacing.space24,
          ),
          children: <Widget>[
            for (final Recipient recipient in widget.controller.recipients)
              OrionPressable(
                onTap: () {
                  widget.controller.selectRecipient(recipient);
                  OrionBottomSheet.dismissOf<bool>(sheetContext, false);
                },
                pressedScale: 0.99,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 11.0),
                  child: Row(
                    children: <Widget>[
                      OrionAvatar(
                        initials: recipient.initials,
                        size: OrionAvatarSize.medium,
                      ),
                      const SizedBox(width: OrionSpacing.space12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              recipient.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 15.0,
                                fontWeight: FontWeight.w600,
                                color: scheme.onSurface,
                              ),
                            ),
                            Text(
                              '${recipient.currencyCode} · ${recipient.bankHint}',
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
                      CurrencyFlag(code: recipient.currencyCode, size: 22.0),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: OrionSpacing.space8),
            OrionButton(
              label: 'Pick another currency',
              variant: OrionButtonVariant.bordered,
              isExpanded: true,
              style: OrionButtonStyle(
                borderRadius: BorderRadius.circular(OrionRadii.radiusPill),
              ),
              onPressed: () {
                OrionBottomSheet.dismissOf<bool>(sheetContext, true);
              },
            ),
          ],
        );
      },
    );
    if (pickAnother == true && mounted) {
      await _pickCurrency(isSource: false);
    }
  }

  Future<void> _openAuthorizeDialog() async {
    final TransfersController c = widget.controller;
    if (!c.canProceed) return;

    final String? pin = await showOrionDialog<String>(
      context: context,
      useRootNavigator: false,
      builder: (BuildContext _) => _AuthorizeTransferDialog(
        summary:
            'Send ${c.sourceSpec.format(c.amount)} to ${c.selectedRecipient.name} (${c.targetSpec.format(c.recipientReceives)}).',
      ),
    );
    if (pin == null || !mounted) return;

    final CurrencySpec targetSpec = c.targetSpec;
    final Future<TransferRecord> submission = c.submitTransfer(pin: pin);
    unawaited(
      OrionToast.promise<TransferRecord>(
        submission,
        controller: widget.toastController,
        loading: 'Sending transfer...',
        loadingDescription: 'Securing ${c.speed.label.toLowerCase()} rail',
        success: (TransferRecord r) =>
            'Sent ${targetSpec.format(r.targetAmount)} to ${r.counterparty}',
        successDescription: (TransferRecord r) =>
            'Ref ${r.referenceCode} · ${r.rail}',
        error: (Object err) => 'Could not complete transfer',
      ),
    );

    try {
      await submission;
      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        Navigator.of(context).pop();
      }
    } catch (_) {
      // Error surfaced via OrionToast.promise.
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (BuildContext context, Widget? _) {
        final TransfersController c = widget.controller;
        final CurrencySpec src = c.sourceSpec;
        final CurrencySpec dst = c.targetSpec;
        final Recipient recipient = c.selectedRecipient;
        final int rateDec = c.currentRate >= 100 ? 2 : 4;

        return Scaffold(
          backgroundColor: scheme.surface,
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560.0),
                child: Column(
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                      child: Row(
                        children: <Widget>[
                          WiseCircleIconButton(
                            icon: Icons.arrow_back_rounded,
                            semanticLabel: 'Back',
                            onTap: () => Navigator.of(context).pop(),
                          ),
                          const SizedBox(width: OrionSpacing.space12),
                          Expanded(
                            child: Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: OrionPressable(
                                onTap: c.refreshFx,
                                pressedScale: 0.96,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14.0,
                                    vertical: 8.0,
                                  ),
                                  decoration: BoxDecoration(
                                    color: scheme.surfaceContainerHigh,
                                    borderRadius: BorderRadius.circular(
                                      OrionRadii.radiusPill,
                                    ),
                                  ),
                                  child: OrionSkeleton(
                                    isLoading: c.isRefreshingFx,
                                    width: 140.0,
                                    height: 16.0,
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: <Widget>[
                                          Text(
                                            '1 ${src.code} = ${formatGroupedNumber(c.currentRate, decimals: rateDec)} ${dst.code}',
                                            style: TextStyle(
                                              fontSize: 13.0,
                                              fontWeight: FontWeight.w600,
                                              color: scheme.onSurface,
                                              fontFeatures: const <FontFeature>[
                                                FontFeature.tabularFigures(),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 4.0),
                                          Icon(
                                            Icons.chevron_right_rounded,
                                            size: 16.0,
                                            color: scheme.onSurfaceVariant,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(OrionSpacing.space20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            _SelectorRow(
                              label: 'From',
                              leading: CurrencyFlag(code: src.code, size: 20.0),
                              text: 'Bank balance · ${src.code}',
                              onTap: c.isSubmitting
                                  ? null
                                  : () => _pickCurrency(isSource: true),
                            ),
                            const SizedBox(height: OrionSpacing.space8),
                            TextField(
                              controller: _amountController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              textAlign: TextAlign.end,
                              inputFormatters: <TextInputFormatter>[
                                LengthLimitingTextInputFormatter(14),
                              ],
                              style: TextStyle(
                                fontSize: 40.0,
                                height: 1.15,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -1.0,
                                color: scheme.onSurface,
                                fontFeatures: const <FontFeature>[
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                                hintText: '0',
                                hintStyle: TextStyle(
                                  fontSize: 40.0,
                                  fontWeight: FontWeight.w800,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                              onChanged: c.setAmountText,
                            ),
                            const SizedBox(height: 6.0),
                            Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: Text(
                                c.amountError ??
                                    'Available: ${src.format(c.balanceOf(src.code), includeSymbol: true)}',
                                textAlign: TextAlign.end,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: c.amountError != null
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: c.amountError != null
                                      ? scheme.error
                                      : scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                            const SizedBox(height: 32.0),
                            _SelectorRow(
                              label: 'To',
                              leading: OrionAvatar(
                                initials: recipient.initials,
                                size: OrionAvatarSize.extraSmall,
                              ),
                              text: '${recipient.name} · ${dst.code}',
                              onTap: c.isSubmitting
                                  ? null
                                  : _pickRecipientSheet,
                            ),
                            const SizedBox(height: OrionSpacing.space12),
                            Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: AlignmentDirectional.centerEnd,
                                child: OrionSkeleton(
                                  isLoading: c.isRefreshingFx,
                                  width: 180.0,
                                  height: 44.0,
                                  child: OrionCounter(
                                    value: c.recipientReceives,
                                    fractionDigits: dst.decimals,
                                    thousandSeparator: ',',
                                    textStyle: TextStyle(
                                      fontSize: 40.0,
                                      height: 1.15,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -1.0,
                                      color: scheme.onSurface,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: scheme.surface,
                        border: Border(
                          top: BorderSide(color: scheme.outlineVariant),
                        ),
                      ),
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                      child: Container(
                        padding: const EdgeInsets.all(OrionSpacing.space12),
                        decoration: BoxDecoration(
                          color: isDark
                              ? scheme.surfaceContainer
                              : scheme.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(20.0),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Icon(
                                  Icons.info_outline_rounded,
                                  size: 16.0,
                                  color: scheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: OrionSpacing.space8),
                                Expanded(
                                  child: Text(
                                    'Includes ${src.format(c.feeAmount)} fee · ${c.speed.arrivalLabel}',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: scheme.onSurface,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: OrionSpacing.space8),
                                OrionPressable(
                                  onTap: c.isSubmitting
                                      ? null
                                      : () => showDeliverySpeedSheet(
                                          context: context,
                                          controller: c,
                                        ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6.0,
                                      vertical: 4.0,
                                    ),
                                    child: Text(
                                      'Change speed',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        decoration: TextDecoration.underline,
                                        decorationColor: scheme.onSurface,
                                        color: scheme.onSurface,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: OrionSpacing.space12),
                            OrionButton(
                              key: const ValueKey<String>(
                                'transfers-confirm-send',
                              ),
                              label: 'Continue',
                              isExpanded: true,
                              size: OrionButtonSize.large,
                              isLoading: c.isSubmitting,
                              style: OrionButtonStyle(
                                borderRadius: BorderRadius.circular(
                                  OrionRadii.radiusPill,
                                ),
                              ),
                              onPressed: c.canProceed
                                  ? () {
                                      unawaited(_openAuthorizeDialog());
                                    }
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SelectorRow extends StatelessWidget {
  const _SelectorRow({
    required this.label,
    required this.leading,
    required this.text,
    required this.onTap,
  });

  final String label;
  final Widget leading;
  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Row(
      children: <Widget>[
        Text(
          label,
          style: TextStyle(
            fontSize: 15.0,
            fontWeight: FontWeight.w600,
            color: scheme.onSurface,
          ),
        ),
        const SizedBox(width: OrionSpacing.space12),
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: OrionPressable(
              onTap: onTap,
              pressedScale: 0.97,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12.0,
                  vertical: 8.0,
                ),
                decoration: BoxDecoration(
                  color: scheme.surface,
                  borderRadius: BorderRadius.circular(OrionRadii.radiusPill),
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    leading,
                    const SizedBox(width: OrionSpacing.space8),
                    Flexible(
                      child: Text(
                        text,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4.0),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 18.0,
                      color: scheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AuthorizeTransferDialog extends StatefulWidget {
  const _AuthorizeTransferDialog({required this.summary});

  final String summary;

  @override
  State<_AuthorizeTransferDialog> createState() =>
      _AuthorizeTransferDialogState();
}

class _AuthorizeTransferDialogState extends State<_AuthorizeTransferDialog> {
  final OrionOtpController _otpController = OrionOtpController();
  String? _error;

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  void _confirm() {
    final String code = _otpController.value.trim();
    if (code.length < 4) {
      setState(() => _error = 'Enter your 4-digit PIN to authorize');
      _otpController.shake();
      return;
    }
    OrionDialog.dismissOf<String>(context, code);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return OrionDialog(
      icon: Container(
        width: 44.0,
        height: 44.0,
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.shield_outlined,
          size: 22.0,
          color: scheme.onPrimaryContainer,
        ),
      ),
      title: 'Authorize transfer',
      description: widget.summary,
      content: OrionOtpField(
        key: const ValueKey<String>('transfers-otp-field'),
        length: 4,
        controller: _otpController,
        obscureText: true,
        error: _error,
        helper: 'Demo PIN — enter any 4 digits',
        onChanged: (String value) {
          if (_error != null && value.isNotEmpty) {
            setState(() => _error = null);
          }
        },
        onSubmitted: (String _) => _confirm(),
      ),
      actions: <OrionDialogAction>[
        OrionDialogAction.cancel(label: 'Cancel'),
        OrionDialogAction.primary(
          label: 'Confirm transfer',
          onPressed: _confirm,
        ),
      ],
    );
  }
}

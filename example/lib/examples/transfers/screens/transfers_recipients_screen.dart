import 'package:flutter/material.dart';
import 'package:orion_ui/orion_ui.dart';

import 'package:orion_ui_example/examples/transfers/screens/recipient_detail_screen.dart';
import 'package:orion_ui_example/examples/transfers/state/transfers_controller.dart';
import 'package:orion_ui_example/examples/transfers/state/transfers_models.dart';
import 'package:orion_ui_example/examples/transfers/state/transfers_seed_data.dart';
import 'package:orion_ui_example/examples/transfers/widgets/currency_flag.dart';

/// Wise-inspired Recipients directory using an open flat list (zero nested
/// borders) that pushes [RecipientDetailScreen] on tap.
class TransfersRecipientsScreen extends StatelessWidget {
  const TransfersRecipientsScreen({
    super.key,
    required this.controller,
    required this.toastController,
  });

  final TransfersController controller;
  final OrionToastController toastController;

  Future<void> _openAddRecipientSheet(BuildContext context) async {
    await showOrionBottomSheet<void>(
      context: context,
      useRootNavigator: false,
      fitContent: true,
      title: 'Add recipient',
      subtitle: 'Save a local bank account for instant payouts',
      builder: (BuildContext sheetContext, ScrollController scrollController) {
        return _AddRecipientSheetBody(
          scrollController: scrollController,
          onSave: (String name, String bank, String code) {
            controller.addRecipient(
              name: name,
              bankName: bank,
              currencyCode: code,
            );
            OrionBottomSheet.dismissOf<void>(sheetContext);
            OrionToast.success(
              'Added $name ($code)',
              controller: toastController,
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? _) {
        final List<Recipient> list = controller.recipients;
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
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: OrionButton(
                      label: 'Add',
                      size: OrionButtonSize.small,
                      leading: const Icon(Icons.add_rounded, size: 16.0),
                      style: OrionButtonStyle(
                        borderRadius: BorderRadius.circular(
                          OrionRadii.radiusPill,
                        ),
                      ),
                      onPressed: () {
                        _openAddRecipientSheet(context);
                      },
                    ),
                  ),
                  const SizedBox(height: OrionSpacing.space12),
                  Text(
                    'Recipients',
                    style: TextStyle(
                      fontSize: 28.0,
                      height: 1.15,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: OrionSpacing.space24),
                  Text(
                    'All accounts',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: OrionSpacing.space8),
                  for (final Recipient recipient in list)
                    _RecipientRow(
                      key: ValueKey<String>(
                        'transfers-recipient-${recipient.id}',
                      ),
                      recipient: recipient,
                      onTap: () {
                        Navigator.of(context).push<void>(
                          MaterialPageRoute<void>(
                            builder: (BuildContext _) => RecipientDetailScreen(
                              recipient: recipient,
                              controller: controller,
                              toastController: toastController,
                            ),
                          ),
                        );
                      },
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

class _RecipientRow extends StatelessWidget {
  const _RecipientRow({
    super.key,
    required this.recipient,
    required this.onTap,
  });

  final Recipient recipient;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color ringColor = isDark
        ? scheme.surface
        : scheme.surfaceContainerLow;

    return OrionPressable(
      onTap: onTap,
      pressedScale: 0.99,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12.0),
        child: Row(
          children: <Widget>[
            Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                OrionAvatar(
                  initials: recipient.initials,
                  size: OrionAvatarSize.large,
                ),
                Positioned(
                  right: -2.0,
                  bottom: -2.0,
                  child: Container(
                    padding: const EdgeInsets.all(2.0),
                    decoration: BoxDecoration(
                      color: ringColor,
                      shape: BoxShape.circle,
                    ),
                    child: CurrencyFlag(
                      code: recipient.currencyCode,
                      size: 18.0,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 14.0),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    recipient.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16.0,
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2.0),
                  Text(
                    recipient.bankHint,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: OrionSpacing.space8),
            Icon(
              Icons.chevron_right_rounded,
              size: 20.0,
              color: scheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _AddRecipientSheetBody extends StatefulWidget {
  const _AddRecipientSheetBody({
    required this.scrollController,
    required this.onSave,
  });

  final ScrollController scrollController;
  final void Function(String name, String bank, String code) onSave;

  @override
  State<_AddRecipientSheetBody> createState() => _AddRecipientSheetBodyState();
}

class _AddRecipientSheetBodyState extends State<_AddRecipientSheetBody> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _bankController = TextEditingController();
  String _currency = 'EUR';
  String? _nameError;

  @override
  void dispose() {
    _nameController.dispose();
    _bankController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: widget.scrollController,
      padding: const EdgeInsets.fromLTRB(
        OrionSpacing.space20,
        OrionSpacing.space8,
        OrionSpacing.space20,
        OrionSpacing.space24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          OrionTextField(
            controller: _nameController,
            label: 'Full name',
            hint: 'e.g. Elena Novak',
            error: _nameError,
            onChanged: (_) {
              if (_nameError != null) {
                setState(() => _nameError = null);
              }
            },
          ),
          const SizedBox(height: OrionSpacing.space12),
          OrionTextField(
            controller: _bankController,
            label: 'Bank name',
            hint: 'e.g. N26 Bank',
          ),
          const SizedBox(height: OrionSpacing.space12),
          Wrap(
            spacing: 8.0,
            runSpacing: 8.0,
            children: <Widget>[
              for (final CurrencySpec spec in TransfersSeedData.currencies)
                OrionChip(
                  text: spec.code,
                  selected: _currency == spec.code,
                  onSelected: (bool _) => setState(() => _currency = spec.code),
                ),
            ],
          ),
          const SizedBox(height: OrionSpacing.space20),
          OrionButton(
            label: 'Save recipient',
            isExpanded: true,
            style: OrionButtonStyle(
              borderRadius: BorderRadius.circular(OrionRadii.radiusPill),
            ),
            onPressed: () {
              final String name = _nameController.text.trim();
              if (name.isEmpty) {
                setState(() => _nameError = 'Enter recipient full name');
                return;
              }
              widget.onSave(name, _bankController.text.trim(), _currency);
            },
          ),
        ],
      ),
    );
  }
}

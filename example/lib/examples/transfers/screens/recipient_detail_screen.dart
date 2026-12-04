import 'package:flutter/material.dart';
import 'package:orion_ui/orion_ui.dart';

import 'package:orion_ui_example/examples/transfers/screens/transfers_send_screen.dart';
import 'package:orion_ui_example/examples/transfers/state/transfers_controller.dart';
import 'package:orion_ui_example/examples/transfers/state/transfers_models.dart';
import 'package:orion_ui_example/examples/transfers/widgets/currency_flag.dart';
import 'package:orion_ui_example/examples/transfers/widgets/wise_surface_card.dart';

/// Calm Wise-inspired Recipient Detail view with centered avatar + corner flag,
/// circular primary Send action, and open hairline Account details list.
class RecipientDetailScreen extends StatelessWidget {
  const RecipientDetailScreen({
    super.key,
    required this.recipient,
    required this.controller,
    required this.toastController,
  });

  final Recipient recipient;
  final TransfersController controller;
  final OrionToastController toastController;

  void _sendToRecipient(BuildContext context) {
    controller.selectRecipient(recipient);
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (BuildContext _) => TransfersSendScreen(
          controller: controller,
          toastController: toastController,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final List<(String, String)> fields = <(String, String)>[
      ('Account holder name', recipient.name),
      ('Currency', recipient.currencyCode),
      ('Account type', recipient.accountType),
      (recipient.routingLabel, recipient.routingNumber),
      ('Account number', recipient.accountNumber),
      ('Bank name', recipient.bankName),
      ('Country', recipient.country),
    ];

    return Scaffold(
      backgroundColor: scheme.surface,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600.0),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                OrionSpacing.space20,
                OrionSpacing.space12,
                OrionSpacing.space20,
                OrionSpacing.space32,
              ),
              children: <Widget>[
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: WiseCircleIconButton(
                    icon: Icons.arrow_back_rounded,
                    semanticLabel: 'Back',
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(height: OrionSpacing.space20),
                Center(
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: <Widget>[
                      OrionAvatar(
                        initials: recipient.initials,
                        size: OrionAvatarSize.extraLarge,
                      ),
                      Positioned(
                        right: -2.0,
                        bottom: -2.0,
                        child: Container(
                          padding: const EdgeInsets.all(2.0),
                          decoration: BoxDecoration(
                            color: scheme.surface,
                            shape: BoxShape.circle,
                          ),
                          child: CurrencyFlag(
                            code: recipient.currencyCode,
                            size: 24.0,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: OrionSpacing.space16),
                Text(
                  recipient.name,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24.0,
                    height: 1.2,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4.0),
                Text(
                  recipient.bankHint,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14.5,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: OrionSpacing.space20),
                Center(
                  child: Semantics(
                    button: true,
                    label: 'Send money to ${recipient.name}',
                    child: OrionPressable(
                      onTap: () => _sendToRecipient(context),
                      pressedScale: 0.94,
                      child: Column(
                        children: <Widget>[
                          Container(
                            width: 52.0,
                            height: 52.0,
                            decoration: BoxDecoration(
                              color: scheme.primary,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.arrow_upward_rounded,
                              size: 24.0,
                              color: scheme.onPrimary,
                            ),
                          ),
                          const SizedBox(height: 6.0),
                          Text(
                            'Send',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: scheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: OrionSpacing.space24),
                Text(
                  'Account details',
                  style: TextStyle(
                    fontSize: 14.0,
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
                const SizedBox(height: OrionSpacing.space20),
                for (final (String label, String value) in fields) ...<Widget>[
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 13.0,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 3.0),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 16.0,
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                    ),
                  ),
                  const SizedBox(height: OrionSpacing.space20),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

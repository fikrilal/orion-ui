import 'package:flutter/material.dart';
import 'package:orion_ui/orion_ui.dart';

import 'package:orion_ui_example/examples/transfers/state/transfers_controller.dart';
import 'package:orion_ui_example/examples/transfers/widgets/virtual_debit_card.dart';

/// Minimalist Wise-grammar Cards tab with a theme-adaptive virtual
/// multi-currency card, circular Freeze & Details quick actions, tactile
/// switches, and a monthly spending limit slider.
class TransfersCardsScreen extends StatelessWidget {
  const TransfersCardsScreen({
    super.key,
    required this.controller,
    required this.toastController,
  });

  final TransfersController controller;
  final OrionToastController toastController;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            OrionSpacing.space20,
            OrionSpacing.space16,
            OrionSpacing.space20,
            OrionSpacing.space32,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    'Cards',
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
                    'Spend in 40+ currencies with zero hidden markups',
                    style: TextStyle(
                      fontSize: 14.0,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: OrionSpacing.space24),
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 380.0),
                      child: VirtualDebitCard(
                        frozen: controller.cardFrozen,
                        showDetails: controller.showCardDetails,
                      ),
                    ),
                  ),
                  const SizedBox(height: OrionSpacing.space20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      _CardQuickAction(
                        icon: controller.cardFrozen
                            ? Icons.play_arrow_rounded
                            : Icons.ac_unit_rounded,
                        label: controller.cardFrozen ? 'Unfreeze' : 'Freeze',
                        active: controller.cardFrozen,
                        onTap: () {
                          final bool next = !controller.cardFrozen;
                          controller.setCardFrozen(next);
                          OrionToast.show(
                            next ? 'Card frozen' : 'Card active again',
                            description: next
                                ? 'All new card charges are paused'
                                : 'Ready for contactless and online payments',
                            controller: toastController,
                          );
                        },
                      ),
                      const SizedBox(width: 36.0),
                      _CardQuickAction(
                        icon: controller.showCardDetails
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        label: controller.showCardDetails ? 'Hide' : 'Details',
                        active: controller.showCardDetails,
                        onTap: controller.toggleCardDetails,
                      ),
                    ],
                  ),
                  const SizedBox(height: 28.0),
                  Text(
                    'Card controls',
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
                  const SizedBox(height: OrionSpacing.space12),
                  OrionSwitch(
                    label: 'Freeze card',
                    subtitle: 'Temporarily block all new card spending',
                    value: controller.cardFrozen,
                    onChanged: (bool v) {
                      controller.setCardFrozen(v);
                      OrionToast.show(
                        v ? 'Card frozen' : 'Card unfrozen',
                        controller: toastController,
                      );
                    },
                  ),
                  const SizedBox(height: OrionSpacing.space12),
                  OrionSwitch(
                    label: 'Contactless & mobile wallet',
                    subtitle: 'Tap to pay in 160+ countries',
                    value: controller.contactlessEnabled,
                    onChanged: controller.setContactlessEnabled,
                  ),
                  const SizedBox(height: OrionSpacing.space12),
                  OrionSwitch(
                    label: 'Online payments',
                    subtitle: 'Allow e-commerce and recurring subscriptions',
                    value: controller.onlinePaymentsEnabled,
                    onChanged: controller.setOnlinePaymentsEnabled,
                  ),
                  const SizedBox(height: 28.0),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'Monthly spending limit',
                          style: TextStyle(
                            fontSize: 15.0,
                            fontWeight: FontWeight.w700,
                            color: scheme.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(width: OrionSpacing.space8),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerEnd,
                          child: OrionCounter(
                            value: controller.monthlySpendingLimit,
                            thousandSeparator: ',',
                            prefix: r'$',
                            textStyle: TextStyle(
                              fontSize: 16.0,
                              fontWeight: FontWeight.w800,
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: OrionSpacing.space12),
                  OrionSlider(
                    min: 500.0,
                    max: 25000.0,
                    step: 500.0,
                    allowTrackTap: true,
                    semanticLabel: 'Monthly spending limit',
                    value: controller.monthlySpendingLimit,
                    onChanged: controller.setMonthlySpendingLimit,
                  ),
                  const SizedBox(height: 6.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        r'$500',
                        style: TextStyle(
                          fontSize: 12.0,
                          color: scheme.onSurfaceVariant,
                          fontFeatures: const <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                        ),
                      ),
                      Text(
                        r'$25,000',
                        style: TextStyle(
                          fontSize: 12.0,
                          color: scheme.onSurfaceVariant,
                          fontFeatures: const <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                        ),
                      ),
                    ],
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

class _CardQuickAction extends StatelessWidget {
  const _CardQuickAction({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: label,
      child: OrionPressable(
        onTap: onTap,
        pressedScale: 0.94,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 48.0,
              height: 48.0,
              decoration: BoxDecoration(
                color: active ? scheme.primary : scheme.surfaceContainerHigh,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 21.0,
                color: active ? scheme.onPrimary : scheme.onSurface,
              ),
            ),
            const SizedBox(height: 6.0),
            Text(
              label,
              style: TextStyle(
                fontSize: 13.0,
                fontWeight: FontWeight.w600,
                color: scheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:orion_ui/orion_ui.dart';

import 'package:orion_ui_example/examples/stays/state/stays_controller.dart';
import 'package:orion_ui_example/examples/stays/state/stays_models.dart';
import 'package:orion_ui_example/examples/stays/widgets/stay_card.dart';
import 'package:orion_ui_example/site/orion_docs_pages.dart';

/// Airy Wishlists tab showing borderless saved stay cards.
class StaysSavedScreen extends StatelessWidget {
  const StaysSavedScreen({
    super.key,
    required this.controller,
    required this.toastController,
    required this.onOpenStay,
  });

  final StaysController controller;
  final OrionToastController toastController;
  final ValueChanged<StayListing> onOpenStay;

  void _removeSaved(StayListing stay) {
    controller.toggleSaved(stay.id);
    OrionToast.info(
      'Removed from Wishlists',
      description: stay.title,
      action: OrionToastAction(
        label: 'Undo',
        onPressed: () {
          if (!controller.isSaved(stay.id)) {
            controller.toggleSaved(stay.id);
          }
        },
      ),
      controller: toastController,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    final double width = MediaQuery.sizeOf(context).width;
    final bool isWide = width >= 760.0;
    final double hPad = isWide ? 24.0 : 16.0;
    final List<StayListing> saved = controller.savedStays;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        hPad,
        safe.top + 20.0,
        hPad,
        safe.bottom + 112.0,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Wishlists',
                style: TextStyle(
                  fontSize: 28.0,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.6,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 4.0),
              Text(
                saved.isEmpty
                    ? 'Save places you want to revisit'
                    : '${saved.length} saved stay${saved.length == 1 ? '' : 's'}',
                style: TextStyle(
                  fontSize: 13.5,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24.0),
              if (saved.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 56.0),
                  child: Column(
                    children: <Widget>[
                      Icon(
                        Icons.favorite_border_rounded,
                        size: 38.0,
                        color: scheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: OrionSpacing.space12),
                      Text(
                        'No saved stays yet',
                        style: TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w600,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4.0),
                      Text(
                        'Tap the heart on any stay while exploring to keep it here.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.0,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: OrionSpacing.space20),
                      OrionButton(
                        label: 'Explore stays',
                        variant: OrionButtonVariant.bordered,
                        size: OrionButtonSize.small,
                        onPressed: () => controller.setActiveTab(0),
                      ),
                    ],
                  ),
                )
              else
                OrionEqualHeightGrid(
                  columns: isWide ? 3 : 2,
                  spacing: isWide ? 20.0 : 12.0,
                  runSpacing: isWide ? 28.0 : 20.0,
                  children: <Widget>[
                    for (final StayListing stay in saved)
                      StayCard(
                        stay: stay,
                        priceRatingLine: controller.cardPriceLine(stay),
                        isSaved: true,
                        onTap: () => onOpenStay(stay),
                        onToggleSaved: () => _removeSaved(stay),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

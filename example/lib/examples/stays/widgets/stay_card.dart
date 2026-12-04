import 'package:flutter/material.dart';
import 'package:orion_ui/orion_ui.dart';

import 'package:orion_ui_example/examples/stays/state/stays_models.dart';
import 'package:orion_ui_example/examples/stays/widgets/stay_artwork.dart';

/// Borderless rounded-square stay card with strictly 2 quiet lines beneath the
/// artwork (`title` + `price · rating`).
class StayCard extends StatelessWidget {
  const StayCard({
    super.key,
    required this.stay,
    required this.priceRatingLine,
    required this.isSaved,
    required this.onTap,
    required this.onToggleSaved,
  });

  final StayListing stay;
  final String priceRatingLine;
  final bool isSaved;
  final VoidCallback onTap;
  final VoidCallback onToggleSaved;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return OrionPressable(
      key: ValueKey<String>('stays-card-${stay.id}'),
      onTap: onTap,
      pressedScale: 0.985,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AspectRatio(
            aspectRatio: 1.05,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                StayArtworkFrame(
                  scene: stay.scene,
                  borderRadius: BorderRadius.circular(OrionRadii.radius16),
                ),
                if (stay.guestFavorite)
                  PositionedDirectional(
                    top: 10.0,
                    start: 10.0,
                    end: 46.0,
                    child: Align(
                      alignment: AlignmentDirectional.topStart,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: scheme.surface.withValues(
                            alpha: isDark ? 0.88 : 0.94,
                          ),
                          borderRadius: BorderRadius.circular(
                            OrionRadii.radiusPill,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9.0,
                            vertical: 4.0,
                          ),
                          child: Text(
                            'Guest favorite',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.0,
                              fontWeight: FontWeight.w600,
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                PositionedDirectional(
                  top: 2.0,
                  end: 2.0,
                  child: Semantics(
                    button: true,
                    toggled: isSaved,
                    label: isSaved
                        ? 'Remove ${stay.title} from wishlists'
                        : 'Save ${stay.title} to wishlists',
                    child: OrionPressable(
                      key: ValueKey<String>('stays-heart-${stay.id}'),
                      onTap: onToggleSaved,
                      pressedScale: 0.88,
                      child: SizedBox(
                        width: OrionSizing.minHitTarget,
                        height: OrionSizing.minHitTarget,
                        child: Center(
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            width: 32.0,
                            height: 32.0,
                            decoration: BoxDecoration(
                              color: isSaved
                                  ? scheme.primary
                                  : const Color(0x52000000),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isSaved
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              size: 17.0,
                              color: isSaved ? scheme.onPrimary : Colors.white,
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
          const SizedBox(height: OrionSpacing.space8),
          Text(
            stay.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14.0,
              fontWeight: FontWeight.w600,
              height: 1.25,
              letterSpacing: -0.15,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 2.0),
          Text(
            priceRatingLine,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.5,
              height: 1.3,
              color: scheme.onSurfaceVariant,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact borderless rounded-square destination card for the Explore carousel
/// (strictly 2 lines: city + vibe).
class DestinationCard extends StatelessWidget {
  const DestinationCard({
    super.key,
    required this.spot,
    required this.selected,
    required this.onTap,
  });

  final DestinationSpot spot;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      selected: selected,
      label: '${spot.city}, ${spot.vibe}',
      child: OrionPressable(
        key: ValueKey<String>('stays-dest-${spot.id}'),
        onTap: onTap,
        pressedScale: 0.97,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AspectRatio(
              aspectRatio: 1.0,
              child: StayArtworkFrame(
                scene: spot.scene,
                borderRadius: BorderRadius.circular(OrionRadii.radius16),
                outlineColor: selected ? scheme.primary : null,
                outlineWidth: selected ? 2.0 : 1.0,
              ),
            ),
            const SizedBox(height: OrionSpacing.space8),
            Text(
              spot.city,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                height: 1.25,
                color: selected ? scheme.primary : scheme.onSurface,
              ),
            ),
            const SizedBox(height: 2.0),
            Text(
              spot.vibe,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.0,
                height: 1.3,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

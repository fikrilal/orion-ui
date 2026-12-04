import 'package:flutter/material.dart';
import 'package:orion_ui/orion_ui.dart';

import 'package:orion_ui_example/examples/stays/state/stays_models.dart';
import 'package:orion_ui_example/site/orion_docs_pages.dart';

/// Hairline horizontal divider separating open detail sections.
class StayDetailDivider extends StatelessWidget {
  const StayDetailDivider({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 20.0),
    child: Container(
      height: 1.0,
      color: Theme.of(context).colorScheme.outlineVariant,
    ),
  );
}

/// Centered listing title, specs, rating summary, and open host row.
class StayDetailHeader extends StatelessWidget {
  const StayDetailHeader({super.key, required this.stay});

  final StayListing stay;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final String beds =
        '${stay.maxGuests} guests · ${stay.bedrooms} bedroom${stay.bedrooms == 1 ? '' : 's'} · '
        '${stay.beds} bed${stay.beds == 1 ? '' : 's'} · ${stay.baths} bath${stay.baths == 1 ? '' : 's'}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          stay.title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 23.0,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
            height: 1.2,
            color: scheme.onSurface,
          ),
        ),
        const SizedBox(height: 6.0),
        Text(
          '${stay.propertyType} in ${stay.location}',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13.5, color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 3.0),
        Text(
          beds,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13.0, color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 8.0),
        Text(
          '★ ${stay.rating.toStringAsFixed(2)} · ${stay.reviewCount} reviews',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: scheme.onSurface,
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          ),
        ),
        const StayDetailDivider(),
        Row(
          children: <Widget>[
            OrionAvatar(name: stay.hostName, size: OrionAvatarSize.medium),
            const SizedBox(width: OrionSpacing.space12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Hosted by ${stay.hostName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15.0,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2.0),
                  Text(
                    '${stay.isSuperhost ? 'Superhost · ' : ''}${stay.hostYears} years hosting',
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
          ],
        ),
      ],
    );
  }
}

/// Quiet highlight rows, amenities list, and "Where you'll sleep" cards.
class StayDetailFeatures extends StatelessWidget {
  const StayDetailFeatures({
    super.key,
    required this.stay,
    required this.descriptionExpanded,
    required this.onToggleDescription,
  });

  final StayListing stay;
  final bool descriptionExpanded;
  final VoidCallback onToggleDescription;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextStyle heading = TextStyle(
      fontSize: 18.0,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.3,
      color: scheme.onSurface,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (int i = 0; i < stay.highlights.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(height: 16.0),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(top: 1.0),
                child: Icon(
                  stay.highlights[i].icon,
                  size: 21.0,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(width: OrionSpacing.space16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      stay.highlights[i].title,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2.0),
                    Text(
                      stay.highlights[i].subtitle,
                      style: TextStyle(
                        fontSize: 13.0,
                        height: 1.4,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
        const StayDetailDivider(),
        Text(
          stay.description,
          maxLines: descriptionExpanded ? null : 3,
          overflow: descriptionExpanded
              ? TextOverflow.visible
              : TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 14.5,
            height: 1.55,
            color: scheme.onSurface,
          ),
        ),
        const SizedBox(height: OrionSpacing.space8),
        OrionPressable(
          onTap: onToggleDescription,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4.0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  descriptionExpanded ? 'Show less' : 'Show more',
                  style: TextStyle(
                    fontSize: 14.0,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurface,
                    decoration: TextDecoration.underline,
                  ),
                ),
                Icon(
                  descriptionExpanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.chevron_right_rounded,
                  size: 18.0,
                  color: scheme.onSurface,
                ),
              ],
            ),
          ),
        ),
        const StayDetailDivider(),
        Text('What this place offers', style: heading),
        const SizedBox(height: OrionSpacing.space16),
        for (int i = 0; i < stay.amenities.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(height: 13.0),
          Row(
            children: <Widget>[
              Icon(stay.amenities[i].icon, size: 20.0, color: scheme.onSurface),
              const SizedBox(width: OrionSpacing.space16),
              Expanded(
                child: Text(
                  stay.amenities[i].label,
                  style: TextStyle(fontSize: 14.5, color: scheme.onSurface),
                ),
              ),
            ],
          ),
        ],
        const StayDetailDivider(),
        Text("Where you'll sleep", style: heading),
        const SizedBox(height: OrionSpacing.space12),
        OrionEqualHeightGrid(
          columns: stay.sleepSpots.length > 1 ? 2 : 1,
          spacing: OrionSpacing.space12,
          runSpacing: OrionSpacing.space12,
          children: <Widget>[
            for (final StaySleepSpot spot in stay.sleepSpots)
              Container(
                padding: const EdgeInsets.all(OrionSpacing.space16),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(OrionRadii.radius12),
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(spot.icon, size: 22.0, color: scheme.onSurface),
                    const SizedBox(height: OrionSpacing.space12),
                    Text(
                      spot.room,
                      style: TextStyle(
                        fontSize: 14.0,
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2.0),
                    Text(
                      spot.bedSummary,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Elevated "Meet your host" card + Co-hosts `OrionAvatarGroup`.
class StayDetailHostCard extends StatelessWidget {
  const StayDetailHostCard({super.key, required this.stay});

  final StayListing stay;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    Widget stat(String value, String label) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 17.0,
            fontWeight: FontWeight.w700,
            color: scheme.onSurface,
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          ),
        ),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 11.5, color: scheme.onSurfaceVariant),
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Meet your host',
          style: TextStyle(
            fontSize: 18.0,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
            color: scheme.onSurface,
          ),
        ),
        const SizedBox(height: OrionSpacing.space16),
        Container(
          padding: const EdgeInsets.all(OrionSpacing.space20),
          decoration: BoxDecoration(
            color: isDark ? scheme.surfaceContainer : scheme.surface,
            borderRadius: BorderRadius.circular(20.0),
            border: Border.all(color: scheme.outlineVariant),
            boxShadow: isDark
                ? const <BoxShadow>[]
                : const <BoxShadow>[
                    BoxShadow(
                      color: Color(0x10000000),
                      blurRadius: 18,
                      offset: Offset(0, 6),
                    ),
                  ],
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                flex: 3,
                child: Column(
                  children: <Widget>[
                    OrionAvatar(
                      name: stay.hostName,
                      size: OrionAvatarSize.extraLarge,
                    ),
                    const SizedBox(height: 10.0),
                    Text(
                      stay.hostName,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 17.0,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2.0),
                    Text(
                      stay.isSuperhost ? 'Superhost' : 'Host',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: OrionSpacing.space16),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    stat('${stay.hostTotalReviews}', 'Reviews'),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Container(height: 1, color: scheme.outlineVariant),
                    ),
                    stat('${stay.hostRating.toStringAsFixed(2)} ★', 'Rating'),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Container(height: 1, color: scheme.outlineVariant),
                    ),
                    stat('${stay.hostYears}', 'Years hosting'),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: OrionSpacing.space16),
        Text(
          stay.hostNote,
          style: TextStyle(
            fontSize: 13.5,
            height: 1.5,
            color: scheme.onSurfaceVariant,
          ),
        ),
        if (stay.coHosts.isNotEmpty) ...<Widget>[
          const SizedBox(height: OrionSpacing.space16),
          Row(
            children: <Widget>[
              OrionAvatarGroup(
                size: OrionAvatarSize.small,
                ringColor: scheme.surface,
                avatars: <OrionAvatar>[
                  for (final String name in stay.coHosts)
                    OrionAvatar(name: name),
                ],
              ),
              const SizedBox(width: OrionSpacing.space12),
              Expanded(
                child: Text(
                  'Co-hosts: ${stay.coHosts.join(', ')}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.0,
                    fontWeight: FontWeight.w500,
                    color: scheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

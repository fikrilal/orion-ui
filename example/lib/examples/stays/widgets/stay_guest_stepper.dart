import 'package:flutter/material.dart';
import 'package:orion_ui/orion_ui.dart';

/// Shared guest-count stepper with accessible 44×44 hit targets and crisp
/// circular controls, reused by Search Sheet and Stay Detail.
class StayGuestStepper extends StatelessWidget {
  const StayGuestStepper({
    super.key,
    required this.guests,
    required this.maxGuests,
    required this.subtitle,
    required this.onChanged,
    this.framed = false,
  });

  final int guests;
  final int maxGuests;
  final String subtitle;
  final ValueChanged<int> onChanged;
  final bool framed;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Widget row = Row(
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Guests',
                style: TextStyle(
                  fontSize: 15.0,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 2.0),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 13.0,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        _StepCircleButton(
          icon: Icons.remove_rounded,
          semanticLabel: 'Decrease guests',
          enabled: guests > 1,
          onTap: () => onChanged(guests - 1),
        ),
        SizedBox(
          width: 30.0,
          child: Center(
            child: Text(
              '$guests',
              style: TextStyle(
                fontSize: 15.0,
                fontWeight: FontWeight.w600,
                color: scheme.onSurface,
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
        _StepCircleButton(
          icon: Icons.add_rounded,
          semanticLabel: 'Increase guests',
          enabled: guests < maxGuests,
          onTap: () => onChanged(guests + 1),
        ),
      ],
    );

    if (!framed) return row;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: OrionSpacing.space16,
        vertical: 10.0,
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(OrionRadii.radius12),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: row,
    );
  }
}

class _StepCircleButton extends StatelessWidget {
  const _StepCircleButton({
    required this.icon,
    required this.semanticLabel,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String semanticLabel;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel,
      child: OrionPressable(
        onTap: enabled ? onTap : null,
        pressedScale: 0.90,
        child: SizedBox(
          width: OrionSizing.minHitTarget,
          height: OrionSizing.minHitTarget,
          child: Center(
            child: Opacity(
              opacity: enabled ? 1.0 : 0.38,
              child: Container(
                width: 32.0,
                height: 32.0,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: scheme.outline),
                ),
                child: Icon(icon, size: 17.0, color: scheme.onSurface),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:orion_ui/orion_ui.dart';

/// Calm elevated Wise-style card surface.
///
/// Uses soft layered shadow elevation on a crisp `surface` card in Light mode
/// and clean `surfaceContainer` + foreground `outlineVariant` hairline in Dark
/// mode — avoiding nested border clutter and never wrapping `ClipRRect` inside
/// a bordered `Container`.
class WiseSurfaceCard extends StatelessWidget {
  const WiseSurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(OrionSpacing.space20),
    this.borderRadius = 20.0,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final BorderRadius radius = BorderRadius.circular(borderRadius);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: isDark
            ? null
            : const <BoxShadow>[
                BoxShadow(
                  color: Color(0x0D000000),
                  blurRadius: 24.0,
                  offset: Offset(0.0, 8.0),
                ),
                BoxShadow(
                  color: Color(0x08000000),
                  blurRadius: 4.0,
                  offset: Offset(0.0, 1.0),
                ),
              ],
      ),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: isDark
            ? BoxDecoration(
                borderRadius: radius,
                border: Border.all(color: scheme.outlineVariant),
              )
            : const BoxDecoration(),
        child: ClipRRect(
          borderRadius: radius,
          child: ColoredBox(
            color: isDark ? scheme.surfaceContainer : scheme.surface,
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}

/// Tactile circular icon button matching Wise's top-bar back/close/action
/// controls while preserving Orion's `44pt` accessible touch target without
/// distorting the `40pt` visual circle.
class WiseCircleIconButton extends StatelessWidget {
  const WiseCircleIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    required this.semanticLabel,
    this.backgroundColor,
    this.foregroundColor,
    this.visualSize = 40.0,
    this.iconSize = 20.0,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final String semanticLabel;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double visualSize;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color fill = backgroundColor ?? scheme.surfaceContainerHigh;
    final Color ink = foregroundColor ?? scheme.onSurface;

    return Semantics(
      button: true,
      label: semanticLabel,
      child: OrionPressable(
        onTap: onTap,
        pressedScale: 0.92,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: OrionSizing.minHitTarget,
            minHeight: OrionSizing.minHitTarget,
          ),
          child: Center(
            widthFactor: 1.0,
            heightFactor: 1.0,
            child: Container(
              width: visualSize,
              height: visualSize,
              decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
              child: Icon(icon, size: iconSize, color: ink),
            ),
          ),
        ),
      ),
    );
  }
}

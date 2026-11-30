import 'package:flutter/material.dart';

import 'package:orion_ui/src/components/avatar/orion_avatar.dart';
import 'package:orion_ui/src/components/avatar/orion_avatar_style.dart';
import 'package:orion_ui/src/theme/orion_tokens.dart';

/// Built-in visual defaults for every [OrionAvatarSize] and [OrionAvatarShape].
abstract final class OrionAvatarPresets {
  /// Resolves the baseline [OrionAvatarStyle] for [size], [shape], and theme.
  static OrionAvatarStyle resolve({
    required OrionAvatarSize size,
    required OrionAvatarShape shape,
    required ColorScheme scheme,
    required TextTheme textTheme,
  }) {
    final (
      double dimension,
      double fontSize,
      double iconSize,
      double statusSize,
      double statusBorderWidth,
      double roundedRadius,
    ) = switch (size) {
      OrionAvatarSize.extraSmall => (24.0, 10.0, 14.0, 6.0, 1.5, 6.0),
      OrionAvatarSize.small => (32.0, 12.0, 16.0, 8.0, 1.5, 8.0),
      OrionAvatarSize.medium => (40.0, 14.0, 20.0, 10.0, 2.0, 10.0),
      OrionAvatarSize.large => (48.0, 16.0, 24.0, 12.0, 2.0, 12.0),
      OrionAvatarSize.extraLarge => (64.0, 22.0, 30.0, 14.0, 2.5, 16.0),
    };

    final BorderRadius radius = switch (shape) {
      OrionAvatarShape.circle => BorderRadius.circular(OrionRadii.radiusPill),
      OrionAvatarShape.rounded => BorderRadius.circular(roundedRadius),
    };

    final TextStyle baseText = (textTheme.labelMedium ?? const TextStyle())
        .copyWith(
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
          height: 1.0,
          color: scheme.onSurface,
        );

    return OrionAvatarStyle(
      size: dimension,
      backgroundColor: scheme.surfaceContainerHighest,
      foregroundColor: scheme.onSurface,
      border: BorderSide(color: scheme.outlineVariant),
      borderRadius: radius,
      textStyle: baseText,
      iconSize: iconSize,
      statusSize: statusSize,
      statusBorderWidth: statusBorderWidth,
      statusBorderColor: scheme.surface,
    );
  }

  /// Resolves a semantic indicator color for [status] that maintains crisp
  /// contrast in both light and dark themes.
  static Color resolveStatusColor(
    OrionAvatarStatus status,
    ColorScheme scheme,
  ) {
    final bool isDark = scheme.brightness == Brightness.dark;
    return switch (status) {
      OrionAvatarStatus.online =>
        isDark ? const Color(0xFF4ADE80) : const Color(0xFF16A34A),
      OrionAvatarStatus.away =>
        isDark ? const Color(0xFFFBBF24) : const Color(0xFFD97706),
      OrionAvatarStatus.busy => scheme.error,
      OrionAvatarStatus.offline => Color.lerp(
        scheme.surface,
        scheme.onSurfaceVariant,
        0.55,
      )!,
    };
  }
}

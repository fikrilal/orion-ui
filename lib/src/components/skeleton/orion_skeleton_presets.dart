import 'package:flutter/material.dart';

import 'package:orion_ui/src/components/skeleton/orion_skeleton_style.dart';
import 'package:orion_ui/src/theme/orion_tokens.dart';

/// Built-in surface-token defaults for `OrionSkeleton`.
abstract final class OrionSkeletonPresets {
  /// Default shimmer sweep duration.
  static const Duration defaultDuration = Duration(milliseconds: 1400);

  /// Default content reveal crossfade duration.
  static const Duration defaultCrossfadeDuration = Duration(milliseconds: 220);

  /// Resolves neutral light/dark shimmer colors from [scheme].
  static OrionSkeletonStyle resolve({required ColorScheme scheme}) {
    final bool isDark = scheme.brightness == Brightness.dark;
    final Color baseColor = isDark
        ? scheme.surfaceContainerHighest
        : Color.lerp(scheme.surfaceContainerHighest, scheme.outline, 0.25)!;
    final Color highlightColor =
        (isDark
                ? Color.lerp(
                    scheme.surfaceContainerHighest,
                    scheme.onSurface,
                    0.14,
                  )!
                : scheme.surface)
            .withValues(alpha: 0.85);

    return OrionSkeletonStyle(
      baseColor: baseColor,
      highlightColor: highlightColor,
      borderRadius: BorderRadius.circular(OrionRadii.radius8),
      duration: defaultDuration,
      shimmerWidthFraction: 0.55,
      crossfadeDuration: defaultCrossfadeDuration,
    );
  }
}

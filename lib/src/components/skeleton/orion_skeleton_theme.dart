import 'package:flutter/material.dart';

import 'package:orion_ui/src/components/skeleton/orion_skeleton_style.dart';

/// Theme-level defaults for every `OrionSkeleton`.
///
/// Install via `OrionTheme.apply(base, extensions: [OrionSkeletonTheme(...)])`.
@immutable
class OrionSkeletonTheme extends ThemeExtension<OrionSkeletonTheme> {
  /// Creates an ambient skeleton theme.
  const OrionSkeletonTheme({this.defaultStyle});

  /// Style applied above built-in presets and below instance overrides.
  final OrionSkeletonStyle? defaultStyle;

  /// Empty fallback used when no [OrionSkeletonTheme] is registered.
  static const OrionSkeletonTheme fallback = OrionSkeletonTheme();

  @override
  OrionSkeletonTheme copyWith({OrionSkeletonStyle? defaultStyle}) {
    return OrionSkeletonTheme(defaultStyle: defaultStyle ?? this.defaultStyle);
  }

  @override
  OrionSkeletonTheme lerp(ThemeExtension<OrionSkeletonTheme>? other, double t) {
    if (other is! OrionSkeletonTheme) {
      return this;
    }
    return t < 0.5 ? this : other;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is OrionSkeletonTheme && other.defaultStyle == defaultStyle;
  }

  @override
  int get hashCode => defaultStyle.hashCode;
}

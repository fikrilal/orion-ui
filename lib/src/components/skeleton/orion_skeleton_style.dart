import 'package:flutter/material.dart';

/// The overridable contract for how an `OrionSkeleton` looks and shimmers.
///
/// Three layers produce the effective style: `OrionSkeletonPresets.resolve`,
/// ambient `OrionSkeletonTheme.defaultStyle`, and instance `style`. Every field
/// is nullable so partial overrides fall through cleanly.
@immutable
class OrionSkeletonStyle {
  /// Creates a skeleton style override.
  const OrionSkeletonStyle({
    this.baseColor,
    this.highlightColor,
    this.borderRadius,
    this.duration,
    this.shimmerWidthFraction,
    this.crossfadeDuration,
  }) : assert(
         shimmerWidthFraction == null ||
             (shimmerWidthFraction >= 0.2 && shimmerWidthFraction <= 1.0),
         'shimmerWidthFraction must be in [0.2, 1.0].',
       );

  /// Resting surface fill of the placeholder block.
  final Color? baseColor;

  /// Highlight color swept across the placeholder while animating.
  final Color? highlightColor;

  /// Default corner radius for rectangular placeholders.
  final BorderRadius? borderRadius;

  /// Duration of one full shimmer sweep.
  final Duration? duration;

  /// Fraction of the placeholder width spanned by the shimmer band (`0.2`–`1.0`).
  final double? shimmerWidthFraction;

  /// Duration of the transition when `isLoading` switches to show `child`.
  final Duration? crossfadeDuration;

  /// Returns a copy with the provided fields replaced.
  OrionSkeletonStyle copyWith({
    Color? baseColor,
    Color? highlightColor,
    BorderRadius? borderRadius,
    Duration? duration,
    double? shimmerWidthFraction,
    Duration? crossfadeDuration,
  }) {
    return OrionSkeletonStyle(
      baseColor: baseColor ?? this.baseColor,
      highlightColor: highlightColor ?? this.highlightColor,
      borderRadius: borderRadius ?? this.borderRadius,
      duration: duration ?? this.duration,
      shimmerWidthFraction: shimmerWidthFraction ?? this.shimmerWidthFraction,
      crossfadeDuration: crossfadeDuration ?? this.crossfadeDuration,
    );
  }

  /// Returns this style with every non-null field of [other] applied on top.
  OrionSkeletonStyle merge(OrionSkeletonStyle? other) {
    if (other == null) {
      return this;
    }
    return OrionSkeletonStyle(
      baseColor: other.baseColor ?? baseColor,
      highlightColor: other.highlightColor ?? highlightColor,
      borderRadius: other.borderRadius ?? borderRadius,
      duration: other.duration ?? duration,
      shimmerWidthFraction: other.shimmerWidthFraction ?? shimmerWidthFraction,
      crossfadeDuration: other.crossfadeDuration ?? crossfadeDuration,
    );
  }

  /// Convenience builder matching the kit's `*.from(...)` convention.
  static OrionSkeletonStyle from({
    Color? baseColor,
    Color? highlightColor,
    BorderRadius? borderRadius,
    Duration? duration,
    double? shimmerWidthFraction,
    Duration? crossfadeDuration,
  }) {
    return OrionSkeletonStyle(
      baseColor: baseColor,
      highlightColor: highlightColor,
      borderRadius: borderRadius,
      duration: duration,
      shimmerWidthFraction: shimmerWidthFraction,
      crossfadeDuration: crossfadeDuration,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is OrionSkeletonStyle &&
        other.baseColor == baseColor &&
        other.highlightColor == highlightColor &&
        other.borderRadius == borderRadius &&
        other.duration == duration &&
        other.shimmerWidthFraction == shimmerWidthFraction &&
        other.crossfadeDuration == crossfadeDuration;
  }

  @override
  int get hashCode => Object.hash(
    baseColor,
    highlightColor,
    borderRadius,
    duration,
    shimmerWidthFraction,
    crossfadeDuration,
  );
}

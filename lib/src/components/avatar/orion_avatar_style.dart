import 'package:flutter/material.dart';

import 'package:orion_ui/src/motion/orion_spring_spec.dart';

/// The overridable contract for how an `OrionAvatar` looks and responds.
///
/// Three layers resolve the effective style, each overriding the last:
/// `OrionAvatarPresets.resolve`, the ambient `OrionAvatarTheme` (`defaultStyle`
/// then `sizeStyles`), and the instance `style` passed to the widget. Every
/// field is nullable so partial overrides fall through cleanly.
@immutable
class OrionAvatarStyle {
  /// Creates an avatar style override.
  const OrionAvatarStyle({
    this.size,
    this.backgroundColor,
    this.foregroundColor,
    this.border,
    this.borderRadius,
    this.textStyle,
    this.iconSize,
    this.statusSize,
    this.statusBorderWidth,
    this.statusBorderColor,
    this.pressedScale,
    this.pressSpring,
  });

  /// Outer width and height of the avatar.
  final double? size;

  /// Surface fill shown behind initials, icons, or while an image loads.
  final Color? backgroundColor;

  /// Text and icon color for initials and fallback glyphs.
  final Color? foregroundColor;

  /// Optional hairline border around the avatar silhouette. Pass
  /// [BorderSide.none] to clear an inherited border.
  final BorderSide? border;

  /// Corner radius overriding the shape preset.
  final BorderRadius? borderRadius;

  /// Typography for initials.
  final TextStyle? textStyle;

  /// Size of the fallback icon.
  final double? iconSize;

  /// Diameter of the presence status dot.
  final double? statusSize;

  /// Width of the surface-colored cutout ring around the status dot.
  final double? statusBorderWidth;

  /// Color of the cutout ring around the status dot. Defaults to
  /// [ColorScheme.surface].
  final Color? statusBorderColor;

  /// Scale while pressed when interactive. Falls back to
  /// `OrionThemeData.pressScale`.
  final double? pressedScale;

  /// Spring governing interactive press motion. Falls back to
  /// `OrionThemeData.pressSpring`.
  final OrionSpringSpec? pressSpring;

  /// Returns a copy with the provided fields replaced.
  OrionAvatarStyle copyWith({
    double? size,
    Color? backgroundColor,
    Color? foregroundColor,
    BorderSide? border,
    BorderRadius? borderRadius,
    TextStyle? textStyle,
    double? iconSize,
    double? statusSize,
    double? statusBorderWidth,
    Color? statusBorderColor,
    double? pressedScale,
    OrionSpringSpec? pressSpring,
  }) {
    return OrionAvatarStyle(
      size: size ?? this.size,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      foregroundColor: foregroundColor ?? this.foregroundColor,
      border: border ?? this.border,
      borderRadius: borderRadius ?? this.borderRadius,
      textStyle: textStyle ?? this.textStyle,
      iconSize: iconSize ?? this.iconSize,
      statusSize: statusSize ?? this.statusSize,
      statusBorderWidth: statusBorderWidth ?? this.statusBorderWidth,
      statusBorderColor: statusBorderColor ?? this.statusBorderColor,
      pressedScale: pressedScale ?? this.pressedScale,
      pressSpring: pressSpring ?? this.pressSpring,
    );
  }

  /// Returns this style with every non-null field of [other] applied on top.
  OrionAvatarStyle merge(OrionAvatarStyle? other) {
    if (other == null) {
      return this;
    }
    return OrionAvatarStyle(
      size: other.size ?? size,
      backgroundColor: other.backgroundColor ?? backgroundColor,
      foregroundColor: other.foregroundColor ?? foregroundColor,
      border: other.border ?? border,
      borderRadius: other.borderRadius ?? borderRadius,
      textStyle: other.textStyle ?? textStyle,
      iconSize: other.iconSize ?? iconSize,
      statusSize: other.statusSize ?? statusSize,
      statusBorderWidth: other.statusBorderWidth ?? statusBorderWidth,
      statusBorderColor: other.statusBorderColor ?? statusBorderColor,
      pressedScale: other.pressedScale ?? pressedScale,
      pressSpring: other.pressSpring ?? pressSpring,
    );
  }

  /// Convenience builder matching the kit's `*.from(...)` convention.
  static OrionAvatarStyle from({
    double? size,
    Color? backgroundColor,
    Color? foregroundColor,
    BorderSide? border,
    BorderRadius? borderRadius,
    TextStyle? textStyle,
    double? iconSize,
    double? statusSize,
    double? statusBorderWidth,
    Color? statusBorderColor,
    double? pressedScale,
    OrionSpringSpec? pressSpring,
  }) {
    return OrionAvatarStyle(
      size: size,
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      border: border,
      borderRadius: borderRadius,
      textStyle: textStyle,
      iconSize: iconSize,
      statusSize: statusSize,
      statusBorderWidth: statusBorderWidth,
      statusBorderColor: statusBorderColor,
      pressedScale: pressedScale,
      pressSpring: pressSpring,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is OrionAvatarStyle &&
        other.size == size &&
        other.backgroundColor == backgroundColor &&
        other.foregroundColor == foregroundColor &&
        other.border == border &&
        other.borderRadius == borderRadius &&
        other.textStyle == textStyle &&
        other.iconSize == iconSize &&
        other.statusSize == statusSize &&
        other.statusBorderWidth == statusBorderWidth &&
        other.statusBorderColor == statusBorderColor &&
        other.pressedScale == pressedScale &&
        other.pressSpring == pressSpring;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
    size,
    backgroundColor,
    foregroundColor,
    border,
    borderRadius,
    textStyle,
    iconSize,
    statusSize,
    statusBorderWidth,
    statusBorderColor,
    pressedScale,
    pressSpring,
  ]);
}

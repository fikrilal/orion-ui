import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:orion_ui/src/components/avatar/orion_avatar.dart';
import 'package:orion_ui/src/components/avatar/orion_avatar_style.dart';

/// Theme-level defaults for every [OrionAvatar].
///
/// Install via `OrionTheme.apply(base, extensions: [OrionAvatarTheme(...)])`.
/// Resolution merges built-in presets, then [defaultStyle], then the matching
/// [sizeStyles] entry, then any instance `style`.
@immutable
class OrionAvatarTheme extends ThemeExtension<OrionAvatarTheme> {
  /// Creates an ambient avatar theme.
  const OrionAvatarTheme({this.defaultStyle, this.sizeStyles});

  /// Style applied before per-size overrides and instance styles.
  final OrionAvatarStyle? defaultStyle;

  /// Per-size overrides layered above [defaultStyle].
  final Map<OrionAvatarSize, OrionAvatarStyle>? sizeStyles;

  /// Empty fallback used when no [OrionAvatarTheme] is registered.
  static const OrionAvatarTheme fallback = OrionAvatarTheme();

  @override
  OrionAvatarTheme copyWith({
    OrionAvatarStyle? defaultStyle,
    Map<OrionAvatarSize, OrionAvatarStyle>? sizeStyles,
  }) {
    return OrionAvatarTheme(
      defaultStyle: defaultStyle ?? this.defaultStyle,
      sizeStyles: sizeStyles ?? this.sizeStyles,
    );
  }

  @override
  OrionAvatarTheme lerp(ThemeExtension<OrionAvatarTheme>? other, double t) {
    if (other is! OrionAvatarTheme) {
      return this;
    }
    return t < 0.5 ? this : other;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is OrionAvatarTheme &&
        other.defaultStyle == defaultStyle &&
        mapEquals(other.sizeStyles, sizeStyles);
  }

  @override
  int get hashCode => Object.hash(
    defaultStyle,
    sizeStyles == null
        ? null
        : Object.hashAllUnordered(
            sizeStyles!.entries.map(
              (MapEntry<OrionAvatarSize, OrionAvatarStyle> entry) =>
                  Object.hash(entry.key, entry.value),
            ),
          ),
  );
}

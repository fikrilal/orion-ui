import 'package:flutter/material.dart';

import 'package:orion_ui/src/theme/orion_colors.dart';
import 'package:orion_ui/src/theme/orion_theme_data.dart';

/// Ambient access to Orion theme tokens.
///
/// This is a thin facade over [ThemeData.extensions]: registering
/// [OrionThemeData] keeps Material's theme resolution, lerp, and animation
/// behavior intact while exposing a single, type-safe accessor.
abstract final class OrionTheme {
  /// Returns the registered [OrionThemeData], falling back to
  /// [OrionThemeData.fallback] when none is registered.
  static OrionThemeData of(BuildContext context) =>
      Theme.of(context).extension<OrionThemeData>() ?? OrionThemeData.fallback;

  /// Returns the registered [OrionThemeData], or null when none is registered.
  static OrionThemeData? maybeOf(BuildContext context) =>
      Theme.of(context).extension<OrionThemeData>();

  /// Registers [data] on [base], preserving every other theme extension.
  ///
  /// When [data] is null an already registered [OrionThemeData] is kept;
  /// [OrionThemeData.fallback] is installed only when none exists. Additional
  /// [extensions] - component themes such as `OrionButtonTheme` - are appended,
  /// each replacing any already registered extension of the same type.
  static ThemeData apply(
    ThemeData base, {
    OrionThemeData? data,
    List<ThemeExtension<dynamic>> extensions =
        const <ThemeExtension<dynamic>>[],
  }) {
    final existing = base.extension<OrionThemeData>();
    return base.copyWith(
      extensions: [
        ...base.extensions.values.where(
          (themeExtension) =>
              themeExtension is! OrionThemeData &&
              !extensions.any(
                (addition) =>
                    addition.runtimeType == themeExtension.runtimeType,
              ),
        ),
        data ?? existing ?? OrionThemeData.fallback,
        ...extensions,
      ],
    );
  }

  /// Default light theme using the shadcn neutral light palette.
  ///
  /// Pass [accent] to derive a brand-accented light [ColorScheme] via
  /// [OrionColors.fromAccent] while keeping the neutral surface and outline
  /// hierarchy intact.
  static ThemeData light({Color? accent}) => _buildTheme(
    accent == null
        ? OrionColors.lightScheme
        : OrionColors.fromAccent(accent, brightness: Brightness.light),
  );

  /// Default dark theme using the shadcn neutral dark palette.
  ///
  /// Pass [accent] to derive a brand-accented dark [ColorScheme] via
  /// [OrionColors.fromAccent] while keeping the neutral surface and outline
  /// hierarchy intact.
  static ThemeData dark({Color? accent}) => _buildTheme(
    accent == null
        ? OrionColors.darkScheme
        : OrionColors.fromAccent(accent, brightness: Brightness.dark),
  );

  static ThemeData _buildTheme(ColorScheme scheme) => apply(
    ThemeData(
      brightness: scheme.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      canvasColor: scheme.surface,
      dividerColor: scheme.outlineVariant,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0.0,
        scrolledUnderElevation: 0.0,
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1.0,
      ),
    ),
  );
}

/// Ergonomic accessor for Orion tokens: `context.orion`.
extension OrionThemeContext on BuildContext {
  OrionThemeData get orion => OrionTheme.of(this);
}

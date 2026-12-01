import 'package:flutter/material.dart';

/// Standalone palettes for Orion when a host app does not supply a scheme.
///
/// Both schemes are the shadcn/ui default neutral theme
/// (https://ui.shadcn.com/docs/theming), converted from OKLCH to sRGB.
/// Components read the ambient [ColorScheme]. A host scheme still wins when
/// the surrounding theme supplies one.
///
/// `background` is [ColorScheme.surface], `card` is [ColorScheme.surfaceContainer],
/// `muted` is [ColorScheme.surfaceContainerHighest], and `muted-foreground` is
/// [ColorScheme.onSurfaceVariant]. `input` is [ColorScheme.outline] and
/// `border` is [ColorScheme.outlineVariant].
abstract final class OrionColors {
  /// shadcn neutral light roles. Primary is near-black, not a generated tint.
  static const ColorScheme lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF171717),
    onPrimary: Color(0xFFFAFAFA),
    primaryContainer: Color(0xFFF4F4F5),
    onPrimaryContainer: Color(0xFF171717),
    secondary: Color(0xFFF5F5F5),
    onSecondary: Color(0xFF171717),
    secondaryContainer: Color(0xFFEDEDED),
    onSecondaryContainer: Color(0xFF171717),
    tertiary: Color(0xFF525252),
    onTertiary: Color(0xFFFAFAFA),
    tertiaryContainer: Color(0xFFE5E5E5),
    onTertiaryContainer: Color(0xFF171717),
    error: Color(0xFFE7000B),
    onError: Color(0xFFFAFAFA),
    errorContainer: Color(0xFFFEE2E2),
    onErrorContainer: Color(0xFF7F1D1D),
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF0A0A0A),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFFAFAFA),
    surfaceContainer: Color(0xFFFFFFFF),
    surfaceContainerHigh: Color(0xFFF5F5F5),
    surfaceContainerHighest: Color(0xFFF5F5F5),
    onSurfaceVariant: Color(0xFF737373),
    outline: Color(0xFFE5E5E5),
    outlineVariant: Color(0xFFE5E5E5),
  );

  /// shadcn neutral dark roles.
  ///
  /// Dark `input` is white at 15% and dark `border` is white at 10%.
  static const ColorScheme darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFE5E5E5),
    onPrimary: Color(0xFF171717),
    primaryContainer: Color(0xFF262626),
    onPrimaryContainer: Color(0xFFFAFAFA),
    secondary: Color(0xFF262626),
    onSecondary: Color(0xFFFAFAFA),
    secondaryContainer: Color(0xFF2E2E2E),
    onSecondaryContainer: Color(0xFFFAFAFA),
    tertiary: Color(0xFFA1A1A1),
    onTertiary: Color(0xFF171717),
    tertiaryContainer: Color(0xFF333333),
    onTertiaryContainer: Color(0xFFFAFAFA),
    error: Color(0xFFFF6467),
    onError: Color(0xFF171717),
    errorContainer: Color(0xFF3F1517),
    onErrorContainer: Color(0xFFFFB4B6),
    surface: Color(0xFF0A0A0A),
    onSurface: Color(0xFFFAFAFA),
    surfaceContainerLowest: Color(0xFF0A0A0A),
    surfaceContainerLow: Color(0xFF121212),
    surfaceContainer: Color(0xFF171717),
    surfaceContainerHigh: Color(0xFF1F1F1F),
    surfaceContainerHighest: Color(0xFF262626),
    onSurfaceVariant: Color(0xFFA1A1A1),
    outline: Color(0x26FFFFFF),
    outlineVariant: Color(0x1AFFFFFF),
  );

  /// Solid destructive fill matching shadcn/ui v4 (`bg-destructive` in light,
  /// `dark:bg-destructive/60` blended over `surfaceContainer` in dark).
  ///
  /// Keeps [ColorScheme.error] bright (`#FF6467`) for error text, icons, and
  /// borders on dark surfaces while toning solid destructive buttons, badges,
  /// checkboxes, and swipe actions down to a deep matte crimson that pairs
  /// cleanly with light ink ([onDestructiveFill]).
  ///
  /// Translucent host `surfaceContainer` backdrops are composited over an
  /// opaque `surface` first so dark mode always yields an opaque fill.
  static Color destructiveFill(ColorScheme scheme) {
    if (scheme.brightness != Brightness.dark) {
      return scheme.error;
    }
    final Color backdrop = scheme.surfaceContainer.a < 1.0
        ? Color.alphaBlend(
            scheme.surfaceContainer,
            scheme.surface.withValues(alpha: 1.0),
          )
        : scheme.surfaceContainer;
    return Color.alphaBlend(
      scheme.error.withValues(alpha: (scheme.error.a * 0.60).clamp(0.0, 1.0)),
      backdrop,
    );
  }

  /// Foreground ink paired with [destructiveFill].
  ///
  /// Returns [ColorScheme.onError] in light mode and picks a WCAG AA ink
  /// (`>= 4.5:1`, `#FAFAFA` on [darkScheme]) against [destructiveFill] in dark
  /// mode.
  static Color onDestructiveFill(ColorScheme scheme) =>
      scheme.brightness == Brightness.dark
      ? _pickOnColor(destructiveFill(scheme))
      : scheme.onError;

  /// Translucent fill for dark outlined controls matching shadcn/ui v4's
  /// `dark:bg-input/30` (`factor: 0.30`) and `dark:hover:bg-input/50`
  /// (`factor: 0.50`).
  ///
  /// Scales [ColorScheme.outline]'s alpha when at or below 15% (such as
  /// [darkScheme]'s 15% white) and caps higher-alpha or opaque host dark
  /// outlines to a 15% base so host dark schemes preserve WCAG AA contrast.
  static Color darkInputFill(ColorScheme scheme, {double factor = 0.30}) {
    final double baseAlpha = scheme.outline.a > 0.15 ? 0.15 : scheme.outline.a;
    return scheme.outline.withValues(
      alpha: (baseAlpha * factor).clamp(0.0, 1.0),
    );
  }

  /// Standard WCAG 2.1 contrast ratio between opaque [a] and [b] (1.0 to 21.0).
  ///
  /// Both colors must be fully opaque (`alpha == 1.0`); composite translucent
  /// foreground colors over their backdrop before measuring contrast.
  static double contrastRatio(Color a, Color b) {
    assert(
      a.a == 1.0 && b.a == 1.0,
      'OrionColors.contrastRatio requires opaque colors. '
      'Composite translucent colors over their backdrop first.',
    );
    final double lumA = a.computeLuminance();
    final double lumB = b.computeLuminance();
    final double lighter = lumA > lumB ? lumA : lumB;
    final double darker = lumA > lumB ? lumB : lumA;
    return (lighter + 0.05) / (darker + 0.05);
  }

  /// Derives a brand-accented [ColorScheme] that swaps primary,
  /// primary-container, fixed-primary, inverse-primary, and surface-tint roles
  /// while preserving the neutral shadcn surface, secondary, error, and
  /// outline hierarchy.
  ///
  /// Guarantees WCAG AA text contrast (`>= 4.5:1`) for:
  /// - `primary` on `surface` (covering bordered/flat buttons and underline tabs),
  /// - `onPrimary` on `primary`, and
  /// - `onPrimaryContainer` on `primaryContainer`,
  /// as well as non-text UI contrast (`>= 3.0:1`) for `primary` on
  /// `surfaceContainerHighest` — regardless of how light or dark [accent] is.
  static ColorScheme fromAccent(
    Color accent, {
    Brightness brightness = Brightness.light,
  }) {
    final Color opaqueAccent = accent.withValues(alpha: 1.0);
    final bool isDark = brightness == Brightness.dark;
    final ColorScheme base = isDark ? darkScheme : lightScheme;
    final ColorScheme oppositeBase = isDark ? lightScheme : darkScheme;

    // Orion uses `scheme.primary` for both solid fills and foreground text on
    // `surface` (bordered/flat buttons, underline tabs) as well as indicators
    // over `surfaceContainerHighest`. Enforcing 4.5:1 against `surface` clears
    // WCAG AA text contrast and >= 3:1 UI contrast on every surface container
    // while keeping standard saturated light brand colors (e.g. Indigo 600,
    // Blue 600, Rose 600) verbatim.
    final Color primary = _ensureContrast(
      opaqueAccent,
      against: base.surface,
      minRatio: 4.5,
      darken: !isDark,
    );
    final Color onPrimary = _pickOnColor(primary);

    final Color inversePrimary = _ensureContrast(
      opaqueAccent,
      against: oppositeBase.surface,
      minRatio: 4.5,
      darken: isDark,
    );

    // Derive container tints from the contrast-normalized `primary` so extreme
    // inputs (pure white in light mode, pure black in dark mode) still produce
    // visibly distinct containers rather than disappearing into the canvas.
    final Color primaryContainer = isDark
        ? Color.lerp(base.surfaceContainer, primary, 0.22)!
        : Color.lerp(base.surface, primary, 0.12)!;
    final Color onPrimaryContainer = _resolveContainerInk(
      primary,
      container: primaryContainer,
      isDark: isDark,
      fallbackInk: base.onSurface,
    );

    // Fixed primary tokens remain invariant across light/dark modes per M3.
    final Color lightPrimary = isDark ? inversePrimary : primary;
    final Color primaryFixed = Color.lerp(
      lightScheme.surface,
      lightPrimary,
      0.16,
    )!;
    final Color primaryFixedDim = Color.lerp(
      lightScheme.surface,
      lightPrimary,
      0.28,
    )!;
    final Color onPrimaryFixed = _resolveContainerInk(
      lightPrimary,
      container: primaryFixedDim,
      isDark: false,
      fallbackInk: lightScheme.onSurface,
    );
    final Color onPrimaryFixedVariant = _ensureContrast(
      HSLColor.fromColor(lightPrimary).withLightness(0.30).toColor(),
      against: primaryFixedDim,
      minRatio: 4.5,
      darken: true,
    );

    return base.copyWith(
      primary: primary,
      onPrimary: onPrimary,
      primaryContainer: primaryContainer,
      onPrimaryContainer: onPrimaryContainer,
      primaryFixed: primaryFixed,
      primaryFixedDim: primaryFixedDim,
      onPrimaryFixed: onPrimaryFixed,
      onPrimaryFixedVariant: onPrimaryFixedVariant,
      inversePrimary: inversePrimary,
      surfaceTint: primary,
    );
  }

  static Color _pickOnColor(Color background) {
    const Color lightInk = Color(0xFFFAFAFA);
    const Color darkInk = Color(0xFF0A0A0A);
    final double lightRatio = contrastRatio(lightInk, background);
    final double darkRatio = contrastRatio(darkInk, background);
    final Color preferred = lightRatio >= darkRatio ? lightInk : darkInk;
    if (contrastRatio(preferred, background) >= 4.5) {
      return preferred;
    }
    // Narrow mid-luminance band (L ~ 0.174..0.189) where off-white/off-black
    // sit just below 4.5:1; pure white or black always clears >= 4.58:1.
    const Color pureWhite = Color(0xFFFFFFFF);
    const Color pureBlack = Color(0xFF000000);
    return contrastRatio(pureWhite, background) >=
            contrastRatio(pureBlack, background)
        ? pureWhite
        : pureBlack;
  }

  static Color _ensureContrast(
    Color color, {
    required Color against,
    required double minRatio,
    required bool darken,
  }) {
    if (contrastRatio(color, against) >= minRatio) {
      return color;
    }
    final HSLColor hsl = HSLColor.fromColor(color);
    double low = darken ? 0.0 : hsl.lightness;
    double high = darken ? hsl.lightness : 1.0;

    // Check if the extreme pole clears the ratio; if not, return the pole.
    final Color extreme = hsl.withLightness(darken ? 0.0 : 1.0).toColor();
    if (contrastRatio(extreme, against) < minRatio) {
      return extreme;
    }

    // Binary search for the minimal lightness shift that meets minRatio.
    Color best = extreme;
    for (int i = 0; i < 16; i++) {
      final double mid = (low + high) / 2;
      final Color candidate = hsl.withLightness(mid).toColor();
      if (contrastRatio(candidate, against) >= minRatio) {
        best = candidate;
        if (darken) {
          low = mid;
        } else {
          high = mid;
        }
      } else {
        if (darken) {
          high = mid;
        } else {
          low = mid;
        }
      }
    }
    return best;
  }

  static Color _resolveContainerInk(
    Color accent, {
    required Color container,
    required bool isDark,
    required Color fallbackInk,
  }) {
    final HSLColor hsl = HSLColor.fromColor(accent);
    final double seedLightness = isDark
        ? hsl.lightness.clamp(0.82, 0.94)
        : hsl.lightness.clamp(0.14, 0.28);
    final Color seeded = hsl.withLightness(seedLightness).toColor();
    final Color adjusted = _ensureContrast(
      seeded,
      against: container,
      minRatio: 4.5,
      darken: !isDark,
    );
    return contrastRatio(adjusted, container) >= 4.5 ? adjusted : fallbackInk;
  }
}

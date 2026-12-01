import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orion_ui/orion_ui.dart';

double _contrastRatio(Color a, Color b) {
  final luminanceA = a.computeLuminance();
  final luminanceB = b.computeLuminance();
  final lighter = luminanceA > luminanceB ? luminanceA : luminanceB;
  final darker = luminanceA > luminanceB ? luminanceB : luminanceA;
  return (lighter + 0.05) / (darker + 0.05);
}

void _expectTextAa(ColorScheme scheme) {
  expect(
    _contrastRatio(scheme.onSurface, scheme.surface),
    greaterThanOrEqualTo(4.5),
    reason: 'body text on surface must meet WCAG AA',
  );
  expect(
    _contrastRatio(scheme.onPrimary, scheme.primary),
    greaterThanOrEqualTo(4.5),
    reason: 'text on brand fills must meet WCAG AA',
  );
  expect(
    _contrastRatio(scheme.onError, scheme.error),
    greaterThanOrEqualTo(4.5),
    reason: 'text on error fills must meet WCAG AA',
  );
  expect(
    _contrastRatio(scheme.onPrimaryContainer, scheme.primaryContainer),
    greaterThanOrEqualTo(4.5),
    reason: 'text on primaryContainer must meet WCAG AA',
  );
  expect(
    _contrastRatio(scheme.onTertiaryContainer, scheme.tertiaryContainer),
    greaterThanOrEqualTo(4.5),
    reason: 'text on tertiaryContainer must meet WCAG AA',
  );
  expect(
    _contrastRatio(scheme.onErrorContainer, scheme.errorContainer),
    greaterThanOrEqualTo(4.5),
    reason: 'text on errorContainer must meet WCAG AA',
  );
}

void main() {
  group('OrionColors', () {
    test('light scheme uses the shadcn neutral tokens and keeps text AA', () {
      final ColorScheme scheme = OrionColors.lightScheme;

      expect(scheme.brightness, Brightness.light);
      expect(scheme.surface, const Color(0xFFFFFFFF));
      expect(scheme.surfaceContainerLowest, const Color(0xFFFFFFFF));
      expect(scheme.surfaceContainerLow, const Color(0xFFFAFAFA));
      expect(scheme.onSurface, const Color(0xFF0A0A0A));
      expect(scheme.primary, const Color(0xFF171717));
      expect(scheme.onPrimary, const Color(0xFFFAFAFA));
      expect(scheme.primaryContainer, const Color(0xFFF4F4F5));
      expect(scheme.tertiaryContainer, const Color(0xFFE5E5E5));
      expect(scheme.secondary, const Color(0xFFF5F5F5));
      expect(scheme.onSurfaceVariant, const Color(0xFF737373));
      expect(scheme.outline, const Color(0xFFE5E5E5));
      expect(scheme.error, const Color(0xFFE7000B));
      expect(scheme.onError, const Color(0xFFFAFAFA));
      _expectTextAa(scheme);
    });

    test('dark scheme uses the shadcn neutral tokens and keeps text AA', () {
      final ColorScheme scheme = OrionColors.darkScheme;

      expect(scheme.brightness, Brightness.dark);
      expect(scheme.surface, const Color(0xFF0A0A0A));
      expect(scheme.surfaceContainerLowest, const Color(0xFF0A0A0A));
      expect(scheme.surfaceContainerLow, const Color(0xFF121212));
      expect(scheme.onSurface, const Color(0xFFFAFAFA));
      expect(scheme.surfaceContainer, const Color(0xFF171717));
      expect(scheme.surfaceContainerHigh, const Color(0xFF1F1F1F));
      expect(scheme.surfaceContainerHighest, const Color(0xFF262626));
      expect(scheme.onSurfaceVariant, const Color(0xFFA1A1A1));
      expect(scheme.primary, const Color(0xFFE5E5E5));
      expect(scheme.onPrimary, const Color(0xFF171717));
      expect(scheme.primaryContainer, const Color(0xFF262626));
      expect(scheme.tertiaryContainer, const Color(0xFF333333));
      expect(scheme.secondary, const Color(0xFF262626));
      expect(scheme.error, const Color(0xFFFF6467));
      expect(scheme.onError, const Color(0xFF171717));
      expect(scheme.outline, const Color(0x26FFFFFF));
      expect(scheme.outlineVariant, const Color(0x1AFFFFFF));
      _expectTextAa(scheme);
    });

    test('light and dark surfaces differ', () {
      expect(
        OrionColors.lightScheme.surface,
        isNot(OrionColors.darkScheme.surface),
      );
    });

    test(
      'destructiveFill tones dark solid fills to matte crimson while keeping WCAG AA',
      () {
        final Color lightBg = OrionColors.destructiveFill(
          OrionColors.lightScheme,
        );
        final Color lightFg = OrionColors.onDestructiveFill(
          OrionColors.lightScheme,
        );
        expect(lightBg, OrionColors.lightScheme.error);
        expect(lightFg, OrionColors.lightScheme.onError);
        expect(
          OrionColors.contrastRatio(lightFg, lightBg),
          greaterThanOrEqualTo(4.5),
        );

        final Color darkBg = OrionColors.destructiveFill(
          OrionColors.darkScheme,
        );
        final Color darkFg = OrionColors.onDestructiveFill(
          OrionColors.darkScheme,
        );
        expect(
          darkBg,
          Color.alphaBlend(
            OrionColors.darkScheme.error.withValues(alpha: 0.60),
            OrionColors.darkScheme.surfaceContainer,
          ),
        );
        expect(darkBg, isNot(OrionColors.darkScheme.error));
        expect(darkFg, const Color(0xFFFAFAFA));
        expect(
          OrionColors.contrastRatio(darkFg, darkBg),
          greaterThanOrEqualTo(4.5),
        );

        // Even a pale Material 3 host dark error keeps WCAG AA ink.
        for (final ColorScheme hostDark in <ColorScheme>[
          const ColorScheme.dark(),
          ColorScheme.fromSeed(
            seedColor: Colors.blue,
            brightness: Brightness.dark,
          ),
          // Translucent host card surface and error must still produce an
          // opaque destructive fill without tripping contrastRatio asserts.
          OrionColors.darkScheme.copyWith(
            surfaceContainer: const Color(0xCC171717),
            error: const Color(0xCCFF6467),
          ),
        ]) {
          final Color hostBg = OrionColors.destructiveFill(hostDark);
          final Color hostFg = OrionColors.onDestructiveFill(hostDark);
          expect(hostBg.a, 1.0);
          expect(
            OrionColors.contrastRatio(hostFg, hostBg),
            greaterThanOrEqualTo(4.5),
          );
        }
      },
    );

    test(
      'darkInputFill scales translucent outlines and caps opaque M3 dark outlines',
      () {
        final Color darkRest = OrionColors.darkInputFill(
          OrionColors.darkScheme,
        );
        expect(
          darkRest.a,
          closeTo(OrionColors.darkScheme.outline.a * 0.30, 0.005),
        );

        for (final ColorScheme opaqueHost in <ColorScheme>[
          const ColorScheme.dark(),
          ColorScheme.fromSeed(
            seedColor: Colors.blue,
            brightness: Brightness.dark,
          ),
          OrionColors.darkScheme.copyWith(outline: Colors.white54),
        ]) {
          final Color rest = OrionColors.darkInputFill(opaqueHost);
          final Color pressed = OrionColors.darkInputFill(
            opaqueHost,
            factor: 0.65,
          );
          expect(rest.a, closeTo(0.15 * 0.30, 0.005));
          expect(pressed.a, closeTo(0.15 * 0.65, 0.005));
          final Color compositedPressed = Color.alphaBlend(
            pressed,
            opaqueHost.surface,
          );
          expect(
            OrionColors.contrastRatio(opaqueHost.primary, compositedPressed),
            greaterThanOrEqualTo(4.5),
          );
        }
      },
    );

    test(
      'contrastRatio matches WCAG 2.1 endpoints and asserts opaque inputs',
      () {
        expect(
          OrionColors.contrastRatio(Colors.black, Colors.white),
          closeTo(21.0, 0.01),
        );
        expect(
          OrionColors.contrastRatio(Colors.white, Colors.white),
          closeTo(1.0, 0.001),
        );
        expect(
          () => OrionColors.contrastRatio(Colors.transparent, Colors.white),
          throwsAssertionError,
        );
      },
    );

    test(
      'fromAccent guarantees WCAG AA text on surface and >= 3:1 on all containers',
      () {
        const List<Color> accents = <Color>[
          Color(0xFF4F46E5), // Indigo 600
          Color(0xFF2563EB), // Blue 600
          Color(0xFFE11D48), // Rose 600
          Color(0xFF16A34A), // Green 600
          Color(0xFFFACC15), // Yellow 400 (very bright)
          Color(0xFFFEF08A), // Pale yellow
          Color(0xFF009688), // Teal 500 (mid-luminance dead zone)
          Color(0xFFF97316), // Orange 500
          Color(0xFF7C3AED), // Violet 600
          Color(0xFF06B6D4), // Cyan 500
          Color(0xFF64748B), // Slate 500
          Color(0xFF0F172A), // Dark navy
          Color(0xFF000000), // Pure black
          Color(0xFFFFFFFF), // Pure white
          Color(0x804F46E5), // Translucent input normalized opaque
        ];

        for (final Brightness brightness in Brightness.values) {
          final ColorScheme base = brightness == Brightness.dark
              ? OrionColors.darkScheme
              : OrionColors.lightScheme;

          for (final Color accent in accents) {
            final ColorScheme derived = OrionColors.fromAccent(
              accent,
              brightness: brightness,
            );

            expect(derived.brightness, brightness);
            expect(derived.primary.a, 1.0);
            expect(derived.onPrimary.a, 1.0);
            expect(derived.surfaceTint, derived.primary);

            // Surface, secondary, error, and outline hierarchy stay neutral.
            expect(derived.surface, base.surface);
            expect(derived.onSurface, base.onSurface);
            expect(derived.surfaceContainer, base.surfaceContainer);
            expect(derived.outline, base.outline);
            expect(derived.outlineVariant, base.outlineVariant);
            expect(derived.secondary, base.secondary);
            expect(derived.error, base.error);

            // Primary clears WCAG AA 4.5:1 on surface (bordered/flat buttons,
            // underline tabs) and >= 3.0:1 on surfaceContainerHighest
            // (progress/slider/switch tracks).
            expect(
              OrionColors.contrastRatio(derived.primary, derived.surface),
              greaterThanOrEqualTo(4.5),
              reason:
                  'primary must clear 4.5:1 against surface for $accent ($brightness)',
            );
            expect(
              OrionColors.contrastRatio(
                derived.primary,
                derived.surfaceContainerHighest,
              ),
              greaterThanOrEqualTo(3.0),
              reason:
                  'primary must clear 3:1 against surfaceContainerHighest for $accent ($brightness)',
            );

            // primaryContainer remains distinct from the canvas even on
            // extreme white/black accents.
            expect(
              derived.primaryContainer,
              isNot(base.surface),
              reason:
                  'primaryContainer must not vanish into surface for $accent',
            );

            // Fixed primary roles stay WCAG AA readable.
            expect(
              OrionColors.contrastRatio(
                derived.onPrimaryFixed,
                derived.primaryFixed,
              ),
              greaterThanOrEqualTo(4.5),
            );
            expect(
              OrionColors.contrastRatio(
                derived.onPrimaryFixedVariant,
                derived.primaryFixedDim,
              ),
              greaterThanOrEqualTo(4.5),
            );

            // All core text pairs meet WCAG AA >= 4.5:1.
            _expectTextAa(derived);
          }
        }
      },
    );

    test(
      'fromAccent preserves exact hex when it already meets contrast floor and derives coherent fixed/inverse roles',
      () {
        const Color indigo = Color(0xFF4F46E5);
        final ColorScheme light = OrionColors.fromAccent(
          indigo,
          brightness: Brightness.light,
        );
        final ColorScheme dark = OrionColors.fromAccent(
          indigo,
          brightness: Brightness.dark,
        );
        expect(light.primary, indigo);
        expect(light.inversePrimary, dark.primary);
        expect(dark.inversePrimary, light.primary);
        expect(light.primaryFixed, dark.primaryFixed);

        const Color sky = Color(0xFF38BDF8);
        final ColorScheme darkSky = OrionColors.fromAccent(
          sky,
          brightness: Brightness.dark,
        );
        expect(darkSky.primary, sky);
      },
    );
  });
}

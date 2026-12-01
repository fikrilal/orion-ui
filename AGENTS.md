# AGENTS.md — Orion UI Engineering Guide

This file is the repository's standing engineering contract for all AI agents and contributors working in `orion-ui`.

## 1. First-Principles Engineering Mandate

Every change in this repository must come from **first principles** — never surface hacks, visual bandaids, or trial-and-error pixel nudges.

- **Diagnose from the actual rendering/layout/color pipeline.** Before writing a fix, trace the exact Flutter `RenderObject`, constraint propagation, `BoxDecoration` compositing order, or `ColorScheme` math causing the symptom. Read the local Flutter SDK source when in doubt — never guess from memory.
- **Fix at the right boundary.** If a bug lives in a kit primitive under `lib/` (e.g., `OrionButton` stretching expanded buttons, `OrionBottomSheet` painting a border outside `ClipRRect`, or a preset overwriting translucent border alpha), fix it in `lib/` and prove it with a unit/widget test — never paper over it inside `example/`.
- **Never patch symptoms with copy hacks or fragile wrappers.** If a layout overflows or misaligns, fix the layout algorithm rather than shortening text or guessing fixed pixel dimensions.
- **Zero third-party dependencies.** `orion_ui` depends strictly on the Flutter SDK (`sdk: ^3.10.3`, `flutter: ">=3.29.0"`). Do not add external packages to `pubspec.yaml`.
- **Three-layer styling contract.** Every component resolves style strictly as: `Presets` (bottom) → `ThemeExtension` (middle) → per-instance `style:` (top). Nullable fields fall through cleanly.

---

## 2. Flutter Layout, Painting & Color Invariants

These invariants were learned directly from real bugs in this codebase and must never be violated:

### Layout & Sizing
- **Never use `IntrinsicHeight` around `Expanded` text/card `Row`s.**
  `RenderParagraph.computeMaxIntrinsicHeight` can disagree by `0.5–1.5px` with real Skia/CanvasKit `performLayout()` (especially with fallback Unicode glyphs such as `→`, fractional `fontSize * height`, or `Container` borders), causing tight-height bottom overflow stripes on Flutter Web.
  - **Use instead:** `Table(defaultVerticalAlignment: TableCellVerticalAlignment.intrinsicHeight)` (which measures every cell using real `performLayout()` in pass 1 and stretches shorter cells to `max(child.size.height)` in pass 2) or a custom `MultiChildRenderObjectWidget`.
- **Decouple accessible hit targets from painted control geometry.**
  Enforcing `OrionSizing.minHitTarget` (`44pt`) must never stretch a `small` (`32pt`) or `medium` (`40pt`) visual face — including when `isExpanded: true`. Always loosen height constraints between the outer hit-target box and the painted face (e.g., `Center(widthFactor: expand ? null : 1.0, heightFactor: 1.0, child: visual)`).
- **Avoid `Navigator` root-page swaps across responsive breakpoints.**
  Keep one persistent root `MaterialPage` whose child adapts to viewport width so resizing across breakpoints never lays out an exiting desktop sidebar inside a narrow mobile viewport.

### Borders, Clipping & Elevation
- **Never combine `Container(decoration: BoxDecoration(border: ...))` with a child `ClipRRect` for translucent borders or frosted glass.**
  `Container` injects border-width padding outside `ClipRRect`, causing translucent hairlines to paint over the dark scrim instead of the surface and stopping `BackdropFilter` 1px shy of the edge. Paint borders as a foreground overlay (`DecoratedBox(position: DecorationPosition.foreground)` or a clipped foreground `CustomPaint`).
- **Know inside `Border.all` vs. outside CSS `ring-1` compositing.**
  In dark mode (`#0A0A0A` canvas, `#171717` card, `10%` white hairline):
  - Inside `Border.all` composites `10%` white over `#171717` → `#2E2E2E` (crisp framed edge).
  - Outside `BoxShadow(color: 10% white, spreadRadius: 1, blurRadius: 0)` composites `10%` white over `#0A0A0A` → `#222222` (matches shadcn/ui v4 `ring-1 dark:ring-foreground/10`).
  Choose intentionally based on whether the surface should read as framed or recessed/ringed.

### Color & shadcn/ui v4 Fidelity
- **Never overwrite alpha on translucent scheme tokens.**
  `OrionColors.darkScheme.outline` (`0x26FFFFFF`, 15% white) and `outlineVariant` (`0x1AFFFFFF`, 10% white) already carry low alpha. Calling `.withValues(alpha: 0.5)` replaces alpha instead of scaling it and turns quiet dark hairlines into glaring bright-white lines. Always scale `color.a * factor` or use `OrionColors.darkInputFill(scheme, factor: ...)`.
- **Preserve WCAG AA (`>= 4.5:1`) on both Orion themes AND arbitrary Material 3 host themes.**
  Test color helpers and presets against `OrionColors.lightScheme`, `OrionColors.darkScheme`, `const ColorScheme.dark()`, `ColorScheme.fromSeed(..., brightness: Brightness.dark)`, and translucent host colors.
  - Keep `darkScheme.error` (`#FF6467`) bright for error text/borders/icons; use `OrionColors.destructiveFill(scheme)` + `OrionColors.onDestructiveFill(scheme)` for solid destructive fills (`#A24547` + `#FAFAFA` on `darkScheme`).
  - Hover/pressed state overlays on destructive or colored fills must move background luminance away from the ink pole (never dropping contrast below `4.5:1`).
  - `OrionColors.darkInputFill` caps host dark outlines above 15% alpha so opaque M3 host schemes never blow out to unreadable gray fills.
- **Do not collapse host Material spacing globally.**
  In `OrionTheme`, keep `DividerThemeData(color: scheme.outlineVariant, thickness: 1.0)` without setting `space: 1.0` so bare `const Divider()` widgets retain Flutter's default `16.0` spacing.

### Tests, Physics & Tooling Pitfalls
- **No async disk I/O or Skia decoding directly inside `FakeAsync` (`testWidgets`).** Use `readAsBytesSync()` or `tester.runAsync(...)`.
- **No `Duration` comparisons in `const` asserts.** Dart `Duration` lacks primitive equality for const checks; validate `duration > Duration.zero` in `State` after initializing `late` controllers.
- **Never run `rm -rf doc`.** Always run `rm -rf doc/api` after `dart doc --dry-run` so `doc/screenshots/*.webp` (referenced by `pubspec.yaml` and `README.md`) are never deleted.

---

## 3. Repository Layout

- `lib/src/theme/` — `OrionColors` (shadcn/ui v4 OKLCH→sRGB neutral palettes, WCAG AA `fromAccent`, `destructiveFill`, `darkInputFill`), `OrionTheme`, `OrionThemeData`, `OrionTokens`.
- `lib/src/motion/` — Analytic spring solvers and velocity-handoff drivers.
- `lib/src/core/` — Shared primitives (`OrionPressable`, haptics).
- `lib/src/components/` — 26 zero-dependency widgets (each with `presets`, `style`, `theme`).
- `test/` — Unit, widget, accessibility, and Linux-pinned Light/Dark golden tests (`test/goldens/`).
- `example/` — Live documentation & interactive showcase site deployed to `https://orion.fikril.dev/`.

---

## 4. Canonical Verification Suite

Run the relevant checks while iterating and the full CI-parity suite on the exact final candidate before reporting work done:

```bash
dart format --output=none --set-exit-if-changed lib test example/lib example/test
flutter analyze && (cd example && flutter analyze)
dart doc --dry-run && rm -rf doc/api
flutter test && (cd example && flutter test)
(cd example && flutter build web --release --base-href "/")
```

- When visual layout or theme rendering changes in `example/`, verify the compiled `example/build/web` in a real browser (CanvasKit) — widget tests on the VM cannot catch CanvasKit font-fallback metrics or browser compositing differences.
- When `lib/` visuals change intentionally, regenerate and visually inspect affected Light/Dark goldens (`flutter test --update-goldens test/goldens/orion_goldens_test.dart`).
- Never commit, push, tag, or publish without explicit user authorization.

import 'package:flutter/material.dart';
import 'package:orion_ui/orion_ui.dart';

import 'package:orion_ui_example/showcase/orion_showcase_kit.dart';
import 'package:orion_ui_example/showcase/orion_showcase_scaffold.dart';
import 'package:orion_ui_example/site/orion_site_route.dart';

/// Shared shadcn/ui v4 document header used on both Docs pages and embedded
/// Component detail pages: breadcrumb, H1 title, optional description, and
/// top-right compact Prev/Next arrow buttons.
class OrionDocPageHeader extends StatelessWidget {
  const OrionDocPageHeader({
    super.key,
    required this.sectionLabel,
    required this.onSectionTap,
    this.categoryLabel,
    required this.title,
    this.description,
    required this.currentRoute,
    required this.onNavigate,
  });

  final String sectionLabel;
  final VoidCallback onSectionTap;
  final String? categoryLabel;
  final String title;
  final String? description;
  final OrionSiteRoute currentRoute;
  final ValueChanged<OrionSiteRoute> onNavigate;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final (OrionSiteRoute? prev, OrionSiteRoute? next) =
        OrionSiteNeighbors.forRoute(currentRoute);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        // Breadcrumb row
        Wrap(
          spacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            MouseRegion(
              cursor: SystemMouseCursors.click,
              child: OrionPressable(
                onTap: onSectionTap,
                pressedScale: 0.98,
                child: Text(
                  sectionLabel,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            if (categoryLabel != null) ...<Widget>[
              Icon(
                Icons.chevron_right_rounded,
                size: 14,
                color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
              ),
              Text(
                categoryLabel!,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: scheme.onSurface,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: OrionSpacing.space8),

        // H1 Title + compact top-right Prev/Next icon buttons
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.7,
                  height: 1.15,
                  color: scheme.onSurface,
                ),
              ),
            ),
            if (prev != null || next != null) ...<Widget>[
              const SizedBox(width: OrionSpacing.space12),
              if (prev != null)
                _CompactPagerIcon(
                  key: const ValueKey<String>('doc-header-prev'),
                  tooltip: 'Previous: ${OrionSiteNeighbors.labelFor(prev)}',
                  icon: Icons.arrow_back_rounded,
                  onTap: () => onNavigate(prev),
                ),
              if (prev != null && next != null) const SizedBox(width: 6),
              if (next != null)
                _CompactPagerIcon(
                  key: const ValueKey<String>('doc-header-next'),
                  tooltip: 'Next: ${OrionSiteNeighbors.labelFor(next)}',
                  icon: Icons.arrow_forward_rounded,
                  onTap: () => onNavigate(next),
                ),
            ],
          ],
        ),

        if (description != null) ...<Widget>[
          const SizedBox(height: OrionSpacing.space8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Text(
              description!,
              style: TextStyle(
                fontSize: 15.5,
                height: 1.5,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _CompactPagerIcon extends StatefulWidget {
  const _CompactPagerIcon({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;

  @override
  State<_CompactPagerIcon> createState() => _CompactPagerIconState();
}

class _CompactPagerIconState extends State<_CompactPagerIcon> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isDark = scheme.brightness == Brightness.dark;
    final Color bg = isDark
        ? OrionColors.darkInputFill(scheme, factor: _hovered ? 0.50 : 0.30)
        : (_hovered ? scheme.surfaceContainerHigh : scheme.secondary);

    return Tooltip(
      message: widget.tooltip,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: Semantics(
          button: true,
          label: widget.tooltip,
          child: OrionPressable(
            onTap: widget.onTap,
            pressedScale: 0.92,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(OrionRadii.radius8),
                border: Border.all(color: scheme.outlineVariant),
              ),
              child: Icon(widget.icon, size: 15, color: scheme.onSurface),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bottom Prev / Next page navigation footer matching shadcn/ui v4 docs.
class OrionDocPrevNextFooter extends StatelessWidget {
  const OrionDocPrevNextFooter({
    super.key,
    required this.currentRoute,
    required this.onNavigate,
  });

  final OrionSiteRoute currentRoute;
  final ValueChanged<OrionSiteRoute> onNavigate;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final (OrionSiteRoute? prev, OrionSiteRoute? next) =
        OrionSiteNeighbors.forRoute(currentRoute);
    if (prev == null && next == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: OrionSpacing.space32),
      child: Column(
        children: <Widget>[
          Divider(height: 1, color: scheme.outlineVariant),
          const SizedBox(height: OrionSpacing.space20),
          Row(
            children: <Widget>[
              if (prev != null)
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: OrionButton(
                      key: const ValueKey<String>('doc-footer-prev'),
                      label: OrionSiteNeighbors.labelFor(prev),
                      variant: OrionButtonVariant.bordered,
                      size: OrionButtonSize.small,
                      leading: const Icon(Icons.arrow_back_rounded, size: 15),
                      onPressed: () => onNavigate(prev),
                    ),
                  ),
                ),
              if (prev != null && next != null)
                const SizedBox(width: OrionSpacing.space12),
              if (next != null)
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: OrionButton(
                      key: const ValueKey<String>('doc-footer-next'),
                      label: OrionSiteNeighbors.labelFor(next),
                      variant: OrionButtonVariant.bordered,
                      size: OrionButtonSize.small,
                      trailing: const Icon(
                        Icons.arrow_forward_rounded,
                        size: 15,
                      ),
                      onPressed: () => onNavigate(next),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Equal-height multi-column card grid built on Flutter's [Table] with
/// [TableCellVerticalAlignment.intrinsicHeight].
///
/// Unlike `IntrinsicHeight(child: Row(...))`, [RenderTable] measures every cell
/// in pass 1 with real `performLayout()` (the exact same Skia/CanvasKit text
/// metrics used at paint time) and stretches shorter cells in pass 2 to the
/// true row maximum — making tight-height 1px overflow mismatches impossible.
class OrionEqualHeightGrid extends StatelessWidget {
  const OrionEqualHeightGrid({
    super.key,
    required this.columns,
    required this.children,
    this.spacing = OrionSpacing.space12,
    this.runSpacing = OrionSpacing.space12,
  }) : assert(columns > 0);

  final int columns;
  final List<Widget> children;
  final double spacing;
  final double runSpacing;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) {
      return const SizedBox.shrink();
    }
    if (columns == 1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (int i = 0; i < children.length; i++) ...<Widget>[
            if (i > 0) SizedBox(height: runSpacing),
            children[i],
          ],
        ],
      );
    }

    final int totalColumns = columns * 2 - 1;
    final Map<int, TableColumnWidth> columnWidths = <int, TableColumnWidth>{
      for (int c = 0; c < totalColumns; c++)
        c: c.isEven ? const FlexColumnWidth() : FixedColumnWidth(spacing),
    };

    final int rowCount = (children.length + columns - 1) ~/ columns;
    final List<TableRow> rows = <TableRow>[];
    for (int r = 0; r < rowCount; r++) {
      if (r > 0) {
        rows.add(
          TableRow(
            children: List<Widget>.filled(
              totalColumns,
              SizedBox(height: runSpacing),
            ),
          ),
        );
      }
      final List<Widget> cells = <Widget>[];
      for (int c = 0; c < columns; c++) {
        if (c > 0) {
          cells.add(const SizedBox.shrink());
        }
        final int index = r * columns + c;
        cells.add(
          index < children.length ? children[index] : const SizedBox.shrink(),
        );
      }
      rows.add(TableRow(children: cells));
    }

    return Table(
      columnWidths: columnWidths,
      defaultVerticalAlignment: TableCellVerticalAlignment.intrinsicHeight,
      children: rows,
    );
  }
}

/// Renders one of the 4 documentation pages under `/docs/<slug>`.
class OrionDocPage extends StatelessWidget {
  const OrionDocPage({
    super.key,
    required this.entry,
    required this.themeController,
    required this.onNavigate,
  });

  final OrionDocEntry entry;
  final OrionShowcaseThemeController themeController;
  final ValueChanged<OrionSiteRoute> onNavigate;

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final bool roomy = width >= 700.0;
    final OrionSiteRoute currentRoute = OrionSiteRoute.docs(entry.slug);

    final Widget body = switch (entry.slug) {
      'installation' => _InstallationDocBody(onNavigate: onNavigate),
      'theming' => _ThemingDocBody(themeController: themeController),
      'styling' => _StylingDocBody(onNavigate: onNavigate),
      _ => _IntroductionDocBody(onNavigate: onNavigate),
    };

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: roomy ? OrionSpacing.space32 : OrionSpacing.space16,
        vertical: roomy ? OrionSpacing.space32 : OrionSpacing.space20,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: kOrionShowcaseMaxContentWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              OrionDocPageHeader(
                sectionLabel: 'Docs',
                onSectionTap: () => onNavigate(const OrionSiteRoute.docs()),
                categoryLabel: entry.title,
                title: entry.title,
                description: entry.description,
                currentRoute: currentRoute,
                onNavigate: onNavigate,
              ),
              const SizedBox(height: OrionSpacing.space24),
              body,
              OrionDocPrevNextFooter(
                currentRoute: currentRoute,
                onNavigate: onNavigate,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IntroductionDocBody extends StatelessWidget {
  const _IntroductionDocBody({required this.onNavigate});

  final ValueChanged<OrionSiteRoute> onNavigate;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _DocProse(
          'Orion UI is a standalone Flutter component kit built with zero '
          'third-party dependencies. Every interactive component is powered by '
          'continuous analytic spring physics and styled with shadcn/ui v4 '
          'neutral light and dark tokens.',
        ),
        const SizedBox(height: OrionSpacing.space24),
        const _DocHeading('Core Principles'),
        const SizedBox(height: OrionSpacing.space12),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final bool twoCols = constraints.maxWidth >= 560;
            final List<Widget> cards = <Widget>[
              const _PrincipleCard(
                icon: Icons.bolt_rounded,
                title: 'Zero Dependencies',
                body:
                    'Depends solely on Flutter SDK primitives. No transitive package conflicts, clean tree-shaking on mobile and web.',
              ),
              const _PrincipleCard(
                icon: Icons.waves_rounded,
                title: 'Analytic Spring Physics',
                body:
                    'Gestures hand off real pointer velocity into critically and under-damped spring drivers with reduced-motion support.',
              ),
              const _PrincipleCard(
                icon: Icons.contrast_rounded,
                title: 'shadcn/ui v4 Fidelity',
                body:
                    'Monochrome light & matte dark ladders, 10%/15% translucent hairlines, and WCAG AA accents.',
              ),
              const _PrincipleCard(
                icon: Icons.layers_outlined,
                title: '3-Layer Styling',
                body:
                    'Presets → ThemeExtension → per-instance style overrides. Change one token without rewriting the widget.',
              ),
            ];

            return OrionEqualHeightGrid(
              columns: twoCols ? 2 : 1,
              children: cards,
            );
          },
        ),
        const SizedBox(height: OrionSpacing.space24),
        const _DocHeading('What Is Included'),
        const SizedBox(height: OrionSpacing.space8),
        _DocProse(
          '26 production-ready components spanning inputs, overlays, '
          'navigation, date/wheel pickers, feedback toasts, avatars, and '
          'shimmer skeletons — verified by 920+ unit, widget, accessibility, '
          'and Light/Dark golden tests.',
        ),
        const SizedBox(height: OrionSpacing.space20),
        Container(
          padding: const EdgeInsets.all(OrionSpacing.space20),
          decoration: BoxDecoration(
            color: scheme.surfaceContainer,
            borderRadius: BorderRadius.circular(OrionRadii.radius12),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Ready to build?',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Install orion_ui in two lines or explore all 26 live components.',
                      style: TextStyle(
                        fontSize: 13,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: OrionSpacing.space12),
              OrionButton(
                label: 'Install',
                size: OrionButtonSize.small,
                onPressed: () =>
                    onNavigate(const OrionSiteRoute.docs('installation')),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InstallationDocBody extends StatelessWidget {
  const _InstallationDocBody({required this.onNavigate});

  final ValueChanged<OrionSiteRoute> onNavigate;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const _DocHeading('Requirements'),
        const SizedBox(height: OrionSpacing.space8),
        const _DocProse(
          'Orion UI requires Flutter >= 3.29.0 and Dart >= 3.10.3. No native '
          'platform plugins or external packages are required.',
        ),
        const SizedBox(height: OrionSpacing.space24),
        const _DocHeading('1. Add the package'),
        const SizedBox(height: OrionSpacing.space8),
        const OrionShowcaseCode(code: 'flutter pub add orion_ui'),
        const SizedBox(height: OrionSpacing.space12),
        const _DocProse('Or add it directly to your pubspec.yaml:'),
        const SizedBox(height: OrionSpacing.space8),
        const OrionShowcaseCode(code: 'dependencies:\n  orion_ui: ^0.2.1'),
        const SizedBox(height: OrionSpacing.space24),
        const _DocHeading('2. Wire OrionTheme on MaterialApp'),
        const SizedBox(height: OrionSpacing.space8),
        const _DocProse(
          'Use OrionTheme.light() and OrionTheme.dark() for the shadcn/ui v4 '
          'neutral palette, or pass an optional accent color to derive a '
          'WCAG AA brand palette automatically:',
        ),
        const SizedBox(height: OrionSpacing.space12),
        const OrionShowcaseCode(
          code: '''import 'package:flutter/material.dart';
import 'package:orion_ui/orion_ui.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: OrionTheme.light(),
      darkTheme: OrionTheme.dark(),
      home: Scaffold(
        body: Center(
          child: OrionButton(
            label: 'Deploy',
            onPressed: () {},
          ),
        ),
      ),
    );
  }
}''',
        ),
        const SizedBox(height: OrionSpacing.space24),
        const _DocHeading('3. Using an existing Material ThemeData'),
        const SizedBox(height: OrionSpacing.space8),
        const _DocProse(
          'Already have a custom ThemeData? Register Orion tokens with '
          'OrionTheme.apply(...) — every Orion component reads your ambient '
          'ColorScheme automatically.',
        ),
        const SizedBox(height: OrionSpacing.space12),
        const OrionShowcaseCode(
          code: '''ThemeData appTheme = OrionTheme.apply(
  ThemeData.dark(useMaterial3: true),
  data: const OrionThemeData(controlRadius: OrionRadii.radius8),
);''',
        ),
      ],
    );
  }
}

class _ThemingDocBody extends StatelessWidget {
  const _ThemingDocBody({required this.themeController});

  final OrionShowcaseThemeController themeController;

  String _hex(Color c) {
    final int a = (c.a * 255).round();
    final int r = (c.r * 255).round();
    final int g = (c.g * 255).round();
    final int b = (c.b * 255).round();
    final String rgb =
        '#${r.toRadixString(16).padLeft(2, '0')}${g.toRadixString(16).padLeft(2, '0')}${b.toRadixString(16).padLeft(2, '0')}'
            .toUpperCase();
    if (a < 255) {
      return '$rgb · ${(c.a * 100).round()}%';
    }
    return rgb;
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color destructiveBg = OrionColors.destructiveFill(scheme);
    final Color inputFill = scheme.brightness == Brightness.dark
        ? OrionColors.darkInputFill(scheme)
        : scheme.surface;

    final List<(String, String, Color)> tokens = <(String, String, Color)>[
      ('surface', 'Page background', scheme.surface),
      ('surfaceContainer', 'Cards, dialogs, sheets', scheme.surfaceContainer),
      (
        'surfaceContainerHigh',
        'Toasts & lifted layers',
        scheme.surfaceContainerHigh,
      ),
      (
        'surfaceContainerHighest',
        'Muted / secondary fill',
        scheme.surfaceContainerHighest,
      ),
      ('primary', 'Primary CTA & focus', scheme.primary),
      ('destructiveFill', 'Solid destructive CTA', destructiveBg),
      ('error', 'Error text & borders', scheme.error),
      ('darkInputFill', 'Outlined control fill', inputFill),
      ('outline', 'Input border (15% dark)', scheme.outline),
      ('outlineVariant', 'Hairline border (10% dark)', scheme.outlineVariant),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const _DocHeading('Interactive Brand Accent'),
        const SizedBox(height: OrionSpacing.space8),
        const _DocProse(
          'Pass any seed Color to OrionTheme.light(accent:) or '
          'OrionColors.fromAccent(...). Orion binary-searches lightness so '
          'primary on surface, onPrimary on primary, and container ink always '
          'clear WCAG AA (>= 4.5:1) while preserving the neutral surface ladder.',
        ),
        const SizedBox(height: OrionSpacing.space16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(OrionSpacing.space20),
          decoration: BoxDecoration(
            color: scheme.surfaceContainer,
            borderRadius: BorderRadius.circular(OrionRadii.radius12),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              OrionShowcaseAccentSwatches(
                controller: themeController,
                swatchSize: 24,
                spacing: 10,
              ),
              const SizedBox(height: OrionSpacing.space16),
              Wrap(
                spacing: OrionSpacing.space12,
                runSpacing: OrionSpacing.space8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  OrionButton(
                    label: 'Primary Action',
                    size: OrionButtonSize.small,
                    onPressed: () {},
                  ),
                  OrionButton(
                    label: 'Bordered',
                    variant: OrionButtonVariant.bordered,
                    size: OrionButtonSize.small,
                    onPressed: () {},
                  ),
                  const OrionBadge(
                    variant: OrionBadgeVariant.primary,
                    child: Text('Accent Badge'),
                  ),
                  const OrionBadge(
                    variant: OrionBadgeVariant.error,
                    child: Text('Destructive'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: OrionSpacing.space24),
        const _DocHeading('Live Active Tokens'),
        const SizedBox(height: OrionSpacing.space8),
        const _DocProse(
          'Toggle dark mode in the top bar to inspect both the light and '
          'matte dark neutral ladders in real time:',
        ),
        const SizedBox(height: OrionSpacing.space12),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final int cols = constraints.maxWidth >= 680
                ? 3
                : (constraints.maxWidth >= 420 ? 2 : 1);
            return OrionEqualHeightGrid(
              columns: cols,
              children: <Widget>[
                for (final (String name, String role, Color color) in tokens)
                  Container(
                    padding: const EdgeInsets.all(OrionSpacing.space12),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(OrionRadii.radius12),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(
                              OrionRadii.radius8,
                            ),
                            border: Border.all(color: scheme.outlineVariant),
                          ),
                        ),
                        const SizedBox(width: OrionSpacing.space12),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                name,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: scheme.onSurface,
                                ),
                              ),
                              Text(
                                role,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                              Text(
                                _hex(color),
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontFamily: 'GeistMono',
                                  fontFamilyFallback: const <String>[
                                    'monospace',
                                  ],
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: OrionSpacing.space24),
        const _DocHeading('Code'),
        const SizedBox(height: OrionSpacing.space8),
        const OrionShowcaseCode(
          code: '''MaterialApp(
  theme: OrionTheme.light(accent: const Color(0xFF4F46E5)),
  darkTheme: OrionTheme.dark(accent: const Color(0xFF4F46E5)),
  home: const HomeScreen(),
);''',
        ),
      ],
    );
  }
}

class _StylingDocBody extends StatelessWidget {
  const _StylingDocBody({required this.onNavigate});

  final ValueChanged<OrionSiteRoute> onNavigate;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const _DocProse(
          'Every Orion component resolves its appearance through three '
          'deterministic layers. Only fields you explicitly set override the '
          'layer underneath — everything else falls through cleanly.',
        ),
        const SizedBox(height: OrionSpacing.space20),
        _LayerRow(
          step: '01',
          title: 'Built-in Presets',
          description:
              'Resolved against the ambient ColorScheme, TextTheme, and OrionThemeData (e.g. OrionButtonPresets.resolve).',
          scheme: scheme,
        ),
        const SizedBox(height: OrionSpacing.space8),
        _LayerRow(
          step: '02',
          title: 'App-Wide ThemeExtension',
          description:
              'Registered once via OrionTheme.apply(base, extensions: [OrionButtonTheme(...)]) for brand-wide defaults.',
          scheme: scheme,
        ),
        const SizedBox(height: OrionSpacing.space8),
        _LayerRow(
          step: '03',
          title: 'Per-Instance style:',
          description:
              'Passed directly on the widget (e.g. OrionButton(style: OrionButtonStyle.from(borderRadius: ...))) for surgical one-off tweaks.',
          scheme: scheme,
        ),
        const SizedBox(height: OrionSpacing.space24),
        const _DocHeading('Example'),
        const SizedBox(height: OrionSpacing.space8),
        const OrionShowcaseCode(
          code: '''// Layer 2: App-wide pill buttons
final ThemeData appTheme = OrionTheme.apply(
  OrionTheme.dark(),
  extensions: <ThemeExtension<dynamic>>[
    OrionButtonTheme(
      defaultStyle: OrionButtonStyle.from(
        borderRadius: BorderRadius.circular(OrionRadii.radiusPill),
      ),
    ),
  ],
);

// Layer 3: One-off destructive override on a single instance
OrionButton(
  label: 'Delete workspace',
  style: OrionButtonStyle.from(
    backgroundColor: OrionColors.destructiveFill(scheme),
    foregroundColor: OrionColors.onDestructiveFill(scheme),
  ),
  onPressed: _deleteWorkspace,
);''',
        ),
        const SizedBox(height: OrionSpacing.space20),
        OrionButton(
          label: 'Explore all 26 components',
          variant: OrionButtonVariant.bordered,
          size: OrionButtonSize.small,
          trailing: const Icon(Icons.arrow_forward_rounded, size: 15),
          onPressed: () => onNavigate(const OrionSiteRoute.componentsIndex()),
        ),
      ],
    );
  }
}

class _LayerRow extends StatelessWidget {
  const _LayerRow({
    required this.step,
    required this.title,
    required this.description,
    required this.scheme,
  });

  final String step;
  final String title;
  final String description;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(OrionSpacing.space16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(OrionRadii.radius12),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(OrionRadii.radius6),
            ),
            child: Text(
              step,
              style: TextStyle(
                fontSize: 11.5,
                fontFamily: 'GeistMono',
                fontFamilyFallback: const <String>['monospace'],
                fontWeight: FontWeight.w700,
                color: scheme.onSurface,
              ),
            ),
          ),
          const SizedBox(width: OrionSpacing.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.45,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PrincipleCard extends StatelessWidget {
  const _PrincipleCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(OrionSpacing.space16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(OrionRadii.radius12),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 18, color: scheme.primary),
          const SizedBox(height: OrionSpacing.space12),
          Text(
            title,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            body,
            style: TextStyle(
              fontSize: 13,
              height: 1.45,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _DocHeading extends StatelessWidget {
  const _DocHeading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.35,
        color: Theme.of(context).colorScheme.onSurface,
      ),
    );
  }
}

class _DocProse extends StatelessWidget {
  const _DocProse(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 14.5,
        height: 1.6,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

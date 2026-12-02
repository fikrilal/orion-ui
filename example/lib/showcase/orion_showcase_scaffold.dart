import 'package:flutter/material.dart';
import 'package:orion_ui/orion_ui.dart';

import 'package:orion_ui_example/showcase/orion_showcase_kit.dart';
import 'package:orion_ui_example/showcase/orion_showcase_screen.dart';
import 'package:orion_ui_example/site/orion_docs_pages.dart';
import 'package:orion_ui_example/site/orion_site_route.dart';

/// Viewport width threshold at which the showcase switches from mobile push
/// navigation to a persistent desktop sidebar + detail split.
const double kOrionShowcaseDesktopBreakpoint = 900.0;

/// Maximum reading width for component showcase pages so cards and controls
/// stay well-proportioned on desktop and ultrawide monitors.
const double kOrionShowcaseMaxContentWidth = 840.0;

/// Named brand accent swatch offered in the live playground theme switcher.
@immutable
class OrionAccentPreset {
  const OrionAccentPreset({required this.label, required this.color});

  final String label;

  /// Null selects Orion's default shadcn neutral palette.
  final Color? color;

  static const List<OrionAccentPreset> presets = <OrionAccentPreset>[
    OrionAccentPreset(label: 'Neutral', color: null),
    OrionAccentPreset(label: 'Indigo', color: Color(0xFF4F46E5)),
    OrionAccentPreset(label: 'Blue', color: Color(0xFF2563EB)),
    OrionAccentPreset(label: 'Emerald', color: Color(0xFF059669)),
    OrionAccentPreset(label: 'Rose', color: Color(0xFFE11D48)),
    OrionAccentPreset(label: 'Amber', color: Color(0xFFD97706)),
  ];
}

/// Font families bundled in the example site matching shadcn/ui v4.
const String kOrionShowcaseFontSans = 'Geist';
const String kOrionShowcaseFontMono = 'GeistMono';

/// Applies shadcn/ui v4 Geist typography and Skia/CanvasKit optical weight
/// compensation for light-on-dark vs. dark-on-light button labels.
///
/// On CanvasKit/FreeType, linear-light `SkMaskGamma` boosts anti-aliased edge
/// coverage for light ink on dark surfaces and compresses it for dark ink on
/// light surfaces. Using `Geist-Variable.ttf`'s continuous `wght` axis via
/// Layer-2 [OrionButtonTheme] keeps solid and bordered button labels optically
/// balanced in both Light and Dark themes (and across all brand accents)
/// without mutating `TextTheme.bodyMedium` (which would shadow child
/// `FontWeight` overrides).
ThemeData applyOrionShowcaseTypography(ThemeData base) {
  final ColorScheme scheme = base.colorScheme;
  TextStyle opticalButtonWeight(Color foreground) {
    final bool lightInk = foreground.computeLuminance() > 0.5;
    return TextStyle(
      fontVariations: <FontVariation>[
        FontVariation.weight(lightInk ? 440.0 : 510.0),
      ],
    );
  }

  final OrionButtonStyle filledStyle = OrionButtonStyle(
    textStyle: opticalButtonWeight(scheme.onPrimary),
  );
  final OrionButtonStyle quietStyle = OrionButtonStyle(
    textStyle: opticalButtonWeight(scheme.primary),
  );

  final ThemeData withFonts = base.copyWith(
    textTheme: base.textTheme.apply(fontFamily: kOrionShowcaseFontSans),
    primaryTextTheme: base.primaryTextTheme.apply(
      fontFamily: kOrionShowcaseFontSans,
    ),
  );

  return OrionTheme.apply(
    withFonts,
    extensions: <ThemeExtension<dynamic>>[
      OrionButtonTheme(
        variantStyles: <OrionButtonVariant, OrionButtonStyle>{
          OrionButtonVariant.solid: filledStyle,
          OrionButtonVariant.glow: filledStyle,
          OrionButtonVariant.bordered: quietStyle,
          OrionButtonVariant.flat: quietStyle,
        },
      ),
    ],
  );
}

/// Shared light/dark and brand-accent controller for the Orion playground.
class OrionShowcaseThemeController extends ChangeNotifier {
  OrionShowcaseThemeController({bool initialDark = false, Color? initialAccent})
    : _isDark = initialDark,
      _accent = initialAccent;

  bool _isDark;
  Color? _accent;

  bool get isDark => _isDark;
  Color? get accent => _accent;
  ThemeMode get themeMode => _isDark ? ThemeMode.dark : ThemeMode.light;

  ThemeData get lightTheme =>
      applyOrionShowcaseTypography(OrionTheme.light(accent: _accent));
  ThemeData get darkTheme =>
      applyOrionShowcaseTypography(OrionTheme.dark(accent: _accent));
  ThemeData get activeTheme => _isDark ? darkTheme : lightTheme;

  void setDark(bool value) {
    if (_isDark == value) {
      return;
    }
    _isDark = value;
    notifyListeners();
  }

  void toggleDark() => setDark(!_isDark);

  void setAccent(Color? accent) {
    if (_accent == accent) {
      return;
    }
    _accent = accent;
    notifyListeners();
  }
}

/// Ambient scope exposing [OrionShowcaseThemeController] and layout mode to
/// every showcase screen.
class OrionShowcaseThemeScope
    extends InheritedNotifier<OrionShowcaseThemeController> {
  const OrionShowcaseThemeScope({
    super.key,
    required OrionShowcaseThemeController controller,
    this.embeddedInDesktopSplit = false,
    this.activeRoute,
    this.activeEntry,
    this.onNavigate,
    required super.child,
  }) : super(notifier: controller);

  /// True when a showcase page renders inside the unified site shell (so
  /// `OrionThemedScaffold` renders the shadcn document header + Prev/Next
  /// footer instead of a nested Material `AppBar`).
  final bool embeddedInDesktopSplit;

  /// Active site route when hosted inside the unified site shell.
  final OrionSiteRoute? activeRoute;

  /// Active showcase entry metadata when hosted inside the unified site shell.
  final OrionShowcaseEntry? activeEntry;

  /// Route navigation callback when hosted inside the unified site shell.
  final ValueChanged<OrionSiteRoute>? onNavigate;

  static OrionShowcaseThemeScope? scopeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OrionShowcaseThemeScope>();

  static OrionShowcaseThemeController? maybeOf(BuildContext context) =>
      scopeOf(context)?.notifier;

  static bool isEmbeddedDesktop(BuildContext context) =>
      scopeOf(context)?.embeddedInDesktopSplit ?? false;

  @override
  bool updateShouldNotify(OrionShowcaseThemeScope oldWidget) =>
      super.updateShouldNotify(oldWidget) ||
      oldWidget.embeddedInDesktopSplit != embeddedInDesktopSplit ||
      oldWidget.activeRoute != activeRoute ||
      oldWidget.activeEntry != activeEntry;
}

/// Horizontal row of circular brand-accent swatches wired to
/// [OrionShowcaseThemeController].
class OrionShowcaseAccentSwatches extends StatelessWidget {
  const OrionShowcaseAccentSwatches({
    super.key,
    required this.controller,
    this.swatchSize = 20.0,
    this.spacing = 6.0,
  });

  final OrionShowcaseThemeController controller;
  final double swatchSize;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color neutralDot = isDark
        ? OrionColors.darkScheme.primary
        : OrionColors.lightScheme.primary;

    return Wrap(
      spacing: spacing,
      runSpacing: spacing,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        for (final OrionAccentPreset preset in OrionAccentPreset.presets)
          _AccentDot(
            preset: preset,
            fill: preset.color ?? neutralDot,
            selected: controller.accent == preset.color,
            ringColor: scheme.onSurface,
            surfaceColor: scheme.surface,
            size: swatchSize,
            onTap: () => controller.setAccent(preset.color),
          ),
      ],
    );
  }
}

class _AccentDot extends StatelessWidget {
  const _AccentDot({
    required this.preset,
    required this.fill,
    required this.selected,
    required this.ringColor,
    required this.surfaceColor,
    required this.size,
    required this.onTap,
  });

  final OrionAccentPreset preset;
  final Color fill;
  final bool selected;
  final Color ringColor;
  final Color surfaceColor;
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: '${preset.label} accent',
      child: Semantics(
        button: true,
        selected: selected,
        label: '${preset.label} accent',
        child: OrionPressable(
          key: ValueKey<String>(
            'showcase-accent-${preset.label.toLowerCase()}',
          ),
          onTap: onTap,
          pressedScale: 0.9,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: size + 6,
            height: size + 6,
            padding: const EdgeInsets.all(2.0),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? ringColor : Colors.transparent,
                width: 1.5,
              ),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: fill,
                shape: BoxShape.circle,
                border: Border.all(
                  color: ringColor.withValues(alpha: 0.14),
                  width: 1.0,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact AppBar trigger opening an [OrionPopover] to switch brand accents
/// without crowding narrow mobile headers.
class OrionShowcaseAccentButton extends StatefulWidget {
  const OrionShowcaseAccentButton({super.key, required this.controller});

  final OrionShowcaseThemeController controller;

  @override
  State<OrionShowcaseAccentButton> createState() =>
      _OrionShowcaseAccentButtonState();
}

class _OrionShowcaseAccentButtonState extends State<OrionShowcaseAccentButton> {
  final OrionPopoverController _popoverController = OrionPopoverController();

  @override
  void dispose() {
    _popoverController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color neutralDot = isDark
        ? OrionColors.darkScheme.primary
        : OrionColors.lightScheme.primary;
    final Color activeColor = widget.controller.accent ?? neutralDot;

    return OrionPopover(
      controller: _popoverController,
      placement: OrionPopoverPlacement.bottomEnd,
      style: OrionPopoverStyle.from(
        padding: const EdgeInsets.all(OrionSpacing.space12),
      ),
      content: SizedBox(
        width: 196,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(
                left: OrionSpacing.space4,
                bottom: OrionSpacing.space8,
              ),
              child: Text(
                'BRAND ACCENT',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
            for (final OrionAccentPreset preset in OrionAccentPreset.presets)
              _AccentPopoverRow(
                preset: preset,
                fill: preset.color ?? neutralDot,
                selected: widget.controller.accent == preset.color,
                onTap: () {
                  widget.controller.setAccent(preset.color);
                  _popoverController.hide();
                },
              ),
          ],
        ),
      ),
      triggerBuilder:
          (BuildContext context, OrionPopoverController controller) => Tooltip(
            message: 'Brand accent',
            child: Semantics(
              button: true,
              label: 'Brand accent',
              child: OrionPressable(
                key: const ValueKey<String>('showcase-accent-button'),
                onTap: controller.toggle,
                pressedScale: 0.92,
                child: Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: scheme.surfaceContainerHigh,
                    border: Border.all(color: scheme.outline),
                  ),
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: activeColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
          ),
    );
  }
}

class _AccentPopoverRow extends StatelessWidget {
  const _AccentPopoverRow({
    required this.preset,
    required this.fill,
    required this.selected,
    required this.onTap,
  });

  final OrionAccentPreset preset;
  final Color fill;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return OrionPressable(
      key: ValueKey<String>(
        'showcase-accent-opt-${preset.label.toLowerCase()}',
      ),
      onTap: onTap,
      pressedScale: 0.98,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: OrionSpacing.space8,
          vertical: OrionSpacing.space8,
        ),
        decoration: BoxDecoration(
          color: selected ? scheme.surfaceContainerHighest : Colors.transparent,
          borderRadius: BorderRadius.circular(OrionRadii.radius8),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
            ),
            const SizedBox(width: OrionSpacing.space12),
            Expanded(
              child: Text(
                preset.label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: scheme.onSurface,
                ),
              ),
            ),
            if (selected)
              Icon(Icons.check_rounded, size: 16, color: scheme.primary),
          ],
        ),
      ),
    );
  }
}

/// Orion canvas shared by all 26 component showcases.
///
/// When hosted inside [OrionShowcaseThemeScope], the AppBar controls stay
/// synchronized with the global light/dark mode and brand accent, and desktop
/// split mode hides the redundant back button. When mounted standalone (e.g.
/// in isolated widget tests), it falls back to local light/dark state.
class OrionThemedScaffold extends StatefulWidget {
  const OrionThemedScaffold({
    super.key,
    required this.title,
    this.description,
    required this.builder,
  });

  final String title;

  /// Editorial lead copy rendered beneath the H1 in the unified site shell.
  /// Falls back to the active [OrionShowcaseEntry.subtitle] when omitted.
  final String? description;
  final WidgetBuilder builder;

  @override
  State<OrionThemedScaffold> createState() => _OrionThemedScaffoldState();
}

class _OrionThemedScaffoldState extends State<OrionThemedScaffold> {
  bool _localDark = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _localDark = Theme.of(context).brightness == Brightness.dark;
      _initialized = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final OrionShowcaseThemeScope? scope = OrionShowcaseThemeScope.scopeOf(
      context,
    );
    final OrionShowcaseThemeController? shared = scope?.notifier;
    final bool embeddedInSite = scope?.embeddedInDesktopSplit ?? false;
    final bool isDark = shared?.isDark ?? _localDark;

    Widget buildScaffold(BuildContext innerContext) {
      final double width = MediaQuery.sizeOf(innerContext).width;
      final bool roomy = width >= 700.0;

      if (embeddedInSite) {
        final OrionShowcaseEntry? activeEntry = scope?.activeEntry;
        final OrionSiteRoute? activeRoute = scope?.activeRoute;
        final ValueChanged<OrionSiteRoute>? onNavigate = scope?.onNavigate;
        final String cleanTitle =
            activeEntry?.title ??
            widget.title.replaceFirst(RegExp(r'^Orion\s+'), '');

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
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (activeRoute != null && onNavigate != null) ...<Widget>[
                      OrionDocPageHeader(
                        sectionLabel: 'Components',
                        onSectionTap: () =>
                            onNavigate(const OrionSiteRoute.componentsIndex()),
                        categoryLabel: activeEntry?.category.label,
                        title: cleanTitle,
                        description:
                            widget.description ?? activeEntry?.subtitle,
                        currentRoute: activeRoute,
                        onNavigate: onNavigate,
                      ),
                      const SizedBox(height: OrionSpacing.space24),
                    ],
                    widget.builder(innerContext),
                    if (activeRoute != null && onNavigate != null)
                      OrionDocPrevNextFooter(
                        currentRoute: activeRoute,
                        onNavigate: onNavigate,
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      }

      return Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: true,
          title: Text(widget.title),
          actions: <Widget>[
            if (shared != null) ...<Widget>[
              OrionShowcaseAccentButton(controller: shared),
              const SizedBox(width: OrionSpacing.space8),
            ],
            Icon(
              isDark ? Icons.dark_mode : Icons.light_mode,
              size: OrionSizing.iconSmall,
            ),
            const SizedBox(width: OrionSpacing.space4),
            OrionSwitch(
              key: const ValueKey<String>('showcase-theme-toggle'),
              size: OrionSwitchSize.small,
              value: isDark,
              semanticLabel: 'Toggle dark theme',
              onChanged: (bool value) {
                if (shared != null) {
                  shared.setDark(value);
                } else {
                  setState(() => _localDark = value);
                }
              },
            ),
            const SizedBox(width: OrionSpacing.space12),
          ],
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: roomy ? OrionSpacing.space32 : OrionSpacing.space16,
            vertical: roomy ? OrionSpacing.space24 : OrionSpacing.space16,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: kOrionShowcaseMaxContentWidth,
              ),
              child: SizedBox(
                width: double.infinity,
                child: widget.builder(innerContext),
              ),
            ),
          ),
        ),
      );
    }

    if (shared != null) {
      return Builder(builder: buildScaffold);
    }

    return Theme(
      data: applyOrionShowcaseTypography(
        _localDark ? OrionTheme.dark() : OrionTheme.light(),
      ),
      child: Builder(builder: buildScaffold),
    );
  }
}

/// A titled block of a showcase page.
class OrionShowcaseSection extends StatelessWidget {
  const OrionShowcaseSection({
    super.key,
    required this.title,
    this.subtitle,
    this.card = false,
    this.code,
    this.centerPreview = false,
    this.stagePadding,
    required this.child,
  });

  final String title;
  final String? subtitle;
  final bool card;

  /// When provided, wraps [child] in a clean `Preview | Code`
  /// [OrionShowcasePanel] instead of a static card.
  final String? code;

  /// Controls stage alignment when [code] is provided.
  final bool centerPreview;

  /// Optional custom padding inside the preview stage when [code] is provided.
  final EdgeInsetsGeometry? stagePadding;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    final Widget header = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.35,
            color: scheme.onSurface,
          ),
        ),
        if (subtitle != null) ...<Widget>[
          const SizedBox(height: 4),
          Text(
            subtitle!,
            style: TextStyle(
              fontSize: 13.5,
              color: scheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
        ],
      ],
    );

    final Widget body;
    if (code != null) {
      body = OrionShowcasePanel(
        preview: child,
        code: code!,
        centerPreview: centerPreview,
        minStageHeight: 0,
        stagePadding:
            stagePadding ?? const EdgeInsets.all(OrionSpacing.space20),
      );
    } else if (card) {
      body = Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(OrionRadii.radius12),
          border: Border.all(color: scheme.outlineVariant, width: 1),
        ),
        padding: const EdgeInsets.all(OrionSpacing.space20),
        child: child,
      );
    } else {
      body = child;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        header,
        const SizedBox(height: OrionSpacing.space12),
        body,
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:orion_ui/orion_ui.dart';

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

  ThemeData get lightTheme => OrionTheme.light(accent: _accent);
  ThemeData get darkTheme => OrionTheme.dark(accent: _accent);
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
    required super.child,
  }) : super(notifier: controller);

  /// True when a showcase page renders inside the desktop split detail pane
  /// (so `OrionThemedScaffold` omits a redundant back button).
  final bool embeddedInDesktopSplit;

  static OrionShowcaseThemeController? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<OrionShowcaseThemeScope>()
      ?.notifier;

  static bool isEmbeddedDesktop(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<OrionShowcaseThemeScope>()
          ?.embeddedInDesktopSplit ??
      false;

  @override
  bool updateShouldNotify(OrionShowcaseThemeScope oldWidget) =>
      super.updateShouldNotify(oldWidget) ||
      oldWidget.embeddedInDesktopSplit != embeddedInDesktopSplit;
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
                    border: Border.all(
                      color: scheme.outlineVariant.withValues(alpha: 0.45),
                    ),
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
    required this.builder,
  });

  final String title;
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
    final OrionShowcaseThemeController? shared =
        OrionShowcaseThemeScope.maybeOf(context);
    final bool embeddedDesktop = OrionShowcaseThemeScope.isEmbeddedDesktop(
      context,
    );
    final bool isDark = shared?.isDark ?? _localDark;

    Widget buildScaffold(BuildContext innerContext) {
      final double width = MediaQuery.sizeOf(innerContext).width;
      final bool roomy = width >= 700.0;
      return Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: !embeddedDesktop,
          title: Text(widget.title),
          actions: <Widget>[
            if (shared != null && !embeddedDesktop) ...<Widget>[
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
      data: _localDark ? OrionTheme.dark() : OrionTheme.light(),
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
    required this.child,
  });

  final String title;
  final String? subtitle;
  final bool card;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;

    final Widget header = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
          ),
        ),
        if (subtitle != null) ...<Widget>[
          const SizedBox(height: 3),
          Text(
            subtitle!,
            style: TextStyle(
              fontSize: 12.5,
              color: scheme.onSurfaceVariant,
              height: 1.3,
            ),
          ),
        ],
      ],
    );

    if (!card) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(bottom: OrionSpacing.space12),
            child: header,
          ),
          child,
        ],
      );
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDark ? scheme.surfaceContainerLow : scheme.surface,
        borderRadius: BorderRadius.circular(OrionRadii.radius12),
        border: Border.all(
          color: isDark
              ? scheme.outlineVariant.withValues(alpha: 0.15)
              : scheme.outlineVariant.withValues(alpha: 0.30),
          width: 1,
        ),
      ),
      padding: const EdgeInsets.all(OrionSpacing.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          header,
          const SizedBox(height: OrionSpacing.space16),
          child,
        ],
      ),
    );
  }
}

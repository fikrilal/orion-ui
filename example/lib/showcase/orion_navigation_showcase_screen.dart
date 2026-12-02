import 'package:flutter/material.dart';
import 'package:orion_ui_example/showcase/orion_showcase_kit.dart';
import 'package:orion_ui_example/showcase/orion_showcase_scaffold.dart';
import 'package:orion_ui/orion_ui.dart';

/// Playground for [OrionNavigationBar].
///
/// The hero Playground hosts the skin selector plus shared Visible and Disabled
/// flags that drive every specimen below: destination badges, 5-tab expanding
/// layout with disabled items, live PageView drag tracking with frosted glass,
/// and docked full-width chrome.
class OrionNavigationShowcaseScreen extends StatefulWidget {
  const OrionNavigationShowcaseScreen({super.key});

  @override
  State<OrionNavigationShowcaseScreen> createState() =>
      _OrionNavigationShowcaseScreenState();
}

/// The instance-level skins the customization section demonstrates.
enum _BarSkin { standard, frosted, filled, docked, dense, icons, expanding }

class _OrionNavigationShowcaseScreenState
    extends State<OrionNavigationShowcaseScreen>
    with TickerProviderStateMixin {
  static const List<OrionNavigationDestination> _destinations =
      <OrionNavigationDestination>[
        OrionNavigationDestination(
          icon: Icon(Icons.chat_bubble_outline),
          selectedIcon: Icon(Icons.chat_bubble),
          label: 'Chats',
          badgeCount: 12,
          semanticLabel: 'Chats, 12 unread',
        ),
        OrionNavigationDestination(
          icon: Icon(Icons.people_outline),
          selectedIcon: Icon(Icons.people),
          label: 'Contacts',
          badgeDot: true,
        ),
        OrionNavigationDestination(
          icon: Icon(Icons.settings_outlined),
          selectedIcon: Icon(Icons.settings),
          label: 'Settings',
        ),
      ];

  static const List<OrionNavigationDestination> _fiveDestinations =
      <OrionNavigationDestination>[
        OrionNavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: 'Home',
        ),
        OrionNavigationDestination(
          icon: Icon(Icons.search_outlined),
          selectedIcon: Icon(Icons.search),
          label: 'Search',
        ),
        OrionNavigationDestination(
          icon: Icon(Icons.inbox_outlined),
          selectedIcon: Icon(Icons.inbox),
          label: 'Inbox',
          badgeCount: 128,
        ),
        OrionNavigationDestination(
          icon: Icon(Icons.lock_outline),
          selectedIcon: Icon(Icons.lock),
          label: 'Pro',
          enabled: false,
        ),
        OrionNavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: 'Profile',
          badgeDot: true,
        ),
      ];

  final PageController _pages = PageController();
  late final AnimationController _jump;

  @override
  void initState() {
    super.initState();
    _jump = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
  }

  // Flags: shared by every sample on the page.
  bool _visible = true;
  bool _disabled = false;

  // Customization: the focused skin choice.
  _BarSkin _skin = _BarSkin.standard;

  // 5-tab sample selection.
  int _fiveIndex = 0;

  // Live sample: the bar follows the pager's selection and drag.
  int _index = 0;
  int? _jumpFrom;
  int _jumpTo = 0;
  double? _drag;
  bool _userDrag = false;

  @override
  void dispose() {
    _jump.dispose();
    _pages.dispose();
    super.dispose();
  }

  void _onScroll(ScrollNotification notification) {
    if (notification is ScrollStartNotification &&
        notification.dragDetails != null) {
      _userDrag = true;
    }
    if (notification is ScrollEndNotification) {
      setState(() {
        _drag = null;
        _userDrag = false;
      });
      return;
    }
    if (!_userDrag || notification is! ScrollUpdateNotification) {
      return;
    }
    final double? page = _pages.page;
    if (page == null) {
      return;
    }
    setState(() => _drag = page);
  }

  void _goTo(int index) {
    final int from = _index;
    setState(() {
      _index = index;
      _drag = null;
      _userDrag = false;
    });
    if ((index - from).abs() > 1) {
      if (!_pages.hasClients) {
        return;
      }
      setState(() {
        _jumpFrom = from;
        _jumpTo = index;
      });
      _jump.forward(from: 0).whenComplete(() {
        if (!mounted) {
          return;
        }
        if (_pages.hasClients) {
          _pages.jumpToPage(index);
        }
        setState(() => _jumpFrom = null);
      });
      return;
    }
    if (_pages.hasClients) {
      _pages.animateToPage(
        index,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  OrionNavigationBarVariant get _skinVariant => _skin == _BarSkin.docked
      ? OrionNavigationBarVariant.docked
      : OrionNavigationBarVariant.floating;

  OrionNavigationBarStyle? _skinStyle(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return switch (_skin) {
      _BarSkin.standard => null,
      _BarSkin.frosted => OrionNavigationBarStyle.from(frosted: true),
      _BarSkin.filled => OrionNavigationBarStyle(
        selectionColor: WidgetStateProperty.resolveWith<Color?>(
          (Set<WidgetState> states) => states.contains(WidgetState.disabled)
              ? scheme.onSurface.withValues(alpha: 0.04)
              : scheme.primary,
        ),
        destinationColor: WidgetStateProperty.resolveWith<Color?>((
          Set<WidgetState> states,
        ) {
          if (states.contains(WidgetState.disabled)) {
            return scheme.onSurface.withValues(alpha: 0.38);
          }
          return states.contains(WidgetState.selected)
              ? scheme.onPrimary
              : scheme.onSurfaceVariant;
        }),
        badge: OrionNavigationBadgeStyle(
          fill: WidgetStateProperty.resolveWith<Color?>(
            (Set<WidgetState> states) => states.contains(WidgetState.selected)
                ? scheme.onPrimary
                : scheme.primary,
          ),
          ink: WidgetStateProperty.resolveWith<Color?>(
            (Set<WidgetState> states) => states.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.onPrimary,
          ),
        ),
      ),
      _BarSkin.docked => null,
      _BarSkin.dense => OrionNavigationBarStyle.from(
        maxWidth: 280,
        minHeight: 52,
        iconSize: 18,
      ),
      _BarSkin.icons => OrionNavigationBarStyle.from(
        labelMode: OrionNavigationLabelMode.none,
      ),
      _BarSkin.expanding => OrionNavigationBarStyle.from(
        labelMode: OrionNavigationLabelMode.selected,
      ),
    };
  }

  String _skinLabel(_BarSkin skin) => switch (skin) {
    _BarSkin.standard => 'Standard',
    _BarSkin.frosted => 'Frosted',
    _BarSkin.filled => 'Filled',
    _BarSkin.docked => 'Docked',
    _BarSkin.dense => 'Dense',
    _BarSkin.icons => 'Icons',
    _BarSkin.expanding => 'Expanding',
  };

  /// One bar under the shared flags.
  OrionNavigationBar _sampleBar({
    OrionNavigationBarStyle? style,
    OrionNavigationBarVariant variant = OrionNavigationBarVariant.floating,
    bool? useSafeArea,
  }) {
    return OrionNavigationBar(
      destinations: _destinations,
      selectedIndex: _index,
      dragPosition: _drag,
      visible: _visible,
      variant: variant,
      useSafeArea: useSafeArea,
      style: style,
      onChanged: _disabled ? null : _goTo,
    );
  }

  /// The exact call the current controls produce.
  String get _snippet {
    final List<String> lines = <String>[
      'OrionNavigationBar(',
      '  destinations: _destinations,',
      '  selectedIndex: $_index, // ${_destinations[_index].label}',
    ];
    if (_skin == _BarSkin.docked) {
      lines.add('  variant: OrionNavigationBarVariant.docked,');
      lines.add('  useSafeArea: false,');
    } else if (_skin == _BarSkin.frosted) {
      lines.add('  style: OrionNavigationBarStyle.from(frosted: true),');
    } else if (_skin == _BarSkin.filled) {
      lines.addAll(<String>[
        '  style: OrionNavigationBarStyle(',
        '    selectionColor: WidgetStatePropertyAll(scheme.primary),',
        '    destinationColor: WidgetStateProperty.resolveWith(',
        '      (states) => states.contains(WidgetState.selected)',
        '          ? scheme.onPrimary',
        '          : scheme.onSurfaceVariant,',
        '    ),',
        '  ),',
      ]);
    } else if (_skin == _BarSkin.icons) {
      lines.add(
        '  style: OrionNavigationBarStyle.from(labelMode: OrionNavigationLabelMode.none),',
      );
    } else if (_skin == _BarSkin.expanding) {
      lines.add(
        '  style: OrionNavigationBarStyle.from(labelMode: OrionNavigationLabelMode.selected),',
      );
    } else if (_skin == _BarSkin.dense) {
      lines.add(
        '  style: OrionNavigationBarStyle.from(maxWidth: 280, minHeight: 52, iconSize: 18),',
      );
    }
    if (!_visible) {
      lines.add('  visible: false,');
    }
    if (_disabled) {
      lines.add('  onChanged: null, // disabled');
    } else {
      lines.add('  onChanged: (index) => setState(() => _selected = index),');
    }
    lines.add(');');
    return lines.join('\n');
  }

  Widget _page(BuildContext context, int index) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return ColoredBox(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          OrionSpacing.space24,
          OrionSpacing.space24,
          OrionSpacing.space24,
          96,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            IconTheme.merge(
              data: IconThemeData(
                size: OrionSizing.iconLarge,
                color: scheme.onSurfaceVariant,
              ),
              child:
                  _destinations[index].selectedIcon ??
                  _destinations[index].icon,
            ),
            const SizedBox(height: OrionSpacing.space12),
            Text(
              _destinations[index].label,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: OrionSpacing.space16),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  for (var row = 0; row < 3; row++)
                    Container(
                      margin: const EdgeInsets.only(top: OrionSpacing.space8),
                      height: 44,
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(
                          OrionRadii.radius12,
                        ),
                        border: Border.all(color: scheme.outlineVariant),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return OrionThemedScaffold(
      title: 'Orion Navigation',
      description:
          'Floating or docked navigation bar with sliding pill, selectedIcon cross-fade, count/dot badges, frosted glass, and pager drag tracking.',
      builder: (BuildContext context) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Hero Playground
            OrionShowcaseSection(
              title: 'Playground',
              subtitle:
                  'Switch floating, docked, frosted, filled, and label modes with shared visibility and disabled flags',
              child: OrionShowcasePanel(
                key: const ValueKey<String>('showcase-panel-playground'),
                centerPreview: false,
                minStageHeight: 0,
                stagePadding: const EdgeInsets.symmetric(
                  horizontal: OrionSpacing.space16,
                  vertical: OrionSpacing.space24,
                ),
                preview: _sampleBar(
                  variant: _skinVariant,
                  useSafeArea: false,
                  style: _skinStyle(context),
                ),
                caption:
                    'Active destination: ${_destinations[_index].label} — Visible and Disabled flags apply to every specimen below.',
                controls: OrionShowcaseControls(
                  children: <Widget>[
                    OrionShowcaseChoice<_BarSkin>(
                      label: 'Skin',
                      values: _BarSkin.values,
                      selected: _skin,
                      labelOf: _skinLabel,
                      onChanged: (_BarSkin value) =>
                          setState(() => _skin = value),
                    ),
                    OrionShowcaseFlagBar(
                      children: <Widget>[
                        OrionShowcaseToggle(
                          label: 'Visible',
                          value: _visible,
                          onChanged: (bool value) =>
                              setState(() => _visible = value),
                        ),
                        OrionShowcaseToggle(
                          label: 'Disabled',
                          value: _disabled,
                          onChanged: (bool value) =>
                              setState(() => _disabled = value),
                        ),
                      ],
                    ),
                  ],
                ),
                code: _snippet,
              ),
            ),
            const SizedBox(height: OrionSpacing.space24),

            // Destinations
            OrionShowcaseSection(
              title: 'Destinations',
              subtitle:
                  'Floating capsule with selectedIcon cross-fade, tabular badgeCount, and compact badgeDot',
              card: true,
              child: _sampleBar(),
            ),
            const SizedBox(height: OrionSpacing.space24),

            // 5-Tab Expanding + Disabled Item
            OrionShowcaseSection(
              title: '5 Destinations & Disabled Tab',
              subtitle:
                  'Adaptive expanding layout with 99+ cap, status dot, and per-destination enabled: false',
              code: '''OrionNavigationBar(
  destinations: const [
    OrionNavigationDestination(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home),
      label: 'Home',
    ),
    OrionNavigationDestination(
      icon: Icon(Icons.inbox_outlined),
      selectedIcon: Icon(Icons.inbox),
      label: 'Inbox',
      badgeCount: 128, // renders 99+
    ),
    OrionNavigationDestination(
      icon: Icon(Icons.lock_outline),
      label: 'Pro',
      enabled: false,
    ),
    OrionNavigationDestination(
      icon: Icon(Icons.person_outline),
      label: 'Profile',
      badgeDot: true,
    ),
  ],
  selectedIndex: _selected,
  style: OrionNavigationBarStyle.from(
    labelMode: OrionNavigationLabelMode.selected,
  ),
  onChanged: (index) => setState(() => _selected = index),
)''',
              child: OrionNavigationBar(
                destinations: _fiveDestinations,
                selectedIndex: _fiveIndex,
                visible: _visible,
                style: OrionNavigationBarStyle.from(
                  labelMode: OrionNavigationLabelMode.selected,
                ),
                onChanged: _disabled
                    ? null
                    : (int index) => setState(() => _fiveIndex = index),
              ),
            ),
            const SizedBox(height: OrionSpacing.space24),

            // Page change & Frosted glass
            OrionShowcaseSection(
              title: 'Page Change & Frosted Glass',
              subtitle:
                  'Live PageView tracking fractional dragPosition with translucent BackdropFilter capsule',
              stagePadding: const EdgeInsets.all(OrionSpacing.space12),
              code: '''Stack(
  children: [
    NotificationListener<ScrollNotification>(
      onNotification: _handleScroll,
      child: PageView(
        controller: _pageController,
        onPageChanged: (index) => setState(() => _index = index),
        children: pages,
      ),
    ),
    Align(
      alignment: Alignment.bottomCenter,
      child: OrionNavigationBar(
        destinations: _destinations,
        selectedIndex: _index,
        dragPosition: _dragPosition,
        style: OrionNavigationBarStyle.from(frosted: true),
        onChanged: _goTo,
      ),
    ),
  ],
)''',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(OrionRadii.radius8),
                child: SizedBox(
                  height: 380,
                  child: LayoutBuilder(
                    builder:
                        (BuildContext context, BoxConstraints constraints) {
                          final double width = constraints.maxWidth;
                          return Stack(
                            children: <Widget>[
                              NotificationListener<ScrollNotification>(
                                onNotification:
                                    (ScrollNotification notification) {
                                      _onScroll(notification);
                                      return false;
                                    },
                                child: PageView(
                                  controller: _pages,
                                  onPageChanged: (int index) =>
                                      setState(() => _index = index),
                                  children: <Widget>[
                                    for (
                                      var i = 0;
                                      i < _destinations.length;
                                      i++
                                    )
                                      _page(context, i),
                                  ],
                                ),
                              ),
                              if (_jumpFrom != null)
                                Positioned.fill(
                                  child: AnimatedBuilder(
                                    animation: _jump,
                                    builder:
                                        (BuildContext context, Widget? child) {
                                          final double t = Curves.easeInOutCubic
                                              .transform(_jump.value);
                                          final double direction =
                                              _jumpTo > _jumpFrom! ? 1 : -1;
                                          return ClipRect(
                                            child: Stack(
                                              fit: StackFit.expand,
                                              children: <Widget>[
                                                Transform.translate(
                                                  offset: Offset(
                                                    -width * t * direction,
                                                    0,
                                                  ),
                                                  child: _page(
                                                    context,
                                                    _jumpFrom!,
                                                  ),
                                                ),
                                                Transform.translate(
                                                  offset: Offset(
                                                    width * (1 - t) * direction,
                                                    0,
                                                  ),
                                                  child: _page(
                                                    context,
                                                    _jumpTo,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                  ),
                                ),
                              Align(
                                alignment: Alignment.bottomCenter,
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    OrionSpacing.space24,
                                    0,
                                    OrionSpacing.space24,
                                    OrionSpacing.space16,
                                  ),
                                  child: _sampleBar(
                                    style: OrionNavigationBarStyle.from(
                                      frosted: true,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                  ),
                ),
              ),
            ),
            const SizedBox(height: OrionSpacing.space24),

            // Docked Variant
            OrionShowcaseSection(
              title: 'Docked Variant',
              subtitle:
                  'Full-width edge-to-edge navigation bar anchored flush to the bottom chrome',
              code: '''OrionNavigationBar(
  destinations: _destinations,
  selectedIndex: _selected,
  variant: OrionNavigationBarVariant.docked,
  useSafeArea: false,
  onChanged: (index) => setState(() => _selected = index),
)''',
              child: _sampleBar(
                variant: OrionNavigationBarVariant.docked,
                useSafeArea: false,
              ),
            ),
          ],
        );
      },
    );
  }
}

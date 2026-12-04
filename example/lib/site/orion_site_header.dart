import 'package:flutter/material.dart';
import 'package:orion_ui/orion_ui.dart';

import 'package:orion_ui_example/showcase/orion_showcase_scaffold.dart';
import 'package:orion_ui_example/showcase/orion_showcase_screen.dart';
import 'package:orion_ui_example/site/orion_site_route.dart';

/// Maximum outer width matching shadcn/ui v4's container rail.
const double kOrionSiteMaxWidth = 1440.0;

/// Sticky top header bar height (`h-14`).
const double kOrionSiteHeaderHeight = 56.0;

/// Sticky shadcn/ui v4-style top site header shared across Home, Docs,
/// Components, and Examples routes.
class OrionSiteHeader extends StatelessWidget {
  const OrionSiteHeader({
    super.key,
    required this.route,
    required this.themeController,
    required this.onNavigate,
    required this.onOpenSearch,
    this.onOpenMobileNav,
  });

  final OrionSiteRoute route;
  final OrionShowcaseThemeController themeController;
  final ValueChanged<OrionSiteRoute> onNavigate;
  final VoidCallback onOpenSearch;
  final VoidCallback? onOpenMobileNav;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;
    final double width = MediaQuery.sizeOf(context).width;
    final bool compact = width < 860.0;
    final bool desktop = width >= kOrionShowcaseDesktopBreakpoint;

    return Material(
      color: scheme.surface,
      child: Container(
        height: kOrionSiteHeaderHeight,
        decoration: route.isHome
            ? null
            : BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: scheme.outlineVariant),
                ),
              ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: kOrionSiteMaxWidth),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: desktop
                    ? OrionSpacing.space24
                    : OrionSpacing.space16,
              ),
              child: Row(
                children: <Widget>[
                  if (!desktop && onOpenMobileNav != null) ...<Widget>[
                    _HeaderIconButton(
                      key: const ValueKey<String>('site-mobile-menu'),
                      tooltip: 'Navigation menu',
                      icon: Icons.menu_rounded,
                      onTap: onOpenMobileNav!,
                    ),
                    const SizedBox(width: OrionSpacing.space8),
                  ],

                  Expanded(
                    child: Row(
                      children: <Widget>[
                        // Brand mark → Home
                        Flexible(
                          child: OrionPressable(
                            key: const ValueKey<String>('site-brand-home'),
                            onTap: () =>
                                onNavigate(const OrionSiteRoute.home()),
                            pressedScale: 0.97,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Container(
                                  width: 24,
                                  height: 24,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: scheme.primary,
                                    borderRadius: BorderRadius.circular(
                                      OrionRadii.radius6,
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.auto_awesome_rounded,
                                    size: 14,
                                    color: scheme.onPrimary,
                                  ),
                                ),
                                const SizedBox(width: OrionSpacing.space8),
                                Flexible(
                                  child: Text(
                                    'orion/ui',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -0.4,
                                      color: scheme.onSurface,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (!compact) ...<Widget>[
                          const SizedBox(width: OrionSpacing.space20),
                          _NavLink(
                            key: const ValueKey<String>('site-nav-docs'),
                            label: 'Docs',
                            active: route.isDocs,
                            onTap: () =>
                                onNavigate(const OrionSiteRoute.docs()),
                          ),
                          const SizedBox(width: OrionSpacing.space4),
                          _NavLink(
                            key: const ValueKey<String>('site-nav-components'),
                            label: 'Components',
                            active:
                                route.section == OrionSiteSection.components,
                            onTap: () => onNavigate(
                              const OrionSiteRoute.componentsIndex(),
                            ),
                          ),
                          // Hidden from site navigation while real-world examples are refined.
                          // const SizedBox(width: OrionSpacing.space4),
                          // _NavLink(
                          //   key: const ValueKey<String>('site-nav-examples'),
                          //   label: 'Examples',
                          //   active: route.isExamples,
                          //   onTap: () =>
                          //       onNavigate(const OrionSiteRoute.examples()),
                          // ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(width: OrionSpacing.space8),

                  // Quick Search trigger (Command Palette)
                  if (!compact)
                    _SearchTriggerPill(
                      key: const ValueKey<String>('site-search-trigger'),
                      onTap: onOpenSearch,
                    )
                  else
                    _HeaderIconButton(
                      key: const ValueKey<String>('site-search-trigger'),
                      tooltip: 'Search docs & components',
                      icon: Icons.search_rounded,
                      onTap: onOpenSearch,
                    ),

                  if (!compact) ...<Widget>[
                    const SizedBox(width: OrionSpacing.space8),
                    _HeaderVerticalRule(color: scheme.outlineVariant),
                    const SizedBox(width: OrionSpacing.space8),
                  ] else
                    const SizedBox(width: OrionSpacing.space8),

                  // Brand Accent Popover
                  OrionShowcaseAccentButton(controller: themeController),

                  if (!compact) ...<Widget>[
                    const SizedBox(width: OrionSpacing.space8),
                    _HeaderVerticalRule(color: scheme.outlineVariant),
                    const SizedBox(width: OrionSpacing.space8),
                  ] else
                    const SizedBox(width: OrionSpacing.space8),

                  // Light / Dark mode switcher
                  _HeaderIconButton(
                    key: const ValueKey<String>('site-theme-toggle'),
                    tooltip: isDark
                        ? 'Switch to light theme'
                        : 'Switch to dark theme',
                    icon: isDark
                        ? Icons.light_mode_outlined
                        : Icons.dark_mode_outlined,
                    onTap: themeController.toggleDark,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeaderVerticalRule extends StatelessWidget {
  const _HeaderVerticalRule({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(height: 16, width: 1, child: ColoredBox(color: color));
  }
}

class _NavLink extends StatefulWidget {
  const _NavLink({
    super.key,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  State<_NavLink> createState() => _NavLinkState();
}

class _NavLinkState extends State<_NavLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: OrionPressable(
        onTap: widget.onTap,
        pressedScale: 0.97,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: _hovered
                ? scheme.onSurface.withValues(alpha: 0.05)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(OrionRadii.radius8),
          ),
          child: Text(
            widget.label,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: widget.active ? FontWeight.w600 : FontWeight.w500,
              color: widget.active || _hovered
                  ? scheme.onSurface
                  : scheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchTriggerPill extends StatefulWidget {
  const _SearchTriggerPill({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  State<_SearchTriggerPill> createState() => _SearchTriggerPillState();
}

class _SearchTriggerPillState extends State<_SearchTriggerPill> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isDark = scheme.brightness == Brightness.dark;
    final Color bg = isDark
        ? OrionColors.darkInputFill(scheme, factor: _hovered ? 0.50 : 0.30)
        : (_hovered ? scheme.surfaceContainerHigh : scheme.surfaceContainerLow);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Semantics(
        button: true,
        label: 'Search documentation and components',
        child: OrionPressable(
          onTap: widget.onTap,
          pressedScale: 0.98,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            height: 32,
            width: 224,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(OrionRadii.radius8),
              border: Border.all(color: scheme.outline),
            ),
            child: Row(
              children: <Widget>[
                Icon(
                  Icons.search_rounded,
                  size: 15,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Search docs...',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.surface,
                    borderRadius: BorderRadius.circular(OrionRadii.radius4),
                    border: Border.all(color: scheme.outlineVariant),
                  ),
                  child: Text(
                    '⌘K',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurfaceVariant,
                      height: 1.0,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeaderIconButton extends StatefulWidget {
  const _HeaderIconButton({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;

  @override
  State<_HeaderIconButton> createState() => _HeaderIconButtonState();
}

class _HeaderIconButtonState extends State<_HeaderIconButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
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
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _hovered
                    ? scheme.onSurface.withValues(alpha: 0.06)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(OrionRadii.radius8),
              ),
              child: Icon(widget.icon, size: 18, color: scheme.onSurface),
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens the Quick Search command palette modal (`Ctrl+K` / `Cmd+K`) built with
/// [OrionDialog] and [OrionTextField].
Future<void> showOrionSiteSearchDialog(
  BuildContext context, {
  required ValueChanged<OrionSiteRoute> onNavigate,
}) {
  return showOrionDialog<void>(
    context: context,
    builder: (BuildContext dialogContext) => _OrionSiteSearchDialog(
      onSelect: (OrionSiteRoute target) {
        OrionDialog.dismissOf<void>(dialogContext);
        onNavigate(target);
      },
    ),
  );
}

class _OrionSiteSearchDialog extends StatefulWidget {
  const _OrionSiteSearchDialog({required this.onSelect});

  final ValueChanged<OrionSiteRoute> onSelect;

  @override
  State<_OrionSiteSearchDialog> createState() => _OrionSiteSearchDialogState();
}

class _OrionSiteSearchDialogState extends State<_OrionSiteSearchDialog> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final List<OrionDocEntry> docs = OrionDocEntry.filter(_query);
    // Hidden from Quick Search while real-world examples are refined.
    // final List<OrionExampleEntry> examples = OrionExampleEntry.filter(_query);
    final List<OrionShowcaseEntry> components = OrionShowcaseEntry.filter(
      _query,
    );

    return OrionDialog(
      title: 'Quick Search',
      showCloseButton: true,
      style: OrionDialogStyle.from(maxWidth: 520),
      content: SizedBox(
        width: double.infinity,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            OrionTextField(
              key: const ValueKey<String>('site-command-search-input'),
              controller: _controller,
              autofocus: true,
              type: OrionTextFieldType.search,
              variant: OrionTextFieldVariant.outline,
              size: OrionTextFieldSize.small,
              hint: 'Jump to docs or any of 26 components...',
              prefix: const Icon(Icons.search_rounded, size: 17),
              onChanged: (String value) => setState(() => _query = value),
              onCleared: () => setState(() => _query = ''),
              onSubmitted: (_) {
                // if (examples.isNotEmpty) {
                //   widget.onSelect(OrionSiteRoute.examples(examples.first.slug));
                // } else
                if (docs.isNotEmpty) {
                  widget.onSelect(OrionSiteRoute.docs(docs.first.slug));
                } else if (components.isNotEmpty) {
                  widget.onSelect(
                    OrionSiteRoute.component(components.first.slug),
                  );
                }
              },
            ),
            const SizedBox(height: OrionSpacing.space12),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 320),
              child: (docs.isEmpty && components.isEmpty)
                  ? Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: OrionSpacing.space24,
                      ),
                      child: Text(
                        'No results for "$_query".',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.5,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    )
                  : SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          // if (examples.isNotEmpty) ...<Widget>[
                          //   const _CommandGroupLabel('REAL-WORLD EXAMPLES'),
                          //   for (final OrionExampleEntry example in examples)
                          //     _CommandRow(
                          //       icon: example.icon,
                          //       title: example.title,
                          //       trailing: 'Example',
                          //       onTap: () => widget.onSelect(
                          //         OrionSiteRoute.examples(example.slug),
                          //       ),
                          //     ),
                          //   const SizedBox(height: OrionSpacing.space8),
                          // ],
                          if (docs.isNotEmpty) ...<Widget>[
                            const _CommandGroupLabel('DOCS'),
                            for (final OrionDocEntry doc in docs)
                              _CommandRow(
                                icon: doc.icon,
                                title: doc.title,
                                trailing: 'Doc',
                                onTap: () => widget.onSelect(
                                  OrionSiteRoute.docs(doc.slug),
                                ),
                              ),
                            const SizedBox(height: OrionSpacing.space8),
                          ],
                          if (components.isNotEmpty) ...<Widget>[
                            _CommandGroupLabel(
                              'COMPONENTS (${components.length})',
                            ),
                            for (final OrionShowcaseEntry entry in components)
                              _CommandRow(
                                icon: entry.icon,
                                title: entry.title,
                                trailing: entry.category.label,
                                onTap: () => widget.onSelect(
                                  OrionSiteRoute.component(entry.slug),
                                ),
                              ),
                          ],
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CommandGroupLabel extends StatelessWidget {
  const _CommandGroupLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 4),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.7,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _CommandRow extends StatefulWidget {
  const _CommandRow({
    required this.icon,
    required this.title,
    required this.trailing,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String trailing;
  final VoidCallback onTap;

  @override
  State<_CommandRow> createState() => _CommandRowState();
}

class _CommandRowState extends State<_CommandRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: OrionPressable(
        onTap: widget.onTap,
        pressedScale: 0.99,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: _hovered
                ? scheme.surfaceContainerHighest
                : Colors.transparent,
            borderRadius: BorderRadius.circular(OrionRadii.radius8),
          ),
          child: Row(
            children: <Widget>[
              Icon(widget.icon, size: 16, color: scheme.onSurfaceVariant),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  widget.title,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: scheme.onSurface,
                  ),
                ),
              ),
              Text(
                widget.trailing,
                style: TextStyle(
                  fontSize: 11.5,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Mobile navigation drawer presented via [showOrionBottomSheet].
Future<void> showOrionMobileNavSheet(
  BuildContext context, {
  required OrionSiteRoute currentRoute,
  required ValueChanged<OrionSiteRoute> onNavigate,
}) {
  return showOrionBottomSheet<void>(
    context: context,
    detents: const <double>[0.85],
    title: 'Navigation',
    showCloseButton: true,
    builder: (BuildContext sheetContext, ScrollController scrollController) {
      final ColorScheme scheme = Theme.of(sheetContext).colorScheme;

      void go(OrionSiteRoute route) {
        Navigator.of(sheetContext).pop();
        onNavigate(route);
      }

      Widget navItem({
        required String label,
        required bool selected,
        required VoidCallback onTap,
      }) {
        return OrionPressable(
          onTap: onTap,
          pressedScale: 0.99,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: selected
                  ? scheme.surfaceContainerHighest
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(OrionRadii.radius8),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
              ),
            ),
          ),
        );
      }

      return ListView(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: <Widget>[
          navItem(
            label: 'Home',
            selected: currentRoute.isHome,
            onTap: () => go(const OrionSiteRoute.home()),
          ),
          navItem(
            label: 'Components Overview',
            selected: currentRoute.isComponentsIndex,
            onTap: () => go(const OrionSiteRoute.componentsIndex()),
          ),
          // Hidden from mobile navigation while real-world examples are refined.
          // const SizedBox(height: 16),
          // const _CommandGroupLabel('EXAMPLES'),
          // for (final OrionExampleEntry example in OrionExampleEntry.entries)
          //   navItem(
          //     label: example.title,
          //     selected:
          //         currentRoute.isExamples &&
          //         currentRoute.exampleEntry?.slug == example.slug,
          //     onTap: () => go(OrionSiteRoute.examples(example.slug)),
          //   ),
          const SizedBox(height: 16),
          const _CommandGroupLabel('GETTING STARTED'),
          for (final OrionDocEntry doc in OrionDocEntry.entries)
            navItem(
              label: doc.title,
              selected: currentRoute.isDocs && currentRoute.slug == doc.slug,
              onTap: () => go(OrionSiteRoute.docs(doc.slug)),
            ),
          for (final OrionShowcaseCategory category
              in OrionShowcaseCategory.values) ...<Widget>[
            const SizedBox(height: 16),
            _CommandGroupLabel(category.label.toUpperCase()),
            for (final OrionShowcaseEntry entry
                in OrionShowcaseEntry.entriesForCategory(category))
              navItem(
                label: entry.title,
                selected:
                    currentRoute.isComponentDetail &&
                    currentRoute.slug == entry.slug,
                onTap: () => go(OrionSiteRoute.component(entry.slug)),
              ),
          ],
        ],
      );
    },
  );
}

import 'package:flutter/material.dart';
import 'package:orion_ui/orion_ui.dart';

import 'package:orion_ui_example/showcase/orion_showcase_scaffold.dart';
import 'package:orion_ui_example/showcase/orion_showcase_screen.dart';
import 'package:orion_ui_example/site/orion_docs_pages.dart';
import 'package:orion_ui_example/site/orion_site_header.dart';
import 'package:orion_ui_example/site/orion_site_route.dart';

/// Unified shadcn/ui v4 workspace hosting Docs pages, the Components overview
/// gallery, and all 26 live component playgrounds alongside a grouped left
/// navigation sidebar on desktop viewports.
class OrionDocsShell extends StatefulWidget {
  const OrionDocsShell({
    super.key,
    required this.route,
    required this.themeController,
    required this.onNavigate,
  });

  final OrionSiteRoute route;
  final OrionShowcaseThemeController themeController;
  final ValueChanged<OrionSiteRoute> onNavigate;

  @override
  State<OrionDocsShell> createState() => _OrionDocsShellState();
}

class _OrionDocsShellState extends State<OrionDocsShell> {
  final TextEditingController _sidebarSearch = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _sidebarSearch.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _sidebarSearch.clear();
    setState(() => _query = '');
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isDesktop =
        MediaQuery.sizeOf(context).width >= kOrionShowcaseDesktopBreakpoint;

    final Widget mainContent = _buildMainContent(context);

    if (!isDesktop) {
      return mainContent;
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: kOrionSiteMaxWidth),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SizedBox(
              key: const ValueKey<String>('showcase-desktop-sidebar'),
              width: 248.0,
              child: _buildSidebar(scheme),
            ),
            VerticalDivider(
              width: 1,
              thickness: 1,
              color: scheme.outlineVariant,
            ),
            Expanded(child: mainContent),
          ],
        ),
      ),
    );
  }

  Widget _buildSidebar(ColorScheme scheme) {
    final String needle = _query.trim().toLowerCase();
    final List<OrionDocEntry> matchingDocs = OrionDocEntry.filter(_query);
    final List<OrionShowcaseEntry> matchingComponents =
        OrionShowcaseEntry.filter(_query);

    return Material(
      color: scheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              OrionSpacing.space16,
              OrionSpacing.space16,
              OrionSpacing.space16,
              OrionSpacing.space8,
            ),
            child: OrionTextField(
              key: const ValueKey<String>('showcase-search-field'),
              controller: _sidebarSearch,
              type: OrionTextFieldType.search,
              variant: OrionTextFieldVariant.outline,
              size: OrionTextFieldSize.small,
              hint: 'Filter...',
              prefix: const Icon(Icons.search_rounded, size: 16),
              onChanged: (String value) => setState(() => _query = value),
              onCleared: _clearSearch,
            ),
          ),
          Expanded(
            child: (matchingDocs.isEmpty && matchingComponents.isEmpty)
                ? Padding(
                    padding: const EdgeInsets.all(OrionSpacing.space16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          'No matches for "$_query"',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: OrionSpacing.space8),
                        OrionButton(
                          label: 'Clear',
                          variant: OrionButtonVariant.bordered,
                          size: OrionButtonSize.small,
                          onPressed: _clearSearch,
                        ),
                      ],
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(
                      OrionSpacing.space12,
                      OrionSpacing.space8,
                      OrionSpacing.space12,
                      OrionSpacing.space32,
                    ),
                    children: <Widget>[
                      if (matchingDocs.isNotEmpty) ...<Widget>[
                        const _SidebarSectionHeading('Getting Started'),
                        for (final OrionDocEntry doc in matchingDocs)
                          _SidebarLink(
                            key: ValueKey<String>(
                              'showcase-sidebar-doc-${doc.slug}',
                            ),
                            label: doc.title,
                            selected:
                                widget.route.isDocs &&
                                widget.route.docEntry?.slug == doc.slug,
                            onTap: () => widget.onNavigate(
                              OrionSiteRoute.docs(doc.slug),
                            ),
                          ),
                        const SizedBox(height: OrionSpacing.space16),
                      ],
                      if (needle.isEmpty) ...<Widget>[
                        const _SidebarSectionHeading('Components'),
                        _SidebarLink(
                          key: const ValueKey<String>(
                            'showcase-sidebar-components-overview',
                          ),
                          label:
                              'All Components (${OrionShowcaseEntry.entries.length})',
                          selected: widget.route.isComponentsIndex,
                          onTap: () => widget.onNavigate(
                            const OrionSiteRoute.componentsIndex(),
                          ),
                        ),
                        const SizedBox(height: OrionSpacing.space12),
                      ],
                      for (final OrionShowcaseCategory category
                          in OrionShowcaseCategory.values) ...<Widget>[
                        () {
                          final List<OrionShowcaseEntry> items =
                              OrionShowcaseEntry.entriesForCategory(category)
                                  .where(
                                    (OrionShowcaseEntry e) =>
                                        matchingComponents.contains(e),
                                  )
                                  .toList(growable: false);
                          if (items.isEmpty) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(
                              bottom: OrionSpacing.space12,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                _SidebarSectionHeading(category.label),
                                for (final OrionShowcaseEntry entry in items)
                                  _SidebarLink(
                                    key: ValueKey<String>(
                                      'showcase-sidebar-${entry.slug}',
                                    ),
                                    label: entry.title,
                                    selected:
                                        widget.route.isComponentDetail &&
                                        widget.route.slug == entry.slug,
                                    onTap: () => widget.onNavigate(
                                      OrionSiteRoute.component(entry.slug),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        }(),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent(BuildContext context) {
    if (widget.route.isDocs) {
      final OrionDocEntry doc =
          widget.route.docEntry ?? OrionDocEntry.entries.first;
      return OrionDocPage(
        key: ValueKey<String>('doc-page-${doc.slug}'),
        entry: doc,
        themeController: widget.themeController,
        onNavigate: widget.onNavigate,
      );
    }

    if (widget.route.isComponentDetail) {
      final OrionShowcaseEntry entry =
          widget.route.componentEntry ?? OrionShowcaseEntry.entries.first;
      return OrionShowcaseThemeScope(
        controller: widget.themeController,
        embeddedInDesktopSplit: true,
        activeRoute: widget.route,
        activeEntry: entry,
        onNavigate: widget.onNavigate,
        child: KeyedSubtree(
          key: ValueKey<String>('detail-${entry.slug}'),
          child: entry.builder(context),
        ),
      );
    }

    return _ComponentsOverviewPage(onNavigate: widget.onNavigate);
  }
}

class _SidebarSectionHeading extends StatelessWidget {
  const _SidebarSectionHeading(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 4, 10, 6),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _SidebarLink extends StatefulWidget {
  const _SidebarLink({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_SidebarLink> createState() => _SidebarLinkState();
}

class _SidebarLinkState extends State<_SidebarLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color bg = widget.selected
        ? scheme.surfaceContainerHighest
        : (_hovered
              ? scheme.onSurface.withValues(alpha: 0.04)
              : Colors.transparent);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 2),
        child: OrionPressable(
          onTap: widget.onTap,
          pressedScale: 0.99,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 110),
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6.5),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(OrionRadii.radius8),
            ),
            child: Text(
              widget.label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: widget.selected ? FontWeight.w600 : FontWeight.w400,
                color: widget.selected || _hovered
                    ? scheme.onSurface
                    : scheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Searchable 26-component gallery index mounted at `/components`.
class _ComponentsOverviewPage extends StatefulWidget {
  const _ComponentsOverviewPage({required this.onNavigate});

  final ValueChanged<OrionSiteRoute> onNavigate;

  @override
  State<_ComponentsOverviewPage> createState() =>
      _ComponentsOverviewPageState();
}

class _ComponentsOverviewPageState extends State<_ComponentsOverviewPage> {
  final TextEditingController _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final double width = MediaQuery.sizeOf(context).width;
    final bool roomy = width >= 700.0;
    final List<OrionShowcaseEntry> filtered = OrionShowcaseEntry.filter(_query);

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
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Components',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.7,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: OrionSpacing.space8),
              Text(
                '${OrionShowcaseEntry.entries.length} zero-dependency Flutter components built with spring physics and shadcn/ui v4 neutral tokens.',
                style: TextStyle(
                  fontSize: 15,
                  height: 1.5,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: OrionSpacing.space20),
              OrionTextField(
                key: const ValueKey<String>('components-overview-search'),
                controller: _search,
                type: OrionTextFieldType.search,
                variant: OrionTextFieldVariant.outline,
                size: OrionTextFieldSize.small,
                hint:
                    'Search all ${OrionShowcaseEntry.entries.length} components...',
                prefix: const Icon(Icons.search_rounded, size: 17),
                onChanged: (String value) => setState(() => _query = value),
                onCleared: () {
                  _search.clear();
                  setState(() => _query = '');
                },
              ),
              const SizedBox(height: OrionSpacing.space24),
              if (filtered.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: OrionSpacing.space32,
                  ),
                  child: Center(
                    child: Column(
                      children: <Widget>[
                        Text(
                          'No components match "$_query".',
                          style: TextStyle(
                            fontSize: 14,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: OrionSpacing.space12),
                        OrionButton(
                          label: 'Clear filter',
                          variant: OrionButtonVariant.bordered,
                          size: OrionButtonSize.small,
                          onPressed: () {
                            _search.clear();
                            setState(() => _query = '');
                          },
                        ),
                      ],
                    ),
                  ),
                )
              else
                for (final OrionShowcaseCategory category
                    in OrionShowcaseCategory.values) ...<Widget>[
                  () {
                    final List<OrionShowcaseEntry> items =
                        OrionShowcaseEntry.entriesForCategory(category)
                            .where(
                              (OrionShowcaseEntry e) => filtered.contains(e),
                            )
                            .toList(growable: false);
                    if (items.isEmpty) {
                      return const SizedBox.shrink();
                    }
                    return Padding(
                      padding: const EdgeInsets.only(
                        bottom: OrionSpacing.space24,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            category.label,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.25,
                              color: scheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: OrionSpacing.space12),
                          LayoutBuilder(
                            builder:
                                (
                                  BuildContext context,
                                  BoxConstraints constraints,
                                ) {
                                  final int cols = constraints.maxWidth >= 680
                                      ? 3
                                      : (constraints.maxWidth >= 420 ? 2 : 1);
                                  return OrionEqualHeightGrid(
                                    columns: cols,
                                    children: <Widget>[
                                      for (final OrionShowcaseEntry entry
                                          in items)
                                        _ComponentIndexCard(
                                          entry: entry,
                                          onTap: () => widget.onNavigate(
                                            OrionSiteRoute.component(
                                              entry.slug,
                                            ),
                                          ),
                                        ),
                                    ],
                                  );
                                },
                          ),
                        ],
                      ),
                    );
                  }(),
                ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ComponentIndexCard extends StatefulWidget {
  const _ComponentIndexCard({required this.entry, required this.onTap});

  final OrionShowcaseEntry entry;
  final VoidCallback onTap;

  @override
  State<_ComponentIndexCard> createState() => _ComponentIndexCardState();
}

class _ComponentIndexCardState extends State<_ComponentIndexCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: OrionPressable(
        key: ValueKey<String>('components-card-${widget.entry.slug}'),
        onTap: widget.onTap,
        pressedScale: 0.985,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsets.all(OrionSpacing.space16),
          decoration: BoxDecoration(
            color: _hovered
                ? scheme.surfaceContainerHigh
                : scheme.surfaceContainer,
            borderRadius: BorderRadius.circular(OrionRadii.radius12),
            border: Border.all(
              color: _hovered ? scheme.outline : scheme.outlineVariant,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(
                    widget.entry.icon,
                    size: 16,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.entry.title,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.2,
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 14,
                    color: _hovered
                        ? scheme.onSurface
                        : scheme.onSurfaceVariant.withValues(alpha: 0.5),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                widget.entry.subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.4,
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

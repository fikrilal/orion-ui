import 'package:flutter/material.dart';
import 'package:orion_ui/orion_ui.dart';

import 'package:orion_ui_example/showcase/orion_accordion_showcase_screen.dart';
import 'package:orion_ui_example/showcase/orion_avatar_showcase_screen.dart';
import 'package:orion_ui_example/showcase/orion_badge_showcase_screen.dart';
import 'package:orion_ui_example/showcase/orion_bottom_sheet_showcase_screen.dart';
import 'package:orion_ui_example/showcase/orion_button_showcase_screen.dart';
import 'package:orion_ui_example/showcase/orion_calendar_showcase_screen.dart';
import 'package:orion_ui_example/showcase/orion_checkbox_showcase_screen.dart';
import 'package:orion_ui_example/showcase/orion_chip_showcase_screen.dart';
import 'package:orion_ui_example/showcase/orion_counter_showcase_screen.dart';
import 'package:orion_ui_example/showcase/orion_dialog_showcase_screen.dart';
import 'package:orion_ui_example/showcase/orion_dropdown_showcase_screen.dart';
import 'package:orion_ui_example/showcase/orion_navigation_showcase_screen.dart';
import 'package:orion_ui_example/showcase/orion_otp_showcase_screen.dart';
import 'package:orion_ui_example/showcase/orion_popover_showcase_screen.dart';
import 'package:orion_ui_example/showcase/orion_progress_showcase_screen.dart';
import 'package:orion_ui_example/showcase/orion_radio_showcase_screen.dart';
import 'package:orion_ui_example/showcase/orion_segmented_showcase_screen.dart';
import 'package:orion_ui_example/showcase/orion_showcase_scaffold.dart';
import 'package:orion_ui_example/showcase/orion_skeleton_showcase_screen.dart';
import 'package:orion_ui_example/showcase/orion_slider_showcase_screen.dart';
import 'package:orion_ui_example/showcase/orion_swipe_showcase_screen.dart';
import 'package:orion_ui_example/showcase/orion_switch_showcase_screen.dart';
import 'package:orion_ui_example/showcase/orion_tabs_showcase_screen.dart';
import 'package:orion_ui_example/showcase/orion_text_field_showcase_screen.dart';
import 'package:orion_ui_example/showcase/orion_toast_showcase_screen.dart';
import 'package:orion_ui_example/showcase/orion_tooltip_showcase_screen.dart';
import 'package:orion_ui_example/showcase/orion_wheel_showcase_screen.dart';

/// Metadata and route entry for one Orion UI component showcase.
@immutable
class OrionShowcaseEntry {
  const OrionShowcaseEntry({
    required this.slug,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.builder,
  });

  /// Stable URL slug used for web hash deep links (e.g. `/#/avatar`).
  final String slug;
  final String title;
  final String subtitle;
  final IconData icon;
  final WidgetBuilder builder;

  /// All 26 component showcases in strict A–Z order.
  static final List<OrionShowcaseEntry> entries = <OrionShowcaseEntry>[
    OrionShowcaseEntry(
      slug: 'accordion',
      title: 'Accordion',
      subtitle: 'A panel that unfolds on the spring',
      icon: Icons.unfold_more_rounded,
      builder: (BuildContext context) => const OrionAccordionShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'avatar',
      title: 'Avatar',
      subtitle: 'Initials, image fallback, status dots, and stacked groups',
      icon: Icons.account_circle_outlined,
      builder: (BuildContext context) => const OrionAvatarShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'badges',
      title: 'Badges',
      subtitle: 'Default pill, role tints, and an optional border',
      icon: Icons.local_offer_outlined,
      builder: (BuildContext context) => const OrionBadgeShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'bottom-sheet',
      title: 'Bottom sheet',
      subtitle:
          'Multi-detent surface with velocity projection and rubber-banding',
      icon: Icons.vertical_align_bottom_rounded,
      builder: (BuildContext context) => const OrionBottomSheetShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'buttons',
      title: 'Buttons',
      subtitle: 'Variants, sizes, icons, loading, and width',
      icon: Icons.smart_button_rounded,
      builder: (BuildContext context) => const OrionButtonShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'calendar',
      title: 'Calendar',
      subtitle: 'A month grid for a single day',
      icon: Icons.calendar_month_outlined,
      builder: (BuildContext context) => const OrionCalendarShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'checkbox',
      title: 'Checkbox',
      subtitle: 'A box that confirms and can sit in between',
      icon: Icons.check_box_outlined,
      builder: (BuildContext context) => const OrionCheckboxShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'chip',
      title: 'Chip',
      subtitle: 'A pill that selects on its own',
      icon: Icons.label_outline_rounded,
      builder: (BuildContext context) => const OrionChipShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'counter',
      title: 'Counter',
      subtitle: 'Digits that roll to the next value',
      icon: Icons.pin_outlined,
      builder: (BuildContext context) => const OrionCounterShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'dialog',
      title: 'Dialog',
      subtitle: 'Centered modal surfaces, confirmations, and alerts',
      icon: Icons.web_asset_rounded,
      builder: (BuildContext context) => const OrionDialogShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'dropdown',
      title: 'Dropdown',
      subtitle: 'A single-select field with anchored transform-origin blossom',
      icon: Icons.arrow_drop_down_circle_outlined,
      builder: (BuildContext context) => const OrionDropdownShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'navigation',
      title: 'Navigation',
      subtitle: 'A floating bar that follows the page',
      icon: Icons.navigation_outlined,
      builder: (BuildContext context) => const OrionNavigationShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'otp-field',
      title: 'OTP field',
      subtitle: 'One-time passcode and PIN slots with tactile spring physics',
      icon: Icons.password_rounded,
      builder: (BuildContext context) => const OrionOtpShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'popover-menu',
      title: 'Popover & menu',
      subtitle:
          'Anchored floating surfaces and dropdown menus with dynamic origin',
      icon: Icons.more_horiz_rounded,
      builder: (BuildContext context) => const OrionPopoverShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'progress',
      title: 'Progress',
      subtitle: 'Steps across a quiet track',
      icon: Icons.linear_scale_rounded,
      builder: (BuildContext context) => const OrionProgressShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'radio',
      title: 'Radio',
      subtitle: 'A circle that marks the one chosen option',
      icon: Icons.radio_button_checked_rounded,
      builder: (BuildContext context) => const OrionRadioShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'segments',
      title: 'Segments',
      subtitle: 'Single choice and a sliding pill',
      icon: Icons.view_week_outlined,
      builder: (BuildContext context) => const OrionSegmentedShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'skeleton',
      title: 'Skeleton',
      subtitle:
          'Surface-token shimmer placeholders with reduced-motion fallback',
      icon: Icons.view_agenda_outlined,
      builder: (BuildContext context) => const OrionSkeletonShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'slider',
      title: 'Slider',
      subtitle: 'A thumb that follows the finger and snaps on release',
      icon: Icons.tune_rounded,
      builder: (BuildContext context) => const OrionSliderShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'swipe',
      title: 'Swipe',
      subtitle: 'A row that reveals its actions under a drag',
      icon: Icons.swipe_left_outlined,
      builder: (BuildContext context) => const OrionSwipeShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'switch',
      title: 'Switch',
      subtitle: 'A thumb that slides on a quiet track',
      icon: Icons.toggle_on_outlined,
      builder: (BuildContext context) => const OrionSwitchShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'tabs',
      title: 'Tabs',
      subtitle:
          'Kinetic stretching indicator, zero-ghosting tabs, and PageView sync',
      icon: Icons.tab_rounded,
      builder: (BuildContext context) => const OrionTabsShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'text-field',
      title: 'Text field',
      subtitle: 'A single line with a quiet focus ring',
      icon: Icons.text_fields_rounded,
      builder: (BuildContext context) => const OrionTextFieldShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'toast',
      title: 'Toast',
      subtitle: 'A perspective card stack that expands on hold',
      icon: Icons.layers_outlined,
      builder: (BuildContext context) => const OrionToastShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'tooltip',
      title: 'Tooltip',
      subtitle: 'Anchor-aware guidance with spring glide and autonomous carets',
      icon: Icons.chat_bubble_outline_rounded,
      builder: (BuildContext context) => const OrionTooltipShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'wheel',
      title: 'Wheel',
      subtitle: 'A picker that rolls and snaps to a detent',
      icon: Icons.donut_large_rounded,
      builder: (BuildContext context) => const OrionWheelShowcaseScreen(),
    ),
  ];

  /// Looks up a showcase entry by URL [slug], returning null when unknown.
  static OrionShowcaseEntry? findBySlug(String? slug) {
    if (slug == null || slug.isEmpty) {
      return null;
    }
    final String normalized = slug.toLowerCase();
    for (final OrionShowcaseEntry entry in entries) {
      if (entry.slug == normalized) {
        return entry;
      }
    }
    return null;
  }

  /// Returns entries matching a case-insensitive substring [query] across
  /// title, subtitle, and slug.
  static List<OrionShowcaseEntry> filter(String query) {
    final String needle = query.trim().toLowerCase();
    if (needle.isEmpty) {
      return entries;
    }
    return entries
        .where(
          (OrionShowcaseEntry entry) =>
              entry.title.toLowerCase().contains(needle) ||
              entry.subtitle.toLowerCase().contains(needle) ||
              entry.slug.contains(needle),
        )
        .toList(growable: false);
  }
}

/// Mobile / narrow-viewport index of all 26 Orion UI component showcases with
/// live search and brand-accent switching.
class OrionShowcaseScreen extends StatefulWidget {
  const OrionShowcaseScreen({
    super.key,
    required this.themeController,
    required this.onSelectEntry,
  });

  final OrionShowcaseThemeController themeController;
  final ValueChanged<OrionShowcaseEntry> onSelectEntry;

  @override
  State<OrionShowcaseScreen> createState() => _OrionShowcaseScreenState();
}

class _OrionShowcaseScreenState extends State<OrionShowcaseScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _query = '');
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool dark = theme.brightness == Brightness.dark;
    final List<OrionShowcaseEntry> filtered = OrionShowcaseEntry.filter(_query);

    final Color iconBgColor = dark
        ? scheme.onSurface.withValues(alpha: 0.06)
        : scheme.onSurface.withValues(alpha: 0.035);
    final Color iconBorderColor = dark
        ? scheme.outlineVariant.withValues(alpha: 0.20)
        : scheme.outlineVariant.withValues(alpha: 0.28);
    final Color iconColor = scheme.onSurface;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Orion Showcase'),
        actions: <Widget>[
          IconButton(
            tooltip: dark ? 'Switch to light theme' : 'Switch to dark theme',
            onPressed: widget.themeController.toggleDark,
            icon: Icon(
              dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: kOrionShowcaseMaxContentWidth,
          ),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              OrionSpacing.space16,
              OrionSpacing.space8,
              OrionSpacing.space16,
              OrionSpacing.space24,
            ),
            children: <Widget>[
              OrionTextField(
                key: const ValueKey<String>('showcase-search-field'),
                controller: _searchController,
                type: OrionTextFieldType.search,
                variant: OrionTextFieldVariant.filled,
                size: OrionTextFieldSize.small,
                hint: 'Search components…',
                prefix: const Icon(Icons.search_rounded, size: 18),
                onChanged: (String value) => setState(() => _query = value),
                onCleared: () => setState(() => _query = ''),
              ),
              const SizedBox(height: OrionSpacing.space12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    'ACCENT',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                      color: scheme.onSurfaceVariant.withValues(alpha: 0.8),
                    ),
                  ),
                  OrionShowcaseAccentSwatches(
                    controller: widget.themeController,
                    swatchSize: 18.0,
                    spacing: 4.0,
                  ),
                ],
              ),
              const SizedBox(height: OrionSpacing.space12),
              Padding(
                padding: const EdgeInsets.only(bottom: OrionSpacing.space12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      _query.trim().isEmpty
                          ? '${OrionShowcaseEntry.entries.length} COMPONENTS'
                          : '${filtered.length} OF ${OrionShowcaseEntry.entries.length} COMPONENTS',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: scheme.onSurfaceVariant.withValues(alpha: 0.8),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: OrionSpacing.space8,
                        vertical: 2.0,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(
                          OrionRadii.radiusPill,
                        ),
                      ),
                      child: Text(
                        'A–Z',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (filtered.isEmpty)
                _EmptySearchState(query: _query, onClear: _clearSearch)
              else
                ...filtered.map((OrionShowcaseEntry entry) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: OrionSpacing.space8),
                    child: OrionPressable(
                      onTap: () => widget.onSelectEntry(entry),
                      pressedScale: 0.98,
                      child: Container(
                        decoration: BoxDecoration(
                          color: dark
                              ? scheme.surfaceContainerLow
                              : scheme.surface,
                          borderRadius: BorderRadius.circular(
                            OrionRadii.radius12,
                          ),
                          border: Border.all(
                            color: dark
                                ? scheme.outlineVariant.withValues(alpha: 0.15)
                                : scheme.outlineVariant.withValues(alpha: 0.30),
                            width: 1,
                          ),
                          boxShadow: dark
                              ? const <BoxShadow>[]
                              : const <BoxShadow>[
                                  BoxShadow(
                                    color: Color(0x06000000),
                                    blurRadius: 6,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: OrionSpacing.space16,
                          vertical: OrionSpacing.space12,
                        ),
                        child: Row(
                          children: <Widget>[
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: iconBgColor,
                                borderRadius: BorderRadius.circular(
                                  OrionRadii.radius12,
                                ),
                                border: Border.all(
                                  color: iconBorderColor,
                                  width: 1,
                                ),
                              ),
                              child: Center(
                                child: Icon(
                                  entry.icon,
                                  size: 22,
                                  color: iconColor,
                                ),
                              ),
                            ),
                            const SizedBox(width: OrionSpacing.space16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    entry.title,
                                    style: TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w600,
                                      color: scheme.onSurface,
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                  const SizedBox(height: OrionSpacing.space4),
                                  Text(
                                    entry.subtitle,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w400,
                                      color: scheme.onSurfaceVariant,
                                      height: 1.3,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: OrionSpacing.space8),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 20,
                              color: scheme.onSurfaceVariant.withValues(
                                alpha: 0.45,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }
}

/// Persistent desktop split layout (`>= 900 pt`): fixed 280 pt sidebar on the
/// start edge beside the live selected component showcase.
class OrionShowcaseSplitShell extends StatefulWidget {
  const OrionShowcaseSplitShell({
    super.key,
    required this.selectedEntry,
    required this.themeController,
    required this.onSelectEntry,
  });

  final OrionShowcaseEntry selectedEntry;
  final OrionShowcaseThemeController themeController;
  final ValueChanged<OrionShowcaseEntry> onSelectEntry;

  @override
  State<OrionShowcaseSplitShell> createState() =>
      _OrionShowcaseSplitShellState();
}

class _OrionShowcaseSplitShellState extends State<OrionShowcaseSplitShell> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _query = '');
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool dark = theme.brightness == Brightness.dark;
    final List<OrionShowcaseEntry> filtered = OrionShowcaseEntry.filter(_query);
    final Color dividerColor = dark
        ? scheme.outlineVariant.withValues(alpha: 0.18)
        : scheme.outlineVariant.withValues(alpha: 0.55);

    return Scaffold(
      body: Row(
        children: <Widget>[
          SizedBox(
            key: const ValueKey<String>('showcase-desktop-sidebar'),
            width: 280.0,
            child: Material(
              color: scheme.surfaceContainerLow,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  // Brand header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      OrionSpacing.space16,
                      OrionSpacing.space16,
                      OrionSpacing.space16,
                      OrionSpacing.space12,
                    ),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 28,
                          height: 28,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: scheme.primary,
                            borderRadius: BorderRadius.circular(
                              OrionRadii.radius8,
                            ),
                          ),
                          child: Icon(
                            Icons.auto_awesome_rounded,
                            size: 16,
                            color: scheme.onPrimary,
                          ),
                        ),
                        const SizedBox(width: OrionSpacing.space12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Orion Showcase',
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.2,
                                  color: scheme.onSurface,
                                ),
                              ),
                              Text(
                                '${OrionShowcaseEntry.entries.length} COMPONENTS',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.7,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Search field
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      OrionSpacing.space12,
                      0,
                      OrionSpacing.space12,
                      OrionSpacing.space8,
                    ),
                    child: OrionTextField(
                      key: const ValueKey<String>('showcase-search-field'),
                      controller: _searchController,
                      type: OrionTextFieldType.search,
                      variant: OrionTextFieldVariant.filled,
                      size: OrionTextFieldSize.small,
                      hint: 'Search components…',
                      prefix: const Icon(Icons.search_rounded, size: 17),
                      onChanged: (String value) =>
                          setState(() => _query = value),
                      onCleared: () => setState(() => _query = ''),
                    ),
                  ),

                  // Scrollable component navigation list
                  Expanded(
                    child: filtered.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.all(OrionSpacing.space16),
                            child: _EmptySearchState(
                              query: _query,
                              onClear: _clearSearch,
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(
                              OrionSpacing.space12,
                              OrionSpacing.space4,
                              OrionSpacing.space12,
                              OrionSpacing.space12,
                            ),
                            itemCount: filtered.length,
                            itemBuilder: (BuildContext context, int index) {
                              final OrionShowcaseEntry entry = filtered[index];
                              final bool selected =
                                  entry.slug == widget.selectedEntry.slug;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 2.0),
                                child: OrionPressable(
                                  key: ValueKey<String>(
                                    'showcase-sidebar-${entry.slug}',
                                  ),
                                  onTap: () => widget.onSelectEntry(entry),
                                  pressedScale: 0.985,
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 140),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: OrionSpacing.space12,
                                      vertical: 9.0,
                                    ),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? scheme.primaryContainer
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(
                                        OrionRadii.radius8,
                                      ),
                                    ),
                                    child: Row(
                                      children: <Widget>[
                                        Icon(
                                          entry.icon,
                                          size: 18,
                                          color: selected
                                              ? scheme.onPrimaryContainer
                                              : scheme.onSurfaceVariant,
                                        ),
                                        const SizedBox(
                                          width: OrionSpacing.space12,
                                        ),
                                        Expanded(
                                          child: Text(
                                            entry.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: selected
                                                  ? FontWeight.w600
                                                  : FontWeight.w500,
                                              color: selected
                                                  ? scheme.onPrimaryContainer
                                                  : scheme.onSurface,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),

                  // Footer: Live Brand Accent swatches
                  Divider(height: 1, thickness: 1, color: dividerColor),
                  Padding(
                    padding: const EdgeInsets.all(OrionSpacing.space16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          'BRAND ACCENT',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: OrionSpacing.space8),
                        OrionShowcaseAccentSwatches(
                          controller: widget.themeController,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          VerticalDivider(width: 1, thickness: 1, color: dividerColor),
          Expanded(
            child: OrionShowcaseThemeScope(
              controller: widget.themeController,
              embeddedInDesktopSplit: true,
              child: KeyedSubtree(
                key: ValueKey<String>(
                  'showcase-detail-${widget.selectedEntry.slug}',
                ),
                child: widget.selectedEntry.builder(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptySearchState extends StatelessWidget {
  const _EmptySearchState({required this.query, required this.onClear});

  final String query;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: OrionSpacing.space24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            Icons.search_off_rounded,
            size: 28,
            color: scheme.onSurfaceVariant.withValues(alpha: 0.65),
          ),
          const SizedBox(height: OrionSpacing.space8),
          Text(
            'No components match "${query.trim()}"',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: OrionSpacing.space12),
          OrionButton(
            label: 'Clear search',
            variant: OrionButtonVariant.bordered,
            size: OrionButtonSize.small,
            onPressed: onClear,
          ),
        ],
      ),
    );
  }
}

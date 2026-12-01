import 'package:flutter/material.dart';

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
import 'package:orion_ui_example/showcase/orion_skeleton_showcase_screen.dart';
import 'package:orion_ui_example/showcase/orion_slider_showcase_screen.dart';
import 'package:orion_ui_example/showcase/orion_swipe_showcase_screen.dart';
import 'package:orion_ui_example/showcase/orion_switch_showcase_screen.dart';
import 'package:orion_ui_example/showcase/orion_tabs_showcase_screen.dart';
import 'package:orion_ui_example/showcase/orion_text_field_showcase_screen.dart';
import 'package:orion_ui_example/showcase/orion_toast_showcase_screen.dart';
import 'package:orion_ui_example/showcase/orion_tooltip_showcase_screen.dart';
import 'package:orion_ui_example/showcase/orion_wheel_showcase_screen.dart';
import 'package:orion_ui_example/site/orion_site_route.dart';

/// Metadata and route entry for one Orion UI component showcase.
@immutable
class OrionShowcaseEntry {
  const OrionShowcaseEntry({
    required this.slug,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.icon,
    required this.builder,
  });

  /// Stable URL slug used for web hash deep links (e.g. `/#/components/avatar`).
  final String slug;
  final String title;
  final String subtitle;
  final OrionShowcaseCategory category;
  final IconData icon;
  final WidgetBuilder builder;

  /// All 26 component showcases in strict A–Z order.
  static final List<OrionShowcaseEntry> entries = <OrionShowcaseEntry>[
    OrionShowcaseEntry(
      slug: 'accordion',
      title: 'Accordion',
      subtitle: 'A panel that unfolds on the spring',
      category: OrionShowcaseCategory.display,
      icon: Icons.unfold_more_rounded,
      builder: (BuildContext context) => const OrionAccordionShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'avatar',
      title: 'Avatar',
      subtitle: 'Initials, image fallback, status dots, and stacked groups',
      category: OrionShowcaseCategory.display,
      icon: Icons.account_circle_outlined,
      builder: (BuildContext context) => const OrionAvatarShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'badges',
      title: 'Badges',
      subtitle: 'Default pill, role tints, and an optional border',
      category: OrionShowcaseCategory.display,
      icon: Icons.local_offer_outlined,
      builder: (BuildContext context) => const OrionBadgeShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'bottom-sheet',
      title: 'Bottom sheet',
      subtitle:
          'Multi-detent surface with velocity projection and rubber-banding',
      category: OrionShowcaseCategory.overlays,
      icon: Icons.vertical_align_bottom_rounded,
      builder: (BuildContext context) => const OrionBottomSheetShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'buttons',
      title: 'Buttons',
      subtitle: 'Variants, sizes, icons, loading, and width',
      category: OrionShowcaseCategory.inputs,
      icon: Icons.smart_button_rounded,
      builder: (BuildContext context) => const OrionButtonShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'calendar',
      title: 'Calendar',
      subtitle: 'A month grid for single dates and ranges',
      category: OrionShowcaseCategory.data,
      icon: Icons.calendar_month_outlined,
      builder: (BuildContext context) => const OrionCalendarShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'checkbox',
      title: 'Checkbox',
      subtitle: 'A box that confirms and can sit in between',
      category: OrionShowcaseCategory.inputs,
      icon: Icons.check_box_outlined,
      builder: (BuildContext context) => const OrionCheckboxShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'chip',
      title: 'Chip',
      subtitle: 'A pill that selects on its own',
      category: OrionShowcaseCategory.display,
      icon: Icons.label_outline_rounded,
      builder: (BuildContext context) => const OrionChipShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'counter',
      title: 'Counter',
      subtitle: 'Digits that roll to the next value',
      category: OrionShowcaseCategory.data,
      icon: Icons.pin_outlined,
      builder: (BuildContext context) => const OrionCounterShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'dialog',
      title: 'Dialog',
      subtitle: 'Centered modal surfaces, confirmations, and alerts',
      category: OrionShowcaseCategory.overlays,
      icon: Icons.web_asset_rounded,
      builder: (BuildContext context) => const OrionDialogShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'dropdown',
      title: 'Dropdown',
      subtitle: 'A single- and multi-select field with anchored blossom',
      category: OrionShowcaseCategory.inputs,
      icon: Icons.arrow_drop_down_circle_outlined,
      builder: (BuildContext context) => const OrionDropdownShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'navigation',
      title: 'Navigation',
      subtitle: 'A floating bar that follows the page',
      category: OrionShowcaseCategory.navigation,
      icon: Icons.navigation_outlined,
      builder: (BuildContext context) => const OrionNavigationShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'otp-field',
      title: 'OTP field',
      subtitle: 'One-time passcode and PIN slots with tactile spring physics',
      category: OrionShowcaseCategory.inputs,
      icon: Icons.password_rounded,
      builder: (BuildContext context) => const OrionOtpShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'popover-menu',
      title: 'Popover & menu',
      subtitle:
          'Anchored floating surfaces and dropdown menus with dynamic origin',
      category: OrionShowcaseCategory.overlays,
      icon: Icons.more_horiz_rounded,
      builder: (BuildContext context) => const OrionPopoverShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'progress',
      title: 'Progress',
      subtitle: 'Steps across a quiet track',
      category: OrionShowcaseCategory.data,
      icon: Icons.linear_scale_rounded,
      builder: (BuildContext context) => const OrionProgressShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'radio',
      title: 'Radio',
      subtitle: 'A circle that marks the one chosen option',
      category: OrionShowcaseCategory.inputs,
      icon: Icons.radio_button_checked_rounded,
      builder: (BuildContext context) => const OrionRadioShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'segments',
      title: 'Segments',
      subtitle: 'Single choice and a sliding pill',
      category: OrionShowcaseCategory.navigation,
      icon: Icons.view_week_outlined,
      builder: (BuildContext context) => const OrionSegmentedShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'skeleton',
      title: 'Skeleton',
      subtitle:
          'Surface-token shimmer placeholders with reduced-motion fallback',
      category: OrionShowcaseCategory.display,
      icon: Icons.view_agenda_outlined,
      builder: (BuildContext context) => const OrionSkeletonShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'slider',
      title: 'Slider',
      subtitle: 'A thumb that follows the finger and snaps on release',
      category: OrionShowcaseCategory.inputs,
      icon: Icons.tune_rounded,
      builder: (BuildContext context) => const OrionSliderShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'swipe',
      title: 'Swipe',
      subtitle: 'A row that reveals its actions under a drag',
      category: OrionShowcaseCategory.data,
      icon: Icons.swipe_left_outlined,
      builder: (BuildContext context) => const OrionSwipeShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'switch',
      title: 'Switch',
      subtitle: 'A thumb that slides on a quiet track',
      category: OrionShowcaseCategory.inputs,
      icon: Icons.toggle_on_outlined,
      builder: (BuildContext context) => const OrionSwitchShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'tabs',
      title: 'Tabs',
      subtitle:
          'Kinetic stretching indicator, zero-ghosting tabs, and PageView sync',
      category: OrionShowcaseCategory.navigation,
      icon: Icons.tab_rounded,
      builder: (BuildContext context) => const OrionTabsShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'text-field',
      title: 'Text field',
      subtitle: 'A single line with a quiet focus ring',
      category: OrionShowcaseCategory.inputs,
      icon: Icons.text_fields_rounded,
      builder: (BuildContext context) => const OrionTextFieldShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'toast',
      title: 'Toast',
      subtitle: 'A perspective card stack that expands on hold',
      category: OrionShowcaseCategory.overlays,
      icon: Icons.layers_outlined,
      builder: (BuildContext context) => const OrionToastShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'tooltip',
      title: 'Tooltip',
      subtitle: 'Anchor-aware guidance with spring glide and autonomous carets',
      category: OrionShowcaseCategory.overlays,
      icon: Icons.chat_bubble_outline_rounded,
      builder: (BuildContext context) => const OrionTooltipShowcaseScreen(),
    ),
    OrionShowcaseEntry(
      slug: 'wheel',
      title: 'Wheel',
      subtitle: 'A picker that rolls and snaps to a detent',
      category: OrionShowcaseCategory.data,
      icon: Icons.donut_large_rounded,
      builder: (BuildContext context) => const OrionWheelShowcaseScreen(),
    ),
  ];

  /// Returns entries belonging to [category] in alphabetical order.
  static List<OrionShowcaseEntry> entriesForCategory(
    OrionShowcaseCategory category,
  ) => entries
      .where((OrionShowcaseEntry e) => e.category == category)
      .toList(growable: false);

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

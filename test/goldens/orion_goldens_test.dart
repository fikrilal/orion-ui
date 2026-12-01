import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orion_ui/orion_ui.dart';

import 'golden_test_helper.dart';

void main() {
  // Linux-pinned goldens match GitHub Actions (`ubuntu-latest`, Flutter 3.41.4)
  // pixel-for-pixel without cross-OS font rasterizer drift on macOS/Windows.
  final bool skipNonLinux = !Platform.isLinux;

  group('Orion UI Light vs Dark Goldens', () {
    testWidgets(
      'controls: buttons, badges, chips, switches, checkboxes, and radios',
      skip: skipNonLinux,
      (WidgetTester tester) async {
        await expectLightDarkGolden(
          tester,
          name: 'controls_light_dark',
          size: const Size(880, 440),
          builder: (BuildContext context, bool isDark) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    OrionButton(label: 'Primary', onPressed: () {}),
                    OrionButton(
                      label: 'Bordered',
                      variant: OrionButtonVariant.bordered,
                      onPressed: () {},
                    ),
                    OrionButton(
                      label: 'Flat',
                      variant: OrionButtonVariant.flat,
                      onPressed: () {},
                    ),
                    OrionButton(
                      size: OrionButtonSize.small,
                      onPressed: () {},
                      child: const Icon(Icons.add, size: 18),
                    ),
                    const OrionButton(label: 'Disabled', onPressed: null),
                  ],
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    const OrionBadge(label: 'Neutral'),
                    const OrionBadge(
                      label: 'Primary',
                      variant: OrionBadgeVariant.primary,
                    ),
                    const OrionBadge(
                      label: 'Secondary',
                      variant: OrionBadgeVariant.secondary,
                    ),
                    const OrionBadge(
                      label: 'Error',
                      variant: OrionBadgeVariant.error,
                    ),
                    const OrionBadge(
                      label: 'Outline',
                      variant: OrionBadgeVariant.outline,
                    ),
                    const OrionBadge.count(
                      value: 128,
                      variant: OrionBadgeVariant.error,
                    ),
                    OrionBadge.dot(variant: OrionBadgeVariant.primary),
                  ],
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    OrionChip(
                      text: 'Draft',
                      selected: false,
                      onSelected: (_) {},
                    ),
                    OrionChip(text: 'Live', selected: true, onSelected: (_) {}),
                    OrionChip(
                      selected: true,
                      showCheckmark: false,
                      onSelected: (_) {},
                      label: const Icon(Icons.bolt_rounded, size: 16),
                    ),
                    OrionChip(
                      text: 'Removable',
                      selected: false,
                      onSelected: null,
                      onDeleted: () {},
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: <Widget>[
                    OrionSwitch(value: false, onChanged: (_) {}),
                    const SizedBox(width: 12),
                    OrionSwitch(value: true, onChanged: (_) {}),
                    const SizedBox(width: 12),
                    OrionSwitch(
                      value: true,
                      activeIcon: const Icon(Icons.check_rounded),
                      onChanged: (_) {},
                    ),
                    const SizedBox(width: 12),
                    const OrionSwitch(value: true, onChanged: null),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: <Widget>[
                    OrionCheckbox(
                      value: true,
                      label: 'Checked',
                      onChanged: (_) {},
                    ),
                    const SizedBox(width: 12),
                    OrionCheckbox(
                      value: false,
                      label: 'Idle',
                      onChanged: (_) {},
                    ),
                    const SizedBox(width: 12),
                    OrionCheckbox(
                      value: null,
                      label: 'Mixed',
                      onChanged: (_) {},
                    ),
                    const SizedBox(width: 12),
                    OrionCheckbox(
                      value: true,
                      error: true,
                      label: 'Error',
                      onChanged: (_) {},
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: <Widget>[
                    OrionRadio(value: true, label: 'Active', onChanged: (_) {}),
                    const SizedBox(width: 16),
                    OrionRadio(value: false, label: 'Idle', onChanged: (_) {}),
                    const SizedBox(width: 16),
                    OrionRadio(
                      value: true,
                      error: true,
                      label: 'Error',
                      onChanged: (_) {},
                    ),
                  ],
                ),
              ],
            );
          },
        );
      },
    );

    testWidgets(
      'inputs: text fields, OTP field, sliders, and dropdown',
      skip: skipNonLinux,
      (WidgetTester tester) async {
        final OrionOtpController lightOtp = OrionOtpController(
          initialValue: '1234',
        );
        final OrionOtpController darkOtp = OrionOtpController(
          initialValue: '1234',
        );
        addTearDown(() {
          lightOtp.dispose();
          darkOtp.dispose();
        });

        await expectLightDarkGolden(
          tester,
          name: 'inputs_light_dark',
          size: const Size(880, 590),
          builder: (BuildContext context, bool isDark) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const OrionTextField(
                  initialValue: 'ada@orion.dev',
                  label: 'Work email',
                  prefix: Icon(Icons.mail_outline_rounded),
                ),
                const SizedBox(height: 14),
                const OrionTextField(
                  variant: OrionTextFieldVariant.filled,
                  initialValue: 'invalid-handle',
                  label: 'Handle',
                  error: 'Must start with @',
                ),
                const SizedBox(height: 18),
                OrionOtpField(
                  controller: isDark ? darkOtp : lightOtp,
                  length: 6,
                  groupLength: 3,
                  label: 'Verification code',
                ),
                const SizedBox(height: 20),
                OrionSlider(
                  value: 0.65,
                  step: 0.25,
                  showTicks: true,
                  onChanged: (_) {},
                ),
                const SizedBox(height: 12),
                OrionRangeSlider(
                  values: const RangeValues(0.2, 0.75),
                  onChanged: (_) {},
                ),
                const SizedBox(height: 16),
                OrionDropdown<String>(
                  value: 'staging',
                  label: 'Environment',
                  options: const <OrionDropdownOption<String>>[
                    OrionDropdownOption<String>(
                      value: 'staging',
                      label: 'Staging',
                    ),
                    OrionDropdownOption<String>(
                      value: 'prod',
                      label: 'Production',
                    ),
                  ],
                  onChanged: (_) {},
                ),
              ],
            );
          },
        );
      },
    );

    testWidgets(
      'navigation & tabs: floating bar, expanding inline 99+ badge, segments, and tabs',
      skip: skipNonLinux,
      (WidgetTester tester) async {
        const List<OrionNavigationDestination> fiveDestinations =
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

        await expectLightDarkGolden(
          tester,
          name: 'navigation_tabs_light_dark',
          size: const Size(880, 520),
          builder: (BuildContext context, bool isDark) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OrionNavigationBar(
                  selectedIndex: 0,
                  onChanged: (_) {},
                  useSafeArea: false,
                  destinations: const <OrionNavigationDestination>[
                    OrionNavigationDestination(
                      icon: Icon(Icons.chat_bubble_outline),
                      selectedIcon: Icon(Icons.chat_bubble),
                      label: 'Chats',
                      badgeCount: 12,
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
                  ],
                ),
                const SizedBox(height: 18),
                OrionNavigationBar(
                  selectedIndex: 0,
                  onChanged: (_) {},
                  useSafeArea: false,
                  style: OrionNavigationBarStyle.from(
                    labelMode: OrionNavigationLabelMode.selected,
                  ),
                  destinations: fiveDestinations,
                ),
                const SizedBox(height: 18),
                OrionNavigationBar(
                  selectedIndex: 2,
                  onChanged: (_) {},
                  useSafeArea: false,
                  style: OrionNavigationBarStyle.from(
                    labelMode: OrionNavigationLabelMode.selected,
                  ),
                  destinations: fiveDestinations,
                ),
                const SizedBox(height: 24),
                OrionSegmentedControl<String>(
                  value: 'live',
                  onChanged: (_) {},
                  segments: const <OrionSegment<String>>[
                    OrionSegment<String>(
                      value: 'overview',
                      label: Text('Overview'),
                    ),
                    OrionSegment<String>(
                      value: 'live',
                      label: Text('Live'),
                      badge: Text('3'),
                    ),
                    OrionSegment<String>(
                      value: 'tickets',
                      label: Text('Tickets'),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                OrionTabs<String>(
                  value: 'overview',
                  variant: OrionTabsVariant.underline,
                  onChanged: (_) {},
                  tabs: const <OrionTab<String>>[
                    OrionTab<String>(
                      value: 'overview',
                      label: 'Overview',
                      icon: Icon(Icons.dashboard_rounded),
                    ),
                    OrionTab<String>(value: 'activity', label: 'Activity'),
                    OrionTab<String>(
                      value: 'pulls',
                      label: 'Pulls',
                      badge: OrionBadge.count(value: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                OrionTabs<String>(
                  value: 'pulls',
                  variant: OrionTabsVariant.pill,
                  onChanged: (_) {},
                  tabs: const <OrionTab<String>>[
                    OrionTab<String>(value: 'overview', label: 'Overview'),
                    OrionTab<String>(value: 'activity', label: 'Activity'),
                    OrionTab<String>(
                      value: 'pulls',
                      label: 'Pulls',
                      badge: OrionBadge.count(value: 12),
                    ),
                  ],
                ),
              ],
            );
          },
        );
      },
    );

    testWidgets(
      'surfaces: dialog, destructive CTA contrast, and bottom sheet',
      skip: skipNonLinux,
      (WidgetTester tester) async {
        await expectLightDarkGolden(
          tester,
          name: 'surfaces_light_dark',
          size: const Size(880, 590),
          builder: (BuildContext context, bool isDark) {
            final ColorScheme scheme = Theme.of(context).colorScheme;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OrionDialog(
                  icon: Icon(
                    Icons.delete_forever_rounded,
                    size: 32,
                    color: scheme.error,
                  ),
                  title: 'Delete Workspace?',
                  description:
                      'This permanently removes all repositories and cannot be undone.',
                  actions: <OrionDialogAction>[
                    OrionDialogAction.cancel(onPressed: () {}),
                    OrionDialogAction.destructive(
                      label: 'Delete',
                      onPressed: () {},
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: Container(
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(OrionRadii.radius16),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: OrionBottomSheet(
                      variant: OrionBottomSheetVariant.floating,
                      detents: const <double>[0.85],
                      initialDetentIndex: 0,
                      title: 'Quick Actions',
                      subtitle: 'Floating modal sheet surface',
                      showCloseButton: true,
                      builder: (BuildContext context, ScrollController scroll) {
                        return Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child: OrionButton(
                                  label: 'Cancel',
                                  variant: OrionButtonVariant.bordered,
                                  isExpanded: true,
                                  onPressed: () {},
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: OrionButton(
                                  label: 'Confirm',
                                  isExpanded: true,
                                  onPressed: () {},
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    testWidgets(
      'pickers & feedback: calendar range, 3D wheel, progress, accordion, and counter',
      skip: skipNonLinux,
      (WidgetTester tester) async {
        await expectLightDarkGolden(
          tester,
          name: 'pickers_feedback_light_dark',
          size: const Size(920, 740),
          builder: (BuildContext context, bool isDark) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OrionCalendar.range(
                  initialMonth: DateTime(2024, 3),
                  showTodayButton: false,
                  rangeValue: DateTimeRange(
                    start: DateTime(2024, 3, 10),
                    end: DateTime(2024, 3, 18),
                  ),
                  onRangeChanged: (_) {},
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    SizedBox(
                      width: 170,
                      child: OrionWheelPicker<String>(
                        value: 'March',
                        visibleItemCount: 3,
                        looping: true,
                        onChanged: (_) {},
                        items: const <OrionWheelItem<String>>[
                          OrionWheelItem<String>(
                            value: 'January',
                            label: Text('January'),
                          ),
                          OrionWheelItem<String>(
                            value: 'February',
                            label: Text('February'),
                          ),
                          OrionWheelItem<String>(
                            value: 'March',
                            label: Text('March'),
                          ),
                          OrionWheelItem<String>(
                            value: 'April',
                            label: Text('April'),
                          ),
                          OrionWheelItem<String>(
                            value: 'May',
                            label: Text('May'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const OrionLinearProgress(
                            value: 0.65,
                            bufferedValue: 0.85,
                          ),
                          const SizedBox(height: 12),
                          const OrionSegmentedProgress(count: 4, value: 2.5),
                          const SizedBox(height: 14),
                          Row(
                            children: <Widget>[
                              const OrionCircularProgress(
                                value: 0.72,
                                size: 36,
                              ),
                              const SizedBox(width: 14),
                              OrionCounter(
                                value: 1240.50,
                                fractionDigits: 2,
                                thousandSeparator: ',',
                                prefix: r'$',
                                textStyle: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                OrionAccordion(
                  title: 'Delivery details',
                  expanded: true,
                  onExpandedChanged: (_) {},
                  child: const Text('Arrives between 09:00 and 12:00.'),
                ),
              ],
            );
          },
        );
      },
    );

    testWidgets(
      'primitives & brand accent: avatars, avatar groups, skeletons, and accented controls',
      skip: skipNonLinux,
      (WidgetTester tester) async {
        await expectLightDarkGolden(
          tester,
          name: 'avatars_skeletons_accent_light_dark',
          size: const Size(880, 430),
          builder: (BuildContext context, bool isDark) {
            final ThemeData brandTheme = isDark
                ? OrionTheme.dark(accent: const Color(0xFF4F46E5))
                : OrionTheme.light(accent: const Color(0xFF4F46E5));

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    OrionAvatar(
                      name: 'Ada Lovelace',
                      size: OrionAvatarSize.extraSmall,
                    ),
                    OrionAvatar(
                      name: 'Grace Hopper',
                      size: OrionAvatarSize.small,
                      status: OrionAvatarStatus.online,
                    ),
                    OrionAvatar(
                      name: 'Alan Turing',
                      size: OrionAvatarSize.medium,
                      status: OrionAvatarStatus.away,
                    ),
                    OrionAvatar(
                      size: OrionAvatarSize.large,
                      status: OrionAvatarStatus.busy,
                    ),
                    OrionAvatar(
                      name: 'Orion UI',
                      size: OrionAvatarSize.large,
                      shape: OrionAvatarShape.rounded,
                      status: OrionAvatarStatus.offline,
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                const Row(
                  children: <Widget>[
                    OrionAvatarGroup(
                      maxVisible: 4,
                      size: OrionAvatarSize.medium,
                      avatars: <OrionAvatar>[
                        OrionAvatar(name: 'Ada Lovelace'),
                        OrionAvatar(name: 'Grace Hopper'),
                        OrionAvatar(name: 'Alan Turing'),
                        OrionAvatar(name: 'Margaret Hamilton'),
                        OrionAvatar(name: 'Linus Torvalds'),
                        OrionAvatar(name: 'Ken Thompson'),
                      ],
                    ),
                    SizedBox(width: 20),
                    OrionAvatarGroup(
                      maxVisible: 2,
                      size: OrionAvatarSize.small,
                      shape: OrionAvatarShape.rounded,
                      avatars: <OrionAvatar>[
                        OrionAvatar(name: 'Design Ops'),
                        OrionAvatar(name: 'Core Kit'),
                        OrionAvatar(name: 'QA Squad'),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                OrionSkeletonScope(
                  child: Row(
                    children: <Widget>[
                      OrionSkeleton.circle(size: 44),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: OrionSkeleton.text(
                          lines: 2,
                          lineHeight: 13,
                          spacing: 7,
                          lastLineWidthFactor: 0.6,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const OrionSkeleton(height: 44),
                const SizedBox(height: 22),
                Theme(
                  data: brandTheme,
                  child: Builder(
                    builder: (BuildContext brandedContext) {
                      final ColorScheme branded = Theme.of(
                        brandedContext,
                      ).colorScheme;
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: branded.primaryContainer,
                          borderRadius: BorderRadius.circular(
                            OrionRadii.radius12,
                          ),
                        ),
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: <Widget>[
                            OrionButton(label: 'Brand CTA', onPressed: () {}),
                            OrionSwitch(value: true, onChanged: (_) {}),
                            const OrionBadge(
                              label: 'Indigo Accent',
                              variant: OrionBadgeVariant.primary,
                            ),
                            Text(
                              'AA Container Ink',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: branded.onPrimaryContainer,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  });
}

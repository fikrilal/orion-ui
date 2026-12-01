import 'package:flutter/material.dart';
import 'package:orion_ui/orion_ui.dart';

import 'package:orion_ui_example/showcase/orion_showcase_scaffold.dart';
import 'package:orion_ui_example/site/orion_site_header.dart';
import 'package:orion_ui_example/site/orion_site_route.dart';

/// shadcn/ui v4-inspired landing page featuring an editorial monochrome hero,
/// live brand-accent preview strip, and a 3-column interactive bento showcase
/// built entirely from real Orion UI components.
class OrionLandingPage extends StatefulWidget {
  const OrionLandingPage({
    super.key,
    required this.themeController,
    required this.onNavigate,
  });

  final OrionShowcaseThemeController themeController;
  final ValueChanged<OrionSiteRoute> onNavigate;

  @override
  State<OrionLandingPage> createState() => _OrionLandingPageState();
}

class _OrionLandingPageState extends State<OrionLandingPage> {
  final OrionToastController _toastController = OrionToastController();
  final TextEditingController _projectNameController = TextEditingController(
    text: 'orion-cloud',
  );
  final OrionOtpController _otpController = OrionOtpController(
    initialValue: '4829',
  );

  bool _pushAlerts = true;
  bool _digestEmail = false;
  bool _edgeCache = true;
  String _region = 'sin1';
  String _environment = 'staging';
  double _replicas = 0.65;
  int _deployCount = 1284;
  DateTime _releaseDate = DateTime(2026, 3, 18);
  String _archTab = 'tokens';
  bool _accPhysics = true;
  bool _accZeroDeps = false;
  final Set<String> _activeFilters = <String>{'Springs', 'Dark mode'};

  @override
  void dispose() {
    _toastController.dispose();
    _projectNameController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  void _triggerDeployToast() {
    final String name = _projectNameController.text.trim().isEmpty
        ? 'orion-cloud'
        : _projectNameController.text.trim();
    setState(() => _deployCount += 1);
    OrionToast.success(
      'Deployed $name',
      description:
          'Live in $_region ($_environment) with edge cache ${_edgeCache ? "on" : "off"}.',
      controller: _toastController,
    );
  }

  void _triggerOtpToast() {
    final String code = _otpController.value;
    if (code.length < 6) {
      OrionToast.show(
        'Enter all 6 digits',
        description: 'Currently $code (${code.length}/6 filled).',
        status: OrionToastStatus.warning,
        controller: _toastController,
      );
      return;
    }
    OrionToast.success(
      'Session verified',
      description: '2FA token $code confirmed.',
      controller: _toastController,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;
    final double width = MediaQuery.sizeOf(context).width;
    final bool wide = width >= 1120.0;
    final bool medium = width >= 720.0;

    return OrionToaster(
      controller: _toastController,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // ── Hero Section ─────────────────────────────────────────────
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: kOrionSiteMaxWidth),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    medium ? OrionSpacing.space24 : OrionSpacing.space16,
                    wide ? 72.0 : 44.0,
                    medium ? OrionSpacing.space24 : OrionSpacing.space16,
                    wide ? 56.0 : 36.0,
                  ),
                  child: Column(
                    children: <Widget>[
                      // Announcement pill
                      OrionPressable(
                        key: const ValueKey<String>('landing-announcement'),
                        onTap: () => widget.onNavigate(
                          const OrionSiteRoute.docs('theming'),
                        ),
                        pressedScale: 0.98,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainer,
                            borderRadius: BorderRadius.circular(
                              OrionRadii.radiusPill,
                            ),
                            border: Border.all(color: scheme.outlineVariant),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Container(
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: scheme.primary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  'shadcn/ui v4 tokens + WCAG AA brand accents',
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w500,
                                    color: scheme.onSurface,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Icon(
                                Icons.arrow_forward_rounded,
                                size: 13,
                                color: scheme.onSurfaceVariant,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: OrionSpacing.space20),

                      // Display Headline
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 760),
                        child: Text(
                          'Spring-driven Flutter UI.\nZero dependencies.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: wide ? 50 : (medium ? 40 : 32),
                            fontWeight: FontWeight.w700,
                            letterSpacing: wide ? -1.6 : -1.0,
                            height: 1.08,
                            color: scheme.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(height: OrionSpacing.space16),

                      // Subheadline
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 620),
                        child: Text(
                          '26 physics-driven widgets built directly on Flutter primitives. '
                          'Authentic shadcn/ui neutral light & dark surfaces, tactile springs, '
                          'and 3-layer styling out of the box.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: medium ? 17 : 15,
                            height: 1.55,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(height: OrionSpacing.space24),

                      // Primary & Secondary CTAs
                      Wrap(
                        spacing: OrionSpacing.space12,
                        runSpacing: OrionSpacing.space8,
                        alignment: WrapAlignment.center,
                        children: <Widget>[
                          OrionButton(
                            key: const ValueKey<String>('landing-get-started'),
                            label: 'Get Started',
                            variant: OrionButtonVariant.solid,
                            size: OrionButtonSize.medium,
                            onPressed: () => widget.onNavigate(
                              const OrionSiteRoute.docs('installation'),
                            ),
                          ),
                          OrionButton(
                            key: const ValueKey<String>(
                              'landing-browse-components',
                            ),
                            label: 'Browse Components',
                            variant: OrionButtonVariant.bordered,
                            size: OrionButtonSize.medium,
                            onPressed: () => widget.onNavigate(
                              const OrionSiteRoute.componentsIndex(),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: OrionSpacing.space24),

                      // Live Brand Accent Strip
                      Wrap(
                        spacing: OrionSpacing.space12,
                        runSpacing: OrionSpacing.space8,
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          Text(
                            'Live theme:',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          OrionShowcaseAccentSwatches(
                            controller: widget.themeController,
                            swatchSize: 18,
                            spacing: 6,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // ── Live Interactive Bento Showcase ──────────────────────────
            Container(
              decoration: BoxDecoration(
                color: isDark ? scheme.surface : scheme.surfaceContainerLow,
                border: isDark
                    ? Border(bottom: BorderSide(color: scheme.outlineVariant))
                    : Border(
                        top: BorderSide(color: scheme.outlineVariant),
                        bottom: BorderSide(color: scheme.outlineVariant),
                      ),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: kOrionSiteMaxWidth,
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: medium
                          ? OrionSpacing.space24
                          : OrionSpacing.space16,
                      vertical: wide ? 40.0 : 24.0,
                    ),
                    child: _buildBentoGrid(
                      scheme: scheme,
                      wide: wide,
                      medium: medium,
                    ),
                  ),
                ),
              ),
            ),

            // ── Compact Editorial Footer ─────────────────────────────────
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: kOrionSiteMaxWidth),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: medium
                        ? OrionSpacing.space24
                        : OrionSpacing.space16,
                    vertical: OrionSpacing.space24,
                  ),
                  child: Wrap(
                    spacing: OrionSpacing.space24,
                    runSpacing: OrionSpacing.space12,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Text(
                        'orion/ui · MIT License · Zero-dependency Flutter UI kit',
                        style: TextStyle(
                          fontSize: 13,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      Wrap(
                        spacing: OrionSpacing.space16,
                        children: <Widget>[
                          _FooterLink(
                            label: 'Docs',
                            onTap: () =>
                                widget.onNavigate(const OrionSiteRoute.docs()),
                          ),
                          _FooterLink(
                            label: 'Installation',
                            onTap: () => widget.onNavigate(
                              const OrionSiteRoute.docs('installation'),
                            ),
                          ),
                          _FooterLink(
                            label: 'Theming',
                            onTap: () => widget.onNavigate(
                              const OrionSiteRoute.docs('theming'),
                            ),
                          ),
                          _FooterLink(
                            label: 'Components',
                            onTap: () => widget.onNavigate(
                              const OrionSiteRoute.componentsIndex(),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBentoGrid({
    required ColorScheme scheme,
    required bool wide,
    required bool medium,
  }) {
    final Widget teamCard = _buildTeamWorkspaceCard(scheme);
    final Widget otpCard = _buildOtpCard(scheme);
    final Widget calendarCard = _buildCalendarCard(scheme);
    final Widget metricsCard = _buildMetricsCard(scheme);
    final Widget projectCard = _buildProjectFormCard(scheme);
    final Widget architectureCard = _buildArchitectureCard(scheme);

    const double gap = OrionSpacing.space20;

    if (wide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              children: <Widget>[
                teamCard,
                const SizedBox(height: gap),
                otpCard,
              ],
            ),
          ),
          const SizedBox(width: gap),
          Expanded(
            child: Column(
              children: <Widget>[
                metricsCard,
                const SizedBox(height: gap),
                calendarCard,
              ],
            ),
          ),
          const SizedBox(width: gap),
          Expanded(
            child: Column(
              children: <Widget>[
                projectCard,
                const SizedBox(height: gap),
                architectureCard,
              ],
            ),
          ),
        ],
      );
    }

    if (medium) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              children: <Widget>[
                teamCard,
                const SizedBox(height: gap),
                metricsCard,
                const SizedBox(height: gap),
                otpCard,
              ],
            ),
          ),
          const SizedBox(width: gap),
          Expanded(
            child: Column(
              children: <Widget>[
                projectCard,
                const SizedBox(height: gap),
                calendarCard,
                const SizedBox(height: gap),
                architectureCard,
              ],
            ),
          ),
        ],
      );
    }

    return Column(
      children: <Widget>[
        teamCard,
        const SizedBox(height: gap),
        projectCard,
        const SizedBox(height: gap),
        metricsCard,
        const SizedBox(height: gap),
        otpCard,
        const SizedBox(height: gap),
        calendarCard,
        const SizedBox(height: gap),
        architectureCard,
      ],
    );
  }

  Widget _buildTeamWorkspaceCard(ColorScheme scheme) {
    return _BentoCard(
      title: 'Workspace Access',
      subtitle: 'Avatars, badges, switches, and tactile actions',
      onInspect: () =>
          widget.onNavigate(const OrionSiteRoute.component('avatar')),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const OrionAvatarGroup(
                maxVisible: 4,
                size: OrionAvatarSize.medium,
                avatars: <OrionAvatar>[
                  OrionAvatar(
                    name: 'Ada Lovelace',
                    status: OrionAvatarStatus.online,
                  ),
                  OrionAvatar(
                    name: 'Grace Hopper',
                    status: OrionAvatarStatus.online,
                  ),
                  OrionAvatar(
                    name: 'Alan Turing',
                    status: OrionAvatarStatus.away,
                  ),
                  OrionAvatar(
                    name: 'Margaret Hamilton',
                    status: OrionAvatarStatus.busy,
                  ),
                  OrionAvatar(name: 'Donald Knuth'),
                  OrionAvatar(name: 'Ken Thompson'),
                ],
              ),
              const Spacer(),
              const OrionBadge(
                variant: OrionBadgeVariant.secondary,
                child: Text('6 members'),
              ),
            ],
          ),
          const SizedBox(height: OrionSpacing.space16),
          const Wrap(
            spacing: OrionSpacing.space8,
            runSpacing: OrionSpacing.space8,
            children: <Widget>[
              OrionBadge(
                variant: OrionBadgeVariant.primary,
                child: Text('Production'),
              ),
              OrionBadge(
                variant: OrionBadgeVariant.error,
                child: Text('2 Alerts'),
              ),
              OrionBadge(
                variant: OrionBadgeVariant.outline,
                child: Text('v0.2.1'),
              ),
            ],
          ),
          const SizedBox(height: OrionSpacing.space16),
          Divider(height: 1, color: scheme.outlineVariant),
          const SizedBox(height: OrionSpacing.space12),
          _ToggleRow(
            label: 'Deployment alerts',
            subtitle: 'Notify when builds finish',
            value: _pushAlerts,
            onChanged: (bool value) => setState(() => _pushAlerts = value),
          ),
          const SizedBox(height: OrionSpacing.space12),
          _ToggleRow(
            label: 'Weekly digest',
            subtitle: 'Summary sent every Monday',
            value: _digestEmail,
            onChanged: (bool value) => setState(() => _digestEmail = value),
          ),
        ],
      ),
    );
  }

  Widget _buildOtpCard(ColorScheme scheme) {
    return _BentoCard(
      title: 'Two-Factor Verification',
      subtitle: 'Spring-driven OTP slots with paste & backspace physics',
      onInspect: () =>
          widget.onNavigate(const OrionSiteRoute.component('otp-field')),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: OrionOtpField(
                controller: _otpController,
                length: 6,
                groupLength: 3,
                label: 'Authentication code',
              ),
            ),
          ),
          const SizedBox(height: OrionSpacing.space16),
          Row(
            children: <Widget>[
              Expanded(
                child: OrionButton(
                  key: const ValueKey<String>('landing-verify-cta'),
                  label: 'Verify code',
                  variant: OrionButtonVariant.solid,
                  size: OrionButtonSize.medium,
                  isExpanded: true,
                  onPressed: _triggerOtpToast,
                ),
              ),
              const SizedBox(width: OrionSpacing.space8),
              Tooltip(
                message: 'Reset code',
                child: OrionButton(
                  key: const ValueKey<String>('landing-otp-reset'),
                  variant: OrionButtonVariant.bordered,
                  size: OrionButtonSize.medium,
                  semanticLabel: 'Reset code',
                  style: OrionButtonStyle.from(
                    padding: EdgeInsets.zero,
                    minWidth: OrionSizing.controlHeightMedium,
                  ),
                  onPressed: () => _otpController.value = '4829',
                  child: const SizedBox(
                    width: OrionSizing.controlHeightMedium,
                    child: Center(child: Icon(Icons.refresh_rounded, size: 17)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricsCard(ColorScheme scheme) {
    final int replicaCount = (1 + (_replicas * 7).round()).clamp(1, 8);
    return _BentoCard(
      title: 'Live Deployment Scale',
      subtitle: 'Segments, rolling counter, spring slider, and progress',
      onInspect: () =>
          widget.onNavigate(const OrionSiteRoute.component('slider')),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          OrionSegmentedControl<String>(
            value: _environment,
            size: OrionSegmentedControlSize.small,
            segments: const <OrionSegment<String>>[
              OrionSegment<String>(value: 'preview', label: Text('Preview')),
              OrionSegment<String>(value: 'staging', label: Text('Staging')),
              OrionSegment<String>(value: 'prod', label: Text('Prod')),
            ],
            onChanged: (String next) => setState(() => _environment = next),
          ),
          const SizedBox(height: OrionSpacing.space16),
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'TOTAL RELEASES',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.7,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    OrionCounter(
                      value: _deployCount.toDouble(),
                      thousandSeparator: ',',
                      style: OrionCounterStyle(
                        textStyle: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.8,
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              OrionButton(
                label: '+1 Ship',
                variant: OrionButtonVariant.bordered,
                size: OrionButtonSize.small,
                onPressed: () => setState(() => _deployCount += 1),
              ),
            ],
          ),
          const SizedBox(height: OrionSpacing.space16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                'Edge replicas',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: scheme.onSurface,
                ),
              ),
              Text(
                '$replicaCount nodes',
                style: TextStyle(
                  fontSize: 12.5,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: OrionSpacing.space4),
          OrionSlider(
            value: _replicas,
            onChanged: (double value) => setState(() => _replicas = value),
          ),
          const SizedBox(height: OrionSpacing.space12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                'Cluster capacity',
                style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
              ),
              Text(
                '${(_replicas * 100).round()}%',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          OrionLinearProgress(value: _replicas),
        ],
      ),
    );
  }

  Widget _buildCalendarCard(ColorScheme scheme) {
    return _BentoCard(
      title: 'Release Window',
      subtitle: 'Interactive month grid with spring selection',
      onInspect: () =>
          widget.onNavigate(const OrionSiteRoute.component('calendar')),
      child: OrionCalendar(
        firstDate: DateTime(2025, 1, 1),
        lastDate: DateTime(2027, 12, 31),
        initialMonth: DateTime(_releaseDate.year, _releaseDate.month, 1),
        value: _releaseDate,
        onChanged: (DateTime date) => setState(() => _releaseDate = date),
      ),
    );
  }

  Widget _buildProjectFormCard(ColorScheme scheme) {
    return _BentoCard(
      title: 'Create Deployment',
      subtitle: 'Inputs, anchored dropdown, checkbox, and spring toast',
      onInspect: () =>
          widget.onNavigate(const OrionSiteRoute.component('text-field')),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          OrionTextField(
            controller: _projectNameController,
            label: 'Project slug',
            hint: 'e.g. orion-cloud',
            size: OrionTextFieldSize.small,
            prefix: const Icon(Icons.folder_outlined, size: 17),
          ),
          const SizedBox(height: OrionSpacing.space12),
          OrionDropdown<String>(
            label: 'Primary region',
            size: OrionDropdownSize.small,
            value: _region,
            options: const <OrionDropdownOption<String>>[
              OrionDropdownOption<String>(
                value: 'sin1',
                label: 'Singapore (sin1)',
              ),
              OrionDropdownOption<String>(
                value: 'fra1',
                label: 'Frankfurt (fra1)',
              ),
              OrionDropdownOption<String>(
                value: 'iad1',
                label: 'Washington D.C. (iad1)',
              ),
            ],
            onChanged: (String? next) {
              if (next != null) {
                setState(() => _region = next);
              }
            },
          ),
          const SizedBox(height: OrionSpacing.space12),
          OrionCheckbox(
            value: _edgeCache,
            label: 'Enable zero-cold-start edge cache',
            onChanged: (bool? next) =>
                setState(() => _edgeCache = next ?? false),
          ),
          const SizedBox(height: OrionSpacing.space16),
          OrionButton(
            key: const ValueKey<String>('landing-deploy-cta'),
            label: 'Deploy now',
            variant: OrionButtonVariant.solid,
            size: OrionButtonSize.medium,
            isExpanded: true,
            onPressed: _triggerDeployToast,
          ),
        ],
      ),
    );
  }

  Widget _buildArchitectureCard(ColorScheme scheme) {
    const List<String> tags = <String>[
      'Springs',
      'Dark mode',
      'Zero deps',
      'WCAG AA',
    ];
    return _BentoCard(
      title: 'Tokens, Tabs & Disclosure',
      subtitle: 'Tabs, selectable chips, and asymmetric spring accordions',
      onInspect: () =>
          widget.onNavigate(const OrionSiteRoute.component('tabs')),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          OrionTabs<String>(
            value: _archTab,
            onChanged: (String next) => setState(() => _archTab = next),
            tabs: const <OrionTab<String>>[
              OrionTab<String>(value: 'tokens', label: 'Tokens'),
              OrionTab<String>(value: 'springs', label: 'Springs'),
              OrionTab<String>(value: 'styling', label: '3-Layer'),
            ],
          ),
          const SizedBox(height: OrionSpacing.space12),
          Wrap(
            spacing: OrionSpacing.space8,
            runSpacing: OrionSpacing.space8,
            children: <Widget>[
              for (final String tag in tags)
                OrionChip(
                  label: Text(tag),
                  selected: _activeFilters.contains(tag),
                  onSelected: (bool on) {
                    setState(() {
                      if (on) {
                        _activeFilters.add(tag);
                      } else {
                        _activeFilters.remove(tag);
                      }
                    });
                  },
                ),
            ],
          ),
          const SizedBox(height: OrionSpacing.space12),
          Divider(height: 1, color: scheme.outlineVariant),
          OrionAccordion(
            header: const Text('Continuous spring physics'),
            expanded: _accPhysics,
            onExpandedChanged: (bool open) =>
                setState(() => _accPhysics = open),
            child: Text(
              'Every interaction runs on analytic critically/under-damped spring '
              'solvers with smooth gesture velocity handoff.',
              style: TextStyle(
                fontSize: 13,
                height: 1.45,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          Divider(height: 1, color: scheme.outlineVariant),
          OrionAccordion(
            header: const Text('Zero third-party packages'),
            expanded: _accZeroDeps,
            onExpandedChanged: (bool open) =>
                setState(() => _accZeroDeps = open),
            child: Text(
              'Depends strictly on the Flutter SDK — no transitive bloat, '
              'no version lockups, tree-shakes cleanly on mobile and web.',
              style: TextStyle(
                fontSize: 13,
                height: 1.45,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BentoCard extends StatelessWidget {
  const _BentoCard({
    required this.title,
    required this.subtitle,
    required this.onInspect,
    required this.child,
  });

  final String title;
  final String subtitle;
  final VoidCallback onInspect;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isDark = scheme.brightness == Brightness.dark;
    // Matches shadcn/ui v4 `ring-1 ring-foreground/5 dark:ring-foreground/10`:
    // an outer spread shadow composites 10% white over `#0A0A0A` (`#222222`)
    // instead of inside-border compositing over `#171717` (`#2E2E2E`).
    final Color ringColor = isDark
        ? scheme.outlineVariant
        : scheme.onSurface.withValues(alpha: 0.06);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(OrionSpacing.space20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(OrionRadii.radius24),
        boxShadow: <BoxShadow>[
          BoxShadow(color: ringColor, spreadRadius: 1.0, blurRadius: 0.0),
          if (!isDark)
            const BoxShadow(
              color: Color(0x0A000000),
              blurRadius: 8.0,
              offset: Offset(0, 2),
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.25,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: OrionSpacing.space8),
              Tooltip(
                message: 'Inspect component',
                child: OrionPressable(
                  onTap: onInspect,
                  pressedScale: 0.92,
                  child: SizedBox(
                    width: 28,
                    height: 28,
                    child: Center(
                      child: Icon(
                        Icons.north_east_rounded,
                        size: 14,
                        color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: OrionSpacing.space16),
          child,
        ],
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.label,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Row(
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  color: scheme.onSurface,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
        const SizedBox(width: OrionSpacing.space12),
        OrionSwitch(
          value: value,
          size: OrionSwitchSize.small,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _FooterLink extends StatelessWidget {
  const _FooterLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: OrionPressable(
        onTap: onTap,
        pressedScale: 0.97,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

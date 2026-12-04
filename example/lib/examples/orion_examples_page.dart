import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:orion_ui/orion_ui.dart';

import 'package:orion_ui_example/examples/stays/stays_app.dart';
import 'package:orion_ui_example/examples/transfers/transfers_app.dart';
import 'package:orion_ui_example/site/orion_site_header.dart';
import 'package:orion_ui_example/site/orion_site_route.dart';

/// Host page for `/examples/<slug>` showcasing full end-to-end real-world apps
/// built strictly with Orion UI components.
///
/// - On mobile viewports (`< 760px`), runs full-bleed natively beneath a
///   compact app switcher so physical devices experience authentic touch,
///   bottom sheets, and haptics without artificial chrome.
/// - On desktop viewports (`>= 760px`), provides an editorial toolbar with a
///   `Mobile` (412px) / `Wide` viewport toggle, clickable component badges,
///   and an isolated [Navigator] so sheets, dialogs, and toasts animate
///   cleanly inside the preview frame.
class OrionExamplesPage extends StatefulWidget {
  const OrionExamplesPage({
    super.key,
    required this.entry,
    required this.onNavigate,
  });

  final OrionExampleEntry entry;
  final ValueChanged<OrionSiteRoute> onNavigate;

  @override
  State<OrionExamplesPage> createState() => _OrionExamplesPageState();
}

class _OrionExamplesPageState extends State<OrionExamplesPage> {
  bool _mobileFrame = true;

  Widget _buildActiveApp() => switch (widget.entry.slug) {
    'transfers' => const OrionTransfersExampleApp(),
    _ => const OrionStaysExampleApp(),
  };

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final double width = MediaQuery.sizeOf(context).width;
    final bool isMobileHost = width < 760.0;

    if (isMobileHost) {
      return Column(
        children: <Widget>[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: OrionSpacing.space12,
              vertical: OrionSpacing.space8,
            ),
            decoration: BoxDecoration(
              color: scheme.surface,
              border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
            ),
            child: OrionSegmentedControl<String>(
              key: const ValueKey<String>('examples-app-switcher'),
              value: widget.entry.slug,
              size: OrionSegmentedControlSize.small,
              segments: const <OrionSegment<String>>[
                OrionSegment<String>(
                  value: 'stays',
                  label: Text('Stays'),
                  icon: Icon(Icons.villa_outlined, size: 15),
                ),
                OrionSegment<String>(
                  value: 'transfers',
                  label: Text('Transfers'),
                  icon: Icon(Icons.currency_exchange_rounded, size: 15),
                ),
              ],
              onChanged: (String slug) =>
                  widget.onNavigate(OrionSiteRoute.examples(slug)),
            ),
          ),
          Expanded(
            child: KeyedSubtree(
              key: ValueKey<String>('example-native-${widget.entry.slug}'),
              child: _buildActiveApp(),
            ),
          ),
        ],
      );
    }

    return Column(
      children: <Widget>[
        // Desktop editorial toolbar
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: scheme.surface,
            border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: kOrionSiteMaxWidth),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: OrionSpacing.space24,
                  vertical: OrionSpacing.space16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        spacing: OrionSpacing.space12,
                        runSpacing: OrionSpacing.space8,
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          OrionSegmentedControl<String>(
                            key: const ValueKey<String>(
                              'examples-app-switcher',
                            ),
                            value: widget.entry.slug,
                            expand: false,
                            size: OrionSegmentedControlSize.small,
                            segments: const <OrionSegment<String>>[
                              OrionSegment<String>(
                                value: 'stays',
                                label: Text('Stays (Airbnb)'),
                                icon: Icon(Icons.villa_outlined, size: 15),
                              ),
                              OrionSegment<String>(
                                value: 'transfers',
                                label: Text('Transfers (Wise)'),
                                icon: Icon(
                                  Icons.currency_exchange_rounded,
                                  size: 15,
                                ),
                              ),
                            ],
                            onChanged: (String slug) => widget.onNavigate(
                              OrionSiteRoute.examples(slug),
                            ),
                          ),
                          OrionSegmentedControl<bool>(
                            key: const ValueKey<String>(
                              'examples-viewport-switcher',
                            ),
                            value: _mobileFrame,
                            expand: false,
                            size: OrionSegmentedControlSize.small,
                            segments: const <OrionSegment<bool>>[
                              OrionSegment<bool>(
                                value: true,
                                label: Text('Mobile'),
                                icon: Icon(Icons.smartphone_rounded, size: 14),
                              ),
                              OrionSegment<bool>(
                                value: false,
                                label: Text('Wide'),
                                icon: Icon(
                                  Icons.desktop_mac_outlined,
                                  size: 14,
                                ),
                              ),
                            ],
                            onChanged: (bool value) =>
                                setState(() => _mobileFrame = value),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: OrionSpacing.space12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            widget.entry.subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.45,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        const SizedBox(width: OrionSpacing.space16),
                        Flexible(
                          child: Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: <Widget>[
                                for (final (String label, String slug)
                                    in widget.entry.components)
                                  _ComponentLinkPill(
                                    label: label,
                                    onTap: () => widget.onNavigate(
                                      OrionSiteRoute.component(slug),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // Interactive app canvas
        Expanded(
          child: ColoredBox(
            color: isDark ? scheme.surface : scheme.surfaceContainerLowest,
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final double maxH = constraints.maxHeight >= 320.0
                    ? math.max(240.0, constraints.maxHeight - 32.0)
                    : constraints.maxHeight;
                final double maxW = constraints.maxWidth >= 368.0
                    ? constraints.maxWidth - 48.0
                    : constraints.maxWidth;

                final double frameWidth = _mobileFrame
                    ? math.min(412.0, maxW)
                    : math.min(1120.0, maxW);
                final double frameHeight = _mobileFrame
                    ? math.min(780.0, maxH)
                    : maxH;

                return Center(
                  child: _ScopedViewportFrame(
                    key: ValueKey<String>('frame-${widget.entry.slug}'),
                    width: frameWidth,
                    height: frameHeight,
                    borderRadius: BorderRadius.circular(
                      _mobileFrame ? OrionRadii.radius24 : OrionRadii.radius16,
                    ),
                    child: _buildActiveApp(),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// Hosts a live mini-app inside a clipped surface with its own [MediaQuery]
/// size and isolated [Navigator] so modal sheets, dialogs, and toasts animate
/// within the preview viewport rather than escaping to the desktop window.
class _ScopedViewportFrame extends StatelessWidget {
  const _ScopedViewportFrame({
    super.key,
    required this.width,
    required this.height,
    required this.borderRadius,
    required this.child,
  });

  final double width;
  final double height;
  final BorderRadius borderRadius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final MediaQueryData parentMq = MediaQuery.of(context);

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: isDark
            ? const <BoxShadow>[
                BoxShadow(
                  color: Color(0x66000000),
                  blurRadius: 32,
                  offset: Offset(0, 14),
                ),
              ]
            : const <BoxShadow>[
                BoxShadow(
                  color: Color(0x14000000),
                  blurRadius: 28,
                  offset: Offset(0, 12),
                ),
                BoxShadow(
                  color: Color(0x0A000000),
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
      ),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: ClipRRect(
          borderRadius: borderRadius,
          child: MediaQuery(
            data: parentMq.copyWith(
              size: Size(width, height),
              padding: EdgeInsets.zero,
              viewPadding: EdgeInsets.zero,
              viewInsets: EdgeInsets.zero,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _ComponentLinkPill extends StatefulWidget {
  const _ComponentLinkPill({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  State<_ComponentLinkPill> createState() => _ComponentLinkPillState();
}

class _ComponentLinkPillState extends State<_ComponentLinkPill> {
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
        pressedScale: 0.96,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
          decoration: BoxDecoration(
            color: _hovered
                ? scheme.surfaceContainerHigh
                : scheme.surfaceContainer,
            borderRadius: BorderRadius.circular(OrionRadii.radiusPill),
            border: Border.all(
              color: _hovered ? scheme.outline : scheme.outlineVariant,
            ),
          ),
          child: Text(
            widget.label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: _hovered ? scheme.onSurface : scheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

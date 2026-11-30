import 'package:flutter/material.dart';
import 'package:orion_ui/orion_ui.dart';
import 'package:orion_ui_example/showcase/orion_showcase_kit.dart';
import 'package:orion_ui_example/showcase/orion_showcase_scaffold.dart';

/// Interactive playground for [OrionSkeleton] and [OrionSkeletonScope].
class OrionSkeletonShowcaseScreen extends StatefulWidget {
  const OrionSkeletonShowcaseScreen({super.key});

  @override
  State<OrionSkeletonShowcaseScreen> createState() =>
      _OrionSkeletonShowcaseScreenState();
}

class _OrionSkeletonShowcaseScreenState
    extends State<OrionSkeletonShowcaseScreen> {
  bool _isLoading = true;
  bool _animate = true;

  String get _snippet =>
      '''
OrionSkeletonScope(
  animate: $_animate,
  child: Row(
    children: [
      OrionSkeleton.circle(
        size: 40,
        isLoading: $_isLoading,
        child: const OrionAvatar(name: 'Jane Doe', size: OrionAvatarSize.medium),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: OrionSkeleton.text(
          lines: 2,
          lineHeight: 16,
          spacing: 8,
          isLoading: $_isLoading,
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Text('Jane Doe'), Text('Design Engineer')],
          ),
        ),
      ),
    ],
  ),
)''';

  @override
  Widget build(BuildContext context) {
    return OrionThemedScaffold(
      title: 'Orion Skeleton',
      builder: (BuildContext context) {
        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;
        final bool isDark = theme.brightness == Brightness.dark;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(bottom: OrionSpacing.space20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: OrionSpacing.space8,
                      vertical: OrionSpacing.space4,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? scheme.onSurface.withValues(alpha: 0.10)
                          : scheme.onSurface.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(
                        OrionRadii.radiusPill,
                      ),
                      border: Border.all(
                        color: isDark
                            ? scheme.outlineVariant.withValues(alpha: 0.20)
                            : scheme.outlineVariant.withValues(alpha: 0.35),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      'LOADING • SURFACE-TOKEN SHIMMER',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(height: OrionSpacing.space8),
                  Text(
                    'Rebuild-isolated CustomPainter shimmer placeholders derived from neutral surface tokens, synchronized via OrionSkeletonScope with automatic reduced-motion fallback.',
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.4,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),

            OrionShowcaseSection(
              title: 'Playground',
              subtitle:
                  'Toggle loading state to preview synchronized shimmer and smooth content reveal',
              child: OrionShowcasePanel(
                key: const ValueKey<String>(
                  'showcase-panel-skeleton-playground',
                ),
                preview: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    OrionSkeletonScope(
                      animate: _animate,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(OrionSpacing.space16),
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(
                            OrionRadii.radius12,
                          ),
                          border: Border.all(
                            color: isDark
                                ? scheme.outlineVariant.withValues(alpha: 0.15)
                                : scheme.outlineVariant.withValues(alpha: 0.30),
                            width: 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                OrionSkeleton.circle(
                                  size: 40,
                                  isLoading: _isLoading,
                                  child: const OrionAvatar(
                                    name: 'Jane Doe',
                                    size: OrionAvatarSize.medium,
                                    status: OrionAvatarStatus.online,
                                  ),
                                ),
                                const SizedBox(width: OrionSpacing.space12),
                                Expanded(
                                  child: OrionSkeleton.text(
                                    lines: 2,
                                    lineHeight: 16,
                                    spacing: 8,
                                    lastLineWidthFactor: 0.55,
                                    isLoading: _isLoading,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          'Jane Doe',
                                          style: TextStyle(
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w600,
                                            color: scheme.onSurface,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Lead Design Engineer · Orion UI',
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            color: scheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: OrionSpacing.space16),
                            OrionSkeleton(
                              height: 92,
                              borderRadius: BorderRadius.circular(
                                OrionRadii.radius12,
                              ),
                              isLoading: _isLoading,
                              child: Container(
                                constraints: const BoxConstraints(
                                  minHeight: 92,
                                ),
                                width: double.infinity,
                                padding: const EdgeInsets.all(
                                  OrionSpacing.space16,
                                ),
                                decoration: BoxDecoration(
                                  color: scheme.surfaceContainerHigh,
                                  borderRadius: BorderRadius.circular(
                                    OrionRadii.radius12,
                                  ),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: <Widget>[
                                    Text(
                                      'Release 0.2.1 deployed',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: scheme.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'All unit, widget, and Light/Dark golden checks passed.',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: OrionSpacing.space20),
                    OrionSwitch(
                      value: _isLoading,
                      label: 'Loading state',
                      subtitle:
                          'Flip off to crossfade from skeleton into loaded content',
                      onChanged: (bool v) => setState(() => _isLoading = v),
                    ),
                    const SizedBox(height: OrionSpacing.space12),
                    OrionSwitch(
                      value: _animate,
                      label: 'Shimmer sweep',
                      subtitle:
                          'Disabling matches MediaQuery.disableAnimations fallback',
                      onChanged: (bool v) => setState(() => _animate = v),
                    ),
                  ],
                ),
                code: _snippet,
              ),
            ),
            const SizedBox(height: OrionSpacing.space24),

            OrionShowcaseSection(
              title: 'Primitives',
              subtitle: 'Box, circle, and multi-line text blocks',
              child: OrionShowcasePanel(
                preview: OrionSkeletonScope(
                  animate: _animate,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          const OrionSkeleton.circle(size: 36),
                          const SizedBox(width: OrionSpacing.space12),
                          const OrionSkeleton(width: 120, height: 16),
                          const Spacer(),
                          OrionSkeleton(
                            width: 56,
                            height: 24,
                            borderRadius: BorderRadius.circular(
                              OrionRadii.radiusPill,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: OrionSpacing.space16),
                      const OrionSkeleton.text(
                        lines: 3,
                        lastLineWidthFactor: 0.62,
                      ),
                    ],
                  ),
                ),
                code: '''
OrionSkeleton.circle(size: 36)
OrionSkeleton(width: 120, height: 16)
OrionSkeleton.text(lines: 3, lastLineWidthFactor: 0.62)''',
              ),
            ),
          ],
        );
      },
    );
  }
}

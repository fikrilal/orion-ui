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
      '''OrionSkeletonScope(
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
);''';

  @override
  Widget build(BuildContext context) {
    return OrionThemedScaffold(
      title: 'Orion Skeleton',
      description:
          'Rebuild-isolated CustomPainter shimmer placeholders derived from neutral surface tokens, synchronized via OrionSkeletonScope with automatic reduced-motion fallback.',
      builder: (BuildContext context) {
        final ColorScheme scheme = Theme.of(context).colorScheme;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            OrionShowcaseSection(
              title: 'Playground',
              subtitle:
                  'Toggle loading state to preview synchronized shimmer and smooth content reveal',
              child: OrionShowcasePanel(
                key: const ValueKey<String>('showcase-panel-playground'),
                centerPreview: false,
                minStageHeight: 0,
                stagePadding: const EdgeInsets.all(OrionSpacing.space20),
                preview: OrionSkeletonScope(
                  animate: _animate,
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
                                crossAxisAlignment: CrossAxisAlignment.start,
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
                          constraints: const BoxConstraints(minHeight: 92),
                          width: double.infinity,
                          padding: const EdgeInsets.all(OrionSpacing.space16),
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
                controls: OrionShowcaseControls(
                  children: <Widget>[
                    OrionSwitch(
                      value: _isLoading,
                      label: 'Loading state',
                      subtitle:
                          'Flip off to crossfade from skeleton into loaded content',
                      onChanged: (bool v) => setState(() => _isLoading = v),
                    ),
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
              code: '''const OrionSkeleton.circle(size: 36)
const OrionSkeleton(width: 120, height: 16)
const OrionSkeleton.text(lines: 3, lastLineWidthFactor: 0.62)''',
              child: OrionSkeletonScope(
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
            ),
            const SizedBox(height: OrionSpacing.space24),

            OrionShowcaseSection(
              title: 'Synchronized List Rows',
              subtitle:
                  'Multiple rows sharing one OrionSkeletonScope animation clock',
              code: '''OrionSkeletonScope(
  child: Column(
    children: [
      for (int i = 0; i < 2; i++)
        Row(
          children: const [
            OrionSkeleton.circle(size: 36),
            SizedBox(width: 12),
            Expanded(
              child: OrionSkeleton.text(lines: 2, lastLineWidthFactor: 0.5),
            ),
          ],
        ),
    ],
  ),
);''',
              child: OrionSkeletonScope(
                animate: _animate,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    for (int i = 0; i < 2; i++) ...<Widget>[
                      if (i > 0) const SizedBox(height: OrionSpacing.space16),
                      const Row(
                        children: <Widget>[
                          OrionSkeleton.circle(size: 36),
                          SizedBox(width: OrionSpacing.space12),
                          Expanded(
                            child: OrionSkeleton.text(
                              lines: 2,
                              lineHeight: 14,
                              spacing: 6,
                              lastLineWidthFactor: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

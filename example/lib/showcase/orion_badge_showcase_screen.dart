import 'package:flutter/material.dart';
import 'package:orion_ui_example/showcase/orion_showcase_kit.dart';
import 'package:orion_ui_example/showcase/orion_showcase_scaffold.dart';
import 'package:orion_ui/orion_ui.dart';

/// Playground for [OrionBadge].
///
/// The hero playground at the top drives one badge through its variant, size,
/// and content axes with a live count stepper behind the Code tab, followed by
/// reference sections for variants, sizes, and content modes.
class OrionBadgeShowcaseScreen extends StatefulWidget {
  const OrionBadgeShowcaseScreen({super.key});

  @override
  State<OrionBadgeShowcaseScreen> createState() =>
      _OrionBadgeShowcaseScreenState();
}

enum _BadgeMode { label, count, dot }

class _OrionBadgeShowcaseScreenState extends State<OrionBadgeShowcaseScreen> {
  // Playground: the focused specimen's axes.
  OrionBadgeVariant _variant = OrionBadgeVariant.neutral;
  OrionBadgeSize _size = OrionBadgeSize.medium;
  _BadgeMode _mode = _BadgeMode.count;
  int _count = 8;

  String _variantLabel(OrionBadgeVariant variant) => switch (variant) {
    OrionBadgeVariant.neutral => 'Neutral',
    OrionBadgeVariant.primary => 'Primary',
    OrionBadgeVariant.secondary => 'Secondary',
    OrionBadgeVariant.error => 'Error',
    OrionBadgeVariant.outline => 'Outline',
  };

  String _sizeLabel(OrionBadgeSize size) => switch (size) {
    OrionBadgeSize.small => 'Small',
    OrionBadgeSize.medium => 'Medium',
    OrionBadgeSize.large => 'Large',
  };

  String _modeLabel(_BadgeMode mode) => switch (mode) {
    _BadgeMode.label => 'Label',
    _BadgeMode.count => 'Count',
    _BadgeMode.dot => 'Dot',
  };

  Widget _playgroundBadge() => switch (_mode) {
    _BadgeMode.label => OrionBadge(
      label: 'New',
      variant: _variant,
      size: _size,
    ),
    _BadgeMode.count => OrionBadge.count(
      value: _count,
      variant: _variant,
      size: _size,
    ),
    _BadgeMode.dot => OrionBadge.dot(variant: _variant),
  };

  /// The exact call the current controls produce.
  String get _snippet {
    final List<String> lines = <String>[
      switch (_mode) {
        _BadgeMode.label => 'OrionBadge(',
        _BadgeMode.count => 'OrionBadge.count(',
        _BadgeMode.dot => 'OrionBadge.dot(',
      },
    ];
    if (_variant != OrionBadgeVariant.neutral) {
      lines.add('  variant: OrionBadgeVariant.${_variant.name},');
    }
    if (_mode != _BadgeMode.dot && _size != OrionBadgeSize.medium) {
      lines.add('  size: OrionBadgeSize.${_size.name},');
    }
    switch (_mode) {
      case _BadgeMode.label:
        lines.add("  label: 'New',");
      case _BadgeMode.count:
        lines.add('  value: $_count,');
      case _BadgeMode.dot:
        break;
    }
    lines.add(')');
    return lines.join('\n');
  }

  @override
  Widget build(BuildContext context) {
    return OrionThemedScaffold(
      title: 'Orion Badges',
      description:
          'Small pill-shaped label, decorative status dot, or tabular count badge. Numbers morph and pop on immediate spring physics.',
      builder: (BuildContext context) {
        final ColorScheme scheme = Theme.of(context).colorScheme;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Hero Playground
            OrionShowcaseSection(
              title: 'Playground',
              subtitle:
                  'Interactive badge workbench with live count stepper and spring physics preview',
              child: OrionShowcasePanel(
                key: const ValueKey<String>('showcase-panel-playground'),
                centerPreview: true,
                preview: _playgroundBadge(),
                caption: _mode == _BadgeMode.count
                    ? 'Step count to trigger immediate spring pop'
                    : 'Live rendered badge preview',
                controls: OrionShowcaseControls(
                  children: <Widget>[
                    OrionShowcaseChoice<OrionBadgeVariant>(
                      label: 'Variant',
                      values: OrionBadgeVariant.values,
                      selected: _variant,
                      labelOf: _variantLabel,
                      onChanged: (OrionBadgeVariant value) =>
                          setState(() => _variant = value),
                    ),
                    if (_mode != _BadgeMode.dot)
                      OrionShowcaseChoice<OrionBadgeSize>(
                        label: 'Size',
                        values: OrionBadgeSize.values,
                        selected: _size,
                        labelOf: _sizeLabel,
                        onChanged: (OrionBadgeSize value) =>
                            setState(() => _size = value),
                      ),
                    OrionShowcaseChoice<_BadgeMode>(
                      label: 'Content',
                      values: _BadgeMode.values,
                      selected: _mode,
                      labelOf: _modeLabel,
                      onChanged: (_BadgeMode value) =>
                          setState(() => _mode = value),
                    ),
                    if (_mode == _BadgeMode.count)
                      Wrap(
                        spacing: OrionSpacing.space8,
                        runSpacing: OrionSpacing.space8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          OrionButton(
                            size: OrionButtonSize.small,
                            semanticLabel: 'Decrement count',
                            onPressed: _count > 0
                                ? () => setState(() => _count--)
                                : null,
                            child: const Icon(Icons.remove, size: 18),
                          ),
                          OrionButton(
                            size: OrionButtonSize.small,
                            semanticLabel: 'Increment count',
                            onPressed: () => setState(() => _count++),
                            child: const Icon(Icons.add, size: 18),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(
                              left: OrionSpacing.space4,
                            ),
                            child: Text(
                              'Count: $_count',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: scheme.onSurface,
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                code: _snippet,
              ),
            ),
            const SizedBox(height: OrionSpacing.space24),

            // Variants Section
            OrionShowcaseSection(
              title: 'Variants',
              subtitle:
                  'Color roles mapped to theme ColorScheme, plus an outline role',
              code: '''const OrionBadge(label: 'Neutral')
const OrionBadge(label: 'Primary', variant: OrionBadgeVariant.primary)
const OrionBadge(label: 'Secondary', variant: OrionBadgeVariant.secondary)
const OrionBadge(label: 'Error', variant: OrionBadgeVariant.error)
const OrionBadge(label: 'Outline', variant: OrionBadgeVariant.outline)''',
              child: Wrap(
                spacing: OrionSpacing.space12,
                runSpacing: OrionSpacing.space12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  for (final OrionBadgeVariant variant
                      in OrionBadgeVariant.values)
                    OrionBadge(
                      variant: variant,
                      child: Text(_variantLabel(variant)),
                    ),
                ],
              ),
            ),
            const SizedBox(height: OrionSpacing.space24),

            // Sizes Card
            OrionShowcaseSection(
              title: 'Sizes',
              subtitle:
                  'Small, Medium, and Large stepped padding and typography',
              card: true,
              child: Wrap(
                spacing: OrionSpacing.space12,
                runSpacing: OrionSpacing.space12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  for (final OrionBadgeSize size in OrionBadgeSize.values)
                    OrionBadge(size: size, child: Text(_sizeLabel(size))),
                ],
              ),
            ),
            const SizedBox(height: OrionSpacing.space24),

            // Content Modes Section
            OrionShowcaseSection(
              title: 'Content',
              subtitle:
                  'Text labels, tabular figures, capped maxCount ("99+"), and bare dots',
              code: '''const OrionBadge(label: 'Label')
const OrionBadge.count(value: 12)
const OrionBadge.count(value: 128, maxCount: 99)
OrionBadge.dot(variant: OrionBadgeVariant.primary)
OrionBadge.dot(variant: OrionBadgeVariant.error)''',
              child: Wrap(
                spacing: OrionSpacing.space12,
                runSpacing: OrionSpacing.space12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  const OrionBadge(child: Text('Label')),
                  const OrionBadge.count(value: 3),
                  const OrionBadge.count(value: 12),
                  const OrionBadge.count(value: 128, maxCount: 99),
                  OrionBadge.dot(variant: OrionBadgeVariant.primary),
                  OrionBadge.dot(variant: OrionBadgeVariant.error),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:orion_ui_example/showcase/orion_showcase_kit.dart';
import 'package:orion_ui_example/showcase/orion_showcase_scaffold.dart';
import 'package:orion_ui/orion_ui.dart';

class _Faq {
  const _Faq(this.question, this.answer);

  final String question;
  final String answer;
}

/// The trailing widgets the playground can swap in.
enum _AccordionTrailing { chevron, tune }

/// The instance-level skins the customization section demonstrates.
enum _AccordionSkin { standard, roomy, accent }

/// Playground for [OrionAccordion].
///
/// The hero playground at the top drives a live disclosure row and the shared
/// `Disabled` flag across every section below: a single controlled row, an
/// exclusive FAQ group, a custom trailing slot, and instance-level styling.
class OrionAccordionShowcaseScreen extends StatefulWidget {
  const OrionAccordionShowcaseScreen({super.key});

  @override
  State<OrionAccordionShowcaseScreen> createState() =>
      _OrionAccordionShowcaseScreenState();
}

class _OrionAccordionShowcaseScreenState
    extends State<OrionAccordionShowcaseScreen> {
  static const List<_Faq> _faq = <_Faq>[
    _Faq(
      'How does the reveal move?',
      'One spring drives the panel extent and the chevron together, so the two '
          'can never disagree.',
    ),
    _Faq(
      'Is the content rebuilt while it animates?',
      'No. The content is laid out at its natural height and only the clipped '
          'extent changes.',
    ),
    _Faq(
      'What happens with reduced motion?',
      'The panel is open or closed on the next frame and the chevron is already '
          'at its end angle.',
    ),
  ];

  // Flag: shared by every row on the page.
  bool _disabled = false;

  bool _single = false;
  int? _open;
  bool _custom = false;

  // Playground: the focused row's own axes.
  bool _playgroundExpanded = false;
  _AccordionTrailing _trailing = _AccordionTrailing.chevron;

  // Customization: the focused skin and its specimen.
  _AccordionSkin _skin = _AccordionSkin.standard;
  bool _skinned = false;

  /// One row under the shared flag.
  OrionAccordion _sample({
    String? title,
    Widget? header,
    required Widget child,
    required bool expanded,
    required ValueChanged<bool> onExpandedChanged,
    Widget? trailing,
    OrionAccordionStyle? style,
  }) {
    return OrionAccordion(
      title: title,
      header: header,
      trailing: trailing,
      expanded: expanded,
      onExpandedChanged: _disabled ? null : onExpandedChanged,
      style: style,
      child: child,
    );
  }

  /// The exact call the current controls produce.
  String get _snippet {
    final List<String> lines = <String>[
      'OrionAccordion(',
      "  title: 'Advanced options',",
      '  expanded: $_playgroundExpanded,',
    ];
    if (_trailing == _AccordionTrailing.tune) {
      lines.add('  trailing: const Icon(Icons.tune),');
    }
    lines.add(
      _disabled
          ? '  onExpandedChanged: null, // disabled'
          : '  onExpandedChanged: _onExpandedChanged,',
    );
    lines.add("  child: const Text('Delivery window: 09:00 - 12:00'),");
    lines.add(');');
    return lines.join('\n');
  }

  @override
  Widget build(BuildContext context) {
    return OrionThemedScaffold(
      title: 'Orion Accordion',
      description:
          'Controlled disclosure row. One spring drives the clip extent and chevron together with aligned insets and calm micro-press physics.',
      builder: (BuildContext context) {
        final ColorScheme scheme = Theme.of(context).colorScheme;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Hero Playground
            OrionShowcaseSection(
              title: 'Playground',
              subtitle:
                  'Live interactive specimen with configurable states, trailing slot, and code generator',
              child: OrionShowcasePanel(
                key: const ValueKey<String>('showcase-panel-playground'),
                centerPreview: false,
                minStageHeight: 0,
                stagePadding: const EdgeInsets.all(OrionSpacing.space20),
                preview: _sample(
                  title: 'Advanced options',
                  expanded: _playgroundExpanded,
                  onExpandedChanged: (bool value) =>
                      setState(() => _playgroundExpanded = value),
                  trailing: _trailing == _AccordionTrailing.tune
                      ? const Icon(Icons.tune)
                      : null,
                  child: Text(
                    'Delivery window: 09:00 - 12:00. Special handling instructions are noted on the parcel.',
                    style: TextStyle(
                      color: scheme.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                ),
                caption:
                    'Tap header to toggle disclosure with subtle press wash & crisp spring',
                controls: OrionShowcaseControls(
                  children: <Widget>[
                    OrionShowcaseChoice<bool>(
                      label: 'State',
                      values: const <bool>[false, true],
                      selected: _playgroundExpanded,
                      labelOf: (bool expanded) =>
                          expanded ? 'Expanded' : 'Collapsed',
                      onChanged: (bool value) =>
                          setState(() => _playgroundExpanded = value),
                    ),
                    OrionShowcaseChoice<_AccordionTrailing>(
                      label: 'Trailing',
                      values: _AccordionTrailing.values,
                      selected: _trailing,
                      labelOf: _trailingLabel,
                      onChanged: (_AccordionTrailing value) =>
                          setState(() => _trailing = value),
                    ),
                    OrionShowcaseFlagBar(
                      children: <Widget>[
                        OrionShowcaseToggle(
                          label: 'Disabled',
                          value: _disabled,
                          onChanged: (bool value) =>
                              setState(() => _disabled = value),
                        ),
                      ],
                    ),
                  ],
                ),
                code: _snippet,
              ),
            ),
            const SizedBox(height: OrionSpacing.space24),

            // Single Accordion
            OrionShowcaseSection(
              title: 'Single',
              subtitle:
                  'Independent disclosure row with aligned header and body copy',
              code: '''OrionAccordion(
  title: 'Delivery details',
  expanded: _expanded,
  onExpandedChanged: (bool open) => setState(() => _expanded = open),
  child: const Text('Left with the concierge, signed for at 09:40.'),
);''',
              child: _sample(
                title: 'Delivery details',
                expanded: _single,
                onExpandedChanged: (bool value) =>
                    setState(() => _single = value),
                child: Text(
                  'Left with the concierge, signed for at 09:40. The driver '
                  'photographed the parcel at the door.',
                  style: TextStyle(color: scheme.onSurfaceVariant, height: 1.4),
                ),
              ),
            ),
            const SizedBox(height: OrionSpacing.space24),

            // One Open at a Time
            OrionShowcaseSection(
              title: 'One open at a time',
              subtitle:
                  'Composed group where expanding one item cleanly collapses the previous',
              code: '''Column(
  children: [
    for (int i = 0; i < items.length; i++) ...[
      OrionAccordion(
        title: items[i].question,
        expanded: _openIndex == i,
        onExpandedChanged: (bool open) =>
            setState(() => _openIndex = open ? i : null),
        child: Text(items[i].answer),
      ),
      if (i < items.length - 1) const Divider(height: 1),
    ],
  ],
);''',
              child: Column(
                children: <Widget>[
                  for (int index = 0; index < _faq.length; index++) ...<Widget>[
                    _sample(
                      title: _faq[index].question,
                      expanded: _open == index,
                      onExpandedChanged: (bool value) =>
                          setState(() => _open = value ? index : null),
                      child: Text(
                        _faq[index].answer,
                        style: TextStyle(
                          color: scheme.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                    ),
                    if (index < _faq.length - 1)
                      Divider(
                        height: 1,
                        thickness: 1,
                        color: scheme.outlineVariant,
                      ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: OrionSpacing.space24),

            // Custom Trailing
            OrionShowcaseSection(
              title: 'Custom trailing',
              subtitle:
                  'Supplied trailing slot replacing the default rotating chevron',
              code: '''OrionAccordion(
  header: const Text('Notification rules'),
  trailing: const Icon(Icons.tune),
  expanded: _open,
  onExpandedChanged: (bool value) => setState(() => _open = value),
  child: const Text('A supplied trailing slot replaces the chevron.'),
);''',
              child: _sample(
                header: const Text(
                  'Notification rules',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                trailing: const Icon(Icons.tune),
                expanded: _custom,
                onExpandedChanged: (bool value) =>
                    setState(() => _custom = value),
                child: Text(
                  'A supplied trailing slot replaces the chevron and is never '
                  'rotated by the reveal.',
                  style: TextStyle(color: scheme.onSurfaceVariant, height: 1.4),
                ),
              ),
            ),
            const SizedBox(height: OrionSpacing.space24),

            // Customization Card
            OrionShowcaseSection(
              title: 'Customization',
              subtitle:
                  'Three-layer style contract: Preset -> OrionAccordionTheme -> Instance OrionAccordionStyle',
              card: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  OrionShowcaseChoice<_AccordionSkin>(
                    label: 'Skin',
                    values: _AccordionSkin.values,
                    selected: _skin,
                    labelOf: _skinLabel,
                    onChanged: (_AccordionSkin value) =>
                        setState(() => _skin = value),
                  ),
                  const SizedBox(height: OrionSpacing.space16),
                  _sample(
                    header: const Text(
                      'Shipping options',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    expanded: _skinned,
                    style: _skinStyle(scheme),
                    onExpandedChanged: (bool value) =>
                        setState(() => _skinned = value),
                    child: Text(
                      'Delivery window: 09:00 - 12:00',
                      style: TextStyle(
                        color: scheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  String _trailingLabel(_AccordionTrailing trailing) => switch (trailing) {
    _AccordionTrailing.chevron => 'Chevron',
    _AccordionTrailing.tune => 'Tune',
  };

  OrionAccordionStyle? _skinStyle(ColorScheme scheme) => switch (_skin) {
    _AccordionSkin.standard => null,
    _AccordionSkin.roomy => OrionAccordionStyle.from(
      headerPadding: const EdgeInsets.symmetric(
        horizontal: OrionSpacing.space16,
        vertical: OrionSpacing.space16,
      ),
    ),
    _AccordionSkin.accent => OrionAccordionStyle.from(
      iconColor: scheme.primary,
      focusRingColor: scheme.primary,
    ),
  };

  String _skinLabel(_AccordionSkin skin) => switch (skin) {
    _AccordionSkin.standard => 'Standard',
    _AccordionSkin.roomy => 'Roomy',
    _AccordionSkin.accent => 'Accent',
  };
}

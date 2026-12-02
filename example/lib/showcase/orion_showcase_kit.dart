import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:orion_ui/orion_ui.dart';

/// Shared chrome for the Orion showcases: a tabbed demo panel, live controls
/// built from the kit's own components, a labelled matrix row, and a code peek.
///
/// The specimens inside the panels are real Orion components, and so are the
/// controls; the host Material layer provides only the panel and the labels.
class OrionShowcasePanel extends StatefulWidget {
  const OrionShowcasePanel({
    super.key,
    required this.preview,
    required this.code,
    this.controls,
    this.caption,
    this.stagePadding,
    this.minStageHeight = 148.0,
    this.centerPreview = true,
  });

  /// The live demo, shown first on the clean canvas stage.
  final Widget preview;

  /// The call the demo stands for, kept behind the Code tab.
  final String code;

  /// Optional interactive control tray rendered directly beneath the stage,
  /// separated by a hairline divider on `surfaceContainer`.
  final Widget? controls;

  /// Optional subtle helper caption shown beneath [preview] on the stage.
  final String? caption;

  /// Optional custom padding inside the preview stage.
  final EdgeInsetsGeometry? stagePadding;

  /// Minimum height of the preview stage so compact controls feel anchored.
  /// Pass `0` for natural intrinsic height.
  final double minStageHeight;

  /// Whether to center [preview] within the stage. Set to `false` for
  /// full-width or stacked layouts (e.g. accordions, text fields, calendars).
  final bool centerPreview;

  @override
  State<OrionShowcasePanel> createState() => _OrionShowcasePanelState();
}

class _OrionShowcasePanelState extends State<OrionShowcasePanel> {
  bool _showCode = false;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool hasControls = widget.controls != null;
    const double outerRadius = OrionRadii.radius12;
    const double innerRadius = outerRadius - 1.0;

    final Widget stageBody = widget.caption == null
        ? widget.preview
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: widget.centerPreview
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.start,
            children: <Widget>[
              widget.preview,
              const SizedBox(height: OrionSpacing.space12),
              Text(
                widget.caption!,
                textAlign: widget.centerPreview
                    ? TextAlign.center
                    : TextAlign.start,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.4,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        // Tabs sit cleanly above the preview frame (shadcn ComponentPreview).
        Row(
          children: <Widget>[
            _tab(
              theme,
              label: 'Preview',
              active: !_showCode,
              onTap: () => setState(() => _showCode = false),
            ),
            const SizedBox(width: OrionSpacing.space16),
            _tab(
              theme,
              label: 'Code',
              active: _showCode,
              onTap: () => setState(() => _showCode = true),
            ),
          ],
        ),
        const SizedBox(height: OrionSpacing.space12),
        if (_showCode)
          OrionShowcaseCode(code: widget.code)
        else
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: scheme.surfaceContainer,
              borderRadius: BorderRadius.circular(outerRadius),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Container(
                  width: double.infinity,
                  constraints: widget.minStageHeight > 0
                      ? BoxConstraints(minHeight: widget.minStageHeight)
                      : null,
                  alignment: widget.centerPreview
                      ? Alignment.center
                      : Alignment.topLeft,
                  padding:
                      widget.stagePadding ??
                      const EdgeInsets.symmetric(
                        horizontal: OrionSpacing.space24,
                        vertical: OrionSpacing.space32,
                      ),
                  decoration: BoxDecoration(
                    color: scheme.surface,
                    borderRadius: BorderRadius.vertical(
                      top: const Radius.circular(innerRadius),
                      bottom: hasControls
                          ? Radius.zero
                          : const Radius.circular(innerRadius),
                    ),
                  ),
                  child: stageBody,
                ),
                if (hasControls) ...<Widget>[
                  Container(height: 1, color: scheme.outlineVariant),
                  Padding(
                    padding: const EdgeInsets.all(OrionSpacing.space20),
                    child: widget.controls,
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Widget _tab(
    ThemeData theme, {
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: OrionPressable(
        onTap: onTap,
        pressedScale: 0.98,
        child: Container(
          padding: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: active ? theme.colorScheme.primary : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: active ? FontWeight.w600 : FontWeight.w500,
              color: active
                  ? theme.colorScheme.onSurface
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

/// A responsive horizontal bar of boolean toggles / compact flags that wraps
/// cleanly on narrow mobile viewports and large text scales instead of cramping
/// into fixed equal-width columns.
class OrionShowcaseFlagBar extends StatelessWidget {
  const OrionShowcaseFlagBar({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: OrionSpacing.space24,
      runSpacing: OrionSpacing.space12,
      children: children,
    );
  }
}

/// A stacked column of live controls with consistent spacing.
///
/// Frameless by default so controls mounted inside
/// [OrionShowcasePanel.controls] never create card-in-card double borders.
class OrionShowcaseControls extends StatelessWidget {
  const OrionShowcaseControls({
    super.key,
    required this.children,
    this.framed = false,
  });

  final List<Widget> children;

  /// Set to `true` only when rendered standalone outside an
  /// [OrionShowcasePanel] controls tray.
  final bool framed;

  @override
  Widget build(BuildContext context) {
    final Column content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (int index = 0; index < children.length; index++) ...<Widget>[
          if (index > 0) const SizedBox(height: OrionSpacing.space16),
          children[index],
        ],
      ],
    );

    if (!framed) {
      return content;
    }

    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(OrionSpacing.space16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(OrionRadii.radius12),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: content,
    );
  }
}

/// A single-select control: a label above a row of chips.
class OrionShowcaseChoice<T> extends StatelessWidget {
  const OrionShowcaseChoice({
    super.key,
    required this.label,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onChanged,
  });

  final String label;
  final List<T> values;
  final T selected;
  final String Function(T value) labelOf;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: OrionSpacing.space8),
          child: Text(label, style: textTheme.labelMedium),
        ),
        Wrap(
          spacing: OrionSpacing.space8,
          runSpacing: OrionSpacing.space8,
          children: [
            for (final T value in values)
              OrionChip(
                key: ValueKey<String>(
                  'showcase-choice-$label-${labelOf(value)}',
                ),
                label: Text(labelOf(value)),
                selected: value == selected,
                onSelected: (bool nowSelected) {
                  if (nowSelected) {
                    onChanged(value);
                  }
                },
              ),
          ],
        ),
      ],
    );
  }
}

/// A labelled boolean control on the kit's own switch.
class OrionShowcaseToggle extends StatelessWidget {
  const OrionShowcaseToggle({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: OrionSpacing.space4),
          child: Text(label, style: Theme.of(context).textTheme.labelMedium),
        ),
        OrionSwitch(
          key: ValueKey<String>('showcase-control-$label'),
          value: value,
          semanticLabel: label,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

/// A labelled slider on the kit's own slider, with a live value readout.
class OrionShowcaseValueSlider extends StatelessWidget {
  const OrionShowcaseValueSlider({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.step,
    this.display,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final double? step;
  final String? display;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: OrionSpacing.space4),
          child: Text(label, style: theme.textTheme.labelMedium),
        ),
        Row(
          children: [
            Expanded(
              child: OrionSlider(
                value: value,
                min: min,
                max: max,
                step: step,
                semanticLabel: label,
                onChanged: onChanged,
              ),
            ),
            const SizedBox(width: OrionSpacing.space8),
            Text(
              display ?? value.toStringAsFixed(2),
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ],
    );
  }
}

/// A fixed-width label beside a specimen, so a matrix scans as rows.
class OrionShowcaseLabeledRow extends StatelessWidget {
  const OrionShowcaseLabeledRow({
    super.key,
    required this.label,
    required this.child,
    this.labelWidth = 96,
  });

  final String label;
  final Widget child;
  final double labelWidth;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: labelWidth,
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: OrionSpacing.space12),
        Expanded(
          child: Align(alignment: Alignment.centerLeft, child: child),
        ),
      ],
    );
  }
}

/// A selectable monospace peek at the code a demo stands for, with a one-click
/// clipboard copy button.
class OrionShowcaseCode extends StatefulWidget {
  const OrionShowcaseCode({super.key, required this.code});

  final String code;

  @override
  State<OrionShowcaseCode> createState() => _OrionShowcaseCodeState();
}

class _OrionShowcaseCodeState extends State<OrionShowcaseCode> {
  bool _copied = false;
  Timer? _resetTimer;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.code));
    if (!mounted) {
      return;
    }
    _resetTimer?.cancel();
    setState(() => _copied = true);
    _resetTimer = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) {
        setState(() => _copied = false);
      }
    });
  }

  @override
  void dispose() {
    _resetTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(OrionRadii.radius8),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Stack(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              OrionSpacing.space16,
              OrionSpacing.space16,
              88.0,
              OrionSpacing.space16,
            ),
            child: SelectableText(
              widget.code,
              style: (theme.textTheme.bodySmall ?? const TextStyle()).copyWith(
                fontFamily: 'GeistMono',
                fontFamilyFallback: const <String>['monospace'],
                height: 1.55,
              ),
            ),
          ),
          PositionedDirectional(
            top: OrionSpacing.space8,
            end: OrionSpacing.space8,
            child: Semantics(
              button: true,
              label: _copied ? 'Copied code snippet' : 'Copy code snippet',
              child: OrionPressable(
                key: const ValueKey<String>('showcase-copy-code'),
                onTap: _copy,
                pressedScale: 0.95,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(
                    horizontal: OrionSpacing.space8,
                    vertical: 5.0,
                  ),
                  decoration: BoxDecoration(
                    color: _copied
                        ? scheme.primary
                        : scheme.surface.withValues(alpha: isDark ? 0.65 : 0.9),
                    borderRadius: BorderRadius.circular(OrionRadii.radius6),
                    border: Border.all(
                      color: _copied ? scheme.primary : scheme.outline,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        _copied ? Icons.check_rounded : Icons.copy_rounded,
                        size: 13.0,
                        color: _copied
                            ? scheme.onPrimary
                            : scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4.0),
                      Text(
                        _copied ? 'Copied' : 'Copy',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: _copied
                              ? scheme.onPrimary
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

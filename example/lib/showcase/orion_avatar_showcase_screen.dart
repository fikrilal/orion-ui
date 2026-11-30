import 'package:flutter/material.dart';
import 'package:orion_ui/orion_ui.dart';
import 'package:orion_ui_example/showcase/orion_showcase_kit.dart';
import 'package:orion_ui_example/showcase/orion_showcase_scaffold.dart';

/// Interactive playground for [OrionAvatar] and [OrionAvatarGroup].
class OrionAvatarShowcaseScreen extends StatefulWidget {
  const OrionAvatarShowcaseScreen({super.key});

  @override
  State<OrionAvatarShowcaseScreen> createState() =>
      _OrionAvatarShowcaseScreenState();
}

enum _StatusOption { none, online, away, busy, offline }

class _OrionAvatarShowcaseScreenState extends State<OrionAvatarShowcaseScreen> {
  OrionAvatarSize _size = OrionAvatarSize.large;
  OrionAvatarShape _shape = OrionAvatarShape.circle;
  _StatusOption _status = _StatusOption.online;
  bool _interactive = true;
  int _taps = 0;

  OrionAvatarStatus? get _resolvedStatus => switch (_status) {
    _StatusOption.none => null,
    _StatusOption.online => OrionAvatarStatus.online,
    _StatusOption.away => OrionAvatarStatus.away,
    _StatusOption.busy => OrionAvatarStatus.busy,
    _StatusOption.offline => OrionAvatarStatus.offline,
  };

  String _sizeLabel(OrionAvatarSize size) => switch (size) {
    OrionAvatarSize.extraSmall => 'XS',
    OrionAvatarSize.small => 'Small',
    OrionAvatarSize.medium => 'Medium',
    OrionAvatarSize.large => 'Large',
    OrionAvatarSize.extraLarge => 'XL',
  };

  String _shapeLabel(OrionAvatarShape shape) => switch (shape) {
    OrionAvatarShape.circle => 'Circle',
    OrionAvatarShape.rounded => 'Rounded',
  };

  String _statusLabel(_StatusOption option) => switch (option) {
    _StatusOption.none => 'None',
    _StatusOption.online => 'Online',
    _StatusOption.away => 'Away',
    _StatusOption.busy => 'Busy',
    _StatusOption.offline => 'Offline',
  };

  String get _snippet {
    final List<String> lines = <String>['OrionAvatar(', "  name: 'Jane Doe',"];
    if (_size != OrionAvatarSize.medium) {
      lines.add('  size: OrionAvatarSize.${_size.name},');
    }
    if (_shape != OrionAvatarShape.circle) {
      lines.add('  shape: OrionAvatarShape.${_shape.name},');
    }
    if (_resolvedStatus != null) {
      lines.add('  status: OrionAvatarStatus.${_resolvedStatus!.name},');
    }
    if (_interactive) {
      lines.add('  onTap: () {},');
    }
    lines.add(')');
    return lines.join('\n');
  }

  @override
  Widget build(BuildContext context) {
    return OrionThemedScaffold(
      title: 'Orion Avatar',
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
                      'IDENTITY • INITIALS, STATUS & STACKS',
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
                    'User and workspace avatars with automatic initials derivation, graceful image fallback, surface-cutout status indicators, and RTL-aware overlapping stacks.',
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
                  'Configure size, shape, presence indicator, and interactive press physics',
              child: OrionShowcasePanel(
                key: const ValueKey<String>('showcase-panel-avatar-playground'),
                preview: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: OrionSpacing.space24,
                        vertical: OrionSpacing.space24,
                      ),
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
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          OrionAvatar(
                            name: 'Jane Doe',
                            size: _size,
                            shape: _shape,
                            status: _resolvedStatus,
                            onTap: _interactive
                                ? () => setState(() => _taps++)
                                : null,
                          ),
                          const SizedBox(height: OrionSpacing.space12),
                          Text(
                            _interactive
                                ? 'Tap to trigger press spring ($_taps)'
                                : 'Static avatar preview',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: scheme.onSurfaceVariant.withValues(
                                alpha: 0.75,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: OrionSpacing.space20),
                    OrionShowcaseChoice<OrionAvatarSize>(
                      label: 'Size',
                      values: OrionAvatarSize.values,
                      selected: _size,
                      labelOf: _sizeLabel,
                      onChanged: (OrionAvatarSize v) =>
                          setState(() => _size = v),
                    ),
                    const SizedBox(height: OrionSpacing.space16),
                    OrionShowcaseChoice<OrionAvatarShape>(
                      label: 'Shape',
                      values: OrionAvatarShape.values,
                      selected: _shape,
                      labelOf: _shapeLabel,
                      onChanged: (OrionAvatarShape v) =>
                          setState(() => _shape = v),
                    ),
                    const SizedBox(height: OrionSpacing.space16),
                    OrionShowcaseChoice<_StatusOption>(
                      label: 'Status',
                      values: _StatusOption.values,
                      selected: _status,
                      labelOf: _statusLabel,
                      onChanged: (_StatusOption v) =>
                          setState(() => _status = v),
                    ),
                    const SizedBox(height: OrionSpacing.space16),
                    OrionSwitch(
                      value: _interactive,
                      label: 'Interactive tap spring',
                      onChanged: (bool v) => setState(() => _interactive = v),
                    ),
                  ],
                ),
                code: _snippet,
              ),
            ),
            const SizedBox(height: OrionSpacing.space24),

            OrionShowcaseSection(
              title: 'Sizes & Fallbacks',
              subtitle:
                  '5 preset sizes across initials, icon fallback, and semantic statuses',
              child: OrionShowcasePanel(
                preview: Wrap(
                  spacing: OrionSpacing.space12,
                  runSpacing: OrionSpacing.space12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    const OrionAvatar(
                      name: 'Ada Lovelace',
                      size: OrionAvatarSize.extraSmall,
                    ),
                    const OrionAvatar(
                      name: 'Grace Hopper',
                      size: OrionAvatarSize.small,
                      status: OrionAvatarStatus.online,
                    ),
                    const OrionAvatar(
                      name: 'Alan Turing',
                      size: OrionAvatarSize.medium,
                      status: OrionAvatarStatus.away,
                    ),
                    const OrionAvatar(
                      size: OrionAvatarSize.large,
                      status: OrionAvatarStatus.busy,
                    ),
                    OrionAvatar(
                      name: 'Orion Team',
                      size: OrionAvatarSize.extraLarge,
                      shape: OrionAvatarShape.rounded,
                      style: OrionAvatarStyle.from(
                        backgroundColor: scheme.primary,
                        foregroundColor: scheme.onPrimary,
                        border: BorderSide.none,
                      ),
                    ),
                  ],
                ),
                code: '''
OrionAvatar(name: 'Ada Lovelace', size: OrionAvatarSize.extraSmall)
OrionAvatar(name: 'Grace Hopper', size: OrionAvatarSize.small, status: OrionAvatarStatus.online)
OrionAvatar(size: OrionAvatarSize.large, status: OrionAvatarStatus.busy)''',
              ),
            ),
            const SizedBox(height: OrionSpacing.space24),

            OrionShowcaseSection(
              title: 'Avatar Group',
              subtitle:
                  'Overlapping stack with surface cutout rings and +N overflow cap',
              child: OrionShowcasePanel(
                preview: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    OrionAvatarGroup(
                      maxVisible: 4,
                      size: OrionAvatarSize.medium,
                      avatars: <OrionAvatar>[
                        OrionAvatar(
                          name: 'Ada Lovelace',
                          style: OrionAvatarStyle.from(
                            backgroundColor: scheme.primary,
                            foregroundColor: scheme.onPrimary,
                            border: BorderSide.none,
                          ),
                        ),
                        const OrionAvatar(name: 'Grace Hopper'),
                        const OrionAvatar(name: 'Alan Turing'),
                        const OrionAvatar(name: 'Margaret Hamilton'),
                        const OrionAvatar(name: 'Linus Torvalds'),
                        const OrionAvatar(name: 'Ken Thompson'),
                      ],
                    ),
                    const SizedBox(height: OrionSpacing.space16),
                    const OrionAvatarGroup(
                      maxVisible: 3,
                      size: OrionAvatarSize.small,
                      shape: OrionAvatarShape.rounded,
                      avatars: <OrionAvatar>[
                        OrionAvatar(name: 'Design Ops'),
                        OrionAvatar(name: 'Core Kit'),
                        OrionAvatar(name: 'Motion Lab'),
                        OrionAvatar(name: 'QA Squad'),
                      ],
                    ),
                  ],
                ),
                code: '''
OrionAvatarGroup(
  maxVisible: 4,
  avatars: const [
    OrionAvatar(name: 'Ada Lovelace'),
    OrionAvatar(name: 'Grace Hopper'),
    OrionAvatar(name: 'Alan Turing'),
    OrionAvatar(name: 'Margaret Hamilton'),
    OrionAvatar(name: 'Linus Torvalds'),
  ],
)''',
              ),
            ),
          ],
        );
      },
    );
  }
}

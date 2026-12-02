import 'dart:async';

import 'package:flutter/material.dart';
import 'package:orion_ui_example/showcase/orion_showcase_kit.dart';
import 'package:orion_ui_example/showcase/orion_showcase_scaffold.dart';
import 'package:orion_ui/orion_ui.dart';

/// Playground for [OrionPopover], [OrionMenu], and [showOrionMenu].
class OrionPopoverShowcaseScreen extends StatefulWidget {
  const OrionPopoverShowcaseScreen({super.key});

  @override
  State<OrionPopoverShowcaseScreen> createState() =>
      _OrionPopoverShowcaseScreenState();
}

enum _PopoverPlacementChoice {
  bottomStart,
  bottomCenter,
  bottomEnd,
  topStart,
  topCenter,
  topEnd,
}

enum _TriggerAlignChoice { start, center, end }

enum _PopoverSkinChoice { standard, frosted, bordered }

class _OrionPopoverShowcaseScreenState
    extends State<OrionPopoverShowcaseScreen> {
  final GlobalKey _imperativeBtnKey = GlobalKey();
  final OrionPopoverController _profileController = OrionPopoverController();

  _PopoverPlacementChoice _placement = _PopoverPlacementChoice.bottomStart;
  _TriggerAlignChoice _triggerAlign = _TriggerAlignChoice.center;
  _PopoverSkinChoice _skin = _PopoverSkinChoice.standard;
  bool _showArrow = false;
  bool _frosted = false;
  bool _cascade = true;

  String _selectedAction = 'None';
  String _sortBy = 'Recent';

  @override
  void dispose() {
    _profileController.dispose();
    super.dispose();
  }

  OrionPopoverPlacement get _activePlacement => switch (_placement) {
    _PopoverPlacementChoice.bottomStart => OrionPopoverPlacement.bottomStart,
    _PopoverPlacementChoice.bottomCenter => OrionPopoverPlacement.bottomCenter,
    _PopoverPlacementChoice.bottomEnd => OrionPopoverPlacement.bottomEnd,
    _PopoverPlacementChoice.topStart => OrionPopoverPlacement.topStart,
    _PopoverPlacementChoice.topCenter => OrionPopoverPlacement.topCenter,
    _PopoverPlacementChoice.topEnd => OrionPopoverPlacement.topEnd,
  };

  Alignment get _stageAlignment => switch (_triggerAlign) {
    _TriggerAlignChoice.start => Alignment.centerLeft,
    _TriggerAlignChoice.center => Alignment.center,
    _TriggerAlignChoice.end => Alignment.centerRight,
  };

  OrionPopoverStyle _resolveSkinStyle(ColorScheme scheme) {
    final OrionPopoverStyle base = switch (_skin) {
      _PopoverSkinChoice.standard => const OrionPopoverStyle(),
      _PopoverSkinChoice.frosted => OrionPopoverStyle.from(frosted: true),
      _PopoverSkinChoice.bordered => OrionPopoverStyle.from(
        borderWidth: 2.0,
        borderColor: scheme.primary,
      ),
    };
    return base.copyWith(
      frosted: _frosted || _skin == _PopoverSkinChoice.frosted,
    );
  }

  String get _snippet {
    final List<String> lines = <String>[
      'OrionMenu(',
      '  placement: OrionPopoverPlacement.${_activePlacement.name},',
    ];
    if (_showArrow) {
      lines.add('  showArrow: true,');
    }
    if (_cascade) {
      lines.add('  cascade: true,');
    }
    if (_frosted || _skin == _PopoverSkinChoice.frosted) {
      lines.add('  style: OrionPopoverStyle.from(frosted: true),');
    } else if (_skin == _PopoverSkinChoice.bordered) {
      lines.add(
        '  style: OrionPopoverStyle.from(borderWidth: 2, borderColor: scheme.primary),',
      );
    }
    lines.addAll(<String>[
      '  triggerBuilder: (context, controller) => OrionButton(',
      '    variant: OrionButtonVariant.solid,',
      '    onPressed: controller.toggle,',
      "    child: const Text('Options Menu'),",
      '  ),',
      '  items: [',
      "    const OrionMenuItem.header('ACTIONS'),",
      "    OrionMenuItem(title: 'Copy Link', leading: const Icon(Icons.link_rounded)),",
      "    OrionMenuItem(title: 'Share File', subtitle: 'Invite team members'),",
      '    const OrionMenuItem.divider(),',
      "    OrionMenuItem(title: 'Delete Item', destructive: true),",
      '  ],',
      ');',
    ]);
    return lines.join('\n');
  }

  Future<void> _openImperativeMenu(BuildContext context) async {
    final RenderBox? box =
        _imperativeBtnKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;
    final Offset origin = box.localToGlobal(Offset.zero);
    final Rect rect = origin & box.size;

    final String? result = await showOrionMenu<String>(
      context: context,
      anchorRect: rect,
      placement: _activePlacement,
      showArrow: _showArrow,
      cascade: _cascade,
      style: _resolveSkinStyle(Theme.of(context).colorScheme),
      items: <OrionMenuItem>[
        const OrionMenuItem.header('SORT BY'),
        OrionMenuItem(
          title: 'Recent',
          value: 'Recent',
          selected: _sortBy == 'Recent',
          onTap: () => setState(() => _sortBy = 'Recent'),
        ),
        OrionMenuItem(
          title: 'Name (A–Z)',
          value: 'Name (A–Z)',
          selected: _sortBy == 'Name (A–Z)',
          onTap: () => setState(() => _sortBy = 'Name (A–Z)'),
        ),
        const OrionMenuItem.divider(),
        OrionMenuItem(
          title: 'Quick Preview',
          value: 'Quick Preview',
          leading: const Icon(Icons.visibility_rounded),
        ),
        OrionMenuItem(
          title: 'Download Copy',
          value: 'Download Copy',
          leading: const Icon(Icons.download_rounded),
        ),
        const OrionMenuItem.divider(),
        OrionMenuItem(
          title: 'Trash Item',
          value: 'Trash Item',
          leading: const Icon(Icons.delete_outline_rounded),
          destructive: true,
        ),
      ],
    );
    if (!mounted || result == null) return;
    setState(() => _selectedAction = result);
  }

  @override
  Widget build(BuildContext context) {
    return OrionThemedScaffold(
      title: 'Orion Popover & Menu',
      description:
          'Origin-aware floating menus and popovers with reactive skins, hover/press row highlights, seamless arrows, section headers, checkmarks, and keyboard navigation.',
      builder: (BuildContext context) {
        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;
        final bool isDark = theme.brightness == Brightness.dark;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Hero Playground
            OrionShowcaseSection(
              title: 'Playground',
              subtitle:
                  'Switch skins, toggle arrow/frosted/cascade, or use arrow keys + Enter inside the menu',
              child: OrionShowcasePanel(
                key: const ValueKey<String>('showcase-panel-playground'),
                centerPreview: true,
                minStageHeight: 160,
                preview: SizedBox(
                  width: double.infinity,
                  child: Align(
                    alignment: _stageAlignment,
                    child: OrionMenu(
                      placement: _activePlacement,
                      showArrow: _showArrow,
                      cascade: _cascade,
                      style: _resolveSkinStyle(scheme),
                      triggerBuilder: (context, controller) => OrionButton(
                        variant: OrionButtonVariant.solid,
                        size: OrionButtonSize.medium,
                        onPressed: controller.toggle,
                        leading: const Icon(Icons.more_horiz_rounded, size: 18),
                        child: const Text('Options Menu'),
                      ),
                      items: <OrionMenuItem>[
                        const OrionMenuItem.header('ACTIONS'),
                        OrionMenuItem(
                          title: 'Copy Link',
                          leading: const Icon(Icons.link_rounded),
                          trailing: const Text('⌘C'),
                          onTap: () =>
                              setState(() => _selectedAction = 'Copy Link'),
                        ),
                        OrionMenuItem(
                          title: 'Share File',
                          subtitle: 'Invite team members',
                          leading: const Icon(Icons.share_rounded),
                          onTap: () =>
                              setState(() => _selectedAction = 'Share File'),
                        ),
                        OrionMenuItem(
                          title: 'Sort: $_sortBy',
                          leading: const Icon(Icons.sort_rounded),
                          selected: true,
                          closeOnTap: false,
                          onTap: () => setState(() {
                            _sortBy = _sortBy == 'Recent'
                                ? 'Name (A–Z)'
                                : 'Recent';
                            _selectedAction = 'Sort: $_sortBy';
                          }),
                        ),
                        const OrionMenuItem(
                          title: 'Export PDF',
                          leading: Icon(Icons.picture_as_pdf_outlined),
                          enabled: false,
                        ),
                        const OrionMenuItem.divider(),
                        OrionMenuItem(
                          title: 'Delete Item',
                          leading: const Icon(Icons.delete_outline_rounded),
                          destructive: true,
                          onTap: () =>
                              setState(() => _selectedAction = 'Delete Item'),
                        ),
                      ],
                    ),
                  ),
                ),
                caption: 'Last selected action: $_selectedAction',
                controls: OrionShowcaseControls(
                  children: <Widget>[
                    OrionShowcaseChoice<_PopoverPlacementChoice>(
                      label: 'Placement',
                      values: _PopoverPlacementChoice.values,
                      selected: _placement,
                      labelOf: (_PopoverPlacementChoice p) => p.name,
                      onChanged: (_PopoverPlacementChoice p) =>
                          setState(() => _placement = p),
                    ),
                    OrionShowcaseChoice<_TriggerAlignChoice>(
                      label: 'Trigger align',
                      values: _TriggerAlignChoice.values,
                      selected: _triggerAlign,
                      labelOf: (_TriggerAlignChoice a) => a.name,
                      onChanged: (_TriggerAlignChoice a) =>
                          setState(() => _triggerAlign = a),
                    ),
                    OrionShowcaseChoice<_PopoverSkinChoice>(
                      label: 'Skin',
                      values: _PopoverSkinChoice.values,
                      selected: _skin,
                      labelOf: (_PopoverSkinChoice s) => s.name,
                      onChanged: (_PopoverSkinChoice s) => setState(() {
                        _skin = s;
                        _frosted = s == _PopoverSkinChoice.frosted;
                      }),
                    ),
                    OrionShowcaseFlagBar(
                      children: <Widget>[
                        OrionShowcaseToggle(
                          label: 'Show arrow',
                          value: _showArrow,
                          onChanged: (bool val) =>
                              setState(() => _showArrow = val),
                        ),
                        OrionShowcaseToggle(
                          label: 'Frosted blur',
                          value: _frosted,
                          onChanged: (bool val) => setState(() {
                            _frosted = val;
                            if (val) {
                              _skin = _PopoverSkinChoice.frosted;
                            } else if (_skin == _PopoverSkinChoice.frosted) {
                              _skin = _PopoverSkinChoice.standard;
                            }
                          }),
                        ),
                        OrionShowcaseToggle(
                          label: 'Cascade reveal',
                          value: _cascade,
                          onChanged: (bool val) =>
                              setState(() => _cascade = val),
                        ),
                      ],
                    ),
                  ],
                ),
                code: _snippet,
              ),
            ),
            const SizedBox(height: OrionSpacing.space24),

            // Frosted Glass Specimen
            OrionShowcaseSection(
              title: 'Frosted Glass Surface',
              subtitle:
                  'Static blur isolation filters rich color behind the popover without re-sampling the full screen',
              code: '''OrionMenu(
  placement: OrionPopoverPlacement.bottomCenter,
  showArrow: true,
  style: OrionPopoverStyle.from(frosted: true),
  triggerBuilder: (context, controller) => OrionButton(
    onPressed: controller.toggle,
    label: 'Open Frosted Menu',
  ),
  items: [
    OrionMenuItem(title: 'View Analytics', leading: const Icon(Icons.insights_rounded)),
    OrionMenuItem(title: 'Export Palette', leading: const Icon(Icons.color_lens_outlined)),
    const OrionMenuItem.divider(),
    OrionMenuItem(title: 'Reset Theme', destructive: true),
  ],
)''',
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(OrionSpacing.space20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(OrionRadii.radius8),
                  gradient: LinearGradient(
                    colors: isDark
                        ? const <Color>[
                            Color(0xFF1E293B),
                            Color(0xFF312E81),
                            Color(0xFF115E59),
                          ]
                        : const <Color>[
                            Color(0xFFE0E7FF),
                            Color(0xFFFCE7F3),
                            Color(0xFFCCFBF1),
                          ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainer.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'TRANSLUCENT SPECIMEN',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Frosted blur over vibrant gradient backdrop',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tap below to open the frosted popover menu directly over this colorful gradient to verify the blur.',
                      style: TextStyle(fontSize: 12, color: scheme.onSurface),
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: OrionMenu(
                        placement: OrionPopoverPlacement.bottomCenter,
                        showArrow: true,
                        style: OrionPopoverStyle.from(frosted: true),
                        triggerBuilder: (context, controller) => OrionButton(
                          variant: OrionButtonVariant.solid,
                          size: OrionButtonSize.medium,
                          onPressed: controller.toggle,
                          leading: const Icon(Icons.blur_on_rounded, size: 18),
                          child: const Text('Open Frosted Menu'),
                        ),
                        items: <OrionMenuItem>[
                          OrionMenuItem(
                            title: 'View Analytics',
                            leading: const Icon(Icons.insights_rounded),
                            onTap: () => setState(
                              () => _selectedAction = 'View Analytics',
                            ),
                          ),
                          OrionMenuItem(
                            title: 'Export Palette',
                            leading: const Icon(Icons.color_lens_outlined),
                            onTap: () => setState(
                              () => _selectedAction = 'Export Palette',
                            ),
                          ),
                          const OrionMenuItem.divider(),
                          OrionMenuItem(
                            title: 'Reset Theme',
                            leading: const Icon(Icons.refresh_rounded),
                            destructive: true,
                            onTap: () =>
                                setState(() => _selectedAction = 'Reset Theme'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: OrionSpacing.space24),

            // Imperative Invocation
            OrionShowcaseSection(
              title: 'Imperative showOrionMenu',
              subtitle:
                  'Present a typed modal menu from any anchor rect with section headers, checkmarks, and keyboard nav',
              code: '''final result = await showOrionMenu<String>(
  context: context,
  anchorRect: anchorRect,
  placement: OrionPopoverPlacement.bottomStart,
  items: [
    const OrionMenuItem.header('SORT BY'),
    OrionMenuItem(title: 'Recent', value: 'Recent', selected: sortBy == 'Recent'),
    OrionMenuItem(title: 'Name (A–Z)', value: 'Name (A–Z)', selected: sortBy == 'Name (A–Z)'),
    const OrionMenuItem.divider(),
    OrionMenuItem(title: 'Trash Item', value: 'Trash Item', destructive: true),
  ],
);''',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Tap the button below to trigger the imperative route menu. Returns the selected value cleanly and dismisses with zero close cooldown.',
                    style: TextStyle(
                      fontSize: 13,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: OrionSpacing.space16),
                  OrionButton(
                    key: _imperativeBtnKey,
                    variant: OrionButtonVariant.bordered,
                    onPressed: () {
                      unawaited(_openImperativeMenu(context));
                    },
                    leading: const Icon(Icons.open_in_new_rounded, size: 18),
                    child: const Text('Open Imperative Menu'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: OrionSpacing.space24),

            // Custom Content Popover
            OrionShowcaseSection(
              title: 'Custom Popover Content',
              subtitle:
                  'OrionPopover accepts any arbitrary widget subtree for rich cards, filters, or forms',
              centerPreview: true,
              code: '''OrionPopover(
  controller: _profileController,
  placement: OrionPopoverPlacement.bottomCenter,
  showArrow: true,
  style: OrionPopoverStyle.from(
    padding: const EdgeInsets.all(OrionSpacing.space16),
    minWidth: 240,
  ),
  triggerBuilder: (context, controller) => OrionButton(
    variant: OrionButtonVariant.flat,
    onPressed: controller.toggle,
    label: 'Profile Card Popover',
  ),
  content: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      const OrionAvatar(name: 'Ahmad Fikril', size: OrionAvatarSize.extraLarge),
      const SizedBox(height: 12),
      OrionButton(
        size: OrionButtonSize.small,
        variant: OrionButtonVariant.bordered,
        onPressed: _profileController.hide,
        label: 'Manage Account',
      ),
    ],
  ),
)''',
              child: OrionPopover(
                controller: _profileController,
                placement: OrionPopoverPlacement.bottomCenter,
                showArrow: true,
                style: OrionPopoverStyle.from(
                  padding: const EdgeInsets.all(OrionSpacing.space16),
                  minWidth: 240,
                ),
                triggerBuilder: (context, controller) => OrionButton(
                  variant: OrionButtonVariant.flat,
                  onPressed: controller.toggle,
                  leading: const Icon(Icons.account_circle_outlined, size: 20),
                  label: 'Profile Card Popover',
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const OrionAvatar(
                      name: 'Ahmad Fikril',
                      size: OrionAvatarSize.extraLarge,
                      status: OrionAvatarStatus.online,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Ahmad Fikril',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      'Design Engineer',
                      style: TextStyle(
                        fontSize: 12,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: OrionButton(
                        size: OrionButtonSize.small,
                        variant: OrionButtonVariant.bordered,
                        onPressed: () {
                          _profileController.hide();
                          setState(() => _selectedAction = 'Manage Account');
                        },
                        child: const Text('Manage Account'),
                      ),
                    ),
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

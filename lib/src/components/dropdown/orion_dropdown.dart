import 'dart:math' as math;
import 'dart:ui' show FlutterView;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:orion_ui/src/components/button/orion_button.dart';
import 'package:orion_ui/src/components/button/orion_button_style.dart';
import 'package:orion_ui/src/components/dropdown/orion_dropdown_option.dart';
import 'package:orion_ui/src/components/dropdown/orion_dropdown_presets.dart';
import 'package:orion_ui/src/components/dropdown/orion_dropdown_style.dart';
import 'package:orion_ui/src/components/dropdown/orion_dropdown_theme.dart';
import 'package:orion_ui/src/components/popover/orion_popover.dart';
import 'package:orion_ui/src/components/popover/orion_popover_controller.dart';
import 'package:orion_ui/src/components/popover/orion_popover_geometry.dart';
import 'package:orion_ui/src/components/sheet/orion_bottom_sheet.dart';
import 'package:orion_ui/src/components/sheet/orion_sheet_controller.dart';
import 'package:orion_ui/src/core/orion_haptics.dart';
import 'package:orion_ui/src/core/orion_pressable.dart';
import 'package:orion_ui/src/motion/orion_spring_driver.dart';
import 'package:orion_ui/src/motion/orion_spring_spec.dart';
import 'package:orion_ui/src/theme/orion_colors.dart';
import 'package:orion_ui/src/theme/orion_theme.dart';
import 'package:orion_ui/src/theme/orion_theme_data.dart';
import 'package:orion_ui/src/theme/orion_tokens.dart';

part 'orion_dropdown_panel.dart';
part 'orion_dropdown_sheet.dart';
part 'orion_dropdown_surface.dart';

/// Optional custom search filter predicate for searchable dropdowns.
typedef OrionDropdownFilter<T> =
    bool Function(OrionDropdownOption<T> option, String query);

/// Optional custom builder for rendering an option row's body inside the menu.
typedef OrionDropdownOptionBuilder<T> =
    Widget Function(
      BuildContext context,
      OrionDropdownOption<T> option,
      bool isSelected,
    );

/// Optional custom builder for the closed trigger face content.
typedef OrionDropdownSelectedBuilder<T> =
    Widget Function(
      BuildContext context,
      List<OrionDropdownOption<T>> selectedOptions,
    );

/// Key assigned to the clear-selection button inside the open panel or sheet
/// when single-select `clearable` is true and a value is selected.
const Key orionDropdownClearButtonKey = Key('orion_dropdown_clear_button');

/// Key assigned to the in-panel / in-sheet search [TextField] when `searchable`
/// is true.
const Key orionDropdownSearchFieldKey = Key('orion_dropdown_search_field');

/// Key assigned to the clear-query button inside the search bar.
const Key orionDropdownSearchClearKey = Key(
  'orion_dropdown_search_clear_button',
);

/// Key assigned to the multi-select "Clear" footer button.
const Key orionDropdownMultiClearKey = Key('orion_dropdown_multi_clear_button');

/// Key assigned to the multi-select "Done" footer button.
const Key orionDropdownMultiDoneKey = Key('orion_dropdown_multi_done_button');

/// A physics-driven single- or multi-select dropdown and combobox form control.
///
/// Use the default constructor for single-select fields and
/// [OrionDropdown.multi] for multi-select fields.
///
/// Features:
/// - **Full trigger-width anchored popover** (`OrionDropdownPresentation.popover`)
///   or **modal bottom-sheet picker** (`OrionDropdownPresentation.sheet`, or
///   responsive `OrionDropdownPresentation.auto`) backed by [OrionBottomSheet].
/// - **In-panel / in-sheet search** (`searchable: true`) with keyboard inset
///   awareness, customizable `searchPlaceholder`, `filter`, `emptyText` /
///   `emptyState`, and `OrionDropdownOption.searchTerms`.
/// - **Clearable selection** (`clearable: true`), **option grouping**
///   (`OrionDropdownOption.group`), **loading state** (`isLoading: true`),
///   **graceful async values** (`unknownValueLabel`), and optional custom
///   `optionBuilder` / `selectedBuilder`.
/// - **Full keyboard navigation** (wrapping Up/Down skipping disabled options,
///   Home/End, Enter/Space, Escape with focus restore, Tab form advance) and
///   [FormField] validation aligned with `OrionTextField`.
class OrionDropdown<T> extends StatefulWidget {
  /// Creates a single-select dropdown control.
  const OrionDropdown({
    super.key,
    required this.options,
    this.value,
    this.onChanged,
    this.clearable = false,
    this.onCleared,
    this.unknownValueLabel,
    this.label,
    this.placeholder,
    this.helper,
    this.error,
    this.prefix,
    this.validator,
    this.autovalidateMode,
    this.reserveCaption = false,
    this.enabled = true,
    this.isLoading = false,
    this.searchable = false,
    this.autofocusSearch = false,
    this.searchPlaceholder = 'Search...',
    this.filter,
    this.emptyText = 'No matches',
    this.emptyState,
    this.sheetTitle,
    this.presentation = OrionDropdownPresentation.popover,
    this.useRootNavigator = true,
    this.optionBuilder,
    this.selectedBuilder,
    this.variant = OrionDropdownVariant.outline,
    this.size = OrionDropdownSize.medium,
    this.placement = OrionPopoverPlacement.bottomStart,
    this.autoFlip = true,
    this.dismissOnScroll = true,
    this.controller,
    this.focusNode,
    this.style,
  }) : _isMulti = false,
       values = const <Never>{},
       onValuesChanged = null,
       multiValidator = null,
       maxVisibleTags = 2;

  /// Creates a multi-select dropdown control.
  ///
  /// Options display leading [OrionCheckbox] indicators and toggling keeps the
  /// panel or bottom sheet open until dismissed or confirmed via `Done`.
  const OrionDropdown.multi({
    super.key,
    required this.options,
    required this.values,
    this.onValuesChanged,
    this.clearable = true,
    this.maxVisibleTags = 2,
    this.label,
    this.placeholder,
    this.helper,
    this.error,
    this.prefix,
    FormFieldValidator<Set<T>>? validator,
    this.autovalidateMode,
    this.reserveCaption = false,
    this.enabled = true,
    this.isLoading = false,
    this.searchable = false,
    this.autofocusSearch = false,
    this.searchPlaceholder = 'Search...',
    this.filter,
    this.emptyText = 'No matches',
    this.emptyState,
    this.sheetTitle,
    this.presentation = OrionDropdownPresentation.popover,
    this.useRootNavigator = true,
    this.optionBuilder,
    this.selectedBuilder,
    this.variant = OrionDropdownVariant.outline,
    this.size = OrionDropdownSize.medium,
    this.placement = OrionPopoverPlacement.bottomStart,
    this.autoFlip = true,
    this.dismissOnScroll = true,
    this.controller,
    this.focusNode,
    this.style,
  }) : _isMulti = true,
       value = null,
       onChanged = null,
       onCleared = null,
       unknownValueLabel = null,
       validator = null,
       multiValidator = validator;

  final bool _isMulti;

  /// The ordered options.
  final List<OrionDropdownOption<T>> options;

  /// The selected value in single-select mode, owned by the host.
  final T? value;

  /// Called once per commit whose value differs from [value] in single-select.
  final ValueChanged<T>? onChanged;

  /// Whether a clear action is shown inside the open menu/sheet when a
  /// selection is active (defaults to `false` for single-select and `true` for
  /// [OrionDropdown.multi]).
  final bool clearable;

  /// Called when the clear button is tapped in single-select mode.
  final VoidCallback? onCleared;

  /// Optional label builder used when [value] is non-null but not yet present
  /// in [options] (for example while options load asynchronously).
  final String Function(T value)? unknownValueLabel;

  /// The selected values in multi-select mode (`OrionDropdown.multi`).
  final Set<T> values;

  /// Called whenever the selected set changes in multi-select mode.
  final ValueChanged<Set<T>>? onValuesChanged;

  /// Maximum number of inline selected tags shown on the trigger in multi-select
  /// mode before collapsing remaining selections into a `+N` badge.
  final int maxVisibleTags;

  /// The field label shown above the face.
  final String? label;

  /// Shown in the face while no value is selected.
  final String? placeholder;

  /// Caption below the face, replaced by the error text when one exists.
  final String? helper;

  /// Explicit error text; the field's validator result wins when present.
  final String? error;

  /// Optional fixed leading widget shown before the text / selected option
  /// leading.
  final Widget? prefix;

  /// Form validation over the nullable single-select value.
  final FormFieldValidator<T?>? validator;

  /// Form validation over the multi-select set.
  final FormFieldValidator<Set<T>>? multiValidator;

  /// When validation runs.
  final AutovalidateMode? autovalidateMode;

  /// Keeps the caption row present so validation cannot reflow the form.
  final bool reserveCaption;

  /// False mutes the control and takes no input.
  final bool enabled;

  /// True shows a compact loading spinner on the trigger and a loading state
  /// when [options] is empty.
  final bool isLoading;

  /// When true, renders a search input docked at the top of the panel or sheet
  /// to filter [options].
  final bool searchable;

  /// Whether opening a [searchable] dropdown by tap automatically focuses the
  /// search field (opening the soft keyboard on mobile). Defaults to `false`
  /// so mobile users can browse options first and tap the search bar on demand.
  /// Opening via hardware keyboard always focuses the search field.
  final bool autofocusSearch;

  /// Placeholder text inside the search input when [searchable] is true.
  final String searchPlaceholder;

  /// Optional custom filter predicate. Defaults to a case-insensitive
  /// subsequence across label, description, group, `searchTerms`, and String
  /// values.
  final OrionDropdownFilter<T>? filter;

  /// Message displayed when search yields no matching options (or options are
  /// empty).
  final String emptyText;

  /// Optional custom empty-state widget overriding [emptyText].
  final Widget? emptyState;

  /// Optional title displayed in the header when presented as a bottom sheet.
  /// Defaults to [label] or [placeholder].
  final String? sheetTitle;

  /// Controls whether the option list opens as an anchored popover, a modal
  /// [OrionBottomSheet], or adapts automatically on compact screens.
  final OrionDropdownPresentation presentation;

  /// Whether the modal bottom sheet (when presented in sheet mode) is pushed
  /// onto the root [Navigator] instead of the nearest enclosing [Navigator].
  ///
  /// Defaults to `true` to match [showOrionBottomSheet]. Pass `false` when the
  /// dropdown lives inside a nested [Navigator] (such as a split-pane host or
  /// scoped preview frame) so the sheet stays contained within that navigator.
  final bool useRootNavigator;

  /// Optional custom builder for each option row's body.
  final OrionDropdownOptionBuilder<T>? optionBuilder;

  /// Optional custom builder for the trigger face's selected-value area.
  final OrionDropdownSelectedBuilder<T>? selectedBuilder;

  /// The face of the trigger.
  final OrionDropdownVariant variant;

  /// The size step of the trigger face.
  final OrionDropdownSize size;

  /// Preferred placement of the popover panel relative to the field.
  final OrionPopoverPlacement placement;

  /// Whether the popover panel flips to the opposite side when space runs out.
  final bool autoFlip;

  /// Whether scrolling an ancestor dismisses the popover panel.
  final bool dismissOnScroll;

  /// Optional programmatic open-state control.
  final OrionPopoverController? controller;

  /// Optional focus node for the trigger.
  final FocusNode? focusNode;

  /// Instance styling overrides.
  final OrionDropdownStyle? style;

  @override
  State<OrionDropdown<T>> createState() => OrionDropdownState<T>();
}

class OrionDropdownState<T> extends State<OrionDropdown<T>>
    with TickerProviderStateMixin {
  /// Focus is not a press: the line arrives cleanly without bouncing.
  static const OrionSpringSpec _faceFocus = OrionSpringSpec(
    stiffness: 380,
    dampingRatio: 1,
    clampOvershoot: true,
  );

  final GlobalKey _triggerKey = GlobalKey();
  final GlobalKey _panelSurfaceKey = GlobalKey();
  final GlobalKey<_OrionDropdownPanelState<T>> _panelStateKey =
      GlobalKey<_OrionDropdownPanelState<T>>();
  final OverlayPortalController _portalController = OverlayPortalController();
  final ScrollController _panelScrollController = ScrollController();
  final FocusNode _panelFocusNode = FocusNode(debugLabel: 'OrionDropdownPanel');
  final FocusNode _queryFocus = FocusNode(debugLabel: 'OrionDropdownQuery');
  final TextEditingController _queryController = TextEditingController();

  late final OrionSpringDriver _openDriver;
  late final OrionSpringDriver _faceFocusDriver;
  late final OrionSpringDriver _highlightDriver;

  OrionPopoverController? _internalController;
  OrionPopoverController get _effectiveController =>
      widget.controller ?? (_internalController ??= OrionPopoverController());

  OrionSheetController? _activeSheetController;
  ValueNotifier<int>? _activeSheetRevision;
  VoidCallback? _dismissPendingSheetOnDispose;
  Set<T> _liveMultiValues = <T>{};

  late FocusNode _focusNode;
  bool _ownsFocus = false;
  bool _focusBound = false;

  bool _isOpen = false;
  bool _isClosing = false;
  bool _isSheetOpen = false;
  bool _hovered = false;
  bool _showActiveHighlight = false;
  bool _queryKeysArmed = false;

  /// Live query inside the search input. Cleared as soon as closing starts.
  String _query = '';

  /// Query applied to the option list. Held through closing so rows do not
  /// jump while the panel leaves.
  String _listQuery = '';

  int? _activeIndex;
  OrionPopoverResolvedLayout? _resolvedLayout;
  Rect? _lastTriggerRect;
  FormFieldState<Object?>? _field;
  ScrollNotificationObserverState? _scrollObserver;

  OrionDropdownStyle _resolvedStyle = const OrionDropdownStyle();

  /// The spring powering the open and close kinematics.
  @visibleForTesting
  OrionSpringDriver get openDriver => _openDriver;

  /// Compatibility alias for [openDriver].
  @visibleForTesting
  OrionSpringDriver get unfoldDriver => _openDriver;

  /// Compatibility alias for [openDriver].
  @visibleForTesting
  OrionSpringDriver get separationDriver => _openDriver;

  /// The spring behind the gliding highlight.
  @visibleForTesting
  OrionSpringDriver get highlightDriver => _highlightDriver;

  /// The index the keyboard and hover cursor points at.
  @visibleForTesting
  int? get activeIndex => _activeIndex;

  /// The trigger's focus node.
  @visibleForTesting
  FocusNode get triggerFocusNode => _focusNode;

  /// Whether the dropdown (popover or sheet) is currently open.
  @visibleForTesting
  bool get isOpen => _isOpen;

  /// The popover panel's global rect, or null while closed or in sheet mode.
  @visibleForTesting
  Rect? get panelRect {
    final RenderObject? renderObject = _panelSurfaceKey.currentContext
        ?.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.attached) return null;
    return renderObject.localToGlobal(Offset.zero) & renderObject.size;
  }

  @override
  void initState() {
    super.initState();
    _liveMultiValues = Set<T>.of(widget.values);
    _openDriver = OrionSpringDriver(
      vsync: this,
      initialValue: 0.0,
      springSpec: OrionDropdownPresets.openSpring,
    );
    _faceFocusDriver = OrionSpringDriver(
      vsync: this,
      initialValue: 0.0,
      springSpec: _faceFocus,
    );
    _highlightDriver = OrionSpringDriver(
      vsync: this,
      initialValue: 0.0,
      springSpec: OrionDropdownPresets.highlightSpring,
    );
    _openDriver.addListener(_onOpenTick);
    _openDriver.addStatusListener(_onOpenStatus);
    _bindFocus(widget.focusNode);
    _attachController();
    _queryFocus.addListener(_onQueryFocusChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _openDriver.reducedMotion = reduced;
    _faceFocusDriver.reducedMotion = reduced;
    _highlightDriver.reducedMotion = reduced;
    _resolvedStyle = _resolveStyle(Theme.of(context));
    _syncMotionSpecs();
    _syncFaceFocus();

    _scrollObserver?.removeListener(_handleScrollNotification);
    _scrollObserver = ScrollNotificationObserver.maybeOf(context);
    _scrollObserver?.addListener(_handleScrollNotification);
  }

  @override
  void didUpdateWidget(OrionDropdown<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget._isMulti) {
      _liveMultiValues = Set<T>.of(widget.values);
    }
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller?.detach();
      _attachController();
    }
    if (widget.focusNode != oldWidget.focusNode) {
      _bindFocus(widget.focusNode);
    }
    if (!identical(widget.options, oldWidget.options)) {
      final int? current = _activeIndex;
      if (_isOpen &&
          current != null &&
          (current >= widget.options.length ||
              !widget.options[current].enabled ||
              _visiblePosition(current) < 0)) {
        _setActive(_resolveFallbackActive(), glide: false);
      }
    }
    if (!widget.enabled && _isOpen) {
      hide();
    }
    _resolvedStyle = _resolveStyle(Theme.of(context));
    _syncMotionSpecs();
    _syncFaceFocus();
    if (_isSheetOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final ValueNotifier<int>? revision = _activeSheetRevision;
        if (mounted && _isSheetOpen && revision != null) {
          revision.value += 1;
        }
      });
    }
  }

  @override
  void dispose() {
    final VoidCallback? dismissPendingSheet = _dismissPendingSheetOnDispose;
    _dismissPendingSheetOnDispose = null;
    if (dismissPendingSheet != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        dismissPendingSheet();
      });
    }
    _scrollObserver?.removeListener(_handleScrollNotification);
    _openDriver.removeListener(_onOpenTick);
    _openDriver.removeStatusListener(_onOpenStatus);
    _effectiveController.detach();
    _internalController?.dispose();
    _focusNode.removeListener(_syncFaceFocus);
    if (_ownsFocus) {
      _focusNode.dispose();
    }
    if (_queryKeysArmed) {
      FocusManager.instance.removeEarlyKeyEventHandler(_onEarlyQueryKey);
    }
    _queryFocus.removeListener(_onQueryFocusChanged);
    _queryFocus.dispose();
    _queryController.dispose();
    _panelFocusNode.dispose();
    _panelScrollController.dispose();
    _openDriver.dispose();
    _faceFocusDriver.dispose();
    _highlightDriver.dispose();
    super.dispose();
  }

  void _attachController() {
    _effectiveController.attach(onShow: show, onHide: () => hide());
  }

  void _bindFocus(FocusNode? incoming) {
    if (_focusBound) {
      _focusNode.removeListener(_syncFaceFocus);
      if (_ownsFocus) {
        _focusNode.dispose();
      }
    }
    _ownsFocus = incoming == null;
    _focusNode = incoming ?? FocusNode();
    _focusNode.addListener(_syncFaceFocus);
    _focusBound = true;
  }

  OrionDropdownStyle _resolveStyle(ThemeData theme) {
    final OrionDropdownTheme dropdownTheme =
        theme.extension<OrionDropdownTheme>() ?? OrionDropdownTheme.fallback;
    return OrionDropdownPresets.resolve(
      variant: widget.variant,
      size: widget.size,
      scheme: theme.colorScheme,
      textTheme: theme.textTheme,
    ).merge(dropdownTheme.defaultStyle).merge(widget.style);
  }

  OrionHapticType _effectiveHaptic(BuildContext context) {
    return _resolvedStyle.hapticType ?? OrionTheme.of(context).selectionHaptic;
  }

  void _syncMotionSpecs() {
    _openDriver.springSpec =
        _resolvedStyle.springSpec ?? OrionDropdownPresets.openSpring;
    _highlightDriver.springSpec =
        _resolvedStyle.highlightSpringSpec ??
        OrionDropdownPresets.highlightSpring;
  }

  void _syncFaceFocus() {
    final double target = (widget.enabled && (_focusNode.hasFocus || _isOpen))
        ? 1.0
        : 0.0;
    if (_faceFocusDriver.reducedMotion) {
      _faceFocusDriver.jumpTo(target);
      return;
    }
    if (_faceFocusDriver.target != target) {
      _faceFocusDriver.retarget(target);
    }
  }

  bool _usesSheet(BuildContext context) {
    return switch (widget.presentation) {
      OrionDropdownPresentation.popover => false,
      OrionDropdownPresentation.sheet => true,
      OrionDropdownPresentation.auto =>
        MediaQuery.sizeOf(context).width < 600.0 &&
            (widget.searchable || widget.options.length > 6),
    };
  }

  bool get _panelIsAbove {
    final OrionPopoverResolvedLayout? layout = _resolvedLayout;
    if (layout != null) {
      return layout.placement == OrionPopoverPlacement.topStart ||
          layout.placement == OrionPopoverPlacement.topCenter ||
          layout.placement == OrionPopoverPlacement.topEnd;
    }
    return widget.placement == OrionPopoverPlacement.topStart ||
        widget.placement == OrionPopoverPlacement.topCenter ||
        widget.placement == OrionPopoverPlacement.topEnd;
  }

  int _indexOf(T? value) {
    if (value == null) return -1;
    for (int i = 0; i < widget.options.length; i++) {
      if (widget.options[i].value == value) return i;
    }
    return -1;
  }

  bool _isValueSelected(T optionValue) {
    if (widget._isMulti) {
      return _liveMultiValues.contains(optionValue);
    }
    return widget.value != null && widget.value == optionValue;
  }

  List<OrionDropdownOption<T>> _selectedOptions() {
    if (!widget._isMulti) {
      final int idx = _indexOf(widget.value);
      return idx >= 0
          ? <OrionDropdownOption<T>>[widget.options[idx]]
          : const <OrionDropdownOption<Never>>[];
    }
    final List<OrionDropdownOption<T>> result = <OrionDropdownOption<T>>[];
    for (final OrionDropdownOption<T> option in widget.options) {
      if (_liveMultiValues.contains(option.value)) {
        result.add(option);
      }
    }
    return result;
  }

  /// Case-insensitive subsequence over label, description, group, searchTerms,
  /// and String values. Custom [widget.filter] wins when provided.
  bool _optionMatches(OrionDropdownOption<T> option, String query) {
    final String trimmed = query.trim();
    if (trimmed.isEmpty) return true;
    if (widget.filter != null) {
      return widget.filter!(option, trimmed);
    }
    final String needle = trimmed.toLowerCase();
    final StringBuffer haystack = StringBuffer(option.label);
    final String? description = option.description;
    if (description != null) {
      haystack
        ..write(' ')
        ..write(description);
    }
    final String? group = option.group;
    if (group != null) {
      haystack
        ..write(' ')
        ..write(group);
    }
    final List<String>? terms = option.searchTerms;
    if (terms != null) {
      for (final String term in terms) {
        haystack
          ..write(' ')
          ..write(term);
      }
    }
    final T value = option.value;
    if (value is String) {
      haystack
        ..write(' ')
        ..write(value);
    }
    final String text = haystack.toString().toLowerCase();
    int queryIndex = 0;
    for (int i = 0; i < text.length; i++) {
      if (text[i] == needle[queryIndex]) queryIndex += 1;
      if (queryIndex == needle.length) return true;
    }
    return false;
  }

  List<int> _visibleIndicesFor(String query) {
    final int count = widget.options.length;
    if (!widget.searchable || query.trim().isEmpty) {
      return List<int>.generate(count, (int index) => index);
    }
    final List<int> indices = <int>[];
    for (int i = 0; i < count; i++) {
      if (_optionMatches(widget.options[i], query)) indices.add(i);
    }
    return indices;
  }

  List<int> _visibleIndices() => _visibleIndicesFor(_listQuery);

  int _visiblePosition(int? optionIndex) {
    if (optionIndex == null) return -1;
    return _visibleIndices().indexOf(optionIndex);
  }

  int? _resolveFallbackActive() {
    final List<int> enabled = _enabledIndices();
    if (!widget._isMulti) {
      final int selected = _indexOf(widget.value);
      if (enabled.contains(selected)) return selected;
    } else if (_liveMultiValues.isNotEmpty) {
      for (final int idx in enabled) {
        if (_liveMultiValues.contains(widget.options[idx].value)) return idx;
      }
    }
    if (enabled.isEmpty) return null;
    return enabled.first;
  }

  List<int> _enabledIndices() {
    final List<int> indices = <int>[];
    for (final int index in _visibleIndices()) {
      if (widget.options[index].enabled) indices.add(index);
    }
    return indices;
  }

  void _setActive(int? index, {bool glide = true, bool showHighlight = false}) {
    final bool changed = index != _activeIndex;
    final bool highlightChanged = showHighlight && !_showActiveHighlight;
    _activeIndex = index;
    if (showHighlight) {
      _showActiveHighlight = true;
    }
    if (index == null) {
      if (highlightChanged) setState(() {});
      return;
    }
    final int position = _visiblePosition(index);
    if (position < 0) return;
    final double target = position.toDouble();
    final bool parked =
        (_highlightDriver.target - target).abs() < 0.001 &&
        (_highlightDriver.value - target).abs() < 0.001;
    if (!changed && parked) {
      if (highlightChanged) setState(() {});
      return;
    }
    if (glide && changed && !_highlightDriver.reducedMotion) {
      _highlightDriver.retarget(target);
    } else {
      _highlightDriver.jumpTo(target);
    }
    if (highlightChanged || changed) {
      setState(() {});
    }
  }

  void _clearHoverHighlight() {
    if (_showActiveHighlight) {
      setState(() => _showActiveHighlight = false);
    }
  }

  void _revealActive() {
    final int position = _visiblePosition(_activeIndex);
    _panelStateKey.currentState?.ensureRowVisible(
      position < 0 ? null : position,
    );
  }

  Rect? _measureTriggerRect() {
    final RenderBox? box =
        _triggerKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    final RenderObject? overlayObj = Overlay.maybeOf(
      context,
    )?.context.findRenderObject();
    final Offset overlayOffset = box.localToGlobal(
      Offset.zero,
      ancestor: overlayObj,
    );
    return overlayOffset & box.size;
  }

  Size _overlayViewportSize(BuildContext context) {
    final RenderObject? overlayObj = Overlay.maybeOf(
      context,
    )?.context.findRenderObject();
    if (overlayObj is RenderBox && overlayObj.hasSize) {
      return overlayObj.size;
    }
    return MediaQuery.sizeOf(context);
  }

  double _resolvePanelWidth(BuildContext context, Rect triggerRect) {
    final double viewportMaxWidth = math.max(
      140.0,
      _overlayViewportSize(context).width - 24.0,
    );
    final double upper = _resolvedStyle.panelMaxWidth != null
        ? math.min(_resolvedStyle.panelMaxWidth!, viewportMaxWidth)
        : viewportMaxWidth;
    final double lower = math.min(140.0, upper);
    return triggerRect.width.clamp(lower, upper);
  }

  double _effectiveKeyboardBottom(BuildContext context, MediaQueryData mq) {
    final FlutterView? view = View.maybeOf(context);
    final double rawBottom = view == null
        ? 0.0
        : view.viewInsets.bottom / view.devicePixelRatio;
    return math.max(mq.viewInsets.bottom, rawBottom);
  }

  /// Opens the dropdown panel or bottom sheet.
  void show({bool fromKeyboard = false}) {
    if ((_isOpen && !_isClosing) || !widget.enabled) return;
    if (_usesSheet(context)) {
      _showSheet();
      return;
    }
    _showPopover(fromKeyboard: fromKeyboard);
  }

  void _showPopover({required bool fromKeyboard}) {
    final Rect? rect = _measureTriggerRect();
    if (rect == null) return;
    _lastTriggerRect = rect;
    _isClosing = false;
    _isOpen = true;
    _showActiveHighlight = fromKeyboard;
    if (widget.searchable) {
      _query = '';
      _listQuery = '';
      _queryController.clear();
    }
    _setActive(
      _resolveFallbackActive(),
      glide: false,
      showHighlight: fromKeyboard,
    );
    _effectiveController.updateOpenState(true);
    _syncMotionSpecs();

    final MediaQueryData mq = MediaQuery.of(context);
    final double panelWidth = _resolvePanelWidth(context, rect);
    final double topInset = mq.padding.top + 12.0;
    final double bottomInset =
        math.max(mq.padding.bottom, _effectiveKeyboardBottom(context, mq)) +
        12.0;
    final double searchChrome = widget.searchable ? 48.0 : 0.0;
    final double footerChrome =
        (widget._isMulti || (widget.clearable && widget.value != null))
        ? 48.0
        : 0.0;
    final double estimatedHeight = math.min(
      _resolvedStyle.panelMaxHeight ?? 320.0,
      searchChrome +
          footerChrome +
          math.max(1, widget.options.length) *
              (_resolvedStyle.rowMinHeight ?? 44.0) +
          ((_resolvedStyle.panelPadding ?? const EdgeInsets.all(8.0))
              .resolve(Directionality.of(context))
              .vertical),
    );
    _resolvedLayout = OrionPopoverGeometry.resolve(
      triggerRect: rect,
      popoverSize: Size(panelWidth, estimatedHeight),
      viewportSize: _overlayViewportSize(context),
      viewportPadding: EdgeInsets.fromLTRB(12.0, topInset, 12.0, bottomInset),
      preferredPlacement: _effectivePlacement(context),
      gap: _resolvedStyle.panelGap ?? 6.0,
      autoFlip: widget.autoFlip,
      showArrow: false,
      arrowSize: Size.zero,
    );

    _portalController.show();
    if (_openDriver.reducedMotion) {
      _openDriver.jumpTo(1.0);
    } else {
      _openDriver.springSpec =
          _resolvedStyle.springSpec ?? OrionDropdownPresets.openSpring;
      _openDriver.retarget(1.0);
    }
    OrionHaptics.trigger(_effectiveHaptic(context));
    _syncFaceFocus();
    setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_isOpen || _isSheetOpen) return;
      if (widget.searchable && (fromKeyboard || widget.autofocusSearch)) {
        _queryFocus.requestFocus();
      } else {
        _panelFocusNode.requestFocus();
      }
      _revealActive();
    });
  }

  void _showSheet() {
    _isOpen = true;
    _isClosing = false;
    _isSheetOpen = true;
    _query = '';
    _listQuery = '';
    _queryController.clear();
    _effectiveController.updateOpenState(true);
    _syncMotionSpecs();
    if (_openDriver.reducedMotion) {
      _openDriver.jumpTo(1.0);
    } else {
      _openDriver.springSpec =
          _resolvedStyle.springSpec ?? OrionDropdownPresets.openSpring;
      _openDriver.retarget(1.0);
    }
    OrionHaptics.trigger(_effectiveHaptic(context));
    _syncFaceFocus();
    setState(() {});

    final OrionSheetController sheetController = OrionSheetController();
    final ValueNotifier<int> sheetRevision = ValueNotifier<int>(0);
    bool sheetCompleted = false;
    _activeSheetController = sheetController;
    _activeSheetRevision = sheetRevision;
    _dismissPendingSheetOnDispose = () {
      if (!sheetCompleted) {
        sheetController.dismiss();
      }
    };

    final bool fitContent = !widget.searchable && widget.options.length <= 7;
    final List<double> detents = widget.searchable
        ? const <double>[0.80]
        : const <double>[0.75];

    showOrionBottomSheet<void>(
      context: context,
      controller: sheetController,
      useRootNavigator: widget.useRootNavigator,
      fitContent: fitContent,
      detents: detents,
      maxHeightFraction: 0.88,
      title:
          widget.sheetTitle ?? widget.label ?? widget.placeholder ?? 'Select',
      showCloseButton: true,
      builder: (BuildContext sheetContext, ScrollController scrollController) {
        return _OrionDropdownSheetBody<T>(
          revision: sheetRevision,
          scrollController: scrollController,
          fitContent: fitContent,
          options: widget.options,
          isMulti: widget._isMulti,
          clearable: widget.clearable,
          hasSingleSelection: !widget._isMulti && widget.value != null,
          isLoading: widget.isLoading,
          searchable: widget.searchable,
          autofocusSearch: widget.autofocusSearch,
          searchPlaceholder: widget.searchPlaceholder,
          emptyText: widget.emptyText,
          emptyState: widget.emptyState,
          resolveStyle: (BuildContext ctx) => _resolveStyle(Theme.of(ctx)),
          optionBuilder: widget.optionBuilder,
          isSelected: _isValueSelected,
          filterOption: _optionMatches,
          selectedCount: () => _liveMultiValues.length,
          onSelectSingle: (int index) {
            if (!mounted) {
              OrionBottomSheet.dismissOf<void>(sheetContext);
              return;
            }
            _commitSingle(index, closeSheetContext: sheetContext);
          },
          onClearSingle: () {
            if (!mounted) {
              OrionBottomSheet.dismissOf<void>(sheetContext);
              return;
            }
            _clearSingle(closeSheetContext: sheetContext);
          },
          onToggleMulti: (int index) {
            if (!mounted) return;
            _toggleMulti(index);
          },
          onClearMulti: () {
            if (!mounted) return;
            _clearAll();
          },
          onDoneMulti: () => OrionBottomSheet.dismissOf<void>(sheetContext),
        );
      },
    ).whenComplete(() {
      sheetCompleted = true;
      if (identical(_activeSheetController, sheetController)) {
        _activeSheetController = null;
        _activeSheetRevision = null;
        _dismissPendingSheetOnDispose = null;
      }
      sheetController.dispose();
      sheetRevision.dispose();
      if (!mounted) return;
      _isSheetOpen = false;
      _isOpen = false;
      _isClosing = false;
      _effectiveController.updateOpenState(false);
      if (_openDriver.reducedMotion) {
        _openDriver.jumpTo(0.0);
      } else {
        _openDriver.springSpec =
            _resolvedStyle.dismissSpringSpec ??
            OrionDropdownPresets.dismissSpring;
        _openDriver.retarget(0.0);
      }
      _syncFaceFocus();
      setState(() {});
    });
  }

  /// Closes the panel or bottom sheet.
  void hide({bool restoreFocus = false}) {
    if (!_isOpen || _isClosing) return;
    if (_isSheetOpen) {
      _isClosing = true;
      _activeSheetController?.dismiss();
      return;
    }
    _isClosing = true;
    if (widget.searchable) {
      _query = '';
      _queryController.clear();
    }
    setState(() {});
    if (restoreFocus) {
      _focusNode.requestFocus();
    }
    if (_openDriver.reducedMotion) {
      _openDriver.jumpTo(0.0);
      _finishClose();
      return;
    }
    _openDriver.springSpec =
        _resolvedStyle.dismissSpringSpec ?? OrionDropdownPresets.dismissSpring;
    _openDriver.retarget(0.0);
    _syncFaceFocus();
  }

  /// Toggles the dropdown between open and closed.
  void toggle() {
    if (_isOpen && !_isClosing) {
      hide();
    } else {
      show();
    }
  }

  void _onOpenTick() {
    if (!_isSheetOpen && _isClosing && _openDriver.value <= 0.02) {
      _finishClose();
    }
  }

  void _onOpenStatus(AnimationStatus status) {
    if (!_isSheetOpen &&
        status == AnimationStatus.completed &&
        _isClosing &&
        _openDriver.value <= 0.02) {
      _finishClose();
    }
  }

  void _finishClose() {
    if (!_isOpen && !_isClosing) return;
    _isClosing = false;
    _isOpen = false;
    _showActiveHighlight = false;
    _listQuery = '';
    if (_openDriver.value > 0.0 || _openDriver.isAnimating) {
      _openDriver.jumpTo(0.0);
    }
    _portalController.hide();
    _effectiveController.updateOpenState(false);
    _syncFaceFocus();
    setState(() {});
  }

  void _commitSingle(int index, {BuildContext? closeSheetContext}) {
    if (index < 0 || index >= widget.options.length) return;
    final OrionDropdownOption<T> option = widget.options[index];
    if (!option.enabled) return;
    final T next = option.value;
    final bool changed = next != widget.value;
    if (closeSheetContext != null) {
      OrionBottomSheet.dismissOf<void>(closeSheetContext);
    } else {
      hide(restoreFocus: true);
    }
    if (!changed) return;
    OrionHaptics.trigger(_effectiveHaptic(context));
    _field?.didChange(next);
    widget.onChanged?.call(next);
  }

  void _toggleMulti(int index) {
    if (index < 0 || index >= widget.options.length) return;
    final OrionDropdownOption<T> option = widget.options[index];
    if (!option.enabled) return;
    final Set<T> next = Set<T>.of(_liveMultiValues);
    if (next.contains(option.value)) {
      next.remove(option.value);
    } else {
      next.add(option.value);
    }
    _liveMultiValues = next;
    OrionHaptics.trigger(_effectiveHaptic(context));
    _field?.didChange(next);
    widget.onValuesChanged?.call(next);
    if (_isSheetOpen) {
      final ValueNotifier<int>? revision = _activeSheetRevision;
      if (revision != null) revision.value += 1;
    }
    setState(() {});
  }

  void _clearSingle({BuildContext? closeSheetContext}) {
    if (!widget.enabled) return;
    if (closeSheetContext != null) {
      OrionBottomSheet.dismissOf<void>(closeSheetContext);
    } else {
      hide(restoreFocus: true);
    }
    OrionHaptics.trigger(_effectiveHaptic(context));
    _field?.didChange(null);
    widget.onCleared?.call();
  }

  void _clearAll() {
    if (!widget.enabled) return;
    OrionHaptics.trigger(_effectiveHaptic(context));
    if (widget._isMulti) {
      final Set<T> empty = <T>{};
      _liveMultiValues = empty;
      _field?.didChange(empty);
      widget.onValuesChanged?.call(empty);
      if (_isSheetOpen) {
        final ValueNotifier<int>? revision = _activeSheetRevision;
        if (revision != null) revision.value += 1;
      }
      setState(() {});
      return;
    }
    _field?.didChange(null);
    widget.onCleared?.call();
  }

  void _commitOrToggle(int index) {
    if (widget._isMulti) {
      _toggleMulti(index);
    } else {
      _commitSingle(index);
    }
  }

  void _step(int delta) {
    final List<int> enabled = _enabledIndices();
    if (enabled.isEmpty) return;
    final int at = enabled.indexOf(_activeIndex ?? -1);
    final int next = at < 0
        ? (delta > 0 ? 0 : enabled.length - 1)
        : (at + delta + enabled.length) % enabled.length;
    _setActive(enabled[next], showHighlight: true);
    _revealActive();
  }

  void _setActiveAndReveal(int? index) {
    _setActive(index, showHighlight: true);
    _revealActive();
  }

  void _onQueryFocusChanged() {
    final bool focused = _queryFocus.hasFocus;
    if (focused && !_queryKeysArmed) {
      FocusManager.instance.addEarlyKeyEventHandler(_onEarlyQueryKey);
      _queryKeysArmed = true;
    } else if (!focused && _queryKeysArmed) {
      FocusManager.instance.removeEarlyKeyEventHandler(_onEarlyQueryKey);
      _queryKeysArmed = false;
    }
  }

  /// Runs before the in-panel search TextField so navigation keys move the
  /// option list while Space and letters type into the query.
  KeyEventResult _onEarlyQueryKey(KeyEvent event) {
    if (!_queryFocus.hasFocus || _isSheetOpen) return KeyEventResult.ignored;
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final LogicalKeyboardKey key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowDown ||
        key == LogicalKeyboardKey.arrowUp) {
      if (!_isOpen || _isClosing) {
        show(fromKeyboard: true);
      } else {
        _step(key == LogicalKeyboardKey.arrowDown ? 1 : -1);
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.home || key == LogicalKeyboardKey.end) {
      if (!_isOpen || _isClosing) return KeyEventResult.ignored;
      final List<int> enabled = _enabledIndices();
      _setActiveAndReveal(
        enabled.isEmpty
            ? null
            : (key == LogicalKeyboardKey.home ? enabled.first : enabled.last),
      );
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.enter) {
      if (_isOpen && !_isClosing && _activeIndex != null) {
        _commitOrToggle(_activeIndex!);
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.escape) {
      if (_isOpen && !_isClosing) hide(restoreFocus: true);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.tab) {
      hide();
      final bool isShift = HardwareKeyboard.instance.isShiftPressed;
      if (isShift) {
        _focusNode.previousFocus();
      } else {
        _focusNode.nextFocus();
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _onQueryChanged(String next) {
    _query = next;
    if (!_isOpen || _isClosing) return;
    _listQuery = next;
    _setActive(
      _resolveFallbackActive(),
      glide: false,
      showHighlight: _showActiveHighlight,
    );
    setState(() {});
  }

  void _clearQuery() {
    _queryController.clear();
    _onQueryChanged('');
  }

  KeyEventResult _onTriggerKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent || _isOpen) {
      return KeyEventResult.ignored;
    }
    final LogicalKeyboardKey key = event.logicalKey;
    final bool activates =
        key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.space ||
        key == LogicalKeyboardKey.arrowDown ||
        key == LogicalKeyboardKey.arrowUp;
    if (!activates) return KeyEventResult.ignored;
    show(fromKeyboard: true);
    return KeyEventResult.handled;
  }

  KeyEventResult _onPanelKey(FocusNode node, KeyEvent event) {
    if (_queryFocus.hasFocus) return KeyEventResult.ignored;
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final LogicalKeyboardKey key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowDown) {
      _step(1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      _step(-1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.home) {
      final List<int> enabled = _enabledIndices();
      _setActiveAndReveal(enabled.isEmpty ? null : enabled.first);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.end) {
      final List<int> enabled = _enabledIndices();
      _setActiveAndReveal(enabled.isEmpty ? null : enabled.last);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.space) {
      final int? active = _activeIndex;
      if (active != null) {
        _commitOrToggle(active);
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.escape) {
      hide(restoreFocus: true);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.tab) {
      hide();
      final bool isShift = HardwareKeyboard.instance.isShiftPressed;
      if (isShift) {
        _focusNode.previousFocus();
      } else {
        _focusNode.nextFocus();
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _handleScrollNotification(ScrollNotification notification) {
    if (!widget.dismissOnScroll || _isSheetOpen) return;
    if (!_isOpen || _isClosing) return;
    // Ignore layout-induced scroll shifts while the user is typing in the
    // search field (such as the viewport adjusting when the soft keyboard opens).
    if (widget.searchable &&
        _queryFocus.hasFocus &&
        notification is! ScrollStartNotification) {
      return;
    }
    final BuildContext? notifContext = notification.context;
    if (notifContext != null && _isInsidePanel(notifContext)) {
      return;
    }
    if (notification is ScrollUpdateNotification &&
        notification.scrollDelta != null &&
        notification.scrollDelta != 0.0) {
      hide();
    } else if (notification is ScrollStartNotification &&
        notification.dragDetails != null) {
      hide();
    }
  }

  bool _isInsidePanel(BuildContext notifContext) {
    if (!notifContext.mounted) return false;
    final BuildContext? panelContext = _panelStateKey.currentContext;
    if (panelContext == null || !panelContext.mounted) return false;
    final RenderObject? panelRenderObject = panelContext.findRenderObject();
    if (panelRenderObject == null) return false;
    final RenderObject? notifRenderObject = notifContext.findRenderObject();
    if (notifRenderObject == null) return false;
    RenderObject? current = notifRenderObject;
    while (current != null) {
      if (current == panelRenderObject) return true;
      current = current.parent;
    }
    return false;
  }

  OrionPopoverPlacement _effectivePlacement(BuildContext context) {
    if (Directionality.of(context) != TextDirection.rtl) {
      return widget.placement;
    }
    return switch (widget.placement) {
      OrionPopoverPlacement.bottomStart => OrionPopoverPlacement.bottomEnd,
      OrionPopoverPlacement.bottomEnd => OrionPopoverPlacement.bottomStart,
      OrionPopoverPlacement.topStart => OrionPopoverPlacement.topEnd,
      OrionPopoverPlacement.topEnd => OrionPopoverPlacement.topStart,
      OrionPopoverPlacement.bottomCenter => OrionPopoverPlacement.bottomCenter,
      OrionPopoverPlacement.topCenter => OrionPopoverPlacement.topCenter,
    };
  }

  @override
  Widget build(BuildContext context) {
    return FormField<Object?>(
      initialValue: widget._isMulti ? widget.values : widget.value,
      validator: (Object? fieldValue) {
        if (widget._isMulti) {
          return widget.multiValidator?.call(
            fieldValue is Set<T> ? fieldValue : widget.values,
          );
        }
        return widget.validator?.call(fieldValue is T ? fieldValue : null);
      },
      autovalidateMode: widget.autovalidateMode ?? AutovalidateMode.disabled,
      builder: (FormFieldState<Object?> field) {
        _field = field;
        return _build(context, field);
      },
    );
  }

  Widget _build(BuildContext context, FormFieldState<Object?> field) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final OrionDropdownStyle style = _resolveStyle(theme);
    final bool enabled = widget.enabled;
    final String? errorText = widget.error != null && widget.error!.isNotEmpty
        ? widget.error
        : field.errorText;
    final bool hasError = errorText != null && errorText.isNotEmpty;
    final String? caption = hasError ? errorText : widget.helper;

    final List<OrionDropdownOption<T>> selected = _selectedOptions();
    final OrionDropdownOption<T>? singleSelected =
        !widget._isMulti && selected.isNotEmpty ? selected.first : null;
    final String? fallbackUnknownLabel =
        !widget._isMulti && singleSelected == null && widget.value != null
        ? widget.unknownValueLabel?.call(widget.value as T)
        : null;

    final String? semanticValue;
    if (widget._isMulti) {
      semanticValue = selected.isEmpty
          ? null
          : selected.map((OrionDropdownOption<T> o) => o.label).join(', ');
    } else {
      semanticValue = singleSelected?.label ?? fallbackUnknownLabel;
    }

    final Widget trigger = Semantics(
      container: true,
      button: true,
      enabled: enabled,
      expanded: _isOpen,
      label: widget.label ?? widget.placeholder,
      value: semanticValue,
      child: ExcludeSemantics(
        child: MouseRegion(
          cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
          onEnter: enabled ? (_) => setState(() => _hovered = true) : null,
          onExit: (_) {
            if (_hovered) setState(() => _hovered = false);
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: enabled ? toggle : null,
            child: Focus(
              focusNode: _focusNode,
              onKeyEvent: _onTriggerKey,
              child: _buildFace(
                context,
                style,
                scheme,
                enabled: enabled,
                hasError: hasError,
                selected: selected,
                singleLabel: singleSelected?.label ?? fallbackUnknownLabel,
                singleLeading: singleSelected?.leading,
              ),
            ),
          ),
        ),
      ),
    );

    final TextStyle labelStyle =
        style.labelStyle ?? theme.textTheme.labelMedium ?? const TextStyle();
    final TextStyle captionStyle =
        style.captionStyle ?? theme.textTheme.bodySmall ?? const TextStyle();
    final Color labelColor =
        style.textColor?.resolve(<WidgetState>{
          if (!enabled) WidgetState.disabled,
        }) ??
        scheme.onSurface;

    return OverlayPortal(
      controller: _portalController,
      overlayChildBuilder: _buildOverlay,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (widget.label != null) ...<Widget>[
            ExcludeSemantics(
              child: Text(
                widget.label!,
                style: labelStyle.copyWith(color: labelColor),
              ),
            ),
            SizedBox(height: style.labelGap ?? 8.0),
          ],
          KeyedSubtree(key: _triggerKey, child: trigger),
          if (caption != null || widget.reserveCaption) ...<Widget>[
            SizedBox(height: style.captionGap ?? 8.0),
            Text(
              caption ?? '',
              style: captionStyle.copyWith(
                color: hasError ? scheme.error : scheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

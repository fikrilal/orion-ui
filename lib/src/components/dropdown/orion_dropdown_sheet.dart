part of 'orion_dropdown.dart';

class _DropdownSearchHeader extends StatelessWidget {
  const _DropdownSearchHeader({
    required this.controller,
    required this.focusNode,
    required this.placeholder,
    required this.hasQuery,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String placeholder;
  final bool hasQuery;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextStyle style =
        (theme.textTheme.bodyMedium ?? const TextStyle(fontSize: 14.0))
            .copyWith(color: scheme.onSurface);

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: scheme.outlineVariant, width: 1.0),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: OrionSpacing.space12,
          vertical: 10.0,
        ),
        child: Row(
          children: <Widget>[
            Icon(
              Icons.search_rounded,
              size: 18.0,
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 8.0),
            Expanded(
              child: TextField(
                key: orionDropdownSearchFieldKey,
                controller: controller,
                focusNode: focusNode,
                maxLines: 1,
                autocorrect: false,
                enableSuggestions: false,
                style: style,
                cursorColor: scheme.primary,
                decoration: InputDecoration(
                  isCollapsed: true,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  hintText: placeholder,
                  hintStyle: style.copyWith(color: scheme.onSurfaceVariant),
                ),
                onChanged: onChanged,
              ),
            ),
            if (hasQuery)
              GestureDetector(
                key: orionDropdownSearchClearKey,
                behavior: HitTestBehavior.opaque,
                onTap: onClear,
                child: Padding(
                  padding: const EdgeInsets.only(left: 8.0),
                  child: Icon(
                    Icons.close_rounded,
                    size: 16.0,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DropdownMultiFooter extends StatelessWidget {
  const _DropdownMultiFooter({
    required this.selectedCount,
    required this.compact,
    required this.showClear,
    required this.onClear,
    required this.onDone,
  });

  final int selectedCount;
  final bool compact;
  final bool showClear;
  final VoidCallback? onClear;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final OrionButtonSize buttonSize = compact
        ? OrionButtonSize.small
        : OrionButtonSize.medium;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: scheme.outlineVariant, width: 1.0),
        ),
      ),
      child: Padding(
        padding: compact
            ? const EdgeInsets.symmetric(
                horizontal: OrionSpacing.space12,
                vertical: OrionSpacing.space8,
              )
            : const EdgeInsets.fromLTRB(
                OrionSpacing.space16,
                OrionSpacing.space12,
                OrionSpacing.space16,
                OrionSpacing.space16,
              ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                '$selectedCount selected',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                    (compact
                            ? theme.textTheme.bodySmall
                            : theme.textTheme.bodyMedium)
                        ?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
              ),
            ),
            const SizedBox(width: OrionSpacing.space8),
            if (showClear) ...<Widget>[
              OrionButton(
                key: orionDropdownMultiClearKey,
                variant: OrionButtonVariant.bordered,
                size: buttonSize,
                label: 'Clear',
                onPressed: onClear,
              ),
              const SizedBox(width: OrionSpacing.space8),
            ],
            OrionButton(
              key: orionDropdownMultiDoneKey,
              variant: OrionButtonVariant.solid,
              size: buttonSize,
              label: 'Done',
              onPressed: onDone,
            ),
          ],
        ),
      ),
    );
  }
}

class _DropdownSingleClearFooter extends StatelessWidget {
  const _DropdownSingleClearFooter({
    required this.compact,
    required this.onClear,
  });

  final bool compact;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: scheme.outlineVariant, width: 1.0),
        ),
      ),
      child: Padding(
        padding: compact
            ? const EdgeInsets.symmetric(
                horizontal: OrionSpacing.space8,
                vertical: OrionSpacing.space4,
              )
            : const EdgeInsets.fromLTRB(
                OrionSpacing.space16,
                OrionSpacing.space12,
                OrionSpacing.space16,
                OrionSpacing.space16,
              ),
        child: OrionButton(
          key: orionDropdownClearButtonKey,
          variant: compact
              ? OrionButtonVariant.flat
              : OrionButtonVariant.bordered,
          size: compact ? OrionButtonSize.small : OrionButtonSize.medium,
          isExpanded: true,
          label: 'Clear selection',
          onPressed: onClear,
        ),
      ),
    );
  }
}

class _OrionDropdownSheetBody<T> extends StatefulWidget {
  const _OrionDropdownSheetBody({
    required this.revision,
    required this.scrollController,
    required this.fitContent,
    required this.options,
    required this.isMulti,
    required this.clearable,
    required this.hasSingleSelection,
    required this.isLoading,
    required this.searchable,
    required this.autofocusSearch,
    required this.searchPlaceholder,
    required this.emptyText,
    required this.emptyState,
    required this.resolveStyle,
    required this.optionBuilder,
    required this.isSelected,
    required this.filterOption,
    required this.selectedCount,
    required this.onSelectSingle,
    required this.onClearSingle,
    required this.onToggleMulti,
    required this.onClearMulti,
    required this.onDoneMulti,
  });

  final ValueNotifier<int> revision;
  final ScrollController scrollController;
  final bool fitContent;
  final List<OrionDropdownOption<T>> options;
  final bool isMulti;
  final bool clearable;
  final bool hasSingleSelection;
  final bool isLoading;
  final bool searchable;
  final bool autofocusSearch;
  final String searchPlaceholder;
  final String emptyText;
  final Widget? emptyState;
  final OrionDropdownStyle Function(BuildContext context) resolveStyle;
  final OrionDropdownOptionBuilder<T>? optionBuilder;
  final bool Function(T value) isSelected;
  final bool Function(OrionDropdownOption<T> option, String query) filterOption;
  final int Function() selectedCount;
  final ValueChanged<int> onSelectSingle;
  final VoidCallback onClearSingle;
  final ValueChanged<int> onToggleMulti;
  final VoidCallback onClearMulti;
  final VoidCallback onDoneMulti;

  @override
  State<_OrionDropdownSheetBody<T>> createState() =>
      _OrionDropdownSheetBodyState<T>();
}

class _OrionDropdownSheetBodyState<T>
    extends State<_OrionDropdownSheetBody<T>> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode(
    debugLabel: 'OrionDropdownSheetSearch',
  );
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  List<int> _filteredIndices() {
    if (!widget.searchable || _query.trim().isEmpty) {
      return List<int>.generate(widget.options.length, (int i) => i);
    }
    final List<int> indices = <int>[];
    for (int i = 0; i < widget.options.length; i++) {
      if (widget.filterOption(widget.options[i], _query)) {
        indices.add(i);
      }
    }
    return indices;
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final OrionDropdownStyle style = widget.resolveStyle(context);

    return ValueListenableBuilder<int>(
      valueListenable: widget.revision,
      builder: (BuildContext context, int _, Widget? _) {
        final List<int> indices = _filteredIndices();
        final List<Widget> listItems = _buildGroupedItems<T>(
          context: context,
          options: widget.options,
          rowIndices: indices,
          isMulti: widget.isMulti,
          isLoading: widget.isLoading,
          emptyText: widget.emptyText,
          emptyState: widget.emptyState,
          style: style,
          optionBuilder: widget.optionBuilder,
          isSelected: widget.isSelected,
          rowKeyFor: null,
          onSelect: widget.isMulti
              ? widget.onToggleMulti
              : widget.onSelectSingle,
          onHover: null,
        );

        final Widget listView = SingleChildScrollView(
          controller: widget.scrollController,
          padding: const EdgeInsets.fromLTRB(
            OrionSpacing.space12,
            OrionSpacing.space4,
            OrionSpacing.space12,
            OrionSpacing.space16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: listItems,
          ),
        );

        return Column(
          mainAxisSize: widget.fitContent ? MainAxisSize.min : MainAxisSize.max,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (widget.searchable)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  OrionSpacing.space16,
                  0.0,
                  OrionSpacing.space16,
                  OrionSpacing.space8,
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest.withValues(
                      alpha: 0.65,
                    ),
                    borderRadius: BorderRadius.circular(OrionRadii.radius12),
                    border: Border.all(
                      color: scheme.outlineVariant,
                      width: 1.0,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: OrionSpacing.space12,
                      vertical: 10.0,
                    ),
                    child: Row(
                      children: <Widget>[
                        Icon(
                          Icons.search_rounded,
                          size: 18.0,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 8.0),
                        Expanded(
                          child: TextField(
                            key: orionDropdownSearchFieldKey,
                            controller: _searchController,
                            focusNode: _searchFocus,
                            autofocus: widget.autofocusSearch,
                            maxLines: 1,
                            autocorrect: false,
                            enableSuggestions: false,
                            decoration: InputDecoration(
                              isCollapsed: true,
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                              hintText: widget.searchPlaceholder,
                            ),
                            onChanged: (String value) =>
                                setState(() => _query = value),
                          ),
                        ),
                        if (_query.isNotEmpty)
                          GestureDetector(
                            key: orionDropdownSearchClearKey,
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            child: Padding(
                              padding: const EdgeInsets.only(left: 8.0),
                              child: Icon(
                                Icons.close_rounded,
                                size: 16.0,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            if (widget.fitContent)
              Flexible(child: listView)
            else
              Expanded(child: listView),
            if (widget.isMulti)
              _DropdownMultiFooter(
                selectedCount: widget.selectedCount(),
                compact: false,
                showClear: widget.clearable,
                onClear: widget.selectedCount() > 0
                    ? widget.onClearMulti
                    : null,
                onDone: widget.onDoneMulti,
              )
            else if (widget.clearable && widget.hasSingleSelection)
              _DropdownSingleClearFooter(
                compact: false,
                onClear: widget.onClearSingle,
              ),
          ],
        );
      },
    );
  }
}

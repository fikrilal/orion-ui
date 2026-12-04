import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:orion_ui/orion_ui.dart';

const List<OrionDropdownOption<String>> _options =
    <OrionDropdownOption<String>>[
      OrionDropdownOption<String>(value: 'nl', label: 'Netherlands'),
      OrionDropdownOption<String>(value: 'de', label: 'Germany'),
      OrionDropdownOption<String>(value: 'fr', label: 'France', enabled: false),
      OrionDropdownOption<String>(value: 'es', label: 'Spain'),
    ];

class _Host extends StatefulWidget {
  const _Host({
    this.initialValue,
    this.onChanged,
    this.enabled = true,
    this.validator,
    this.error,
    this.label,
    this.formKey,
    this.alignment = Alignment.center,
    this.disableAnimations = false,
    this.searchable = false,
    this.options,
  });

  final String? initialValue;
  final ValueChanged<String>? onChanged;
  final bool enabled;
  final FormFieldValidator<String?>? validator;
  final String? error;
  final String? label;
  final GlobalKey<FormState>? formKey;
  final AlignmentGeometry alignment;
  final bool disableAnimations;
  final bool searchable;
  final List<OrionDropdownOption<String>>? options;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  String? _value;

  @override
  void initState() {
    super.initState();
    _value = widget.initialValue;
  }

  @override
  Widget build(BuildContext context) {
    final Widget dropdown = OrionDropdown<String>(
      options: widget.options ?? _options,
      value: _value,
      label: widget.label,
      placeholder: 'Pick one',
      error: widget.error,
      validator: widget.validator,
      enabled: widget.enabled,
      searchable: widget.searchable,
      onChanged: (String value) {
        setState(() => _value = value);
        widget.onChanged?.call(value);
      },
    );
    return MaterialApp(
      theme: OrionTheme.light(),
      builder: widget.disableAnimations
          ? (BuildContext context, Widget? child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: child!,
            )
          : null,
      home: Scaffold(
        body: Align(
          alignment: widget.alignment,
          child: SizedBox(
            width: 300,
            child: widget.formKey != null
                ? Form(key: widget.formKey, child: dropdown)
                : dropdown,
          ),
        ),
      ),
    );
  }
}

OrionDropdownState<String> _state(WidgetTester tester) => tester
    .state<OrionDropdownState<String>>(find.byType(OrionDropdown<String>));

Future<void> _setViewport(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

Future<void> _open(
  WidgetTester tester, [
  String placeholder = 'Pick one',
]) async {
  await tester.tap(find.text(placeholder));
  await tester.pumpAndSettle();
}

void main() {
  group('OrionDropdown', () {
    testWidgets('shows the placeholder, then the selected label', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const _Host());
      expect(find.text('Pick one'), findsOneWidget);
      expect(find.text('Netherlands'), findsNothing);
    });

    testWidgets('shows explicit error text in the caption', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const _Host(error: 'Bad value'));
      expect(find.text('Bad value'), findsOneWidget);
    });

    testWidgets('shows the selected label for a known value', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const _Host(initialValue: 'nl'));
      expect(find.text('Netherlands'), findsOneWidget);
    });

    testWidgets('handles an async/unknown value gracefully without asserting', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const _Host(initialValue: 'zz'));
      expect(tester.takeException(), isNull);
      expect(find.text('Pick one'), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          theme: OrionTheme.light(),
          home: Scaffold(
            body: Center(
              child: OrionDropdown<String>(
                options: _options,
                value: 'zz',
                unknownValueLabel: (String v) => 'Loading ($v)',
              ),
            ),
          ),
        ),
      );
      expect(find.text('Loading (zz)'), findsOneWidget);
    });

    testWidgets(
      'opens anchored below the field with rounded borders preserved',
      (WidgetTester tester) async {
        await _setViewport(tester, const Size(400, 700));
        await tester.pumpWidget(const _Host());
        final Rect triggerRect = tester.getRect(
          find.byType(OrionDropdown<String>),
        );

        await tester.tap(find.text('Pick one'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        final OrionDropdownState<String> state = _state(tester);
        expect(state.isOpen, isTrue);
        expect(state.openDriver.value, greaterThan(0.0));

        await tester.pumpAndSettle();
        final Rect separated = state.panelRect!;
        expect((separated.top - (triggerRect.bottom + 6)).abs(), lessThan(0.5));
        expect(state.openDriver.value, closeTo(1.0, 0.001));

        // The trigger field maintains its clean rounded borders at all times
        final DecoratedBox triggerDecorated = tester.widget<DecoratedBox>(
          find
              .descendant(
                of: find.byType(OrionDropdown<String>),
                matching: find.byType(DecoratedBox),
              )
              .first,
        );
        final BoxDecoration decoration =
            triggerDecorated.decoration as BoxDecoration;
        final BorderRadius radius = decoration.borderRadius as BorderRadius;
        expect(radius.bottomLeft.x, greaterThan(0));
        expect(radius.bottomRight.x, greaterThan(0));
      },
    );

    testWidgets('flips above the field when there is no room below', (
      WidgetTester tester,
    ) async {
      await _setViewport(tester, const Size(400, 300));
      await tester.pumpWidget(const _Host(alignment: Alignment.bottomCenter));
      final Rect triggerRect = tester.getRect(
        find.byType(OrionDropdown<String>),
      );

      await _open(tester);

      final Rect panelRect = _state(tester).panelRect!;
      expect(panelRect.bottom, lessThanOrEqualTo(triggerRect.top + 0.5));
      expect((triggerRect.top - panelRect.bottom - 6).abs(), lessThan(1.0));
    });

    testWidgets('commits the selection once and closes', (
      WidgetTester tester,
    ) async {
      final List<String> changes = <String>[];
      await tester.pumpWidget(_Host(onChanged: changes.add));
      await _open(tester);
      expect(find.text('Germany'), findsOneWidget);

      await tester.tap(find.text('Germany'));
      await tester.pumpAndSettle();

      expect(changes, equals(<String>['de']));
      expect(find.text('Germany'), findsOneWidget);
      expect(_state(tester).panelRect, isNull);
    });

    testWidgets('re-committing the current value closes silently', (
      WidgetTester tester,
    ) async {
      final List<String> changes = <String>[];
      await tester.pumpWidget(
        _Host(initialValue: 'nl', onChanged: changes.add),
      );
      await _open(tester, 'Netherlands');
      expect(find.text('Netherlands'), findsNWidgets(2));

      await tester.tap(find.text('Netherlands').last);
      await tester.pumpAndSettle();

      expect(changes, isEmpty);
      expect(_state(tester).panelRect, isNull);
    });

    testWidgets('an outside tap closes without changing the value', (
      WidgetTester tester,
    ) async {
      final List<String> changes = <String>[];
      await tester.pumpWidget(
        _Host(initialValue: 'nl', onChanged: changes.add),
      );
      await _open(tester, 'Netherlands');

      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      expect(changes, isEmpty);
      expect(_state(tester).panelRect, isNull);
    });

    testWidgets('a drag outside the panel dismisses it', (
      WidgetTester tester,
    ) async {
      await _setViewport(tester, const Size(400, 700));
      await tester.pumpWidget(const _Host());
      await _open(tester);
      expect(find.text('Netherlands'), findsOneWidget);

      await tester.dragFrom(const Offset(380, 660), const Offset(0, -100));
      await tester.pumpAndSettle();

      expect(find.text('Netherlands'), findsNothing);
    });

    testWidgets('a disabled control does not open', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const _Host(enabled: false));
      await tester.tap(find.text('Pick one'));
      await tester.pumpAndSettle();
      expect(find.text('Netherlands'), findsNothing);
    });

    testWidgets(
      'keyboard steps skip disabled options, wrap, and commit with enter',
      (WidgetTester tester) async {
        final List<String> changes = <String>[];
        await tester.pumpWidget(_Host(onChanged: changes.add));
        final OrionDropdownState<String> state = _state(tester);
        state.triggerFocusNode.requestFocus();
        await tester.pump();

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();
        expect(state.isOpen, isTrue);
        expect(state.activeIndex, 0);

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
        await tester.pump();
        expect(state.activeIndex, 3, reason: 'wraps to the last enabled row');

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
        expect(state.activeIndex, 0);

        await tester.sendKeyEvent(LogicalKeyboardKey.end);
        await tester.pump();
        expect(state.activeIndex, 3);

        await tester.sendKeyEvent(LogicalKeyboardKey.home);
        await tester.pump();
        expect(state.activeIndex, 0);

        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(changes, equals(<String>['nl']));
        expect(state.isOpen, isFalse);
        expect(state.triggerFocusNode.hasFocus, isTrue);
      },
    );

    testWidgets('two arrow keys in one frame move two rows', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const _Host());
      final OrionDropdownState<String> state = _state(tester);
      state.triggerFocusNode.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(state.activeIndex, 0);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(state.activeIndex, 3, reason: '0 -> 1 -> 3, skipping disabled');
      await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowDown);
    });

    testWidgets('escape closes and restores focus to the trigger', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const _Host());
      final OrionDropdownState<String> state = _state(tester);
      state.triggerFocusNode.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(state.isOpen, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(state.isOpen, isFalse);
      expect(state.panelRect, isNull);
      expect(state.triggerFocusNode.hasFocus, isTrue);
    });

    testWidgets('tab closes the panel', (WidgetTester tester) async {
      await tester.pumpWidget(const _Host());
      final OrionDropdownState<String> state = _state(tester);
      state.triggerFocusNode.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(state.isOpen, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      expect(state.isOpen, isFalse);
    });

    testWidgets('reduced motion opens and closes at final geometry', (
      WidgetTester tester,
    ) async {
      await _setViewport(tester, const Size(400, 700));
      await tester.pumpWidget(const _Host(disableAnimations: true));
      final Rect triggerRect = tester.getRect(
        find.byType(OrionDropdown<String>),
      );

      await tester.tap(find.text('Pick one'));
      await tester.pump();

      final OrionDropdownState<String> state = _state(tester);
      expect(state.openDriver.value, 1.0);
      final Rect panelRect = state.panelRect!;
      expect((panelRect.top - (triggerRect.bottom + 6)).abs(), lessThan(1.0));

      await tester.tapAt(const Offset(5, 5));
      await tester.pump();
      expect(state.isOpen, isFalse);
      expect(state.panelRect, isNull);
    });

    testWidgets('validation runs through the form and clears on selection', (
      WidgetTester tester,
    ) async {
      final GlobalKey<FormState> formKey = GlobalKey<FormState>();
      await tester.pumpWidget(
        _Host(
          formKey: formKey,
          validator: (String? value) => value == null ? 'Required' : null,
        ),
      );

      expect(formKey.currentState!.validate(), isFalse);
      await tester.pumpAndSettle();
      expect(find.text('Required'), findsOneWidget);

      await _open(tester);
      await tester.tap(find.text('Spain'));
      await tester.pumpAndSettle();

      expect(formKey.currentState!.validate(), isTrue);
      await tester.pump();
      expect(find.text('Required'), findsNothing);
    });

    testWidgets('exposes one semantic node for the control and its options', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        const _Host(initialValue: 'nl', label: 'Country'),
      );

      final Finder triggerNode = find.byWidgetPredicate(
        (Widget widget) =>
            widget is Semantics && widget.properties.label == 'Country',
      );
      final SemanticsNode collapsed = tester.getSemantics(triggerNode);
      expect(collapsed.label, 'Country');
      expect(collapsed.value, 'Netherlands');
      expect(collapsed.flagsCollection.isButton, isTrue);
      expect(collapsed.flagsCollection.isEnabled, Tristate.isTrue);
      expect(collapsed.flagsCollection.isExpanded, Tristate.isFalse);

      await _open(tester, 'Netherlands');
      expect(
        tester.getSemantics(triggerNode).flagsCollection.isExpanded,
        Tristate.isTrue,
      );

      final SemanticsNode optionNode = tester.getSemantics(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is Semantics && widget.properties.selected == true,
        ),
      );
      expect(optionNode.label, 'Netherlands');
      expect(optionNode.flagsCollection.isSelected, Tristate.isTrue);
      expect(optionNode.flagsCollection.isInMutuallyExclusiveGroup, isTrue);
      handle.dispose();
    });

    testWidgets(
      'displays selected option leading widget on trigger face, and prefix wins',
      (WidgetTester tester) async {
        const Key optionLeadingKey = ValueKey<String>('option-star');
        const Key prefixKey = ValueKey<String>('fixed-prefix');

        const List<OrionDropdownOption<String>> richOptions = [
          OrionDropdownOption<String>(
            value: 'star',
            label: 'Favorite',
            leading: Icon(Icons.star, key: optionLeadingKey),
          ),
          OrionDropdownOption<String>(value: 'plain', label: 'Regular'),
        ];

        // 1. When value is null, option leading is not shown
        await tester.pumpWidget(
          MaterialApp(
            theme: OrionTheme.light(),
            home: const Scaffold(
              body: Center(
                child: OrionDropdown<String>(
                  options: richOptions,
                  placeholder: 'Select...',
                ),
              ),
            ),
          ),
        );
        expect(find.byKey(optionLeadingKey), findsNothing);

        // 2. When an option with leading is selected, its leading widget renders on the face
        await tester.pumpWidget(
          MaterialApp(
            theme: OrionTheme.light(),
            home: const Scaffold(
              body: Center(
                child: OrionDropdown<String>(
                  options: richOptions,
                  value: 'star',
                  placeholder: 'Select...',
                ),
              ),
            ),
          ),
        );
        expect(find.byKey(optionLeadingKey), findsOneWidget);

        // 3. Explicit prefix on the dropdown overrides option leading
        await tester.pumpWidget(
          MaterialApp(
            theme: OrionTheme.light(),
            home: const Scaffold(
              body: Center(
                child: OrionDropdown<String>(
                  prefix: Icon(Icons.language, key: prefixKey),
                  options: richOptions,
                  value: 'star',
                  placeholder: 'Select...',
                ),
              ),
            ),
          ),
        );
        expect(find.byKey(prefixKey), findsOneWidget);
        expect(find.byKey(optionLeadingKey), findsNothing);
      },
    );

    testWidgets('taps inside the panel padding do not dismiss the panel', (
      WidgetTester tester,
    ) async {
      await _setViewport(tester, const Size(400, 700));
      await tester.pumpWidget(const _Host());
      await _open(tester);

      final OrionDropdownState<String> state = _state(tester);
      expect(state.isOpen, isTrue);
      final Rect panelRect = state.panelRect!;

      // Tap near the edge of the panel (inside the 8pt padding, away from row text)
      await tester.tapAt(Offset(panelRect.left + 2, panelRect.top + 2));
      await tester.pumpAndSettle();

      // Panel must stay open!
      expect(state.isOpen, isTrue);
      expect(state.panelRect, isNotNull);
    });

    testWidgets(
      'zero-rebuild transform invariant: option rows do not rebuild on open ticks',
      (WidgetTester tester) async {
        int rowBuildCount = 0;
        final List<OrionDropdownOption<String>> testOptions = [
          OrionDropdownOption(
            value: 'a',
            label: 'Alpha',
            leading: Builder(
              builder: (context) {
                rowBuildCount++;
                return const Icon(Icons.star);
              },
            ),
          ),
        ];

        await tester.pumpWidget(
          MaterialApp(
            theme: OrionTheme.light(),
            home: Scaffold(
              body: Center(
                child: OrionDropdown<String>(
                  options: testOptions,
                  placeholder: 'Select',
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Select'));
        await tester.pump(); // Overlay added to tree and laid out once
        final int initialBuilds = rowBuildCount;
        expect(initialBuilds, 1);

        // Pump multiple frames during active spring blossom
        for (int i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
        await tester.pumpAndSettle();

        expect(rowBuildCount, initialBuilds);
      },
    );

    testWidgets(
      'cooperates with parent scrollable: drag cancels trigger tap and scrolls list',
      (WidgetTester tester) async {
        final ScrollController scrollController = ScrollController();
        addTearDown(scrollController.dispose);

        await tester.pumpWidget(
          MaterialApp(
            theme: OrionTheme.light(),
            home: Scaffold(
              body: ListView(
                controller: scrollController,
                children: const [
                  SizedBox(height: 200),
                  OrionDropdown<String>(
                    options: _options,
                    placeholder: 'Scrollable Dropdown',
                  ),
                  SizedBox(height: 800),
                ],
              ),
            ),
          ),
        );

        expect(scrollController.offset, 0.0);
        // Drag upwards starting directly over the dropdown trigger
        await tester.drag(
          find.text('Scrollable Dropdown'),
          const Offset(0, -150),
        );
        await tester.pumpAndSettle();

        expect(scrollController.offset, greaterThan(100.0));
        expect(find.text('Netherlands'), findsNothing); // Panel remained closed
      },
    );

    testWidgets('options length shrinking while open re-measures safely', (
      WidgetTester tester,
    ) async {
      List<OrionDropdownOption<String>> currentOptions = _options; // 4 options
      late void Function(void Function()) setStateHost;

      await tester.pumpWidget(
        MaterialApp(
          theme: OrionTheme.light(),
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                setStateHost = setState;
                return Center(
                  child: OrionDropdown<String>(
                    options: currentOptions,
                    placeholder: 'Dynamic',
                  ),
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('Dynamic'));
      await tester.pumpAndSettle();
      expect(find.text('Spain'), findsOneWidget);

      // Shrink options while open to 2 options
      setStateHost(() {
        currentOptions = const [
          OrionDropdownOption<String>(value: 'nl', label: 'Netherlands'),
          OrionDropdownOption<String>(value: 'de', label: 'Germany'),
        ];
      });
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text('Spain'), findsNothing);
      expect(find.text('Germany'), findsOneWidget);
    });

    testWidgets('touch press down scales option row and recovers on release', (
      WidgetTester tester,
    ) async {
      await _setViewport(tester, const Size(400, 700));
      await tester.pumpWidget(const _Host());
      await _open(tester);

      final Finder netherlandsRow = find.widgetWithText(
        OrionPressable,
        'Netherlands',
      );
      expect(netherlandsRow, findsOneWidget);

      // Start press gesture on Netherlands row
      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.text('Netherlands')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      final OrionPressableState pressableState = tester
          .state<OrionPressableState>(netherlandsRow);
      expect(pressableState.driver.value, lessThan(1.0));

      // Release finger
      await gesture.up();
      await tester.pumpAndSettle();

      // Tap on Netherlands committed the selection and closed the panel
      expect(find.text('Netherlands'), findsOneWidget);
      expect(_state(tester).panelRect, isNull);
    });

    testWidgets('deactivation safety: unmounting mid-flight does not throw', (
      WidgetTester tester,
    ) async {
      bool mounted = true;
      late void Function(void Function()) setStateHost;

      await tester.pumpWidget(
        MaterialApp(
          theme: OrionTheme.light(),
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                setStateHost = setState;
                return Center(
                  child: mounted
                      ? const OrionDropdown<String>(
                          options: _options,
                          placeholder: 'Unmount test',
                        )
                      : const SizedBox(),
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('Unmount test'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 30));

      // Unmount while opening animation is active
      setStateHost(() => mounted = false);
      await tester.pumpAndSettle();

      expect(find.text('Unmount test'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'mid-flight retargeting: closing mid-open reverses smoothly without snapping',
      (WidgetTester tester) async {
        await _setViewport(tester, const Size(400, 700));
        await tester.pumpWidget(const _Host());

        // Open
        await tester.tap(find.text('Pick one'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 40));

        final OrionDropdownState<String> state = _state(tester);
        expect(state.isOpen, isTrue);
        final double midOpenVal = state.openDriver.value;
        expect(midOpenVal, greaterThan(0.0));
        expect(midOpenVal, lessThan(1.0));

        // Close mid-flight via hide
        state.hide();
        await tester.pump();
        // Immediately after retargeting, value is continuous
        expect(state.openDriver.value, closeTo(midOpenVal, 0.05));

        await tester.pumpAndSettle();
        expect(state.isOpen, isFalse);
        expect(state.panelRect, isNull);
      },
    );

    testWidgets(
      'a searchable dropdown shows a search icon and in-panel field',
      (WidgetTester tester) async {
        await tester.pumpWidget(const _Host());
        expect(find.byIcon(Icons.search_rounded), findsNothing);

        await tester.pumpWidget(const _Host(searchable: true));
        expect(find.byIcon(Icons.search_rounded), findsOneWidget);

        await _open(tester);
        expect(find.byKey(orionDropdownSearchFieldKey), findsOneWidget);
        expect(find.byType(TextField), findsOneWidget);
      },
    );

    testWidgets('searchable defaults to false', (WidgetTester tester) async {
      await tester.pumpWidget(const _Host());
      expect(
        tester
            .widget<OrionDropdown<String>>(find.byType(OrionDropdown<String>))
            .searchable,
        isFalse,
      );
    });

    testWidgets(
      'a query keeps a case-insensitive subsequence of the label, description, and string value',
      (WidgetTester tester) async {
        const List<OrionDropdownOption<String>> described =
            <OrionDropdownOption<String>>[
              OrionDropdownOption<String>(
                value: 'a',
                label: 'Alpha',
                description: 'Netherlands office',
              ),
              OrionDropdownOption<String>(value: 'b', label: 'Beta'),
              OrionDropdownOption<String>(
                value: 'netherlands',
                label: 'Lowlands',
              ),
            ];
        await tester.pumpWidget(
          const _Host(searchable: true, options: described),
        );
        await _open(tester);
        await tester.enterText(find.byType(TextField), '  NeT ');
        await tester.pump();

        expect(find.text('Alpha'), findsOneWidget);
        expect(find.text('Lowlands'), findsOneWidget);
        expect(find.text('Beta'), findsNothing);

        await tester.enterText(find.byType(TextField), 'off');
        await tester.pump();
        expect(find.text('Alpha'), findsOneWidget);
        expect(find.text('Lowlands'), findsNothing);
      },
    );

    testWidgets('an int value is not searched through its toString', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: OrionTheme.light(),
          home: const Scaffold(
            body: Center(
              child: SizedBox(
                width: 300,
                child: OrionDropdown<int>(
                  searchable: true,
                  placeholder: 'Pick one',
                  options: <OrionDropdownOption<int>>[
                    OrionDropdownOption<int>(value: 123, label: 'Count'),
                    OrionDropdownOption<int>(value: 7, label: 'Seven'),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await _open(tester);
      await tester.enterText(find.byType(TextField), '123');
      await tester.pump();
      expect(find.text('No matches'), findsOneWidget);
      expect(find.text('Count'), findsNothing);

      await tester.enterText(find.byType(TextField), 'sev');
      await tester.pump();
      expect(find.text('Seven'), findsOneWidget);
      expect(find.text('Count'), findsNothing);
    });

    testWidgets(
      'a disabled match stays visible, is not the cursor, and does not commit',
      (WidgetTester tester) async {
        final List<String> changes = <String>[];
        await tester.pumpWidget(
          _Host(searchable: true, onChanged: changes.add),
        );
        await _open(tester);
        await tester.enterText(find.byType(TextField), 'fra');
        await tester.pump();

        expect(find.text('France'), findsOneWidget);
        expect(find.text('Netherlands'), findsNothing);
        expect(_state(tester).activeIndex, isNull);

        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(changes, isEmpty);
        expect(_state(tester).isOpen, isTrue);
        expect(find.text('No matches'), findsNothing);
      },
    );

    testWidgets(
      'a query that hides the cursor falls back, and Enter commits that row',
      (WidgetTester tester) async {
        final List<String> changes = <String>[];
        await tester.pumpWidget(
          _Host(searchable: true, initialValue: 'nl', onChanged: changes.add),
        );
        await tester.tap(find.text('Netherlands'));
        await tester.pumpAndSettle();
        expect(_state(tester).activeIndex, 0);

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
        expect(_state(tester).activeIndex, 3);

        await tester.enterText(find.byKey(orionDropdownSearchFieldKey), 'ger');
        await tester.pump();
        expect(find.text('Spain'), findsNothing);
        // Trigger retains the current selected label ('Netherlands') while the
        // panel list itself filters down to only 'Germany'.
        expect(find.text('Netherlands'), findsOneWidget);
        expect(find.text('Germany'), findsOneWidget);
        expect(_state(tester).activeIndex, 1);

        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(changes, equals(<String>['de']));
        expect(_state(tester).isOpen, isFalse);
        expect(find.text('Germany'), findsOneWidget);
      },
    );

    testWidgets('an empty result stays open and Enter commits nothing', (
      WidgetTester tester,
    ) async {
      final List<String> changes = <String>[];
      await tester.pumpWidget(_Host(searchable: true, onChanged: changes.add));
      await _open(tester);
      await tester.enterText(find.byType(TextField), 'zzzz');
      await tester.pump();

      expect(find.text('No matches'), findsOneWidget);
      expect(find.text('Netherlands'), findsNothing);
      expect(_state(tester).activeIndex, isNull);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(changes, isEmpty);
      expect(_state(tester).isOpen, isTrue);
    });

    testWidgets(
      'closing clears the query on the face and the next open lists everything',
      (WidgetTester tester) async {
        await tester.pumpWidget(const _Host(searchable: true));
        await _open(tester);
        await tester.enterText(find.byType(TextField), 'net');
        await tester.pump();
        expect(find.text('Germany'), findsNothing);

        await tester.tapAt(const Offset(5, 5));
        await tester.pump();
        final OrionDropdownState<String> state = _state(tester);
        expect(state.isOpen, isTrue);
        expect(find.text('Germany'), findsNothing);
        expect(find.text('Netherlands'), findsOneWidget);
        expect(find.text('Pick one'), findsOneWidget);

        await tester.pumpAndSettle();
        expect(state.isOpen, isFalse);
        expect(find.byType(TextField), findsNothing);
        expect(find.text('Pick one'), findsOneWidget);

        await _open(tester);
        expect(find.text('Germany'), findsOneWidget);
        expect(find.text('Spain'), findsOneWidget);
        expect(find.text('France'), findsOneWidget);
      },
    );

    testWidgets(
      'arrows move the visible rows, and an arrow while closed only opens',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          const _Host(searchable: true, initialValue: 'es'),
        );
        final OrionDropdownState<String> state = _state(tester);
        state.triggerFocusNode.requestFocus();
        await tester.pump();

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();
        expect(state.isOpen, isTrue);
        expect(state.activeIndex, 3);

        await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowDown);
        await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
        expect(state.activeIndex, 1, reason: 'Spain -> Netherlands -> Germany');
        await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowDown);

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(state.isOpen, isFalse);
        expect(state.triggerFocusNode.hasFocus, isTrue);
      },
    );

    testWidgets('space types into the query when search field is focused', (
      WidgetTester tester,
    ) async {
      final List<String> changes = <String>[];
      await tester.pumpWidget(_Host(searchable: true, onChanged: changes.add));
      await _open(tester);
      expect(_state(tester).activeIndex, 0);

      // Opening by tap does not auto-focus the search TextField by default
      // (avoids popping the soft keyboard on mobile before the user taps Search).
      final TextField searchField = tester.widget<TextField>(
        find.byKey(orionDropdownSearchFieldKey),
      );
      expect(searchField.focusNode!.hasFocus, isFalse);

      await tester.tap(find.byKey(orionDropdownSearchFieldKey));
      await tester.pump();
      expect(searchField.focusNode!.hasFocus, isTrue);

      // The hardware key must not commit. A widget test has no IME, so the
      // character arrives through the text input connection.
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(changes, isEmpty);
      expect(_state(tester).isOpen, isTrue);
      expect(_state(tester).activeIndex, 0);

      await tester.showKeyboard(find.byType(TextField));
      tester.testTextInput.enterText(' ');
      await tester.pump();
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        ' ',
      );
      expect(changes, isEmpty);
      expect(_state(tester).isOpen, isTrue);
      expect(find.text('Netherlands'), findsOneWidget);
    });

    testWidgets('a tap in the query stays open and the chevron closes it', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const _Host(searchable: true));
      await _open(tester);
      expect(_state(tester).isOpen, isTrue);

      await tester.tap(find.byType(TextField));
      await tester.pump();
      expect(_state(tester).isOpen, isTrue);

      await tester.tap(find.byIcon(Icons.keyboard_arrow_down_rounded));
      await tester.pumpAndSettle();
      expect(_state(tester).isOpen, isFalse);
    });
  });

  group('OrionDropdownStyle', () {
    test('merges field-by-field and lerps with discrete specs swapping', () {
      const OrionDropdownStyle base = OrionDropdownStyle(
        panelGap: 4,
        pressScale: 0.9,
        springSpec: OrionDropdownPresets.unfoldSpring,
      );
      final OrionDropdownStyle merged = base.merge(
        const OrionDropdownStyle(panelGap: 12),
      );
      expect(merged.panelGap, 12);
      expect(merged.pressScale, 0.9);

      final OrionDropdownStyle lerped = OrionDropdownStyle.lerp(
        base,
        const OrionDropdownStyle(
          panelGap: 8,
          springSpec: OrionDropdownPresets.separationSpring,
        ),
        0.25,
      )!;
      expect(lerped.panelGap, closeTo(5, 0.001));
      // The kit's lerp convention treats a missing side as 0, like the tabs
      // and popover styles do.
      expect(lerped.pressScale, closeTo(0.675, 0.001));
      expect(lerped.springSpec, OrionDropdownPresets.unfoldSpring);
    });
  });

  group('OrionDropdown Rework Capabilities', () {
    testWidgets('panel matches full trigger width beyond 320 pt by default', (
      WidgetTester tester,
    ) async {
      await _setViewport(tester, const Size(440, 700));
      await tester.pumpWidget(
        MaterialApp(
          theme: OrionTheme.light(),
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 380,
                child: OrionDropdown<String>(
                  options: _options,
                  placeholder: 'Wide dropdown',
                  onChanged: (_) {},
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Wide dropdown'));
      await tester.pumpAndSettle();

      final Rect panel = _state(tester).panelRect!;
      expect(panel.width, closeTo(380.0, 0.5));
    });

    testWidgets(
      'clearable single-select clears from inside the open menu without a trigger X',
      (WidgetTester tester) async {
        String? value = 'nl';
        bool cleared = false;

        await tester.pumpWidget(
          MaterialApp(
            theme: OrionTheme.light(),
            home: Scaffold(
              body: StatefulBuilder(
                builder: (BuildContext context, StateSetter setState) {
                  return Center(
                    child: SizedBox(
                      width: 300,
                      child: OrionDropdown<String>(
                        options: _options,
                        value: value,
                        placeholder: 'Choose',
                        clearable: true,
                        onChanged: (String v) => setState(() => value = v),
                        onCleared: () {
                          cleared = true;
                          setState(() => value = null);
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );

        // No clear button on the closed trigger (prevents accidental clears).
        expect(find.byKey(orionDropdownClearButtonKey), findsNothing);
        expect(find.byIcon(Icons.close_rounded), findsNothing);

        // Open menu -> Clear selection button appears inside the panel footer.
        await tester.tap(find.text('Netherlands'));
        await tester.pumpAndSettle();
        expect(find.byKey(orionDropdownClearButtonKey), findsOneWidget);

        await tester.tap(find.byKey(orionDropdownClearButtonKey));
        await tester.pumpAndSettle();

        expect(cleared, isTrue);
        expect(value, isNull);
        expect(_state(tester).isOpen, isFalse);
        expect(find.text('Choose'), findsOneWidget);
      },
    );

    testWidgets(
      'OrionDropdown.multi toggles multiple options, shows tags + overflow, and clears in menu',
      (WidgetTester tester) async {
        await _setViewport(tester, const Size(400, 700));
        Set<String> selected = <String>{'nl'};

        await tester.pumpWidget(
          MaterialApp(
            theme: OrionTheme.light(),
            home: Scaffold(
              body: StatefulBuilder(
                builder: (BuildContext context, StateSetter setState) {
                  return Center(
                    child: SizedBox(
                      width: 320,
                      child: OrionDropdown<String>.multi(
                        options: _options,
                        values: selected,
                        placeholder: 'Pick countries',
                        clearable: true,
                        maxVisibleTags: 2,
                        onValuesChanged: (Set<String> next) =>
                            setState(() => selected = next),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );

        // No clear X on closed trigger or inline tags.
        expect(find.byIcon(Icons.close_rounded), findsNothing);

        await tester.tap(find.text('Netherlands'));
        await tester.pumpAndSettle();
        expect(_state(tester).isOpen, isTrue);

        // Selecting Germany and Spain keeps the panel open.
        await tester.tap(find.text('Germany'));
        await tester.pump();
        await tester.tap(find.text('Spain'));
        await tester.pump();

        expect(_state(tester).isOpen, isTrue);
        expect(selected, <String>{'nl', 'de', 'es'});
        expect(find.text('3 selected'), findsOneWidget);
        expect(find.text('+1'), findsOneWidget);

        // Clear button inside footer clears all values while staying open.
        await tester.tap(find.byKey(orionDropdownMultiClearKey));
        await tester.pump();
        expect(selected, isEmpty);
        expect(find.text('0 selected'), findsOneWidget);

        // Done button closes the panel.
        await tester.tap(find.byKey(orionDropdownMultiDoneKey));
        await tester.pumpAndSettle();
        expect(_state(tester).isOpen, isFalse);
        expect(find.text('Pick countries'), findsOneWidget);
      },
    );

    testWidgets(
      'bottom sheet presentation opens OrionBottomSheet, filters, and commits',
      (WidgetTester tester) async {
        await _setViewport(tester, const Size(400, 800));
        String? selected;

        await tester.pumpWidget(
          MaterialApp(
            theme: OrionTheme.light(),
            home: Scaffold(
              body: StatefulBuilder(
                builder: (BuildContext context, StateSetter setState) {
                  return Center(
                    child: SizedBox(
                      width: 320,
                      child: OrionDropdown<String>(
                        options: _options,
                        value: selected,
                        label: 'Country',
                        placeholder: 'Pick in sheet',
                        searchable: true,
                        presentation: OrionDropdownPresentation.sheet,
                        onChanged: (String v) => setState(() => selected = v),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );

        await tester.tap(find.text('Pick in sheet'));
        await tester.pumpAndSettle();

        expect(find.byType(OrionBottomSheet), findsOneWidget);
        expect(find.byKey(orionDropdownSearchFieldKey), findsOneWidget);

        await tester.enterText(find.byKey(orionDropdownSearchFieldKey), 'spa');
        await tester.pump();
        expect(find.text('Spain'), findsOneWidget);
        expect(find.text('Germany'), findsNothing);

        await tester.tap(find.text('Spain'));
        await tester.pumpAndSettle();

        expect(selected, 'es');
        expect(find.byType(OrionBottomSheet), findsNothing);
        expect(find.text('Spain'), findsOneWidget);
      },
    );

    testWidgets(
      'renders group headers, matches searchTerms aliases, and hides empty groups',
      (WidgetTester tester) async {
        const List<OrionDropdownOption<String>> grouped =
            <OrionDropdownOption<String>>[
              OrionDropdownOption<String>(
                value: 'us',
                label: 'United States',
                group: 'Americas',
                searchTerms: <String>['USA', 'America'],
              ),
              OrionDropdownOption<String>(
                value: 'jp',
                label: 'Japan',
                group: 'Asia',
                searchTerms: <String>['Nippon'],
              ),
            ];

        await tester.pumpWidget(
          const _Host(searchable: true, options: grouped),
        );
        await _open(tester);

        expect(find.text('Americas'), findsOneWidget);
        expect(find.text('Asia'), findsOneWidget);

        await tester.enterText(find.byKey(orionDropdownSearchFieldKey), 'usa');
        await tester.pump();
        expect(find.text('United States'), findsOneWidget);
        expect(find.text('Americas'), findsOneWidget);
        expect(find.text('Japan'), findsNothing);
        expect(find.text('Asia'), findsNothing);

        // Clear search button restores all groups.
        await tester.tap(find.byKey(orionDropdownSearchClearKey));
        await tester.pump();
        expect(find.text('Japan'), findsOneWidget);
        expect(find.text('Asia'), findsOneWidget);
      },
    );

    testWidgets(
      'keeps searchable popover above soft keyboard viewInsets and omits border when width <= 0',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(400, 700);
        tester.view.devicePixelRatio = 1.0;
        tester.view.viewInsets = const FakeViewPadding(bottom: 300.0);
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
          tester.view.resetViewInsets();
        });

        await tester.pumpWidget(
          MaterialApp(
            theme: OrionTheme.light(),
            home: Scaffold(
              body: Align(
                alignment: const Alignment(0, 0.1),
                child: SizedBox(
                  width: 300,
                  child: OrionDropdown<String>(
                    options: _options,
                    searchable: true,
                    placeholder: 'Search above keyboard',
                    style: OrionDropdownStyle.from(
                      borderWidth: 0,
                      panelBorderWidth: 0,
                    ),
                    onChanged: (_) {},
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Search above keyboard'));
        await tester.pumpAndSettle();

        final Rect panel = _state(tester).panelRect!;
        // Panel must stay above the 300pt keyboard (700 - 300 = 400).
        expect(panel.bottom, lessThanOrEqualTo(400.0));

        // Zero-width borders are omitted completely (no 1-px hairline).
        final DecoratedBox triggerBox = tester.widget<DecoratedBox>(
          find
              .descendant(
                of: find.byType(OrionDropdown<String>),
                matching: find.byType(DecoratedBox),
              )
              .first,
        );
        expect((triggerBox.decoration as BoxDecoration).border, isNull);
      },
    );

    testWidgets(
      'presets elevate dark panel to surfaceContainer and render crisp onSurface row labels',
      (WidgetTester tester) async {
        final OrionDropdownStyle dark = OrionDropdownPresets.resolve(
          variant: OrionDropdownVariant.outline,
          size: OrionDropdownSize.medium,
          scheme: OrionColors.darkScheme,
          textTheme: OrionTheme.dark().textTheme,
        );
        expect(dark.panelColor, OrionColors.darkScheme.surfaceContainer);
        expect(dark.panelBorderColor, OrionColors.darkScheme.outlineVariant);
        expect(
          dark.fillColor?.resolve(const <WidgetState>{}),
          OrionColors.darkInputFill(OrionColors.darkScheme),
        );
        expect(
          dark.fillColor?.resolve(const <WidgetState>{WidgetState.disabled}),
          OrionColors.darkInputFill(OrionColors.darkScheme, factor: 0.15),
        );
        expect(dark.labelColor, OrionColors.darkScheme.onSurface);
        expect(dark.panelMaxWidth, isNull);
      },
    );

    testWidgets('autofocusSearch: true focuses search field on tap open', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: OrionTheme.light(),
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 300,
                child: OrionDropdown<String>(
                  options: _options,
                  placeholder: 'Autofocus search',
                  searchable: true,
                  autofocusSearch: true,
                  onChanged: (_) {},
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Autofocus search'));
      await tester.pumpAndSettle();

      final TextField searchField = tester.widget<TextField>(
        find.byKey(orionDropdownSearchFieldKey),
      );
      expect(searchField.focusNode!.hasFocus, isTrue);
    });

    testWidgets(
      'searchable multi-select sheet scrolls immediately on first swipe so last item clears footer',
      (WidgetTester tester) async {
        await _setViewport(tester, const Size(360, 560));
        final List<OrionDropdownOption<int>> manyOptions =
            List<OrionDropdownOption<int>>.generate(
              12,
              (int i) => OrionDropdownOption<int>(
                value: i,
                label: 'Option $i',
                description: 'Detail for option $i',
              ),
            );
        Set<int> selected = <int>{};

        await tester.pumpWidget(
          MaterialApp(
            theme: OrionTheme.light(),
            home: Scaffold(
              body: StatefulBuilder(
                builder: (BuildContext context, StateSetter setState) {
                  return Center(
                    child: SizedBox(
                      width: 300,
                      child: OrionDropdown<int>.multi(
                        options: manyOptions,
                        values: selected,
                        placeholder: 'Pick items',
                        searchable: true,
                        presentation: OrionDropdownPresentation.sheet,
                        onValuesChanged: (Set<int> next) =>
                            setState(() => selected = next),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );

        await tester.tap(find.text('Pick items'));
        await tester.pumpAndSettle();

        // Drag upward inside the sheet list to reach the final option.
        await tester.drag(find.text('Option 2'), const Offset(0, -500));
        await tester.pumpAndSettle();

        final double lastBottom = tester
            .getBottomLeft(find.text('Detail for option 11'))
            .dy;
        final double doneTop = tester
            .getTopLeft(find.byKey(orionDropdownMultiDoneKey))
            .dy;
        expect(lastBottom, lessThan(doneTop));

        await tester.tap(find.text('Option 11'));
        await tester.pumpAndSettle();
        expect(selected, contains(11));
      },
    );

    testWidgets('can be re-opened immediately while closing without cooldown', (
      WidgetTester tester,
    ) async {
      await _setViewport(tester, const Size(400, 700));
      await tester.pumpWidget(const _Host());
      await _open(tester);

      // Select an option to start closing the popover.
      await tester.tap(find.text('Germany'));
      await tester.pump(const Duration(milliseconds: 50));

      // Re-tap trigger immediately mid-close: barrier must not block it.
      await tester.tap(find.text('Germany').first);
      await tester.pumpAndSettle();

      expect(_state(tester).isOpen, isTrue);
      expect(find.text('Netherlands'), findsOneWidget);
    });

    testWidgets('sheet presentation preserves locally scoped dark Theme', (
      WidgetTester tester,
    ) async {
      await _setViewport(tester, const Size(400, 700));
      await tester.pumpWidget(
        MaterialApp(
          theme: OrionTheme.light(),
          home: Theme(
            data: OrionTheme.dark(),
            child: Scaffold(
              body: Center(
                child: SizedBox(
                  width: 300,
                  child: OrionDropdown<String>(
                    options: const <OrionDropdownOption<String>>[
                      OrionDropdownOption<String>(
                        value: 'id',
                        label: 'Indonesia',
                      ),
                      OrionDropdownOption<String>(value: 'jp', label: 'Japan'),
                    ],
                    value: null,
                    placeholder: 'Select country',
                    presentation: OrionDropdownPresentation.sheet,
                    onChanged: (_) {},
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Select country'));
      await tester.pumpAndSettle();

      final Finder optionFinder = find.text('Indonesia');
      expect(optionFinder, findsOneWidget);
      final BuildContext optionContext = tester.element(optionFinder);
      expect(Theme.of(optionContext).brightness, Brightness.dark);
      expect(
        Theme.of(optionContext).colorScheme.surface,
        OrionColors.darkScheme.surface,
      );
    });

    testWidgets(
      'sheet presentation updates row styles live when host theme flips while open',
      (WidgetTester tester) async {
        await _setViewport(tester, const Size(400, 700));
        ThemeMode mode = ThemeMode.light;
        late StateSetter setAppState;

        await tester.pumpWidget(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              setAppState = setState;
              return MaterialApp(
                themeMode: mode,
                theme: OrionTheme.light(),
                darkTheme: OrionTheme.dark(),
                home: Scaffold(
                  body: Center(
                    child: SizedBox(
                      width: 300,
                      child: OrionDropdown<String>(
                        options: const <OrionDropdownOption<String>>[
                          OrionDropdownOption<String>(
                            value: 'id',
                            label: 'Indonesia',
                          ),
                        ],
                        value: null,
                        placeholder: 'Select country',
                        presentation: OrionDropdownPresentation.sheet,
                        onChanged: (_) {},
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );

        await tester.tap(find.text('Select country'));
        await tester.pumpAndSettle();

        Text rowText = tester.widget<Text>(find.text('Indonesia'));
        expect(rowText.style?.color, OrionColors.lightScheme.onSurface);

        setAppState(() => mode = ThemeMode.dark);
        await tester.pumpAndSettle();

        rowText = tester.widget<Text>(find.text('Indonesia'));
        expect(
          rowText.style?.color,
          OrionColors.darkScheme.onSurface,
          reason:
              'sheet rows must resolve style dynamically from live sheet Theme',
        );
      },
    );

    testWidgets(
      'popover panel paints border as foreground overlay above clipped rows',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: OrionTheme.light(),
            home: Scaffold(
              body: Center(
                child: SizedBox(
                  width: 300,
                  child: OrionDropdown<String>(
                    options: _options,
                    placeholder: 'Open popover',
                    presentation: OrionDropdownPresentation.popover,
                    onChanged: (_) {},
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open popover'));
        await tester.pumpAndSettle();

        final Iterable<DecoratedBox> foregroundBorders = tester
            .widgetList<DecoratedBox>(find.byType(DecoratedBox))
            .where(
              (DecoratedBox box) =>
                  box.position == DecorationPosition.foreground &&
                  box.decoration is BoxDecoration &&
                  (box.decoration as BoxDecoration).border != null,
            );
        expect(foregroundBorders, isNotEmpty);
      },
    );

    testWidgets(
      'popover aligns directly below trigger inside an offset nested Navigator',
      (WidgetTester tester) async {
        await _setViewport(tester, const Size(1200, 800));
        final GlobalKey frameKey = GlobalKey();
        final GlobalKey dropdownKey = GlobalKey();

        await tester.pumpWidget(
          MaterialApp(
            theme: OrionTheme.light(),
            home: Scaffold(
              body: Padding(
                padding: const EdgeInsets.only(left: 220, top: 140),
                child: SizedBox(
                  key: frameKey,
                  width: 700,
                  height: 520,
                  child: Navigator(
                    onGenerateRoute: (RouteSettings settings) =>
                        MaterialPageRoute<void>(
                          settings: settings,
                          builder: (BuildContext _) => Scaffold(
                            body: Padding(
                              padding: const EdgeInsets.only(left: 48, top: 40),
                              child: SizedBox(
                                width: 240,
                                child: OrionDropdown<String>(
                                  key: dropdownKey,
                                  options: _options,
                                  placeholder: 'Nested popover',
                                  presentation:
                                      OrionDropdownPresentation.popover,
                                  onChanged: (_) {},
                                ),
                              ),
                            ),
                          ),
                        ),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Nested popover'));
        await tester.pumpAndSettle();

        final Rect triggerRect = tester.getRect(find.byKey(dropdownKey));
        final Rect frameRect = tester.getRect(find.byKey(frameKey));
        final Rect panel = _state(tester).panelRect!;

        expect(panel.left, closeTo(triggerRect.left, 1.5));
        expect(panel.top, greaterThanOrEqualTo(triggerRect.bottom));
        expect(panel.top - triggerRect.bottom, lessThanOrEqualTo(16.0));
        expect(panel.right, lessThanOrEqualTo(frameRect.right));
        expect(panel.bottom, lessThanOrEqualTo(frameRect.bottom));
      },
    );

    testWidgets(
      'useRootNavigator: false keeps sheet modal contained inside nested Navigator',
      (WidgetTester tester) async {
        await _setViewport(tester, const Size(1200, 800));
        final GlobalKey frameKey = GlobalKey();
        String? picked;

        await tester.pumpWidget(
          MaterialApp(
            theme: OrionTheme.light(),
            home: Scaffold(
              body: Center(
                child: SizedBox(
                  key: frameKey,
                  width: 380,
                  height: 560,
                  child: Navigator(
                    onGenerateRoute: (RouteSettings settings) =>
                        MaterialPageRoute<void>(
                          settings: settings,
                          builder: (BuildContext _) => Scaffold(
                            body: Center(
                              child: SizedBox(
                                width: 240,
                                child: OrionDropdown<String>(
                                  options: _options,
                                  placeholder: 'Scoped sheet',
                                  presentation: OrionDropdownPresentation.sheet,
                                  useRootNavigator: false,
                                  onChanged: (String v) => picked = v,
                                ),
                              ),
                            ),
                          ),
                        ),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Scoped sheet'));
        await tester.pumpAndSettle();

        final Rect frameRect = tester.getRect(find.byKey(frameKey));
        final Rect sheetRect = tester.getRect(find.byType(OrionBottomSheet));

        expect(sheetRect.left, greaterThanOrEqualTo(frameRect.left - 0.5));
        expect(sheetRect.right, lessThanOrEqualTo(frameRect.right + 0.5));
        expect(sheetRect.bottom, closeTo(frameRect.bottom, 1.0));
        expect(sheetRect.width, closeTo(frameRect.width, 1.0));

        await tester.tap(find.text('Germany'));
        await tester.pumpAndSettle();
        expect(picked, 'de');
      },
    );

    testWidgets(
      'disposing dropdown while root sheet is open cleans up without crashing',
      (WidgetTester tester) async {
        await _setViewport(tester, const Size(400, 700));
        bool mounted = true;
        late StateSetter rebuild;

        await tester.pumpWidget(
          MaterialApp(
            theme: OrionTheme.light(),
            home: StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                rebuild = setState;
                return Scaffold(
                  body: mounted
                      ? Center(
                          child: SizedBox(
                            width: 240,
                            child: OrionDropdown<String>(
                              options: _options,
                              placeholder: 'Open root sheet',
                              presentation: OrionDropdownPresentation.sheet,
                              onChanged: (_) {},
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                );
              },
            ),
          ),
        );

        await tester.tap(find.text('Open root sheet'));
        await tester.pumpAndSettle();
        expect(find.byType(OrionBottomSheet), findsOneWidget);

        rebuild(() => mounted = false);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  });
}

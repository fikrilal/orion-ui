import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orion_ui/orion_ui.dart';

import 'package:orion_ui_example/main.dart';
import 'package:orion_ui_example/showcase/orion_avatar_showcase_screen.dart';
import 'package:orion_ui_example/showcase/orion_showcase_scaffold.dart';
import 'package:orion_ui_example/showcase/orion_skeleton_showcase_screen.dart';

void main() {
  testWidgets('Orion Showcase index renders all 26 entries and navigates', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const OrionShowcaseApp());
    await tester.pumpAndSettle();

    expect(find.text('Orion Showcase'), findsOneWidget);
    expect(find.text('26 COMPONENTS'), findsOneWidget);
    expect(find.text('Avatar'), findsOneWidget);
    expect(find.text('Buttons'), findsOneWidget);

    await tester.tap(find.text('Buttons'));
    await tester.pumpAndSettle();

    expect(find.text('Orion Buttons'), findsOneWidget);
    expect(find.text('Playground'), findsOneWidget);
  });

  testWidgets(
    'Desktop split shell renders sidebar + detail pane, filters search, switches brand accent, and copies code',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      String? copiedText;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (MethodCall call) async {
          if (call.method == 'Clipboard.setData') {
            copiedText =
                (call.arguments as Map<dynamic, dynamic>)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(() {
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        );
      });

      await tester.pumpWidget(const OrionShowcaseApp());
      await tester.pumpAndSettle();

      // Desktop split mounts sidebar and default first component without back button.
      expect(
        find.byKey(const ValueKey<String>('showcase-desktop-sidebar')),
        findsOneWidget,
      );
      expect(find.text('Orion Accordion'), findsOneWidget);
      expect(find.byType(BackButton), findsNothing);

      // Search filters the sidebar and selects Buttons.
      await tester.enterText(
        find.byKey(const ValueKey<String>('showcase-search-field')),
        'button',
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('showcase-sidebar-buttons')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('showcase-sidebar-calendar')),
        findsNothing,
      );

      await tester.tap(
        find.byKey(const ValueKey<String>('showcase-sidebar-buttons')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Orion Buttons'), findsOneWidget);

      // Live brand accent switcher updates the Theme ColorScheme across the app.
      await tester.tap(
        find.byKey(const ValueKey<String>('showcase-accent-indigo')),
      );
      await tester.pumpAndSettle();
      final ThemeData accentedTheme = Theme.of(
        tester.element(find.text('Orion Buttons')),
      );
      expect(accentedTheme.colorScheme.primary, const Color(0xFF4F46E5));

      // Switch to Code tab and verify one-click clipboard copy.
      await tester.tap(find.text('Code').first);
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('showcase-copy-code')).first,
      );
      await tester.pump();
      expect(copiedText, contains('OrionButton('));
      expect(find.text('Copied'), findsOneWidget);

      // Advance past the 1800ms reset timer so no pending timers remain.
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Copy'), findsWidgets);
    },
  );

  testWidgets(
    'Deep link initialSlug opens target showcase, mobile accent popover works, and resize preserves route',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(500, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(const OrionShowcaseApp(initialSlug: 'avatar'));
      await tester.pumpAndSettle();

      expect(find.text('Orion Avatar'), findsOneWidget);

      // Mobile AppBar accent popover opens, applies Emerald accent, and closes.
      await tester.tap(
        find.byKey(const ValueKey<String>('showcase-accent-button')),
      );
      await tester.pumpAndSettle();
      expect(find.text('BRAND ACCENT'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey<String>('showcase-accent-opt-emerald')),
      );
      await tester.pumpAndSettle();
      expect(find.text('BRAND ACCENT'), findsNothing);
      final ColorScheme scheme = Theme.of(
        tester.element(find.text('Orion Avatar')),
      ).colorScheme;
      expect(
        scheme.primary,
        OrionColors.fromAccent(
          const Color(0xFF059669),
          brightness: Brightness.light,
        ).primary,
      );

      // Widening across the 900 pt desktop breakpoint preserves the active Avatar screen.
      tester.view.physicalSize = const Size(1280, 800);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('showcase-desktop-sidebar')),
        findsOneWidget,
      );
      expect(find.text('Orion Avatar'), findsOneWidget);

      // Shrinking back to mobile preserves Avatar with a working back button.
      tester.view.physicalSize = const Size(500, 800);
      await tester.pumpAndSettle();
      expect(find.text('Orion Avatar'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Orion Showcase'), findsOneWidget);
      expect(find.text('26 COMPONENTS'), findsOneWidget);
    },
  );

  testWidgets(
    'OrionThemedScaffold inherits dark parent theme and toggles via OrionSwitch',
    (WidgetTester tester) async {
      Brightness? bodyBrightness;
      await tester.pumpWidget(
        MaterialApp(
          theme: OrionTheme.dark(),
          home: OrionThemedScaffold(
            title: 'Test Screen',
            builder: (BuildContext context) {
              bodyBrightness = Theme.of(context).brightness;
              return const Text('Body');
            },
          ),
        ),
      );

      expect(bodyBrightness, Brightness.dark);
      final Finder toggle = find.byKey(
        const ValueKey<String>('showcase-theme-toggle'),
      );
      expect(toggle, findsOneWidget);
      expect(tester.widget<OrionSwitch>(toggle).value, isTrue);

      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(bodyBrightness, Brightness.light);
      expect(tester.widget<OrionSwitch>(toggle).value, isFalse);
    },
  );

  testWidgets(
    'Avatar and Skeleton showcases render cleanly on narrow mobile viewports with scaled text',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: OrionTheme.light(),
          home: const MediaQuery(
            data: MediaQueryData(
              size: Size(360, 640),
              textScaler: TextScaler.linear(1.25),
            ),
            child: OrionAvatarShowcaseScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Orion Avatar'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        MaterialApp(
          theme: OrionTheme.light(),
          home: const MediaQuery(
            data: MediaQueryData(
              size: Size(360, 640),
              textScaler: TextScaler.linear(1.25),
            ),
            child: OrionSkeletonShowcaseScreen(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Orion Skeleton'), findsOneWidget);

      // Scroll 'Loading state' switch into view on the 640 pt viewport, toggle
      // it off, and verify zero overflow + start alignment of loaded text.
      await tester.ensureVisible(find.text('Loading state'));
      await tester.pump();
      await tester.tap(find.text('Loading state'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
      expect(find.text('Jane Doe'), findsOneWidget);

      final double avatarRight = tester.getTopRight(find.text('JD')).dx;
      final double nameLeft = tester.getTopLeft(find.text('Jane Doe')).dx;
      expect(nameLeft - avatarRight, lessThan(36.0));
    },
  );

  testWidgets(
    'Dark desktop showcase aligns sidebar and panels onto shadcn surfaceContainer and outlineVariant',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 820);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const OrionShowcaseApp());
      await tester.pumpAndSettle();

      // Switch to dark mode via the theme toggle switch.
      await tester.tap(
        find.byKey(const ValueKey<String>('showcase-theme-toggle')),
      );
      await tester.pumpAndSettle();

      final ColorScheme dark = OrionColors.darkScheme;
      final Material sidebarMaterial = tester.widget<Material>(
        find
            .descendant(
              of: find.byKey(
                const ValueKey<String>('showcase-desktop-sidebar'),
              ),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(sidebarMaterial.color, dark.surfaceContainer);

      final Container panelContainer = tester.widget<Container>(
        find
            .descendant(
              of: find.byKey(
                const ValueKey<String>('showcase-panel-playground'),
              ),
              matching: find.byType(Container),
            )
            .first,
      );
      final BoxDecoration panelDeco =
          panelContainer.decoration! as BoxDecoration;
      expect(panelDeco.color, dark.surfaceContainer);
      expect((panelDeco.border! as Border).top.color, dark.outlineVariant);
    },
  );
}

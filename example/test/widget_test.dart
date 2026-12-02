import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orion_ui/orion_ui.dart';

import 'package:orion_ui_example/main.dart';
import 'package:orion_ui_example/showcase/orion_avatar_showcase_screen.dart';
import 'package:orion_ui_example/showcase/orion_showcase_scaffold.dart';
import 'package:orion_ui_example/showcase/orion_showcase_screen.dart';
import 'package:orion_ui_example/showcase/orion_skeleton_showcase_screen.dart';
import 'package:orion_ui_example/site/orion_site_route.dart';

void main() {
  testWidgets(
    'Landing page renders shadcn hero, live accent swatches, and interactive bento navigating to Docs and Components',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const OrionShowcaseApp());
      await tester.pumpAndSettle();

      expect(find.text('orion/ui'), findsOneWidget);
      expect(
        find.text('Spring-driven Flutter UI.\nZero dependencies.'),
        findsOneWidget,
      );
      expect(find.text('Workspace Access'), findsOneWidget);
      expect(find.text('Live Deployment Scale'), findsOneWidget);
      expect(find.text('Create Deployment'), findsOneWidget);

      // Verify OTP Verify code and icon-only bordered Reset button match height.
      final Size verifyFace = tester.getSize(
        find
            .descendant(
              of: find.byKey(const ValueKey<String>('landing-verify-cta')),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      final Size resetFace = tester.getSize(
        find
            .descendant(
              of: find.byKey(const ValueKey<String>('landing-otp-reset')),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect(resetFace.height, closeTo(verifyFace.height, 0.1));
      expect(resetFace.width, closeTo(resetFace.height, 0.1));

      // Live brand accent swatch on Landing updates ColorScheme immediately.
      await tester.tap(
        find.byKey(const ValueKey<String>('showcase-accent-indigo')),
      );
      await tester.pumpAndSettle();
      expect(
        Theme.of(tester.element(find.text('orion/ui'))).colorScheme.primary,
        const Color(0xFF4F46E5),
      );

      // Primary CTA navigates to Docs -> Installation.
      await tester.tap(
        find.byKey(const ValueKey<String>('landing-get-started')),
      );
      await tester.pumpAndSettle();
      expect(find.text('flutter pub add orion_ui'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('showcase-desktop-sidebar')),
        findsOneWidget,
      );

      // Top nav switches to Components overview grid listing all 26 entries.
      await tester.tap(
        find.byKey(const ValueKey<String>('site-nav-components')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Inputs & Forms'), findsWidgets);
      expect(
        find.byKey(const ValueKey<String>('components-card-buttons')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Desktop Docs & Components shell filters grouped sidebar, navigates Prev/Next, copies code, and toggles dark mode',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 820);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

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

      await tester.pumpWidget(
        const OrionShowcaseApp(
          initialRoute: OrionSiteRoute.component('accordion'),
        ),
      );
      await tester.pumpAndSettle();

      // Embedded component renders shadcn H1 header without nested Material AppBar.
      expect(
        find.byKey(const ValueKey<String>('showcase-desktop-sidebar')),
        findsOneWidget,
      );
      expect(find.byType(AppBar), findsNothing);
      expect(find.text('Accordion'), findsWidgets);

      // Sidebar search filters components and navigates to Buttons.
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
      expect(find.text('Playground'), findsOneWidget);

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

      // Switch back to Preview and toggle Dark mode via SiteHeader switcher.
      await tester.tap(find.text('Preview').first);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('site-theme-toggle')));
      await tester.pumpAndSettle();

      final ColorScheme dark = OrionColors.darkScheme;
      final Container panelContainer = tester.widget<Container>(
        find
            .descendant(
              of: find.byKey(
                const ValueKey<String>('showcase-panel-playground'),
              ),
              matching: find.byWidgetPredicate(
                (Widget w) =>
                    w is Container &&
                    w.decoration is BoxDecoration &&
                    (w.decoration! as BoxDecoration).color ==
                        dark.surfaceContainer,
              ),
            )
            .first,
      );
      final BoxDecoration panelDeco =
          panelContainer.decoration! as BoxDecoration;
      expect(panelDeco.color, dark.surfaceContainer);
      expect((panelDeco.border! as Border).top.color, dark.outlineVariant);

      // Header Next pager advances to the next component in sidebar order.
      await tester.tap(find.byKey(const ValueKey<String>('doc-header-next')));
      await tester.pumpAndSettle();
      expect(find.text('Checkbox'), findsWidgets);
    },
  );

  testWidgets(
    'Legacy initialSlug deep link opens component, Quick Search jumps to Docs, accent popover works, and mobile resize stays clean',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(500, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const OrionShowcaseApp(initialSlug: 'avatar'));
      await tester.pumpAndSettle();

      expect(find.text('Avatar'), findsWidgets);
      expect(tester.takeException(), isNull);

      // Header accent popover opens, applies Emerald accent, and closes.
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
        tester.element(find.text('orion/ui')),
      ).colorScheme;
      expect(
        scheme.primary,
        OrionColors.fromAccent(
          const Color(0xFF059669),
          brightness: Brightness.light,
        ).primary,
      );

      // Widening across the desktop breakpoint preserves Avatar alongside sidebar.
      tester.view.physicalSize = const Size(1280, 800);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('showcase-desktop-sidebar')),
        findsOneWidget,
      );

      // Quick Search dialog filters and jumps to Theming & Accents doc page.
      await tester.tap(
        find.byKey(const ValueKey<String>('site-search-trigger')),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey<String>('site-command-search-input')),
        'theming',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Theming & Accents').last);
      await tester.pumpAndSettle();
      expect(find.text('Interactive Brand Accent'), findsOneWidget);
      expect(find.text('Live Active Tokens'), findsOneWidget);
    },
  );

  testWidgets(
    'OrionThemedScaffold inherits dark parent theme and toggles via OrionSwitch when mounted standalone',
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
      addTearDown(tester.view.reset);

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
    'Introduction Core Principles cards align to equal height and width across both rows',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const OrionShowcaseApp(
          initialRoute: OrionSiteRoute.docs('introduction'),
        ),
      );
      await tester.pumpAndSettle();

      final List<String> titles = <String>[
        'Zero Dependencies',
        'Analytic Spring Physics',
        'shadcn/ui v4 Fidelity',
        '3-Layer Styling',
      ];
      final List<Size> sizes = <Size>[
        for (final String title in titles)
          tester.getSize(
            find
                .ancestor(
                  of: find.text(title),
                  matching: find.byWidgetPredicate(
                    (Widget w) =>
                        w is Container &&
                        w.decoration is BoxDecoration &&
                        (w.decoration! as BoxDecoration).border != null,
                  ),
                )
                .first,
          ),
      ];

      expect(find.byType(IntrinsicHeight), findsNothing);
      expect(find.byType(Table), findsOneWidget);
      expect(tester.takeException(), isNull);
      expect(sizes[0].width, closeTo(sizes[1].width, 0.5));
      expect(sizes[0].height, closeTo(sizes[1].height, 0.5));
      expect(sizes[2].width, closeTo(sizes[3].width, 0.5));
      expect(sizes[2].height, closeTo(sizes[3].height, 0.5));
      expect(sizes[0].height, closeTo(sizes[2].height, 0.5));
    },
  );

  testWidgets(
    'All 26 component showcases render Playground, toggle Code tab, and stay overflow-free on desktop dark and narrow mobile',
    (WidgetTester tester) async {
      addTearDown(tester.view.reset);
      final void Function(FlutterErrorDetails)? prevOnError =
          FlutterError.onError;
      final List<FlutterErrorDetails> capturedErrors = <FlutterErrorDetails>[];
      FlutterError.onError = (FlutterErrorDetails details) {
        capturedErrors.add(details);
        prevOnError?.call(details);
      };
      addTearDown(() => FlutterError.onError = prevOnError);

      // 1. Desktop Dark mode across all 26 component pages.
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;

      for (final OrionShowcaseEntry entry in OrionShowcaseEntry.entries) {
        capturedErrors.clear();
        await tester.pumpWidget(
          OrionShowcaseApp(
            key: ValueKey<String>('desktop-${entry.slug}'),
            initialRoute: OrionSiteRoute.component(entry.slug),
          ),
        );
        await tester.pump(const Duration(milliseconds: 200));
        expect(
          tester.takeException(),
          isNull,
          reason:
              '${entry.slug} threw on desktop light:\n'
              '${capturedErrors.map((FlutterErrorDetails d) => '${d.exception}\n${d.stack}').join('\n---\n')}',
        );

        // Toggle to Dark mode and verify Playground + Code tab switch.
        await tester.tap(
          find.byKey(const ValueKey<String>('site-theme-toggle')),
        );
        await tester.pump(const Duration(milliseconds: 200));
        expect(
          tester.takeException(),
          isNull,
          reason: '${entry.slug} threw on desktop dark',
        );
        expect(
          find.text('Playground'),
          findsOneWidget,
          reason: '${entry.slug} should have a single Playground section',
        );
        final Finder playground = find.byKey(
          const ValueKey<String>('showcase-panel-playground'),
        );
        expect(
          playground,
          findsOneWidget,
          reason: '${entry.slug} missing showcase-panel-playground key',
        );
        expect(
          find.byType(IntrinsicHeight),
          findsNothing,
          reason: '${entry.slug} must not use IntrinsicHeight',
        );

        await tester.tap(
          find.descendant(of: playground, matching: find.text('Code')),
        );
        await tester.pump(const Duration(milliseconds: 100));
        expect(
          find.descendant(
            of: playground,
            matching: find.byKey(const ValueKey<String>('showcase-copy-code')),
          ),
          findsOneWidget,
          reason: '${entry.slug} Code tab did not render copyable snippet',
        );
        await tester.tap(
          find.descendant(of: playground, matching: find.text('Preview')),
        );
        await tester.pump(const Duration(milliseconds: 100));
        expect(
          tester.takeException(),
          isNull,
          reason: '${entry.slug} threw toggling Code/Preview',
        );
      }

      // 2. Narrow mobile (360x640, 1.2x text scale) across all 26 screens.
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;

      final List<String> mobileFailures = <String>[];
      for (final OrionShowcaseEntry entry in OrionShowcaseEntry.entries) {
        capturedErrors.clear();
        await tester.pumpWidget(
          MediaQuery(
            key: ValueKey<String>('mobile-${entry.slug}'),
            data: const MediaQueryData(
              size: Size(360, 640),
              textScaler: TextScaler.linear(1.2),
            ),
            child: OrionShowcaseApp(
              initialRoute: OrionSiteRoute.component(entry.slug),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 200));
        final Object? err = tester.takeException();
        if (err != null) {
          final String firstErr = capturedErrors.isEmpty
              ? '$err'
              : capturedErrors
                    .map(
                      (FlutterErrorDetails d) =>
                          '${d.exceptionAsString()} @ ${d.informationCollector?.call().take(3).join(' ')}',
                    )
                    .join(' || ');
          mobileFailures.add('${entry.slug}: $firstErr');
        }
      }
      expect(mobileFailures, isEmpty, reason: mobileFailures.join('\n\n'));
    },
  );

  test('OrionSiteRoute parses home, docs, components, and legacy slugs', () {
    expect(OrionSiteRoute.parse(Uri.parse('/')), const OrionSiteRoute.home());
    expect(
      OrionSiteRoute.parse(Uri.parse('/docs')),
      const OrionSiteRoute.docs('introduction'),
    );
    expect(
      OrionSiteRoute.parse(Uri.parse('/docs/theming')),
      const OrionSiteRoute.docs('theming'),
    );
    expect(
      OrionSiteRoute.parse(Uri.parse('/components')),
      const OrionSiteRoute.componentsIndex(),
    );
    expect(
      OrionSiteRoute.parse(Uri.parse('/components/buttons')),
      const OrionSiteRoute.component('buttons'),
    );
    expect(
      OrionSiteRoute.parse(Uri.parse('/avatar')),
      const OrionSiteRoute.component('avatar'),
    );
    expect(
      OrionSiteRoute.parse(Uri.parse('/#/docs/installation')),
      const OrionSiteRoute.docs('installation'),
    );
  });
}

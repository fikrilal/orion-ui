import 'package:flutter/material.dart';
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
}

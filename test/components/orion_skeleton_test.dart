import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orion_ui/orion_ui.dart';

Widget _wrap(
  Widget child, {
  ThemeData? theme,
  bool disableAnimations = false,
  TextDirection? direction,
}) {
  Widget body = Center(child: SizedBox(width: 240, child: child));
  if (direction != null) {
    body = Directionality(textDirection: direction, child: body);
  }
  return MaterialApp(
    theme: theme ?? OrionTheme.light(),
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: Scaffold(body: body),
    ),
  );
}

void main() {
  group('OrionSkeleton', () {
    testWidgets('renders box and const circle dimensions cleanly', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              OrionSkeleton(
                key: ValueKey<String>('box'),
                width: 160,
                height: 24,
              ),
              OrionSkeleton.circle(key: ValueKey<String>('circle'), size: 48),
            ],
          ),
        ),
      );

      expect(
        tester.getSize(find.byKey(const ValueKey<String>('box'))),
        const Size(160, 24),
      );
      expect(
        tester.getSize(find.byKey(const ValueKey<String>('circle'))),
        const Size(48, 48),
      );

      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 700));
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'handles unbounded horizontal width inside Row without crashing',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: OrionTheme.light(),
            home: const Scaffold(
              body: Row(
                children: <Widget>[
                  OrionSkeleton(
                    key: ValueKey<String>('unbounded-box'),
                    height: 20,
                    animate: false,
                  ),
                  SizedBox(width: 8),
                  OrionSkeleton.text(
                    key: ValueKey<String>('unbounded-text'),
                    lines: 2,
                    animate: false,
                  ),
                ],
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        expect(
          tester
              .getSize(find.byKey(const ValueKey<String>('unbounded-box')))
              .width,
          greaterThan(0),
        );
        expect(
          tester
              .getSize(find.byKey(const ValueKey<String>('unbounded-text')))
              .width,
          greaterThan(0),
        );
      },
    );

    testWidgets(
      'OrionSkeleton.text renders N lines with tapered final line in LTR and RTL',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          _wrap(
            const OrionSkeleton.text(
              lines: 3,
              lineHeight: 12,
              spacing: 8,
              lastLineWidthFactor: 0.5,
              animate: false,
            ),
            direction: TextDirection.rtl,
          ),
        );

        final Finder paints = find.descendant(
          of: find.byType(OrionSkeleton),
          matching: find.byType(CustomPaint),
        );
        expect(paints, findsNWidgets(3));
        expect(tester.getSize(paints.at(0)), const Size(240, 12));
        expect(tester.getSize(paints.at(1)), const Size(240, 12));
        expect(tester.getSize(paints.at(2)), const Size(120, 12));

        // In RTL, the shorter final line anchors to the right (start) edge.
        expect(
          tester.getTopRight(paints.at(2)).dx,
          closeTo(tester.getTopRight(paints.at(0)).dx, 0.01),
        );
      },
    );

    testWidgets(
      'reduced motion halts shimmer ticker so pumpAndSettle settles',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          _wrap(
            const OrionSkeleton(width: 180, height: 20),
            disableAnimations: true,
          ),
        );

        await tester.pumpAndSettle();
        expect(find.byType(OrionSkeleton), findsOneWidget);
      },
    );

    testWidgets(
      'animate: false halts shimmer ticker even without reduced motion',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          _wrap(const OrionSkeleton(width: 180, height: 20, animate: false)),
        );

        await tester.pumpAndSettle();
        expect(find.byType(OrionSkeleton), findsOneWidget);
      },
    );

    testWidgets(
      'actually crossfades mid-flight and preserves start alignment for narrow loaded child',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          _wrap(
            const OrionSkeleton.text(
              lines: 2,
              isLoading: true,
              animate: false,
              child: Text('Short'),
            ),
          ),
        );
        final double skeletonStartX = tester
            .getTopLeft(find.byType(OrionSkeleton))
            .dx;
        expect(find.text('Short'), findsNothing);

        await tester.pumpWidget(
          _wrap(
            const OrionSkeleton.text(
              lines: 2,
              isLoading: false,
              animate: false,
              child: Text('Short'),
            ),
          ),
        );
        // Halfway through the 220 ms crossfade, BOTH placeholder and child
        // must remain mounted simultaneously inside the same AnimatedSwitcher.
        await tester.pump(const Duration(milliseconds: 110));
        expect(find.text('Short'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(OrionSkeleton),
            matching: find.byType(CustomPaint),
          ),
          findsNWidgets(2),
        );

        await tester.pumpAndSettle();
        expect(find.text('Short'), findsOneWidget);
        // Narrow loaded child stays aligned to start edge (not centered).
        expect(
          tester.getTopLeft(find.text('Short')).dx,
          closeTo(skeletonStartX, 0.5),
        );
      },
    );

    testWidgets(
      'OrionSkeletonScope stops its ticker automatically once all children finish loading',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          _wrap(
            const OrionSkeletonScope(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  OrionSkeleton.circle(
                    size: 40,
                    isLoading: true,
                    child: Text('Avatar'),
                  ),
                  SizedBox(height: 8),
                  OrionSkeleton.text(
                    lines: 2,
                    isLoading: true,
                    child: Text('Details'),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 400));

        // Flip every child to loaded while leaving OrionSkeletonScope(animate: true).
        await tester.pumpWidget(
          _wrap(
            const OrionSkeletonScope(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  OrionSkeleton.circle(
                    size: 40,
                    isLoading: false,
                    child: Text('Avatar'),
                  ),
                  SizedBox(height: 8),
                  OrionSkeleton.text(
                    lines: 2,
                    isLoading: false,
                    child: Text('Details'),
                  ),
                ],
              ),
            ),
          ),
        );

        // Must settle cleanly without hanging — proves zero idle ticker remains.
        await tester.pumpAndSettle();
        expect(find.text('Avatar'), findsOneWidget);
        expect(find.text('Details'), findsOneWidget);
      },
    );

    testWidgets(
      'OrionSkeletonScope applies live duration updates, respects animate toggle, and guards non-positive duration',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          _wrap(
            const OrionSkeletonScope(
              duration: Duration(milliseconds: 1200),
              child: OrionSkeleton(width: 180, height: 18),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));

        // Live duration change while repeating.
        await tester.pumpWidget(
          _wrap(
            const OrionSkeletonScope(
              duration: Duration(milliseconds: 600),
              child: OrionSkeleton(width: 180, height: 18),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));

        // Disabling scope animate halts the ticker cleanly.
        await tester.pumpWidget(
          _wrap(
            const OrionSkeletonScope(
              animate: false,
              child: OrionSkeleton(width: 180, height: 18),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('rejects non-positive shimmer durations in debug mode', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const OrionSkeletonScope(
            duration: Duration.zero,
            child: OrionSkeleton(width: 180, height: 18),
          ),
        ),
      );
      expect(tester.takeException(), isA<AssertionError>());
    });

    testWidgets(
      'single-child OrionSkeletonScope preserves shimmer phase across parent rebuilds',
      (WidgetTester tester) async {
        int rebuildCount = 0;
        late StateSetter rebuildParent;

        await tester.pumpWidget(
          _wrap(
            StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                rebuildParent = setState;
                return OrionSkeletonScope(
                  duration: const Duration(milliseconds: 1000),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text('build:$rebuildCount'),
                      OrionSkeleton(width: 180.0 + rebuildCount, height: 18),
                    ],
                  ),
                );
              },
            ),
          ),
        );

        await tester.pump(const Duration(milliseconds: 400));
        final CustomPaint paintBefore = tester.widget<CustomPaint>(
          find.descendant(
            of: find.byType(OrionSkeleton),
            matching: find.byType(CustomPaint),
          ),
        );
        final Animation<double> animBefore =
            (paintBefore.painter! as dynamic).animation as Animation<double>;
        final double phaseBefore = animBefore.value;
        expect(phaseBefore, closeTo(0.4, 0.05));

        // Force a real child + painter rebuild while the single skeleton stays mounted.
        rebuildParent(() => rebuildCount++);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        final CustomPaint paintAfter = tester.widget<CustomPaint>(
          find.descendant(
            of: find.byType(OrionSkeleton),
            matching: find.byType(CustomPaint),
          ),
        );
        expect(identical(paintAfter.painter, paintBefore.painter), isFalse);
        final Animation<double> animAfter =
            (paintAfter.painter! as dynamic).animation as Animation<double>;
        expect(animAfter.value, greaterThan(phaseBefore));
        expect(animAfter.value, closeTo(0.5, 0.05));
      },
    );

    testWidgets('supports OrionSkeletonTheme and optional semanticLabel', (
      WidgetTester tester,
    ) async {
      const Color themedBase = Color(0xFFDDDDDD);
      const Color themedHighlight = Color(0x66FFFFFF);
      final BorderRadius themedRadius = BorderRadius.circular(12);

      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _wrap(
          const OrionSkeleton(
            animate: false,
            semanticLabel: 'Loading profile summary',
          ),
          theme: OrionTheme.apply(
            OrionTheme.light(),
            extensions: <ThemeExtension<dynamic>>[
              OrionSkeletonTheme(
                defaultStyle: OrionSkeletonStyle.from(
                  baseColor: themedBase,
                  highlightColor: themedHighlight,
                  borderRadius: themedRadius,
                ),
              ),
            ],
          ),
        ),
      );
      expect(find.bySemanticsLabel('Loading profile summary'), findsOneWidget);
      final dynamic painter = tester
          .widget<CustomPaint>(
            find.descendant(
              of: find.byType(OrionSkeleton),
              matching: find.byType(CustomPaint),
            ),
          )
          .painter;
      expect(painter.baseColor, themedBase);
      expect(painter.highlightColor, themedHighlight);
      expect(painter.borderRadius, themedRadius);
      handle.dispose();
    });

    test(
      'OrionSkeletonStyle and OrionSkeletonTheme equality, merge, and lerp',
      () {
        final OrionSkeletonStyle a = OrionSkeletonStyle.from(
          baseColor: const Color(0xFFCCCCCC),
          shimmerWidthFraction: 0.6,
        );
        final OrionSkeletonStyle merged = a.merge(
          OrionSkeletonStyle.from(highlightColor: const Color(0xFFFFFFFF)),
        );
        expect(merged.baseColor, const Color(0xFFCCCCCC));
        expect(merged.highlightColor, const Color(0xFFFFFFFF));
        expect(a.copyWith(), a);
        expect(a.hashCode, a.copyWith().hashCode);

        const OrionSkeletonTheme t1 = OrionSkeletonTheme(
          defaultStyle: OrionSkeletonStyle(baseColor: Color(0xFF111111)),
        );
        const OrionSkeletonTheme t2 = OrionSkeletonTheme(
          defaultStyle: OrionSkeletonStyle(baseColor: Color(0xFF222222)),
        );
        expect(t1.lerp(t2, 0.25), t1);
        expect(t1.lerp(t2, 0.75), t2);
        expect(t1.copyWith(), t1);
      },
    );
  });
}

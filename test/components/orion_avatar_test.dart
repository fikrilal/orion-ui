import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orion_ui/orion_ui.dart';

class _FailingImageProvider extends ImageProvider<_FailingImageProvider> {
  const _FailingImageProvider();

  @override
  Future<_FailingImageProvider> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<_FailingImageProvider>(this);

  @override
  ImageStreamCompleter loadImage(
    _FailingImageProvider key,
    ImageDecoderCallback decode,
  ) {
    return OneFrameImageStreamCompleter(
      Future<ImageInfo>.error(StateError('Simulated network error')),
    );
  }
}

class _SyncImageProvider extends ImageProvider<_SyncImageProvider> {
  const _SyncImageProvider(this.image);

  final ui.Image image;

  @override
  Future<_SyncImageProvider> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<_SyncImageProvider>(this);

  @override
  ImageStreamCompleter loadImage(
    _SyncImageProvider key,
    ImageDecoderCallback decode,
  ) {
    return OneFrameImageStreamCompleter(
      SynchronousFuture<ImageInfo>(ImageInfo(image: image.clone())),
    );
  }
}

Widget _wrap(
  Widget child, {
  ThemeData? theme,
  TextDirection? direction,
  TextScaler? textScaler,
}) {
  Widget content = Scaffold(body: Center(child: child));
  if (direction != null) {
    content = Directionality(textDirection: direction, child: content);
  }
  if (textScaler != null) {
    content = MediaQuery(
      data: MediaQueryData(textScaler: textScaler),
      child: content,
    );
  }
  return MaterialApp(theme: theme ?? OrionTheme.light(), home: content);
}

void main() {
  group('OrionAvatar', () {
    test(
      'initialsFromName handles ASCII and multi-codepoint Unicode clusters',
      () {
        expect(OrionAvatar.initialsFromName('Jane Doe'), 'JD');
        expect(OrionAvatar.initialsFromName('  Mary   Jane   Watson  '), 'MW');
        expect(OrionAvatar.initialsFromName('ada'), 'A');
        expect(OrionAvatar.initialsFromName('   '), '');
        // NFD combining acute accent stays intact.
        expect(OrionAvatar.initialsFromName('E\u0301mile Zola'), 'E\u0301Z');
        // Regional-indicator flag and ZWJ family emoji stay intact.
        expect(OrionAvatar.initialsFromName('🇺🇸 User'), '🇺🇸U');
        expect(
          OrionAvatar.initialsFromName('👨‍👩‍👧‍👦 Team'),
          '👨‍👩‍👧‍👦T',
        );
      },
    );

    testWidgets('derives initials from name and respects explicit initials', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              OrionAvatar(name: 'Jane Doe'),
              OrionAvatar(name: 'Jane Doe', initials: 'AI'),
            ],
          ),
        ),
      );

      expect(find.text('JD'), findsOneWidget);
      expect(find.text('AI'), findsOneWidget);
    });

    testWidgets('falls back to default person icon when no name or initials', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_wrap(const OrionAvatar()));

      expect(find.byIcon(Icons.person_outline_rounded), findsOneWidget);
    });

    testWidgets('gracefully displays initials when image fails to load', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const OrionAvatar(
            name: 'Ada Lovelace',
            image: _FailingImageProvider(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('AL'), findsOneWidget);
    });

    testWidgets(
      'unmounts fallback once image loads so transparent PNGs never bleed initials, and reverts on image swap',
      (WidgetTester tester) async {
        final ui.Image decoded = (await tester.runAsync(
          () => createTestImage(width: 4, height: 4),
        ))!;
        addTearDown(decoded.dispose);

        await tester.pumpWidget(
          _wrap(
            OrionAvatar(
              name: 'Grace Hopper',
              image: _SyncImageProvider(decoded),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(Image), findsOneWidget);
        expect(find.text('GH'), findsNothing);

        // Swapping to a failing provider reverts cleanly to the new fallback
        // instead of holding onto the previous user's decoded frame.
        await tester.pumpWidget(
          _wrap(
            const OrionAvatar(
              name: 'Alan Turing',
              image: _FailingImageProvider(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('AT'), findsOneWidget);
      },
    );

    testWidgets(
      'renders sizes, shapes, opaque offline dot, and removes rings when border/statusBorderWidth are zero',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          _wrap(
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const OrionAvatar(
                  key: ValueKey<String>('xs'),
                  initials: 'XS',
                  size: OrionAvatarSize.extraSmall,
                  status: OrionAvatarStatus.offline,
                ),
                OrionAvatar(
                  key: const ValueKey<String>('xl'),
                  initials: 'XL',
                  size: OrionAvatarSize.extraLarge,
                  shape: OrionAvatarShape.rounded,
                  status: OrionAvatarStatus.online,
                  style: OrionAvatarStyle.from(
                    border: BorderSide.none,
                    statusBorderWidth: 0.0,
                  ),
                ),
              ],
            ),
          ),
        );

        expect(
          tester.getSize(find.byKey(const ValueKey<String>('xs'))),
          const Size(24, 24),
        );
        expect(
          tester.getSize(find.byKey(const ValueKey<String>('xl'))),
          const Size(64, 64),
        );

        // Offline dot is fully opaque.
        final Color offlineColor = OrionAvatarPresets.resolveStatusColor(
          OrionAvatarStatus.offline,
          OrionColors.lightScheme,
        );
        expect(offlineColor.a, 1.0);

        // statusBorderWidth: 0.0 omits Border.all completely (no 1px hairline).
        final Container onlineDot = tester.widget<Container>(
          find.byWidgetPredicate((Widget w) {
            if (w is Container && w.decoration is BoxDecoration) {
              final BoxDecoration d = w.decoration! as BoxDecoration;
              return d.shape == BoxShape.circle &&
                  d.color == const Color(0xFF16A34A);
            }
            return false;
          }),
        );
        expect((onlineDot.decoration! as BoxDecoration).border, isNull);
      },
    );

    testWidgets(
      'supports keyboard focus and Enter/Space activation and exposes status/fallback semantics',
      (WidgetTester tester) async {
        int taps = 0;
        final FocusNode focusNode = FocusNode();
        addTearDown(focusNode.dispose);

        final SemanticsHandle handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _wrap(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                OrionAvatar(
                  name: 'Jane Doe',
                  status: OrionAvatarStatus.online,
                  focusNode: focusNode,
                  onTap: () => taps++,
                ),
                const OrionAvatar(fallback: Text('Custom Bot')),
              ],
            ),
          ),
        );

        final SemanticsNode avatarSemantics = tester.getSemantics(
          find.bySemanticsLabel('Jane Doe'),
        );
        expect(avatarSemantics.value, 'online');
        expect(find.bySemanticsLabel('Custom Bot'), findsOneWidget);

        // Keyboard focus preserves focusable/focused flags in semantics and
        // activates on Enter/Space.
        FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.alwaysTraditional;
        addTearDown(
          () => FocusManager.instance.highlightStrategy =
              FocusHighlightStrategy.automatic,
        );

        focusNode.requestFocus();
        await tester.pump();
        expect(
          tester.getSemantics(find.bySemanticsLabel('Jane Doe')),
          matchesSemantics(
            label: 'Jane Doe',
            value: 'online',
            isButton: true,
            isFocusable: true,
            isFocused: true,
            hasTapAction: true,
            hasFocusAction: true,
          ),
        );

        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(taps, 1);

        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pumpAndSettle();
        expect(taps, 2);

        // Toggling onTap off and back on on the SAME State instance must clear
        // any stale focus highlight via didUpdateWidget.
        bool interactive = true;
        late StateSetter setInteractive;
        await tester.pumpWidget(
          _wrap(
            StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                setInteractive = setState;
                return OrionAvatar(
                  name: 'Jane Doe',
                  focusNode: focusNode,
                  onTap: interactive ? () => taps++ : null,
                  style: OrionAvatarStyle.from(border: BorderSide.none),
                );
              },
            ),
          ),
        );
        final State avatarStateBefore = tester.state(find.byType(OrionAvatar));
        focusNode.requestFocus();
        await tester.pump();

        setInteractive(() => interactive = false);
        await tester.pump();
        setInteractive(() => interactive = true);
        await tester.pump();

        expect(
          identical(tester.state(find.byType(OrionAvatar)), avatarStateBefore),
          isTrue,
        );
        final Iterable<DecoratedBox> focusRingBoxes = tester
            .widgetList<DecoratedBox>(find.byType(DecoratedBox))
            .where(
              (DecoratedBox box) =>
                  box.position == DecorationPosition.foreground &&
                  box.decoration is BoxDecoration &&
                  (box.decoration as BoxDecoration).border != null,
            );
        expect(focusRingBoxes, isEmpty);

        handle.dispose();
      },
    );

    testWidgets('resolves 3-layer styling (preset -> theme -> instance)', (
      WidgetTester tester,
    ) async {
      const Color themeBg = Color(0xFF1E293B);
      const Color instanceFg = Color(0xFFFDE047);

      await tester.pumpWidget(
        _wrap(
          OrionAvatar(
            initials: 'OR',
            size: OrionAvatarSize.large,
            style: OrionAvatarStyle.from(foregroundColor: instanceFg),
          ),
          theme: OrionTheme.apply(
            OrionTheme.light(),
            extensions: <ThemeExtension<dynamic>>[
              OrionAvatarTheme(
                defaultStyle: OrionAvatarStyle.from(backgroundColor: themeBg),
                sizeStyles: <OrionAvatarSize, OrionAvatarStyle>{
                  OrionAvatarSize.large: OrionAvatarStyle.from(size: 54),
                },
              ),
            ],
          ),
        ),
      );

      expect(tester.getSize(find.byType(OrionAvatar)), const Size(54, 54));
      final Text text = tester.widget<Text>(find.text('OR'));
      expect(text.style?.color, instanceFg);
      final DecoratedBox box = tester.widget<DecoratedBox>(
        find.descendant(
          of: find.byType(OrionAvatar),
          matching: find.byWidgetPredicate(
            (Widget w) =>
                w is DecoratedBox &&
                w.decoration is BoxDecoration &&
                (w.decoration as BoxDecoration).color == themeBg,
          ),
        ),
      );
      expect((box.decoration as BoxDecoration).color, themeBg);
    });

    test(
      'OrionAvatarStyle and OrionAvatarTheme equality and hashCode contract',
      () {
        final OrionAvatarStyle a = OrionAvatarStyle.from(size: 44);
        final OrionAvatarStyle b = a.copyWith(size: 44);
        expect(a, b);
        expect(a.hashCode, b.hashCode);

        // Non-const equal maps must have identical hashCodes.
        final OrionAvatarTheme t1 = OrionAvatarTheme(
          defaultStyle: const OrionAvatarStyle(size: 36),
          sizeStyles: <OrionAvatarSize, OrionAvatarStyle>{
            OrionAvatarSize.small: OrionAvatarStyle.from(size: 30),
            OrionAvatarSize.large: OrionAvatarStyle.from(size: 52),
          },
        );
        final OrionAvatarTheme t2 = OrionAvatarTheme(
          defaultStyle: const OrionAvatarStyle(size: 36),
          sizeStyles: <OrionAvatarSize, OrionAvatarStyle>{
            OrionAvatarSize.large: OrionAvatarStyle.from(size: 52),
            OrionAvatarSize.small: OrionAvatarStyle.from(size: 30),
          },
        );
        expect(t1, t2);
        expect(t1.hashCode, t2.hashCode);

        const OrionAvatarTheme other = OrionAvatarTheme(
          defaultStyle: OrionAvatarStyle(size: 48),
        );
        expect(t1.lerp(other, 0.2), t1);
        expect(t1.lerp(other, 0.8), other);
        expect(t1.copyWith(), t1);
      },
    );
  });

  group('OrionAvatarGroup', () {
    testWidgets('returns empty box when avatars list is empty', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrap(const OrionAvatarGroup(avatars: <OrionAvatar>[])),
      );
      expect(tester.getSize(find.byType(OrionAvatarGroup)), Size.zero);
    });

    testWidgets(
      'caps visible avatars, inherits OrionAvatarTheme on +N badge, and scales large counts under high TextScaler',
      (WidgetTester tester) async {
        int overflowTaps = 0;
        const Color themedBg = Color(0xFF312E81);
        const Color themedFg = Color(0xFFE0E7FF);
        final BorderRadius themedRadius = BorderRadius.circular(6.0);

        await tester.pumpWidget(
          _wrap(
            OrionAvatarGroup(
              maxVisible: 2,
              size: OrionAvatarSize.extraSmall,
              onOverflowTap: () => overflowTaps++,
              avatars: <OrionAvatar>[
                for (int i = 0; i < 122; i++) OrionAvatar(name: 'User $i'),
              ],
            ),
            theme: OrionTheme.apply(
              OrionTheme.light(),
              extensions: <ThemeExtension<dynamic>>[
                OrionAvatarTheme(
                  defaultStyle: OrionAvatarStyle.from(
                    backgroundColor: themedBg,
                    foregroundColor: themedFg,
                    borderRadius: themedRadius,
                  ),
                ),
              ],
            ),
            textScaler: const TextScaler.linear(1.8),
          ),
        );

        expect(find.text('+120'), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Overflow badge inherits OrionAvatarTheme colors and uses FittedBox.
        final Text overflowText = tester.widget<Text>(find.text('+120'));
        expect(overflowText.style?.color, themedFg);
        expect(
          find.ancestor(
            of: find.text('+120'),
            matching: find.byType(FittedBox),
          ),
          findsOneWidget,
        );

        // Cutout ring respects themed square-ish borderRadius (6 + ringWidth 2 = 8).
        final Container ringContainer = tester.widget<Container>(
          find
              .ancestor(
                of: find.text('+120'),
                matching: find.byWidgetPredicate(
                  (Widget w) =>
                      w is Container &&
                      w.decoration is BoxDecoration &&
                      (w.decoration! as BoxDecoration).borderRadius ==
                          BorderRadius.circular(8.0),
                ),
              )
              .first,
        );
        expect(
          (ringContainer.decoration! as BoxDecoration).borderRadius,
          BorderRadius.circular(8.0),
        );

        await tester.tap(find.text('+120'));
        await tester.pumpAndSettle();
        expect(overflowTaps, 1);
      },
    );

    testWidgets('stacks right-to-left in RTL directionality', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const OrionAvatarGroup(
            avatars: <OrionAvatar>[
              OrionAvatar(name: 'Alpha One'),
              OrionAvatar(name: 'Beta Two'),
            ],
          ),
          direction: ui.TextDirection.rtl,
        ),
      );

      final double firstX = tester.getCenter(find.text('AO')).dx;
      final double secondX = tester.getCenter(find.text('BT')).dx;
      expect(firstX, greaterThan(secondX));
    });
  });
}

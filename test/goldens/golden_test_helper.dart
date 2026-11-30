import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orion_ui/orion_ui.dart';

bool _fontsLoaded = false;

/// Resolves Flutter's bundled `material_fonts` directory from the active SDK so
/// golden tests render real Roboto glyphs and Material Icons deterministically
/// on both local Linux and Linux CI without committing font binaries.
Directory _resolveMaterialFontsDir() {
  final List<String> candidates = <String>[
    if (Platform.environment['FLUTTER_ROOT'] case final String root
        when root.isNotEmpty)
      '$root/bin/cache/artifacts/material_fonts',
  ];

  // Walk upward from the running flutter_tester / dart executable inside the
  // SDK cache to locate `bin/cache/artifacts/material_fonts`.
  Directory current = File(Platform.resolvedExecutable).parent;
  for (int depth = 0; depth < 8; depth++) {
    final String candidate =
        '${current.path}/bin/cache/artifacts/material_fonts';
    candidates.add(candidate);
    final String cacheCandidate = '${current.path}/artifacts/material_fonts';
    candidates.add(cacheCandidate);
    final Directory parent = current.parent;
    if (parent.path == current.path) break;
    current = parent;
  }

  for (final String path in candidates) {
    final Directory dir = Directory(path);
    if (dir.existsSync()) {
      return dir;
    }
  }

  throw StateError(
    'Unable to locate Flutter SDK material_fonts directory from '
    'FLUTTER_ROOT or ${Platform.resolvedExecutable}.',
  );
}

Future<ByteData> _readFontBytes(File file) {
  return Future<ByteData>.value(ByteData.sublistView(file.readAsBytesSync()));
}

/// Loads Roboto and MaterialIcons from the pinned Flutter SDK once per isolate.
///
/// Must be invoked outside `FakeAsync` (e.g. via `tester.runAsync` or
/// `setUpAll`) because [FontLoader.load] dispatches asynchronous engine calls.
Future<void> loadOrionGoldenFonts() async {
  if (_fontsLoaded) return;
  final Directory fontsDir = _resolveMaterialFontsDir();

  final FontLoader roboto = FontLoader('Roboto')
    ..addFont(_readFontBytes(File('${fontsDir.path}/Roboto-Regular.ttf')))
    ..addFont(_readFontBytes(File('${fontsDir.path}/Roboto-Medium.ttf')))
    ..addFont(_readFontBytes(File('${fontsDir.path}/Roboto-Bold.ttf')));
  await roboto.load();

  final FontLoader materialIcons = FontLoader('MaterialIcons')
    ..addFont(
      _readFontBytes(File('${fontsDir.path}/MaterialIcons-Regular.otf')),
    );
  await materialIcons.load();

  _fontsLoaded = true;
}

/// Renders [builder] side-by-side in [OrionTheme.light] and [OrionTheme.dark]
/// at a deterministic 1.0x pixel ratio with animations settled, then verifies
/// the output against `goldens/<name>.png`.
Future<void> expectLightDarkGolden(
  WidgetTester tester, {
  required String name,
  required Size size,
  required Widget Function(BuildContext context, bool isDark) builder,
  Future<void> Function(WidgetTester tester)? afterPump,
}) async {
  await tester.runAsync(loadOrionGoldenFonts);

  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  final GlobalKey boundaryKey = GlobalKey();

  Widget pane(ThemeData theme, String heading, bool isDark) {
    return Expanded(
      child: Theme(
        data: theme.copyWith(
          textTheme: theme.textTheme.apply(fontFamily: 'Roboto'),
        ),
        child: Builder(
          builder: (BuildContext context) {
            final ColorScheme scheme = Theme.of(context).colorScheme;
            return Material(
              color: scheme.surface,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(
                              OrionRadii.radiusPill,
                            ),
                            border: Border.all(color: scheme.outlineVariant),
                          ),
                          child: Text(
                            heading,
                            style: TextStyle(
                              fontFamily: 'Roboto',
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Expanded(child: builder(context, isDark)),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: OrionTheme.light(),
      home: MediaQuery(
        data: const MediaQueryData(size: Size.zero, disableAnimations: true),
        child: Builder(
          builder: (BuildContext context) {
            return MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(size: size, disableAnimations: true),
              child: Scaffold(
                body: RepaintBoundary(
                  key: boundaryKey,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      pane(OrionTheme.light(), 'LIGHT', false),
                      const VerticalDivider(
                        width: 1,
                        thickness: 1,
                        color: Color(0x33737373),
                      ),
                      pane(OrionTheme.dark(), 'DARK', true),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    ),
  );

  await tester.pumpAndSettle();
  if (afterPump != null) {
    await afterPump(tester);
    await tester.pumpAndSettle();
  }

  await expectLater(
    find.byKey(boundaryKey),
    matchesGoldenFile('goldens/$name.png'),
  );
}

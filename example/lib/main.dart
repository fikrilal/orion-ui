import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:orion_ui_example/showcase/orion_showcase_scaffold.dart';
import 'package:orion_ui_example/showcase/orion_showcase_screen.dart';

void main() {
  runApp(const OrionShowcaseApp());
}

/// Interactive Orion UI playground with responsive desktop split navigation,
/// live light/dark + brand-accent theming, and hash URL deep linking.
class OrionShowcaseApp extends StatefulWidget {
  const OrionShowcaseApp({super.key, this.initialSlug});

  /// Optional initial component slug (e.g. `'avatar'`, `'buttons'`) used by
  /// tests or deep-link bootstrapping.
  final String? initialSlug;

  @override
  State<OrionShowcaseApp> createState() => _OrionShowcaseAppState();
}

class _OrionShowcaseAppState extends State<OrionShowcaseApp> {
  final OrionShowcaseThemeController _themeController =
      OrionShowcaseThemeController();
  late final _OrionShowcaseRouterDelegate _routerDelegate;
  final _OrionShowcaseRouteInformationParser _routeParser =
      const _OrionShowcaseRouteInformationParser();
  PlatformRouteInformationProvider? _routeInformationProvider;

  @override
  void initState() {
    super.initState();
    _routerDelegate = _OrionShowcaseRouterDelegate(
      themeController: _themeController,
    );
    if (widget.initialSlug != null) {
      _routeInformationProvider = PlatformRouteInformationProvider(
        initialRouteInformation: RouteInformation(
          uri: Uri(path: '/${widget.initialSlug}'),
        ),
      );
    }
  }

  @override
  void dispose() {
    _routeInformationProvider?.dispose();
    _routerDelegate.dispose();
    _themeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _themeController,
      builder: (BuildContext context, Widget? child) {
        return OrionShowcaseThemeScope(
          controller: _themeController,
          child: MaterialApp.router(
            title: 'Orion UI Showcase',
            debugShowCheckedModeBanner: false,
            themeMode: _themeController.themeMode,
            theme: _themeController.lightTheme,
            darkTheme: _themeController.darkTheme,
            routerDelegate: _routerDelegate,
            routeInformationParser: _routeParser,
            routeInformationProvider: _routeInformationProvider,
          ),
        );
      },
    );
  }
}

@immutable
class _ShowcaseRoute {
  const _ShowcaseRoute(this.slug);

  final String? slug;

  @override
  bool operator ==(Object other) =>
      other is _ShowcaseRoute && other.slug == slug;

  @override
  int get hashCode => slug.hashCode;
}

class _OrionShowcaseRouteInformationParser
    extends RouteInformationParser<_ShowcaseRoute> {
  const _OrionShowcaseRouteInformationParser();

  @override
  Future<_ShowcaseRoute> parseRouteInformation(
    RouteInformation routeInformation,
  ) {
    final Uri uri = routeInformation.uri;
    String? candidate;
    if (uri.pathSegments.isNotEmpty) {
      candidate = uri.pathSegments.first;
    } else if (uri.fragment.isNotEmpty) {
      final List<String> fragmentSegments = Uri.parse(
        uri.fragment,
      ).pathSegments;
      if (fragmentSegments.isNotEmpty) {
        candidate = fragmentSegments.first;
      }
    }
    final OrionShowcaseEntry? match = OrionShowcaseEntry.findBySlug(candidate);
    return SynchronousFuture<_ShowcaseRoute>(_ShowcaseRoute(match?.slug));
  }

  @override
  RouteInformation restoreRouteInformation(_ShowcaseRoute configuration) {
    final String? slug = configuration.slug;
    return RouteInformation(uri: Uri(path: slug == null ? '/' : '/$slug'));
  }
}

class _OrionShowcaseRouterDelegate extends RouterDelegate<_ShowcaseRoute>
    with ChangeNotifier, PopNavigatorRouterDelegateMixin<_ShowcaseRoute> {
  _OrionShowcaseRouterDelegate({required this.themeController});

  final OrionShowcaseThemeController themeController;

  @override
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  String? _selectedSlug;

  @override
  _ShowcaseRoute get currentConfiguration => _ShowcaseRoute(_selectedSlug);

  void _selectSlug(String? slug) {
    if (_selectedSlug == slug) {
      return;
    }
    _selectedSlug = slug;
    notifyListeners();
  }

  @override
  Future<void> setNewRoutePath(_ShowcaseRoute configuration) {
    _selectedSlug = OrionShowcaseEntry.findBySlug(configuration.slug)?.slug;
    return SynchronousFuture<void>(null);
  }

  @override
  Widget build(BuildContext context) {
    final bool isDesktop =
        MediaQuery.sizeOf(context).width >= kOrionShowcaseDesktopBreakpoint;
    final OrionShowcaseEntry? selectedEntry = OrionShowcaseEntry.findBySlug(
      _selectedSlug,
    );

    // Keep one persistent root MaterialPage whose body adapts immediately to
    // the viewport width so resizing across the desktop breakpoint never lays
    // out an exiting desktop sidebar inside a narrow mobile viewport.
    final Widget rootChild = isDesktop
        ? OrionShowcaseSplitShell(
            selectedEntry: selectedEntry ?? OrionShowcaseEntry.entries.first,
            themeController: themeController,
            onSelectEntry: (OrionShowcaseEntry entry) =>
                _selectSlug(entry.slug),
          )
        : OrionShowcaseScreen(
            themeController: themeController,
            onSelectEntry: (OrionShowcaseEntry entry) =>
                _selectSlug(entry.slug),
          );

    return Navigator(
      key: navigatorKey,
      pages: <Page<Object?>>[
        MaterialPage<void>(
          key: const ValueKey<String>('showcase-root'),
          child: rootChild,
        ),
        if (!isDesktop && selectedEntry != null)
          MaterialPage<void>(
            key: ValueKey<String>('showcase-page-${selectedEntry.slug}'),
            child: selectedEntry.builder(context),
          ),
      ],
      onDidRemovePage: (Page<Object?> page) {
        if (!isDesktop &&
            _selectedSlug != null &&
            page.key == ValueKey<String>('showcase-page-$_selectedSlug')) {
          _selectSlug(null);
        }
      },
    );
  }
}

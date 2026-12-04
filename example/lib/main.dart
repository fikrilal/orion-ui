import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:orion_ui_example/examples/orion_examples_page.dart';
import 'package:orion_ui_example/showcase/orion_showcase_scaffold.dart';
import 'package:orion_ui_example/site/orion_docs_shell.dart';
import 'package:orion_ui_example/site/orion_landing_page.dart';
import 'package:orion_ui_example/site/orion_site_header.dart';
import 'package:orion_ui_example/site/orion_site_route.dart';

void main() {
  runApp(const OrionShowcaseApp());
}

/// Interactive Orion UI documentation & component site modeled on shadcn/ui v4:
/// Landing hero + live bento grid, Docs, grouped 26-component playground,
/// Quick Search (`Ctrl+K` / `Cmd+K`), live light/dark + brand-accent theming,
/// and URL deep linking.
class OrionShowcaseApp extends StatefulWidget {
  const OrionShowcaseApp({super.key, this.initialSlug, this.initialRoute});

  /// Optional legacy component slug (e.g. `'avatar'`, `'buttons'`) that boots
  /// directly onto `/components/<slug>`.
  final String? initialSlug;

  /// Optional initial [OrionSiteRoute] used by tests or deep-link bootstrapping.
  final OrionSiteRoute? initialRoute;

  @override
  State<OrionShowcaseApp> createState() => _OrionShowcaseAppState();
}

class _OrionShowcaseAppState extends State<OrionShowcaseApp> {
  final OrionShowcaseThemeController _themeController =
      OrionShowcaseThemeController();
  late final _OrionSiteRouterDelegate _routerDelegate;
  final _OrionSiteRouteInformationParser _routeParser =
      const _OrionSiteRouteInformationParser();
  PlatformRouteInformationProvider? _routeInformationProvider;

  @override
  void initState() {
    super.initState();
    _routerDelegate = _OrionSiteRouterDelegate(
      themeController: _themeController,
    );
    final OrionSiteRoute? initial =
        widget.initialRoute ??
        (widget.initialSlug != null
            ? OrionSiteRoute.parse(Uri(path: '/${widget.initialSlug}'))
            : null);
    if (initial != null) {
      _routeInformationProvider = PlatformRouteInformationProvider(
        initialRouteInformation: RouteInformation(uri: initial.toUri()),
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
            title: 'Orion UI — Spring-driven Flutter Components',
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

class _OrionSiteRouteInformationParser
    extends RouteInformationParser<OrionSiteRoute> {
  const _OrionSiteRouteInformationParser();

  @override
  Future<OrionSiteRoute> parseRouteInformation(
    RouteInformation routeInformation,
  ) {
    return SynchronousFuture<OrionSiteRoute>(
      OrionSiteRoute.parse(routeInformation.uri),
    );
  }

  @override
  RouteInformation restoreRouteInformation(OrionSiteRoute configuration) {
    return RouteInformation(uri: configuration.toUri());
  }
}

class _OrionSiteRouterDelegate extends RouterDelegate<OrionSiteRoute>
    with ChangeNotifier, PopNavigatorRouterDelegateMixin<OrionSiteRoute> {
  _OrionSiteRouterDelegate({required this.themeController});

  final OrionShowcaseThemeController themeController;

  @override
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  OrionSiteRoute _route = const OrionSiteRoute.home();

  @override
  OrionSiteRoute get currentConfiguration => _route;

  void _navigate(OrionSiteRoute next) {
    if (_route == next) {
      return;
    }
    _route = next;
    notifyListeners();
  }

  @override
  Future<void> setNewRoutePath(OrionSiteRoute configuration) {
    _route = configuration;
    return SynchronousFuture<void>(null);
  }

  @override
  Future<bool> popRoute() async {
    final NavigatorState? nav = navigatorKey.currentState;
    if (nav != null && nav.canPop()) {
      nav.pop();
      return true;
    }
    if (_route.isComponentDetail) {
      _navigate(const OrionSiteRoute.componentsIndex());
      return true;
    }
    if (!_route.isHome) {
      _navigate(const OrionSiteRoute.home());
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Navigator(
      key: navigatorKey,
      pages: <Page<Object?>>[
        MaterialPage<void>(
          key: const ValueKey<String>('orion-site-root'),
          child: _OrionSiteRootShell(
            route: _route,
            themeController: themeController,
            onNavigate: _navigate,
          ),
        ),
      ],
      onDidRemovePage: (Page<Object?> page) {},
    );
  }
}

class _OrionSiteRootShell extends StatelessWidget {
  const _OrionSiteRootShell({
    required this.route,
    required this.themeController,
    required this.onNavigate,
  });

  final OrionSiteRoute route;
  final OrionShowcaseThemeController themeController;
  final ValueChanged<OrionSiteRoute> onNavigate;

  @override
  Widget build(BuildContext context) {
    void openSearch() {
      showOrionSiteSearchDialog(context, onNavigate: onNavigate);
    }

    void openMobileNav() {
      showOrionMobileNavSheet(
        context,
        currentRoute: route,
        onNavigate: onNavigate,
      );
    }

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.keyK, meta: true): openSearch,
        const SingleActivator(LogicalKeyboardKey.keyK, control: true):
            openSearch,
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          body: SafeArea(
            bottom: false,
            child: Column(
              children: <Widget>[
                OrionSiteHeader(
                  route: route,
                  themeController: themeController,
                  onNavigate: onNavigate,
                  onOpenSearch: openSearch,
                  onOpenMobileNav: openMobileNav,
                ),
                Expanded(
                  child: route.isHome
                      ? OrionLandingPage(
                          themeController: themeController,
                          onNavigate: onNavigate,
                        )
                      : route.isExamples
                      ? OrionExamplesPage(
                          entry:
                              route.exampleEntry ??
                              OrionExampleEntry.entries.first,
                          onNavigate: onNavigate,
                        )
                      : OrionDocsShell(
                          route: route,
                          themeController: themeController,
                          onNavigate: onNavigate,
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

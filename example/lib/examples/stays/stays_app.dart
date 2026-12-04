import 'package:flutter/material.dart';
import 'package:orion_ui/orion_ui.dart';

import 'package:orion_ui_example/examples/stays/screens/stay_detail_screen.dart';
import 'package:orion_ui_example/examples/stays/screens/stays_explore_screen.dart';
import 'package:orion_ui_example/examples/stays/screens/stays_inbox_screen.dart';
import 'package:orion_ui_example/examples/stays/screens/stays_saved_screen.dart';
import 'package:orion_ui_example/examples/stays/screens/stays_trips_screen.dart';
import 'package:orion_ui_example/examples/stays/state/stays_controller.dart';
import 'package:orion_ui_example/examples/stays/state/stays_models.dart';

/// Real-world Airbnb-inspired Stays application built strictly with Orion UI.
///
/// Wires a scoped [OrionToaster], [OrionSwipeScope], reactive [StaysController],
/// 4-tab [IndexedStack] (`Explore`, `Wishlists`, `Trips`, `Messages`), real
/// push navigation to [StayDetailScreen], and a floating frosted
/// [OrionNavigationBar].
class OrionStaysExampleApp extends StatefulWidget {
  const OrionStaysExampleApp({super.key});

  @override
  State<OrionStaysExampleApp> createState() => _OrionStaysExampleAppState();
}

class _OrionStaysExampleAppState extends State<OrionStaysExampleApp> {
  late final StaysController _controller;
  late final OrionToastController _toastController;

  @override
  void initState() {
    super.initState();
    _controller = StaysController();
    _toastController = OrionToastController();
  }

  @override
  void dispose() {
    _controller.dispose();
    _toastController.dispose();
    super.dispose();
  }

  void _openStayDetail(BuildContext context, StayListing stay) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (BuildContext routeContext) => StayDetailScreen(
          stay: stay,
          controller: _controller,
          toastController: _toastController,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Overlay.wrap(
      child: OrionToaster(
        controller: _toastController,
        position: OrionToastPosition.topCenter,
        child: OrionSwipeScope(
          child: Navigator(
            onGenerateRoute: (RouteSettings settings) =>
                MaterialPageRoute<void>(
                  settings: settings,
                  builder: (BuildContext routeContext) => _StaysTabShell(
                    controller: _controller,
                    toastController: _toastController,
                    onOpenStay: (StayListing stay) =>
                        _openStayDetail(routeContext, stay),
                  ),
                ),
          ),
        ),
      ),
    );
  }
}

class _StaysTabShell extends StatelessWidget {
  const _StaysTabShell({
    required this.controller,
    required this.toastController,
    required this.onOpenStay,
  });

  final StaysController controller;
  final OrionToastController toastController;
  final ValueChanged<StayListing> onOpenStay;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final EdgeInsets safe = MediaQuery.paddingOf(context);

    return Material(
      color: scheme.surface,
      child: ListenableBuilder(
        listenable: controller,
        builder: (BuildContext context, Widget? _) {
          return Stack(
            children: <Widget>[
              Positioned.fill(
                child: IndexedStack(
                  index: controller.activeTab,
                  children: <Widget>[
                    StaysExploreScreen(
                      controller: controller,
                      toastController: toastController,
                      onOpenStay: onOpenStay,
                    ),
                    StaysSavedScreen(
                      controller: controller,
                      toastController: toastController,
                      onOpenStay: onOpenStay,
                    ),
                    StaysTripsScreen(
                      controller: controller,
                      toastController: toastController,
                    ),
                    StaysInboxScreen(
                      controller: controller,
                      toastController: toastController,
                    ),
                  ],
                ),
              ),
              Positioned(
                left: OrionSpacing.space16,
                right: OrionSpacing.space16,
                bottom: safe.bottom + OrionSpacing.space12,
                child: Center(
                  child: OrionNavigationBar(
                    key: const ValueKey<String>('stays-nav-bar'),
                    variant: OrionNavigationBarVariant.floating,
                    style: const OrionNavigationBarStyle(frosted: true),
                    selectedIndex: controller.activeTab,
                    onChanged: (int index) {
                      OrionSwipeScope.closeAll(context);
                      controller.setActiveTab(index);
                    },
                    destinations: <OrionNavigationDestination>[
                      const OrionNavigationDestination(
                        icon: Icon(Icons.search_rounded),
                        label: 'Explore',
                      ),
                      const OrionNavigationDestination(
                        icon: Icon(Icons.favorite_outline_rounded),
                        selectedIcon: Icon(Icons.favorite_rounded),
                        label: 'Wishlists',
                      ),
                      const OrionNavigationDestination(
                        icon: Icon(Icons.luggage_outlined),
                        selectedIcon: Icon(Icons.luggage_rounded),
                        label: 'Trips',
                      ),
                      OrionNavigationDestination(
                        icon: const Icon(Icons.chat_bubble_outline_rounded),
                        selectedIcon: const Icon(Icons.chat_bubble_rounded),
                        label: 'Messages',
                        badgeCount: controller.unreadCount,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

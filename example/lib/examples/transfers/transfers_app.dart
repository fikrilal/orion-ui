import 'package:flutter/material.dart';
import 'package:orion_ui/orion_ui.dart';

import 'package:orion_ui_example/examples/transfers/screens/transfers_cards_screen.dart';
import 'package:orion_ui_example/examples/transfers/screens/transfers_home_screen.dart';
import 'package:orion_ui_example/examples/transfers/screens/transfers_recipients_screen.dart';
import 'package:orion_ui_example/examples/transfers/screens/transfers_schedule_screen.dart';
import 'package:orion_ui_example/examples/transfers/state/transfers_controller.dart';

/// Wise-inspired multi-currency Transfers real-world example app built strictly
/// with Orion UI components and ambient `ColorScheme` tokens.
class OrionTransfersExampleApp extends StatefulWidget {
  const OrionTransfersExampleApp({super.key});

  @override
  State<OrionTransfersExampleApp> createState() =>
      _OrionTransfersExampleAppState();
}

class _OrionTransfersExampleAppState extends State<OrionTransfersExampleApp> {
  final TransfersController _controller = TransfersController();
  final OrionToastController _toastController = OrionToastController();

  @override
  void dispose() {
    _controller.dispose();
    _toastController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Overlay.wrap(
      child: OrionToaster(
        controller: _toastController,
        position: OrionToastPosition.bottomCenter,
        edgeOffset: 76.0,
        child: OrionSwipeScope(
          child: OrionSkeletonScope(
            child: Navigator(
              onGenerateRoute: (RouteSettings settings) =>
                  MaterialPageRoute<void>(
                    settings: settings,
                    builder: (BuildContext _) => _TransfersTabShell(
                      controller: _controller,
                      toastController: _toastController,
                    ),
                  ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TransfersTabShell extends StatefulWidget {
  const _TransfersTabShell({
    required this.controller,
    required this.toastController,
  });

  final TransfersController controller;
  final OrionToastController toastController;

  @override
  State<_TransfersTabShell> createState() => _TransfersTabShellState();
}

class _TransfersTabShellState extends State<_TransfersTabShell> {
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color canvas = isDark ? scheme.surface : scheme.surfaceContainerLow;

    return Scaffold(
      backgroundColor: canvas,
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _selectedTab,
          children: <Widget>[
            TransfersHomeScreen(
              controller: widget.controller,
              toastController: widget.toastController,
            ),
            TransfersCardsScreen(
              controller: widget.controller,
              toastController: widget.toastController,
            ),
            TransfersRecipientsScreen(
              controller: widget.controller,
              toastController: widget.toastController,
            ),
            TransfersScheduleScreen(
              controller: widget.controller,
              toastController: widget.toastController,
            ),
          ],
        ),
      ),
      bottomNavigationBar: OrionNavigationBar(
        key: const ValueKey<String>('transfers-nav-bar'),
        variant: OrionNavigationBarVariant.docked,
        selectedIndex: _selectedTab,
        onChanged: (int index) {
          OrionSwipeScope.closeAll(context);
          setState(() => _selectedTab = index);
        },
        destinations: const <OrionNavigationDestination>[
          OrionNavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          OrionNavigationDestination(
            icon: Icon(Icons.credit_card_outlined),
            selectedIcon: Icon(Icons.credit_card_rounded),
            label: 'Cards',
          ),
          OrionNavigationDestination(
            icon: Icon(Icons.people_outline_rounded),
            selectedIcon: Icon(Icons.people_rounded),
            label: 'Recipients',
          ),
          OrionNavigationDestination(
            icon: Icon(Icons.event_repeat_outlined),
            selectedIcon: Icon(Icons.event_repeat_rounded),
            label: 'Schedule',
          ),
        ],
      ),
    );
  }
}

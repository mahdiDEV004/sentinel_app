import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:app_sentinel/providers/alert_provider.dart';
import 'package:app_sentinel/screens/alerts_screen.dart';
import 'package:app_sentinel/screens/dashboard_screen.dart';
import 'package:app_sentinel/screens/devices_screen.dart';
import 'package:app_sentinel/screens/menu_screen.dart';
import 'package:app_sentinel/screens/sensors_screen.dart';
import 'package:app_sentinel/screens/zone_selector_screen.dart';

class NavigationHub extends StatefulWidget {
  const NavigationHub({super.key});

  @override
  State<NavigationHub> createState() => _NavigationHubState();
}

class _NavigationHubState extends State<NavigationHub> {
  int _selectedIndex = 0;

  static const _screens = [
    DashboardScreen(),
    ZoneSelectorScreen(),
    AlertsScreen(),
    SensorsScreen(),
    DevicesScreen(),
    MenuScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final unreadCount = context.select<AlertProvider, int>(
      (provider) => provider.unreadCount,
    );

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
          if (index == 1) context.read<AlertProvider>().resetUnread();
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          const NavigationDestination(
            icon: Icon(Icons.account_tree_outlined),
            selectedIcon: Icon(Icons.account_tree),
            label: 'Zones',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: unreadCount > 0,
              label: Text('$unreadCount'),
              child: const Icon(Icons.notifications_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: unreadCount > 0,
              label: Text('$unreadCount'),
              child: const Icon(Icons.notifications),
            ),
            label: 'Alerts',
          ),
          const NavigationDestination(
            icon: Icon(Icons.sensors_outlined),
            selectedIcon: Icon(Icons.sensors),
            label: 'Sensors',
          ),
          const NavigationDestination(
            icon: Icon(Icons.power_settings_new_outlined),
            selectedIcon: Icon(Icons.power_settings_new),
            label: 'Devices',
          ),
          const NavigationDestination(
            icon: Icon(Icons.menu_outlined),
            selectedIcon: Icon(Icons.menu),
            label: 'Menu',
          ),
        ],
      ),
    );
  }
}

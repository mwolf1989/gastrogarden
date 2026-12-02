import 'package:flutter/material.dart';

import '../garden_controller.dart';
import 'history_screen.dart';
import 'overview_screen.dart';
import 'schedule_screen.dart';
import 'settings_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.garden,
    required this.onDisconnect,
  });

  final GardenController garden;
  final VoidCallback onDisconnect;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final g = widget.garden;
    return ListenableBuilder(
      listenable: g,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          title: Text(g.link.name),
          actions: [
            IconButton(
              tooltip: 'Einstellungen',
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => showSettingsSheet(context, g),
            ),
            IconButton(
              tooltip: 'Trennen',
              icon: const Icon(Icons.link_off),
              onPressed: widget.onDisconnect,
            ),
          ],
        ),
        body: Column(
          children: [
            if (!g.connected)
              MaterialBanner(
                content: const Text('Verbindung zum Garten verloren.'),
                leading: const Icon(Icons.bluetooth_disabled),
                actions: [
                  TextButton(
                    onPressed: widget.onDisconnect,
                    child: const Text('Neu verbinden'),
                  ),
                ],
              ),
            if (g.error != null && g.connected)
              MaterialBanner(
                content: Text(g.error!),
                leading: const Icon(Icons.error_outline),
                actions: [
                  TextButton(onPressed: g.refresh, child: const Text('Erneut')),
                ],
              ),
            if (g.busy) const LinearProgressIndicator(minHeight: 2),
            Expanded(
              child: IndexedStack(
                index: _tab,
                children: [
                  OverviewScreen(garden: g),
                  ScheduleScreen(garden: g),
                  HistoryScreen(garden: g, visible: _tab == 2),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (i) => setState(() => _tab = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: 'Übersicht',
            ),
            NavigationDestination(
              icon: Icon(Icons.schedule_outlined),
              selectedIcon: Icon(Icons.schedule),
              label: 'Zeitplan',
            ),
            NavigationDestination(
              icon: Icon(Icons.show_chart_outlined),
              selectedIcon: Icon(Icons.show_chart),
              label: 'Verlauf',
            ),
          ],
        ),
      ),
    );
  }
}

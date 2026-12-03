import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../destinations/destinations_screen.dart';
import '../settings/settings_screen.dart';
import '../trips/trips_model.dart';
import '../trips/trips_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _pages = <Widget>[
    DestinationsScreen(),
    TripsScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: _TripsBadgeIcon(selected: false),
            selectedIcon: _TripsBadgeIcon(selected: true),
            label: 'My trips',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

class _TripsBadgeIcon extends StatelessWidget {
  const _TripsBadgeIcon({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    // Select only the trip count so the badge rebuilds only when items.length changes.
    final count = context.select<TripsModel, int>((m) => m.items.length);
    final icon = Icon(selected ? Icons.luggage : Icons.luggage_outlined);
    if (count == 0) return icon;
    return Badge.count(count: count, child: icon);
  }
}

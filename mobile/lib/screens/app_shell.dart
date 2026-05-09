import 'package:flutter/material.dart';

import '../features/dashboard/dashboard_screen.dart';
import '../features/explore/explore_screen.dart';
import '../features/items/item_form_screen.dart';
import '../features/items/item_list_screen.dart';
import 'home_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      const HomeScreen(),
      const ItemListScreen(),
      const ExploreScreen(),
      const DashboardScreen(),
    ];
    return Scaffold(
      body: screens[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index >= 3 ? _index + 1 : _index,
        onDestinationSelected: (value) {
          if (value == 3) {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const ItemFormScreen()));
            return;
          }
          setState(() => _index = value > 3 ? value - 1 : value);
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Inicio'),
          NavigationDestination(icon: Icon(Icons.list_alt), selectedIcon: Icon(Icons.list), label: 'Lista'),
          NavigationDestination(icon: Icon(Icons.travel_explore), selectedIcon: Icon(Icons.explore), label: 'Explorar'),
          NavigationDestination(icon: Icon(Icons.edit_note), selectedIcon: Icon(Icons.note_add), label: 'Manual'),
          NavigationDestination(icon: Icon(Icons.insights), selectedIcon: Icon(Icons.bar_chart), label: 'Analise'),
        ],
      ),
    );
  }
}

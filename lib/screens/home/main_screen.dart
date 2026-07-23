import 'package:flutter/material.dart';
import '../dashboard/dashboard_screen.dart';
import 'cartera_screen.dart';
import '../clients/clients_screen.dart';
import 'mas_screen.dart';
import '../sales/new_sale_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final _screens = [
    const DashboardScreen(),
    const CarteraScreen(),
    const ClientsScreen(),
    const MasScreen(),
  ];

  void _openNewSale() {
    Navigator.of(context)
        .push(
      MaterialPageRoute(builder: (_) => const NewSaleScreen()),
    )
        .then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 600;

        if (isWide) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: _currentIndex,
                  onDestinationSelected: (i) =>
                      setState(() => _currentIndex = i),
                  labelType: NavigationRailLabelType.all,
                  leading: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: FloatingActionButton(
                      heroTag: 'fab_new_sale_rail',
                      onPressed: _openNewSale,
                      backgroundColor: cs.primary,
                      foregroundColor: cs.onPrimary,
                      elevation: 2,
                      mini: true,
                      child: const Icon(Icons.add_rounded, size: 22),
                    ),
                  ),
                  indicatorColor: cs.primary.withOpacity(0.15),
                  selectedIconTheme: IconThemeData(color: cs.primary),
                  unselectedIconTheme:
                      IconThemeData(color: cs.onSurface.withOpacity(0.5)),
                  selectedLabelTextStyle: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: cs.primary,
                    fontSize: 12,
                  ),
                  unselectedLabelTextStyle: TextStyle(
                    color: cs.onSurface.withOpacity(0.5),
                    fontSize: 12,
                  ),
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home),
                      label: Text('Inicio'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.account_balance_wallet_outlined),
                      selectedIcon: Icon(Icons.account_balance_wallet),
                      label: Text('Cartera'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.people_outline),
                      selectedIcon: Icon(Icons.people),
                      label: Text('Clientes'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.more_horiz),
                      selectedIcon: Icon(Icons.more_horiz),
                      label: Text('Más'),
                    ),
                  ],
                ),
                Container(
                  width: 1,
                  color: cs.outline.withOpacity(0.1),
                ),
                Expanded(
                  child: _screens[_currentIndex],
                ),
              ],
            ),
          );
        }

        // Mobile layout (original)
        return Scaffold(
          body: _screens[_currentIndex],
          floatingActionButton: FloatingActionButton(
            heroTag: 'fab_new_sale',
            onPressed: _openNewSale,
            backgroundColor: cs.primary,
            foregroundColor: cs.onPrimary,
            elevation: 4,
            child: const Icon(Icons.add_rounded, size: 28),
          ),
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerDocked,
          bottomNavigationBar: NavigationBar(
            selectedIndex: _currentIndex,
            onDestinationSelected: (i) => setState(() => _currentIndex = i),
            height: 70,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Inicio',
              ),
              NavigationDestination(
                icon: Icon(Icons.account_balance_wallet_outlined),
                selectedIcon: Icon(Icons.account_balance_wallet),
                label: 'Cartera',
              ),
              NavigationDestination(
                icon: Icon(Icons.people_outline),
                selectedIcon: Icon(Icons.people),
                label: 'Clientes',
              ),
              NavigationDestination(
                icon: Icon(Icons.more_horiz),
                selectedIcon: Icon(Icons.more_horiz),
                label: 'Más',
              ),
            ],
          ),
        );
      },
    );
  }
}

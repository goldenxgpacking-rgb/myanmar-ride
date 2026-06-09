import 'package:flutter/material.dart';
import 'driver_home_screen.dart';
import 'driver_earnings_screen.dart';
import 'driver_profile_screen.dart';

/// Driver main navigator with bottom navigation
class DriverMainNavigator extends StatefulWidget {
  const DriverMainNavigator({super.key});

  @override
  State<DriverMainNavigator> createState() => _DriverMainNavigatorState();
}

class _DriverMainNavigatorState extends State<DriverMainNavigator> {
  int _currentIndex = 0;

  final _pages = const [
    DriverHomeScreen(),
    DriverEarningsScreen(),
    DriverProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFF1B5E20).withValues(alpha: 0.15),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: Color(0xFF1B5E20)),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet, color: Color(0xFF1B5E20)),
            label: 'Earnings',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: Color(0xFF1B5E20)),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

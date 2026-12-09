import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tickora/core/strings/app_strings.dart';

/// Bottom navigation around the four tab branches.
class HomeShell extends StatelessWidget {
  const HomeShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: navigationShell,
    bottomNavigationBar: NavigationBar(
      selectedIndex: navigationShell.currentIndex,
      onDestinationSelected: (index) => navigationShell.goBranch(
        index,
        // Tapping the active tab returns it to its first page.
        initialLocation: index == navigationShell.currentIndex,
      ),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.bookmark_border),
          selectedIcon: Icon(Icons.bookmark),
          label: AppStrings.navWatchlist,
        ),
        NavigationDestination(
          icon: Icon(Icons.show_chart),
          label: AppStrings.navMarkets,
        ),
        NavigationDestination(
          icon: Icon(Icons.account_balance_wallet_outlined),
          selectedIcon: Icon(Icons.account_balance_wallet),
          label: AppStrings.navHoldings,
        ),
        NavigationDestination(
          icon: Icon(Icons.receipt_long_outlined),
          selectedIcon: Icon(Icons.receipt_long),
          label: AppStrings.navOrders,
        ),
      ],
    ),
  );
}

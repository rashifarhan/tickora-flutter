import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tickora/app/router/app_routes.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/theme/app_breakpoints.dart';
import 'package:tickora/core/widgets/header_actions_scope.dart';

/// Navigation around the four tab branches (navigation B): a bottom bar on
/// compact widths, a rail from [AppBreakpoints.medium] up. Same
/// destinations, same order.
class HomeShell extends StatelessWidget {
  const HomeShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  static const List<_Destination> _destinations = [
    _Destination(Icons.home_outlined, Icons.home, AppStrings.navHome),
    _Destination(Icons.star_border, Icons.star, AppStrings.navWatchlist),
    _Destination(
      Icons.bar_chart_outlined,
      Icons.bar_chart,
      AppStrings.navMarkets,
    ),
    _Destination(Icons.work_outline, Icons.work, AppStrings.navPortfolio),
  ];

  void _select(int index) => navigationShell.goBranch(
    index,
    // Tapping the active tab returns it to its first page.
    initialLocation: index == navigationShell.currentIndex,
  );

  @override
  Widget build(BuildContext context) => HeaderActionsScope(
    onOpenSettings: () => context.push(AppRoutes.settings),
    child: _layout(context),
  );

  Widget _layout(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return switch (AppBreakpoints.classOf(width)) {
      WindowClass.compact => Scaffold(
        body: navigationShell,
        bottomNavigationBar: NavigationBar(
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: _select,
          destinations: [
            for (final d in _destinations)
              NavigationDestination(
                icon: Icon(d.icon),
                selectedIcon: Icon(d.selectedIcon),
                label: d.label,
              ),
          ],
        ),
      ),
      WindowClass.medium || WindowClass.expanded => Scaffold(
        body: Row(
          children: [
            SafeArea(
              right: false,
              child: _ScrollableRail(
                selectedIndex: navigationShell.currentIndex,
                onSelected: _select,
                destinations: _destinations,
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(
              // The rail already absorbs the left inset (notch in landscape).
              child: MediaQuery.removePadding(
                context: context,
                removeLeft: true,
                child: navigationShell,
              ),
            ),
          ],
        ),
      ),
    };
  }
}

/// A rail that scrolls when a short window (landscape phone, large text)
/// cannot fit every destination.
class _ScrollableRail extends StatelessWidget {
  const _ScrollableRail({
    required this.selectedIndex,
    required this.onSelected,
    required this.destinations,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final List<_Destination> destinations;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight),
        child: IntrinsicHeight(
          child: NavigationRail(
            selectedIndex: selectedIndex,
            onDestinationSelected: onSelected,
            destinations: [
              for (final d in destinations)
                NavigationRailDestination(
                  icon: Icon(d.icon),
                  selectedIcon: Icon(d.selectedIcon),
                  label: Text(d.label),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

final class _Destination {
  const _Destination(this.icon, this.selectedIcon, this.label);

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

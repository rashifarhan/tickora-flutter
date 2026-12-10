import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tickora/app/router/app_routes.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/strings/screen_guides.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/widgets/titled_screen.dart';
import 'package:tickora/features/portfolio/presentation/widgets/holdings_view.dart';
import 'package:tickora/features/portfolio/presentation/widgets/orders_view.dart';
import 'package:tickora/features/portfolio/presentation/widgets/portfolio_segment.dart';
import 'package:tickora/features/portfolio/presentation/widgets/portfolio_segment_control.dart';

/// Portfolio tab: Holdings and Orders segments.
///
/// The route is the source of truth for the segment, so "View orders" from a
/// confirmation and the switch here always agree. Both segments stay alive in
/// an [IndexedStack], keeping their scroll positions and filters.
class PortfolioScreen extends StatelessWidget {
  const PortfolioScreen({required this.showOrders, super.key});

  /// Opens on the Orders segment instead of Holdings.
  final bool showOrders;

  @override
  Widget build(BuildContext context) {
    final segment = showOrders
        ? PortfolioSegment.orders
        : PortfolioSegment.holdings;
    return TitledScreen(
      guide: ScreenGuides.portfolio,
      title: AppStrings.portfolioTitle,
      simulatedLabel: AppStrings.virtualFunds,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.md,
              AppSpacing.xs,
            ),
            child: PortfolioSegmentControl(
              selected: segment,
              onChanged: (selected) => context.go(switch (selected) {
                PortfolioSegment.holdings => AppRoutes.portfolio,
                PortfolioSegment.orders => AppRoutes.portfolioOrders,
              }),
            ),
          ),
          Expanded(
            child: IndexedStack(
              index: segment.index,
              children: const [HoldingsView(), OrdersView()],
            ),
          ),
        ],
      ),
    );
  }
}

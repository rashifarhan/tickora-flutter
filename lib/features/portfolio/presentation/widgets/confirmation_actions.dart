import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tickora/app/router/app_routes.dart';
import 'package:tickora/core/strings/portfolio_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';

/// Ways on from a confirmation. Each replaces the stack (`go`), so Back can
/// never return to the ticket and resubmit.
class ConfirmationActions extends StatelessWidget {
  const ConfirmationActions({super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      FilledButton(
        onPressed: () => context.go(AppRoutes.portfolio),
        child: const Text(PortfolioStrings.viewHoldings),
      ),
      const SizedBox(height: AppSpacing.sm),
      OutlinedButton(
        onPressed: () => context.go(AppRoutes.portfolioOrders),
        child: const Text(PortfolioStrings.viewOrders),
      ),
      const SizedBox(height: AppSpacing.xs),
      TextButton(
        onPressed: () => context.go(AppRoutes.markets),
        child: const Text(PortfolioStrings.backToMarkets),
      ),
    ],
  );
}

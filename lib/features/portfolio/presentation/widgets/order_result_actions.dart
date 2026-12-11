import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tickora/app/router/app_routes.dart';
import 'package:tickora/core/strings/portfolio_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';

/// Ways on from an order result.
///
/// Right after an execution the ticket has been replaced by the result, so
/// Done pops back to the screen the order was placed from and Back can never
/// resubmit. After a rejection the ticket is still underneath: Change order
/// returns to it with its inputs, and Done closes both. Opened from the
/// history, only the links to holdings and orders are offered.
class OrderResultActions extends StatelessWidget {
  const OrderResultActions({
    required this.placed,
    required this.executed,
    super.key,
  });

  final bool placed;
  final bool executed;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (placed && executed)
        FilledButton(
          onPressed: () => _close(context, routes: 1),
          child: const Text(PortfolioStrings.done),
        ),
      if (placed && !executed) ...[
        FilledButton(
          onPressed: () => _close(context, routes: 1),
          child: const Text(PortfolioStrings.changeOrder),
        ),
        const SizedBox(height: AppSpacing.xs),
        TextButton(
          onPressed: () => _close(context, routes: 2),
          child: const Text(PortfolioStrings.done),
        ),
      ],
      if (executed || !placed) ...[
        const SizedBox(height: AppSpacing.xs),
        const _Links(),
      ],
    ],
  );

  /// Pops [routes] pages, or goes Home when there is nothing to pop (the
  /// result was opened from a link).
  static void _close(BuildContext context, {required int routes}) {
    final navigator = Navigator.of(context);
    if (!navigator.canPop()) {
      context.go(AppRoutes.home);
      return;
    }
    var popped = 0;
    navigator.popUntil((route) => route.isFirst || popped++ == routes);
  }
}

class _Links extends StatelessWidget {
  const _Links();

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: AppSpacing.xs,
    children: [
      TextButton(
        onPressed: () => context.go(AppRoutes.portfolio),
        child: const Text(PortfolioStrings.viewHoldings),
      ),
      TextButton(
        onPressed: () => context.go(AppRoutes.portfolioOrders),
        child: const Text(PortfolioStrings.viewOrders),
      ),
    ],
  );
}

import 'package:flutter/material.dart';
import 'package:tickora/core/strings/portfolio_strings.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/features/portfolio/presentation/widgets/status_pill.dart';

/// Whether an order executed or was rejected: the first thing to read on an
/// order card. Executed uses the accent green of the success mark with a
/// tick; Rejected uses the loss red with a cross.
class OrderStatusPill extends StatelessWidget {
  const OrderStatusPill({required this.executed, super.key});

  final bool executed;

  @override
  Widget build(BuildContext context) {
    final trading = context.tradingTheme;
    return executed
        ? StatusPill(
            label: PortfolioStrings.statusExecuted,
            icon: Icons.check_circle_outline,
            fill: trading.accentTint,
            ink: trading.accent,
          )
        : StatusPill(
            label: PortfolioStrings.statusRejected,
            icon: Icons.cancel_outlined,
            fill: trading.flashLoss,
            ink: trading.loss,
          );
  }
}

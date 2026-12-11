import 'package:flutter/material.dart';
import 'package:tickora/core/strings/portfolio_strings.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/features/portfolio/presentation/widgets/status_pill.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';

/// A small pill saying Buy (green on the accent tint) or Sell (loss colour on
/// the loss tint). The word carries the meaning; colour only reinforces it.
class OrderSideLabel extends StatelessWidget {
  const OrderSideLabel({required this.side, super.key});

  final OrderSide side;

  static String textOf(OrderSide side) => switch (side) {
    OrderSide.buy => PortfolioStrings.sideBuy,
    OrderSide.sell => PortfolioStrings.sideSell,
  };

  @override
  Widget build(BuildContext context) {
    final trading = context.tradingTheme;
    return switch (side) {
      OrderSide.buy => StatusPill(
        label: textOf(side),
        fill: trading.accentTint,
        ink: trading.accent,
      ),
      OrderSide.sell => StatusPill(
        label: textOf(side),
        fill: trading.flashLoss,
        ink: trading.loss,
      ),
    };
  }
}

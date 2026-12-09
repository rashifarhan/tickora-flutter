import 'package:flutter/material.dart';
import 'package:tickora/core/strings/portfolio_strings.dart';
import 'package:tickora/core/theme/app_radii.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';

/// A quiet pill saying Buy or Sell. The word carries the meaning, not colour.
class OrderSideLabel extends StatelessWidget {
  const OrderSideLabel({required this.side, super.key});

  final OrderSide side;

  static String textOf(OrderSide side) => switch (side) {
    OrderSide.buy => PortfolioStrings.sideBuy,
    OrderSide.sell => PortfolioStrings.sideSell,
  };

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.tradingTheme.segmentFill,
      borderRadius: AppRadii.pill,
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xxs,
      ),
      child: Text(textOf(side), style: Theme.of(context).textTheme.labelSmall),
    ),
  );
}

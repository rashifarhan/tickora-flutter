import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:tickora/app/router/app_routes.dart';
import 'package:tickora/core/constants/stock_catalog.dart';
import 'package:tickora/core/money/money_format.dart';
import 'package:tickora/core/strings/home_strings.dart';
import 'package:tickora/core/theme/app_radii.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';
import 'package:tickora/features/trading/domain/entities/trade_order.dart';

/// One executed order: side, stock, shares and price, and when it ran.
/// Tapping opens its confirmation, as the Orders list does.
class RecentOrderRow extends StatelessWidget {
  const RecentOrderRow({required this.order, super.key});

  final TradeOrder order;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final muted = context.tradingTheme.muted;
    return InkWell(
      onTap: () => context.push(AppRoutes.confirmationFor(order.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.xxs,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SidePill(side: order.side),
                const SizedBox(width: AppSpacing.xs),
                Flexible(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(order.symbol, style: textTheme.titleSmall),
                      Text(
                        StockCatalog.bySymbol(order.symbol)?.companyName ??
                            order.symbol,
                        style: textTheme.bodySmall?.copyWith(color: muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  HomeStrings.orderFill(
                    order.quantity,
                    MoneyFormat.rupees(order.price),
                  ),
                  style: textTheme.bodyMedium,
                ),
                Text(
                  // Executed times are UTC; show them in local time.
                  DateFormat.yMMMd().add_jm().format(
                    order.executedAt.toLocal(),
                  ),
                  style: textTheme.bodySmall?.copyWith(color: muted),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A quiet pill saying Buy or Sell. The word carries the meaning, not
/// colour.
class _SidePill extends StatelessWidget {
  const _SidePill({required this.side});

  final OrderSide side;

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
      child: Text(switch (side) {
        OrderSide.buy => HomeStrings.sideBuy,
        OrderSide.sell => HomeStrings.sideSell,
      }, style: Theme.of(context).textTheme.labelSmall),
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:tickora/app/router/app_routes.dart';
import 'package:tickora/core/money/money_format.dart';
import 'package:tickora/core/strings/home_strings.dart';
import 'package:tickora/core/theme/app_radii.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';
import 'package:tickora/features/trading/domain/entities/trade_order.dart';

/// One executed order: a tinted side icon, the stock and what happened
/// ("Bought 2 shares"), the order amount and when it ran. Tapping opens its
/// confirmation, as the Orders list does.
///
/// Everything after the icon is one text column. Each line puts its second
/// item at the end when it fits and under the first otherwise, so wrapped
/// text always lines up with the symbol instead of drifting under the icon.
class RecentActivityRow extends StatelessWidget {
  const RecentActivityRow({required this.order, super.key});

  final TradeOrder order;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final muted = textTheme.bodySmall?.copyWith(
      color: context.tradingTheme.muted,
    );
    return InkWell(
      onTap: () => context.push(AppRoutes.confirmationFor(order.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SideIcon(side: order.side),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _SplitLine(
                    start: Text(order.symbol, style: textTheme.titleSmall),
                    end: Text(
                      MoneyFormat.rupees(order.value),
                      style: textTheme.titleSmall,
                    ),
                  ),
                  _SplitLine(
                    start: Text(switch (order.side) {
                      OrderSide.buy => HomeStrings.bought(order.quantity),
                      OrderSide.sell => HomeStrings.sold(order.quantity),
                    }, style: muted),
                    end: Text(
                      // Executed times are UTC; show them in local time.
                      DateFormat.yMMMd().add_jm().format(
                        order.executedAt.toLocal(),
                      ),
                      style: muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// [start] and [end] on one line, or [end] under [start] when both do not
/// fit (narrow window, large text).
class _SplitLine extends StatelessWidget {
  const _SplitLine({required this.start, required this.end});

  final Widget start;
  final Widget end;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: AppSpacing.md,
    children: [start, end],
  );
}

/// Shopping cart for a buy, price tag for a sell, on a soft accent square.
/// Decorative: the "Bought" / "Sold" text beside it carries the meaning.
class _SideIcon extends StatelessWidget {
  const _SideIcon({required this.side});

  final OrderSide side;

  @override
  Widget build(BuildContext context) {
    final trading = context.tradingTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: trading.accentTint,
        borderRadius: AppRadii.input,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xs),
        child: Icon(switch (side) {
          OrderSide.buy => Icons.shopping_cart_outlined,
          OrderSide.sell => Icons.sell_outlined,
        }, color: trading.accent),
      ),
    );
  }
}

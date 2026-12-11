import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:tickora/app/router/app_routes.dart';
import 'package:tickora/core/money/money_format.dart';
import 'package:tickora/core/strings/home_strings.dart';
import 'package:tickora/core/theme/app_radii.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/features/orders/domain/entities/order_history_entry.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';

/// One history entry: a tinted side icon, the stock and what happened
/// ("Bought 2 shares"), then the order amount, or a Rejected pill for an
/// attempt that was not placed, and when it happened. Tapping opens its
/// result, as the Orders list does.
///
/// Everything after the icon is one text column. Each line puts its second
/// item at the end when it fits and under the first otherwise, so wrapped
/// text always lines up with the symbol instead of drifting under the icon.
class RecentActivityRow extends StatelessWidget {
  const RecentActivityRow({required this.entry, super.key});

  final OrderHistoryEntry entry;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final muted = textTheme.bodySmall?.copyWith(
      color: context.tradingTheme.muted,
    );
    return InkWell(
      onTap: () => context.push(AppRoutes.confirmationFor(entry.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SideIcon(side: entry.side),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _SplitLine(
                    start: Text(entry.symbol, style: textTheme.titleSmall),
                    end: switch (entry) {
                      ExecutedEntry(:final order) => Text(
                        MoneyFormat.rupees(order.value),
                        style: textTheme.titleSmall,
                      ),
                      RejectedEntry() => const _RejectedLabel(),
                    },
                  ),
                  _SplitLine(
                    start: Text(switch ((entry, entry.side)) {
                      (ExecutedEntry(), OrderSide.buy) => HomeStrings.bought(
                        entry.quantity,
                      ),
                      (ExecutedEntry(), OrderSide.sell) => HomeStrings.sold(
                        entry.quantity,
                      ),
                      (RejectedEntry(), OrderSide.buy) =>
                        HomeStrings.triedToBuy(entry.quantity),
                      (RejectedEntry(), OrderSide.sell) =>
                        HomeStrings.triedToSell(entry.quantity),
                    }, style: muted),
                    end: Text(
                      // Stored times are UTC; show them in local time.
                      DateFormat.yMMMd().add_jm().format(entry.at.toLocal()),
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

/// "Rejected" in the loss red with a cross, so it reads without colour too.
class _RejectedLabel extends StatelessWidget {
  const _RejectedLabel();

  @override
  Widget build(BuildContext context) {
    final loss = context.tradingTheme.loss;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.cancel_outlined, size: AppSpacing.md, color: loss),
        const SizedBox(width: AppSpacing.xxs),
        Text(
          HomeStrings.rejected,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(color: loss),
        ),
      ],
    );
  }
}

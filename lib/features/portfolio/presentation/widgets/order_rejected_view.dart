import 'package:flutter/material.dart';
import 'package:tickora/core/strings/portfolio_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/features/portfolio/presentation/widgets/order_result_actions.dart';
import 'package:tickora/features/portfolio/presentation/widgets/order_result_parts.dart';
import 'package:tickora/features/portfolio/presentation/widgets/order_time_format.dart';
import 'package:tickora/features/portfolio/presentation/widgets/rejection_copy.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';
import 'package:tickora/features/trading/domain/entities/rejected_order.dart';

/// Why an order was not placed, and the reassurance that nothing changed.
class OrderRejectedView extends StatelessWidget {
  const OrderRejectedView({
    required this.order,
    required this.placed,
    super.key,
  });

  final RejectedOrder order;

  /// True right after the attempt; false when opened from the history.
  final bool placed;

  @override
  Widget build(BuildContext context) {
    final isBuy = order.side == OrderSide.buy;
    final time = placed
        ? formatOrderClockTime(order.rejectedAt)
        : formatOrderTime(order.rejectedAt);
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        OrderResultHeadline(
          placed: placed,
          executed: false,
          title: PortfolioStrings.orderNotPlaced,
          sentence: isBuy
              ? PortfolioStrings.triedBuySentence(order.quantity, order.symbol)
              : PortfolioStrings.triedSellSentence(
                  order.quantity,
                  order.symbol,
                ),
        ),
        const SizedBox(height: AppSpacing.lg),
        _ReasonCard(order: order),
        const SizedBox(height: AppSpacing.sm),
        OrderResultFootnote(
          text: PortfolioStrings.simulatedOrderAt(time),
          centred: placed,
        ),
        const SizedBox(height: AppSpacing.lg),
        OrderResultActions(placed: placed, executed: false),
      ],
    );
  }
}

class _ReasonCard extends StatelessWidget {
  const _ReasonCard({required this.order});

  final RejectedOrder order;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(RejectionCopy.reason(order), style: textTheme.bodyLarge),
            const SizedBox(height: AppSpacing.sm),
            Divider(height: 1, color: context.tradingTheme.rowDivider),
            const SizedBox(height: AppSpacing.sm),
            Text(PortfolioStrings.nothingChanged, style: textTheme.titleSmall),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/money/money_format.dart';
import 'package:tickora/core/strings/glossary.dart';
import 'package:tickora/core/strings/trading_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/widgets/simulated_badge.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';
import 'package:tickora/features/trading/presentation/bloc/trade_ticket_state.dart';
import 'package:tickora/features/trading/presentation/widgets/ticket_value_row.dart';

/// "What this order does": the order's value and its effect on the wallet
/// or holding at the current price, always visible and live. Every figure
/// comes from the bloc's one evaluation.
class OrderPreviewCard extends StatelessWidget {
  const OrderPreviewCard({required this.state, super.key});

  final TicketReady state;

  static String _money(Money? amount) => amount == null
      ? TradingStrings.previewNotAvailable
      : MoneyFormat.rupees(amount);

  static String _count(int? value) => value == null
      ? TradingStrings.previewNotAvailable
      : TradingStrings.count(value);

  static String _shares(int? value) => value == null
      ? TradingStrings.previewNotAvailable
      : TradingStrings.shares(value);

  @override
  Widget build(BuildContext context) {
    final evaluation = state.evaluation;
    final change = evaluation.change;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _Title(),
            const SizedBox(height: AppSpacing.xs),
            TicketValueRow(
              label: TradingStrings.pricePerShare,
              value: _money(state.quote.ltp),
            ),
            TicketValueRow(
              label: TradingStrings.previewQuantity,
              value: _shares(evaluation.quantity),
            ),
            ...switch (state.side) {
              OrderSide.buy => [
                TicketValueRow(
                  label: TradingStrings.previewTotal,
                  value: _money(evaluation.estimatedTotal),
                ),
                TicketValueRow(
                  label: TradingStrings.previewRemainingFunds,
                  info: Glossary.availableFunds,
                  value: _money(change?.balanceAfter),
                ),
                TicketValueRow(
                  label: TradingStrings.previewMaxBuyable,
                  value: TradingStrings.shares(evaluation.maxBuyable),
                ),
              ],
              OrderSide.sell => [
                TicketValueRow(
                  label: TradingStrings.previewProceeds,
                  value: _money(evaluation.estimatedTotal),
                ),
                TicketValueRow(
                  label: TradingStrings.previewHeld,
                  value: TradingStrings.nowToAfter(
                    _count(state.heldQuantity),
                    _count(change?.quantityAfter),
                  ),
                ),
                TicketValueRow(
                  label: TradingStrings.previewFundsAfterSale,
                  info: Glossary.availableFunds,
                  value: _money(change?.balanceAfter),
                ),
              ],
            },
          ],
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title();

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: AppSpacing.xs,
    runSpacing: AppSpacing.xs,
    children: [
      Text(
        TradingStrings.previewTitle,
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const SimulatedBadge(label: TradingStrings.simulatedOrder),
    ],
  );
}

import 'package:flutter/material.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/money/money_format.dart';
import 'package:tickora/core/strings/glossary.dart';
import 'package:tickora/core/strings/trading_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';
import 'package:tickora/features/trading/presentation/bloc/trade_ticket_state.dart';
import 'package:tickora/features/trading/presentation/widgets/ticket_value_row.dart';

/// Everything the order does to your money, in one card: what you have,
/// what the order costs or pays, and what is left. The inputs (side and
/// quantity) stay on the page above it; the price per share is the big live
/// price in the header. Every figure comes from the bloc's one evaluation
/// and follows the live price.
class OrderPreviewCard extends StatelessWidget {
  const OrderPreviewCard({required this.state, super.key});

  final TicketReady state;

  static String _money(Money? amount) => amount == null
      ? TradingStrings.previewNotAvailable
      : MoneyFormat.rupees(amount);

  static String _count(int? value) => value == null
      ? TradingStrings.previewNotAvailable
      : TradingStrings.count(value);

  @override
  Widget build(BuildContext context) {
    final evaluation = state.evaluation;
    final change = evaluation.change;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: switch (state.side) {
            OrderSide.buy => [
              TicketValueRow(
                label: TradingStrings.availableFunds,
                info: Glossary.availableFunds,
                value: MoneyFormat.rupees(state.balance),
              ),
              TicketValueRow(
                label: TradingStrings.previewTotal,
                value: _money(evaluation.estimatedTotal),
              ),
              TicketValueRow(
                label: TradingStrings.previewRemainingFunds,
                value: _money(change?.balanceAfter),
              ),
              TicketValueRow(
                label: TradingStrings.previewMaxBuyable,
                value: TradingStrings.shares(evaluation.maxBuyable),
              ),
            ],
            OrderSide.sell => [
              TicketValueRow(
                label: TradingStrings.previewHeld,
                value: TradingStrings.nowToAfter(
                  _count(state.heldQuantity),
                  _count(change?.quantityAfter),
                ),
              ),
              TicketValueRow(
                label: TradingStrings.previewProceeds,
                value: _money(evaluation.estimatedTotal),
              ),
              TicketValueRow(
                label: TradingStrings.previewFundsAfterSale,
                info: Glossary.availableFunds,
                value: _money(change?.balanceAfter),
              ),
            ],
          },
        ),
      ),
    );
  }
}

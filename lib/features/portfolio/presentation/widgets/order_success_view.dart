import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/core/money/money_format.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/strings/portfolio_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/features/portfolio/presentation/bloc/held_shares_cubit.dart';
import 'package:tickora/features/portfolio/presentation/bloc/held_shares_state.dart';
import 'package:tickora/features/portfolio/presentation/bloc/virtual_funds_cubit.dart';
import 'package:tickora/features/portfolio/presentation/bloc/virtual_funds_state.dart';
import 'package:tickora/features/portfolio/presentation/widgets/order_result_actions.dart';
import 'package:tickora/features/portfolio/presentation/widgets/order_result_parts.dart';
import 'package:tickora/features/portfolio/presentation/widgets/order_time_format.dart';
import 'package:tickora/features/portfolio/presentation/widgets/pnl_text.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';
import 'package:tickora/features/trading/domain/entities/trade_order.dart';

/// What an executed order did: one sentence, the money that moved, and a
/// short receipt whose "now" lines follow the ledger live.
class OrderSuccessView extends StatelessWidget {
  const OrderSuccessView({
    required this.order,
    required this.placed,
    super.key,
  });

  final TradeOrder order;

  /// True right after the order; false when opened from the history.
  final bool placed;

  @override
  Widget build(BuildContext context) {
    final isBuy = order.side == OrderSide.buy;
    final realizedPnl = order.realizedPnl;
    final time = placed
        ? formatOrderClockTime(order.executedAt)
        : formatOrderTime(order.executedAt);
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        OrderResultHeadline(
          placed: placed,
          executed: true,
          title: PortfolioStrings.orderExecuted,
          sentence: isBuy
              ? PortfolioStrings.boughtSentence(order.quantity, order.symbol)
              : PortfolioStrings.soldSentence(order.quantity, order.symbol),
        ),
        const SizedBox(height: AppSpacing.xs),
        OrderResultAmount(
          amount: MoneyFormat.rupees(order.value),
          caption: isBuy
              ? PortfolioStrings.paidFromFunds
              : PortfolioStrings.addedToFunds,
          centred: placed,
        ),
        const SizedBox(height: AppSpacing.lg),
        OrderReceiptCard(
          lines: [
            OrderReceiptLine.text(
              label: PortfolioStrings.pricePerShare,
              value: MoneyFormat.rupees(order.price),
            ),
            if (realizedPnl != null)
              OrderReceiptLine(
                label: PortfolioStrings.realisedPnlLong,
                value: PnlText(
                  pnl: realizedPnl,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
            OrderReceiptLine(
              label: PortfolioStrings.sharesOwnedNow(order.symbol),
              value: _SharesNow(symbol: order.symbol),
            ),
            const OrderReceiptLine(
              label: PortfolioStrings.virtualFundsNow,
              value: _FundsNow(),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        OrderResultFootnote(
          text: PortfolioStrings.simulatedOrderAt(time),
          centred: placed,
        ),
        const SizedBox(height: AppSpacing.lg),
        OrderResultActions(placed: placed, executed: true),
      ],
    );
  }
}

class _SharesNow extends StatelessWidget {
  const _SharesNow({required this.symbol});

  final String symbol;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<HeldSharesCubit, HeldSharesState>(
        builder: (context, state) => OrderReceiptValue(switch (state) {
          HeldSharesLoading() => AppStrings.priceUnavailable,
          final HeldSharesKnown known => known.of(symbol).toString(),
          HeldSharesUnavailable() => PortfolioStrings.valueUnavailable,
        }),
      );
}

class _FundsNow extends StatelessWidget {
  const _FundsNow();

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<VirtualFundsCubit, VirtualFundsState>(
        builder: (context, state) => OrderReceiptValue(switch (state) {
          VirtualFundsLoading() => AppStrings.priceUnavailable,
          VirtualFundsLoaded(:final balance) => MoneyFormat.rupees(balance),
          VirtualFundsFailed() => PortfolioStrings.valueUnavailable,
        }),
      );
}

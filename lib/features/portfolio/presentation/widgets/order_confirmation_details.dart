import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/core/money/money_format.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/strings/portfolio_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/features/portfolio/presentation/bloc/virtual_funds_cubit.dart';
import 'package:tickora/features/portfolio/presentation/bloc/virtual_funds_state.dart';
import 'package:tickora/features/portfolio/presentation/widgets/confirmation_actions.dart';
import 'package:tickora/features/portfolio/presentation/widgets/order_side_label.dart';
import 'package:tickora/features/portfolio/presentation/widgets/order_time_format.dart';
import 'package:tickora/features/portfolio/presentation/widgets/pnl_text.dart';
import 'package:tickora/features/portfolio/presentation/widgets/split_line.dart';
import 'package:tickora/features/portfolio/presentation/widgets/status_pill.dart';
import 'package:tickora/features/portfolio/presentation/widgets/symbol_label.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';
import 'package:tickora/features/trading/domain/entities/trade_order.dart';

/// What one executed order did: price, shares moved, money moved and the
/// virtual funds now.
class OrderConfirmationDetails extends StatelessWidget {
  const OrderConfirmationDetails({required this.order, super.key});

  final TradeOrder order;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isBuy = order.side == OrderSide.buy;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Text(
          isBuy
              ? PortfolioStrings.boughtHeadline(order.quantity, order.symbol)
              : PortfolioStrings.soldHeadline(order.quantity, order.symbol),
          // Inter, not Fraunces: the headline contains a share count.
          style: textTheme.titleLarge,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          PortfolioStrings.simulatedOrderNote,
          style: textTheme.bodyMedium?.copyWith(
            color: context.tradingTheme.muted,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _DetailsCard(order: order),
        const SizedBox(height: AppSpacing.lg),
        const ConfirmationActions(),
      ],
    );
  }
}

class _DetailsCard extends StatelessWidget {
  const _DetailsCard({required this.order});

  final TradeOrder order;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isBuy = order.side == OrderSide.buy;
    final realizedPnl = order.realizedPnl;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Column(
          children: [
            _CardHeader(order: order),
            Divider(
              color: context.tradingTheme.rowDivider,
              indent: AppSpacing.md,
              endIndent: AppSpacing.md,
            ),
            const SizedBox(height: AppSpacing.xxs),
            _DetailLine.text(
              label: PortfolioStrings.quantity,
              value: PortfolioStrings.shareCount(order.quantity),
            ),
            _DetailLine.text(
              label: PortfolioStrings.executionPrice,
              value: MoneyFormat.rupees(order.price),
            ),
            _DetailLine.text(
              label: PortfolioStrings.orderValue,
              value: MoneyFormat.rupees(order.value),
            ),
            _DetailLine.text(
              label: isBuy
                  ? PortfolioStrings.amountDebited
                  : PortfolioStrings.amountCredited,
              value: MoneyFormat.rupees(order.value),
            ),
            _DetailLine.text(
              label: isBuy
                  ? PortfolioStrings.sharesAdded
                  : PortfolioStrings.sharesRemoved,
              value: PortfolioStrings.signedShares(
                isBuy ? order.quantity : -order.quantity,
              ),
            ),
            if (realizedPnl != null)
              _DetailLine(
                label: PortfolioStrings.realisedPnlLong,
                value: PnlText(pnl: realizedPnl, style: textTheme.titleSmall),
              ),
            _DetailLine.text(
              label: PortfolioStrings.executedAt,
              value: formatOrderTime(order.executedAt),
            ),
            const _DetailLine(
              label: PortfolioStrings.virtualFundsNow,
              value: _FundsNow(),
            ),
          ],
        ),
      ),
    );
  }
}

/// The same symbol, side and status line as an order card in the history.
class _CardHeader extends StatelessWidget {
  const _CardHeader({required this.order});

  final TradeOrder order;

  @override
  Widget build(BuildContext context) {
    final trading = context.tradingTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: SizedBox(
        width: double.infinity,
        child: SplitLine(
          start: SymbolLabel(
            symbol: order.symbol,
            trailing: OrderSideLabel(side: order.side),
          ),
          end: StatusPill(
            label: PortfolioStrings.statusExecuted,
            fill: trading.segmentFill,
            ink: trading.secondaryText,
          ),
        ),
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.label, required this.value});

  _DetailLine.text({required String label, required String value})
    : this(label: label, value: _Value(value));

  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.xs,
    ),
    child: SizedBox(
      width: double.infinity,
      child: SplitLine(
        start: Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: context.tradingTheme.muted),
        ),
        end: value,
      ),
    ),
  );
}

class _Value extends StatelessWidget {
  const _Value(this.text);

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: Theme.of(context).textTheme.titleSmall);
}

class _FundsNow extends StatelessWidget {
  const _FundsNow();

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<VirtualFundsCubit, VirtualFundsState>(
        builder: (context, state) => _Value(switch (state) {
          VirtualFundsLoading() => AppStrings.priceUnavailable,
          VirtualFundsLoaded(:final balance) => MoneyFormat.rupees(balance),
          VirtualFundsFailed() => PortfolioStrings.valueUnavailable,
        }),
      );
}

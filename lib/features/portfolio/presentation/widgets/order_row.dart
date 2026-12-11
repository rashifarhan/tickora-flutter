import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tickora/app/router/app_routes.dart';
import 'package:tickora/core/money/money_format.dart';
import 'package:tickora/core/strings/portfolio_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/app_typography.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/features/orders/domain/entities/order_history_entry.dart';
import 'package:tickora/features/portfolio/presentation/widgets/order_side_label.dart';
import 'package:tickora/features/portfolio/presentation/widgets/order_status_pill.dart';
import 'package:tickora/features/portfolio/presentation/widgets/order_time_format.dart';
import 'package:tickora/features/portfolio/presentation/widgets/pnl_text.dart';
import 'package:tickora/features/portfolio/presentation/widgets/rejection_copy.dart';
import 'package:tickora/features/portfolio/presentation/widgets/split_line.dart';
import 'package:tickora/features/portfolio/presentation/widgets/symbol_label.dart';
import 'package:tickora/features/trading/domain/entities/rejected_order.dart';
import 'package:tickora/features/trading/domain/entities/trade_order.dart';

/// One history entry as a card: symbol with a Buy/Sell pill and the status
/// pill (Executed or Rejected), then the figures and the time (the day is in
/// the heading above). An executed order shows quantity, price, total and
/// realised P&L for sells; a rejected one shows the shares tried and why.
/// Tapping opens its result, which the chevron promises.
class OrderRow extends StatelessWidget {
  const OrderRow({required this.entry, super.key});

  final OrderHistoryEntry entry;

  @override
  Widget build(BuildContext context) {
    final trading = context.tradingTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.confirmationFor(entry.id)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SplitLine(
                start: SymbolLabel(
                  symbol: entry.symbol,
                  trailing: OrderSideLabel(side: entry.side),
                ),
                end: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    OrderStatusPill(executed: entry is ExecutedEntry),
                    Icon(Icons.chevron_right, color: trading.muted),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              switch (entry) {
                ExecutedEntry(:final order) => _OrderFigures(order: order),
                RejectedEntry(:final order) => _RejectedFigures(order: order),
              },
              const SizedBox(height: AppSpacing.xxs),
              Text(
                formatOrderClockTime(entry.at),
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: trading.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrderFigures extends StatelessWidget {
  const _OrderFigures({required this.order});

  final TradeOrder order;

  @override
  Widget build(BuildContext context) {
    final realizedPnl = order.realizedPnl;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.xxs,
          children: [
            _InlineFigure.text(
              label: PortfolioStrings.quantityShort,
              value: PortfolioStrings.shareCount(order.quantity),
            ),
            _InlineFigure.text(
              label: PortfolioStrings.price,
              value: MoneyFormat.rupees(order.price),
            ),
          ],
        ),
        _InlineFigure.text(
          label: PortfolioStrings.total,
          value: MoneyFormat.rupees(order.value),
        ),
        if (realizedPnl != null)
          _InlineFigure(
            label: PortfolioStrings.realisedPnl,
            value: PnlText(pnl: realizedPnl),
          ),
      ],
    );
  }
}

class _RejectedFigures extends StatelessWidget {
  const _RejectedFigures({required this.order});

  final RejectedOrder order;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _InlineFigure.text(
        label: PortfolioStrings.quantityShort,
        value: PortfolioStrings.shareCount(order.quantity),
      ),
      _InlineFigure.text(
        label: PortfolioStrings.reason,
        value: RejectionCopy.short(order.reason),
      ),
    ],
  );
}

/// `Label: value` on one line, wrapping the value under the label when
/// space is short.
class _InlineFigure extends StatelessWidget {
  const _InlineFigure({required this.label, required this.value});

  _InlineFigure.text({required String label, required String value})
    : this(label: label, value: _FigureValue(value));

  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) => Wrap(
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Text(
        PortfolioStrings.inlineLabel(label),
        style: Theme.of(context).textTheme.bodyMedium
            ?.copyWith(color: context.tradingTheme.muted),
      ),
      value,
    ],
  );
}

class _FigureValue extends StatelessWidget {
  const _FigureValue(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium;
    return Text(
      text,
      style: style == null
          ? null
          : AppTypography.withWeight(style, FontWeight.w500),
    );
  }
}

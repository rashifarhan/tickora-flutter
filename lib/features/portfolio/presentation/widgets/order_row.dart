import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tickora/app/router/app_routes.dart';
import 'package:tickora/core/money/money_format.dart';
import 'package:tickora/core/strings/portfolio_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/features/portfolio/presentation/widgets/figure_grid.dart';
import 'package:tickora/features/portfolio/presentation/widgets/labeled_figure.dart';
import 'package:tickora/features/portfolio/presentation/widgets/order_side_label.dart';
import 'package:tickora/features/portfolio/presentation/widgets/order_time_format.dart';
import 'package:tickora/features/portfolio/presentation/widgets/pnl_text.dart';
import 'package:tickora/features/portfolio/presentation/widgets/split_line.dart';
import 'package:tickora/features/portfolio/presentation/widgets/symbol_label.dart';
import 'package:tickora/features/trading/domain/entities/trade_order.dart';

/// One executed order. Tapping opens its confirmation.
class OrderRow extends StatelessWidget {
  const OrderRow({required this.order, super.key});

  final TradeOrder order;

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: () => context.push(AppRoutes.confirmationFor(order.id)),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SplitLine(
                start: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    OrderSideLabel(side: order.side),
                    const SizedBox(width: AppSpacing.xs),
                    Flexible(child: SymbolLabel(symbol: order.symbol)),
                  ],
                ),
                end: Text(
                  formatOrderTime(order.executedAt),
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: context.tradingTheme.muted),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              _OrderFigures(order: order),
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
    return FigureGrid(
      children: [
        LabeledFigure.text(
          label: PortfolioStrings.shares,
          value: '${order.quantity}',
        ),
        LabeledFigure.text(
          label: PortfolioStrings.price,
          value: MoneyFormat.rupees(order.price),
        ),
        LabeledFigure.text(
          label: PortfolioStrings.value,
          value: MoneyFormat.rupees(order.value),
        ),
        if (realizedPnl != null)
          LabeledFigure(
            label: PortfolioStrings.realisedPnl,
            value: PnlText(pnl: realizedPnl),
          ),
      ],
    );
  }
}

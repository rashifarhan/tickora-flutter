import 'package:flutter/material.dart';
import 'package:tickora/core/money/money_format.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/strings/portfolio_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/features/portfolio/domain/entities/holding_valuation.dart';
import 'package:tickora/features/portfolio/presentation/widgets/figure_grid.dart';
import 'package:tickora/features/portfolio/presentation/widgets/labeled_figure.dart';
import 'package:tickora/features/portfolio/presentation/widgets/pnl_text.dart';
import 'package:tickora/features/portfolio/presentation/widgets/split_line.dart';
import 'package:tickora/features/portfolio/presentation/widgets/symbol_label.dart';

/// The figures of one valued holding: symbol and P&L on top, then quantity,
/// average cost, LTP and current value. Pure rendering: rebuilt only when
/// this holding's valuation changes.
class HoldingRowContent extends StatelessWidget {
  const HoldingRowContent({required this.holding, super.key});

  final HoldingValuation holding;

  // Four columns fit a phone at normal text size; 2×2 at 320 dp or large
  // text, then one per line.
  static const double _minColumnEms = 5;

  // A share count needs about half the width of a rupee amount.
  static const List<int> _columnFlex = [1, 2, 2, 2];

  @override
  Widget build(BuildContext context) {
    final ltp = holding.ltp;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SplitLine(
            start: SymbolLabel(symbol: holding.symbol),
            end: PnlText(
              pnl: holding.pnl,
              pnlBps: holding.pnlBps,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Divider(color: context.tradingTheme.rowDivider),
          const SizedBox(height: AppSpacing.xs),
          FigureGrid(
            minColumnEms: _minColumnEms,
            dividers: true,
            flex: _columnFlex,
            children: [
              LabeledFigure.text(
                label: PortfolioStrings.quantityShort,
                value: '${holding.quantity}',
              ),
              LabeledFigure.text(
                label: PortfolioStrings.averageCost,
                value: MoneyFormat.rupees(holding.averageCost),
              ),
              LabeledFigure.text(
                label: PortfolioStrings.ltp,
                value: ltp == null
                    ? AppStrings.priceUnavailable
                    : MoneyFormat.rupees(ltp),
              ),
              LabeledFigure.text(
                label: PortfolioStrings.currentValue,
                value: MoneyFormat.rupees(holding.currentValue),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

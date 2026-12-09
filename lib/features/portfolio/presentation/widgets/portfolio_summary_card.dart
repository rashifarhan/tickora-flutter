import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/core/money/money_format.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/strings/glossary.dart';
import 'package:tickora/core/strings/glossary_entry.dart';
import 'package:tickora/core/strings/portfolio_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/features/portfolio/domain/entities/portfolio_totals.dart';
import 'package:tickora/features/portfolio/presentation/bloc/holdings_cubit.dart';
import 'package:tickora/features/portfolio/presentation/bloc/holdings_state.dart';
import 'package:tickora/features/portfolio/presentation/bloc/virtual_funds_cubit.dart';
import 'package:tickora/features/portfolio/presentation/bloc/virtual_funds_state.dart';
import 'package:tickora/features/portfolio/presentation/widgets/figure_grid.dart';
import 'package:tickora/features/portfolio/presentation/widgets/pnl_text.dart';
import 'package:tickora/features/portfolio/presentation/widgets/split_line.dart';
import 'package:tickora/features/portfolio/presentation/widgets/term_label.dart';

/// Current holdings value as the headline, then invested and unrealised P&L
/// side by side (stacked when narrow), then the virtual funds.
///
/// Each figure selects only what it shows: the totals change with prices,
/// the funds only after an order. The totals come from the same valuation
/// pass as the rows, so they always equal the sum of the rows.
class PortfolioSummaryCard extends StatelessWidget {
  const PortfolioSummaryCard({super.key});

  // Labels carry an ⓘ, so columns need more room than plain figures.
  static const double _minColumnEms = 11;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final valueStyle = textTheme.titleSmall;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const TermLabel(
              label: PortfolioStrings.holdingsValue,
              entry: Glossary.currentValue,
            ),
            _TotalsValue(
              (totals) => _Headline(MoneyFormat.rupees(totals.currentValue)),
            ),
            const SizedBox(height: AppSpacing.sm),
            const Divider(),
            const SizedBox(height: AppSpacing.xs),
            FigureGrid(
              minColumnEms: _minColumnEms,
              dividers: true,
              children: [
                _SummaryFigure(
                  label: PortfolioStrings.invested,
                  entry: Glossary.invested,
                  value: _TotalsValue(
                    (totals) => Text(
                      MoneyFormat.rupees(totals.invested),
                      style: valueStyle,
                    ),
                  ),
                ),
                _SummaryFigure(
                  label: PortfolioStrings.unrealisedPnl,
                  entry: Glossary.unrealisedPnl,
                  value: _TotalsValue(
                    (totals) => PnlText(
                      pnl: totals.pnl,
                      pnlBps: totals.pnlBps,
                      style: valueStyle,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Divider(color: context.tradingTheme.rowDivider),
            const SizedBox(height: AppSpacing.xxs),
            const SplitLine(
              start: TermLabel(
                label: PortfolioStrings.virtualFunds,
                entry: Glossary.availableFunds,
              ),
              end: _FundsValue(),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryFigure extends StatelessWidget {
  const _SummaryFigure({
    required this.label,
    required this.entry,
    required this.value,
  });

  final String label;
  final GlossaryEntry entry;
  final Widget value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      TermLabel(label: label, entry: entry),
      value,
    ],
  );
}

/// The big current-value figure. A single number, so at very large text on
/// a narrow phone it scales down rather than breaking across lines.
class _Headline extends StatelessWidget {
  const _Headline(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: Text(
      text,
      style: Theme.of(context).textTheme.displaySmall,
      maxLines: 1,
      softWrap: false,
    ),
  );
}

class _TotalsValue extends StatelessWidget {
  const _TotalsValue(this.builder);

  final Widget Function(PortfolioTotals totals) builder;

  @override
  Widget build(BuildContext context) =>
      BlocSelector<HoldingsCubit, HoldingsState, PortfolioTotals?>(
        selector: (state) => switch (state) {
          HoldingsLoaded(:final totals) => totals,
          HoldingsLoading() || HoldingsEmpty() || HoldingsFailed() => null,
        },
        builder: (context, totals) => totals == null
            ? const Text(AppStrings.priceUnavailable)
            : builder(totals),
      );
}

class _FundsValue extends StatelessWidget {
  const _FundsValue();

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleSmall;
    return BlocBuilder<VirtualFundsCubit, VirtualFundsState>(
      builder: (context, state) => Text(switch (state) {
        VirtualFundsLoading() => AppStrings.priceUnavailable,
        VirtualFundsLoaded(:final balance) => MoneyFormat.rupees(balance),
        VirtualFundsFailed() => PortfolioStrings.valueUnavailable,
      }, style: style),
    );
  }
}

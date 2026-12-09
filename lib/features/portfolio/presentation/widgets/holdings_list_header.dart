import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/core/strings/glossary.dart';
import 'package:tickora/core/strings/portfolio_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/features/portfolio/domain/entities/holdings_sort.dart';
import 'package:tickora/features/portfolio/presentation/bloc/holdings_cubit.dart';
import 'package:tickora/features/portfolio/presentation/widgets/term_label.dart';

/// "Sort by" chips, and the ⓘ for average cost used in the cards below, so
/// help lives in the header and never inside a card.
class HoldingsListHeader extends StatelessWidget {
  const HoldingsListHeader({required this.sort, super.key});

  final HoldingsSort sort;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            PortfolioStrings.sortBy,
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: context.tradingTheme.muted),
          ),
          for (final option in HoldingsSort.values)
            ChoiceChip(
              label: Text(_labelOf(option)),
              selected: option == sort,
              onSelected: (_) =>
                  context.read<HoldingsCubit>().sortChanged(option),
            ),
        ],
      ),
      const TermLabel(
        label: PortfolioStrings.averageCostTerm,
        entry: Glossary.averageCost,
      ),
    ],
  );

  static String _labelOf(HoldingsSort sort) => switch (sort) {
    HoldingsSort.pnl => PortfolioStrings.sortPnl,
    HoldingsSort.symbol => PortfolioStrings.sortSymbol,
    HoldingsSort.currentValue => PortfolioStrings.sortCurrentValue,
  };
}

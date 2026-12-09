import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/core/strings/glossary.dart';
import 'package:tickora/core/strings/glossary_entry.dart';
import 'package:tickora/core/strings/portfolio_strings.dart';
import 'package:tickora/core/theme/app_radii.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/core/widgets/info_button.dart';
import 'package:tickora/features/portfolio/domain/entities/holdings_sort.dart';
import 'package:tickora/features/portfolio/presentation/bloc/holdings_cubit.dart';

/// Sort choices and the ⓘ for the terms used in the rows below, so help
/// lives in the header and never inside a row.
class HoldingsListHeader extends StatelessWidget {
  const HoldingsListHeader({required this.sort, super.key});

  final HoldingsSort sort;

  @override
  Widget build(BuildContext context) {
    final labelStyle = Theme.of(context).textTheme.labelMedium
        ?.copyWith(color: context.tradingTheme.muted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(PortfolioStrings.sortBy, style: labelStyle),
            for (final option in HoldingsSort.values)
              ChoiceChip(
                label: Text(_labelOf(option)),
                selected: option == sort,
                showCheckmark: false,
                shape: const RoundedRectangleBorder(
                  borderRadius: AppRadii.pill,
                ),
                onSelected: (_) =>
                    context.read<HoldingsCubit>().sortChanged(option),
              ),
          ],
        ),
        Wrap(
          spacing: AppSpacing.md,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _Term(
              label: PortfolioStrings.averageCostTerm,
              entry: Glossary.averageCost,
              style: labelStyle,
            ),
            _Term(
              label: PortfolioStrings.unrealisedPnlTerm,
              entry: Glossary.unrealisedPnl,
              style: labelStyle,
            ),
          ],
        ),
      ],
    );
  }

  static String _labelOf(HoldingsSort sort) => switch (sort) {
    HoldingsSort.pnl => PortfolioStrings.sortPnl,
    HoldingsSort.symbol => PortfolioStrings.sortSymbol,
    HoldingsSort.currentValue => PortfolioStrings.sortCurrentValue,
  };
}

class _Term extends StatelessWidget {
  const _Term({required this.label, required this.entry, this.style});

  final String label;
  final GlossaryEntry entry;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Flexible(child: Text(label, style: style)),
      InfoButton(entry: entry),
    ],
  );
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/core/strings/portfolio_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/features/portfolio/domain/entities/order_filter.dart';
import 'package:tickora/features/portfolio/presentation/bloc/orders_cubit.dart';

/// All / Buy / Sell chips; the selected one is filled by the chip theme.
class OrderFilterBar extends StatelessWidget {
  const OrderFilterBar({required this.filter, super.key});

  final OrderFilter filter;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.xs,
    runSpacing: AppSpacing.xs,
    children: [
      for (final option in OrderFilter.values)
        ChoiceChip(
          label: Text(switch (option) {
            OrderFilter.all => PortfolioStrings.filterAll,
            OrderFilter.buy => PortfolioStrings.filterBuy,
            OrderFilter.sell => PortfolioStrings.filterSell,
          }),
          selected: option == filter,
          onSelected: (_) => context.read<OrdersCubit>().filterChanged(option),
        ),
    ],
  );
}

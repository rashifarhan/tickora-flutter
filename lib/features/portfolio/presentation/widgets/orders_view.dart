import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tickora/app/router/app_routes.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/strings/portfolio_strings.dart';
import 'package:tickora/core/theme/app_radii.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/core/widgets/app_empty_state.dart';
import 'package:tickora/core/widgets/app_error_view.dart';
import 'package:tickora/core/widgets/app_loading_view.dart';
import 'package:tickora/features/portfolio/domain/entities/order_filter.dart';
import 'package:tickora/features/portfolio/presentation/bloc/orders_cubit.dart';
import 'package:tickora/features/portfolio/presentation/bloc/orders_state.dart';
import 'package:tickora/features/portfolio/presentation/widgets/card_group_sliver.dart';
import 'package:tickora/features/portfolio/presentation/widgets/order_row.dart';
import 'package:tickora/features/portfolio/presentation/widgets/portfolio_segment.dart';
import 'package:tickora/features/trading/domain/entities/trade_order.dart';

/// The Orders segment: history newest first with an All / Buy / Sell filter.
/// History changes only when an order commits, never on a price tick.
class OrdersView extends StatelessWidget {
  const OrdersView({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<OrdersCubit, OrdersState>(
    builder: (context, state) => switch (state) {
      OrdersLoading() => const AppLoadingView(),
      OrdersEmpty() => AppEmptyState(
        icon: Icons.receipt_long_outlined,
        title: PortfolioStrings.ordersEmptyTitle,
        message: PortfolioStrings.ordersEmptyMessage,
        actionLabel: PortfolioStrings.browseMarkets,
        onAction: () => context.go(AppRoutes.markets),
      ),
      OrdersFailed() => AppErrorView(
        title: PortfolioStrings.ordersErrorTitle,
        message: PortfolioStrings.ordersErrorMessage,
        actionLabel: AppStrings.retry,
        onAction: () => context.read<OrdersCubit>().retry(),
      ),
      OrdersLoaded(:final filter, :final orders) => _OrdersList(
        filter: filter,
        orders: orders,
      ),
    },
  );
}

class _OrdersList extends StatelessWidget {
  const _OrdersList({required this.filter, required this.orders});

  final OrderFilter filter;
  final List<TradeOrder> orders;

  @override
  Widget build(BuildContext context) => CustomScrollView(
    key: const PageStorageKey<PortfolioSegment>(PortfolioSegment.orders),
    slivers: [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.xs,
          AppSpacing.md,
          AppSpacing.sm,
        ),
        sliver: SliverToBoxAdapter(child: _FilterBar(filter: filter)),
      ),
      if (orders.isEmpty)
        SliverPadding(
          padding: const EdgeInsets.all(AppSpacing.md),
          sliver: SliverToBoxAdapter(child: _NoMatch(filter: filter)),
        )
      else
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            AppSpacing.lg,
          ),
          sliver: CardGroupSliver(
            itemCount: orders.length,
            itemBuilder: (context, index) =>
                OrderRow(key: ValueKey(orders[index].id), order: orders[index]),
          ),
        ),
    ],
  );
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.filter});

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
          showCheckmark: false,
          shape: const RoundedRectangleBorder(borderRadius: AppRadii.pill),
          onSelected: (_) => context.read<OrdersCubit>().filterChanged(option),
        ),
    ],
  );
}

class _NoMatch extends StatelessWidget {
  const _NoMatch({required this.filter});

  final OrderFilter filter;

  @override
  Widget build(BuildContext context) => Text(
    switch (filter) {
      // "All" never matches nothing: no orders at all is the empty state.
      OrderFilter.all => PortfolioStrings.ordersEmptyTitle,
      OrderFilter.buy => PortfolioStrings.noBuyOrders,
      OrderFilter.sell => PortfolioStrings.noSellOrders,
    },
    style: Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: context.tradingTheme.muted),
    textAlign: TextAlign.center,
  );
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tickora/app/router/app_routes.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/strings/portfolio_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/core/widgets/app_empty_state.dart';
import 'package:tickora/core/widgets/app_error_view.dart';
import 'package:tickora/core/widgets/app_loading_view.dart';
import 'package:tickora/features/portfolio/domain/entities/order_day_group.dart';
import 'package:tickora/features/portfolio/domain/entities/order_filter.dart';
import 'package:tickora/features/portfolio/presentation/bloc/orders_cubit.dart';
import 'package:tickora/features/portfolio/presentation/bloc/orders_state.dart';
import 'package:tickora/features/portfolio/presentation/widgets/info_note.dart';
import 'package:tickora/features/portfolio/presentation/widgets/order_day_header.dart';
import 'package:tickora/features/portfolio/presentation/widgets/order_filter_bar.dart';
import 'package:tickora/features/portfolio/presentation/widgets/order_row.dart';
import 'package:tickora/features/portfolio/presentation/widgets/portfolio_segment.dart';

/// The Orders segment: history grouped by day, newest first, with an
/// All / Buy / Sell filter. History changes only when an order commits,
/// never on a price tick.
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
      OrdersLoaded(:final filter, :final days) => _OrdersList(
        filter: filter,
        days: days,
      ),
    },
  );
}

class _OrdersList extends StatelessWidget {
  const _OrdersList({required this.filter, required this.days});

  final OrderFilter filter;
  final List<OrderDayGroup> days;

  @override
  Widget build(BuildContext context) => CustomScrollView(
    key: const PageStorageKey<PortfolioSegment>(PortfolioSegment.orders),
    slivers: [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.xs,
          AppSpacing.md,
          AppSpacing.lg,
        ),
        sliver: SliverMainAxisGroup(
          slivers: [
            const SliverToBoxAdapter(child: _Intro()),
            SliverPadding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              sliver: SliverToBoxAdapter(child: OrderFilterBar(filter: filter)),
            ),
            if (days.isEmpty)
              SliverPadding(
                padding: const EdgeInsets.only(top: AppSpacing.lg),
                sliver: SliverToBoxAdapter(child: _NoMatch(filter: filter)),
              )
            else
              for (final group in days) _DaySliver(group: group),
            const SliverPadding(
              padding: EdgeInsets.only(top: AppSpacing.lg),
              sliver: SliverToBoxAdapter(
                child: InfoNote(text: PortfolioStrings.ordersFooterNote),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

/// One day's heading and its order cards, built lazily.
class _DaySliver extends StatelessWidget {
  const _DaySliver({required this.group});

  final OrderDayGroup group;

  @override
  Widget build(BuildContext context) => SliverMainAxisGroup(
    slivers: [
      SliverPadding(
        padding: const EdgeInsets.only(
          top: AppSpacing.lg,
          bottom: AppSpacing.xs,
        ),
        sliver: SliverToBoxAdapter(child: OrderDayHeader(group: group)),
      ),
      SliverList.separated(
        itemCount: group.orders.length,
        itemBuilder: (context, index) => OrderRow(
          key: ValueKey(group.orders[index].id),
          entry: group.orders[index],
        ),
        separatorBuilder: (context, index) =>
            const SizedBox(height: AppSpacing.xs),
      ),
    ],
  );
}

class _Intro extends StatelessWidget {
  const _Intro();

  @override
  Widget build(BuildContext context) => Text(
    PortfolioStrings.ordersIntro,
    style: Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: context.tradingTheme.muted),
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

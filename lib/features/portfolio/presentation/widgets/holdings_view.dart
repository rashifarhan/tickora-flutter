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
import 'package:tickora/features/portfolio/domain/entities/holdings_sort.dart';
import 'package:tickora/features/portfolio/presentation/bloc/holdings_cubit.dart';
import 'package:tickora/features/portfolio/presentation/bloc/holdings_state.dart';
import 'package:tickora/features/portfolio/presentation/widgets/holding_row.dart';
import 'package:tickora/features/portfolio/presentation/widgets/holdings_list_header.dart';
import 'package:tickora/features/portfolio/presentation/widgets/portfolio_segment.dart';
import 'package:tickora/features/portfolio/presentation/widgets/portfolio_summary_card.dart';
import 'package:tickora/features/portfolio/presentation/widgets/unrealised_pnl_tip.dart';

/// The Holdings segment. Rebuilds only when the kind of state, the sort or
/// the row order changes; prices reach rows and totals through selectors.
class HoldingsView extends StatelessWidget {
  const HoldingsView({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<HoldingsCubit, HoldingsState>(
        buildWhen: (previous, current) => !current.hasSameLayoutAs(previous),
        builder: (context, state) => switch (state) {
          HoldingsLoading() => const AppLoadingView(),
          HoldingsEmpty() => AppEmptyState(
            icon: Icons.account_balance_wallet_outlined,
            title: PortfolioStrings.holdingsEmptyTitle,
            message: PortfolioStrings.holdingsEmptyMessage,
            actionLabel: PortfolioStrings.browseMarkets,
            onAction: () => context.go(AppRoutes.markets),
          ),
          HoldingsFailed() => AppErrorView(
            title: PortfolioStrings.holdingsErrorTitle,
            message: PortfolioStrings.holdingsErrorMessage,
            actionLabel: AppStrings.retry,
            onAction: () => context.read<HoldingsCubit>().retry(),
          ),
          HoldingsLoaded(:final sort, :final symbols) => _HoldingsList(
            sort: sort,
            symbols: symbols,
          ),
        },
      );
}

class _HoldingsList extends StatelessWidget {
  const _HoldingsList({required this.sort, required this.symbols});

  final HoldingsSort sort;
  final List<String> symbols;

  @override
  Widget build(BuildContext context) => CustomScrollView(
    key: const PageStorageKey<PortfolioSegment>(PortfolioSegment.holdings),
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
            const SliverToBoxAdapter(child: PortfolioSummaryCard()),
            SliverPadding(
              padding: const EdgeInsets.only(
                top: AppSpacing.md,
                bottom: AppSpacing.xs,
              ),
              sliver: SliverToBoxAdapter(child: HoldingsListHeader(sort: sort)),
            ),
            // One card per holding: each has a header and a figure grid, so
            // a gap between cards separates them more clearly than a divider
            // inside one group would.
            SliverList.separated(
              itemCount: symbols.length,
              itemBuilder: (context, index) => HoldingRow(
                key: ValueKey(symbols[index]),
                symbol: symbols[index],
              ),
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppSpacing.xs),
            ),
            const SliverPadding(
              padding: EdgeInsets.only(top: AppSpacing.md),
              sliver: SliverToBoxAdapter(child: UnrealisedPnlTip()),
            ),
            const SliverPadding(
              padding: EdgeInsets.only(top: AppSpacing.md),
              sliver: SliverToBoxAdapter(child: _SimulatedAccountNote()),
            ),
          ],
        ),
      ),
    ],
  );
}

class _SimulatedAccountNote extends StatelessWidget {
  const _SimulatedAccountNote();

  @override
  Widget build(BuildContext context) => Text(
    PortfolioStrings.simulatedAccountNote,
    textAlign: TextAlign.center,
    style: Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: context.tradingTheme.muted),
  );
}

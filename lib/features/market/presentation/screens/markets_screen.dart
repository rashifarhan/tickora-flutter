import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tickora/app/router/app_routes.dart';
import 'package:tickora/core/constants/stock_info.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/strings/market_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/core/widgets/app_empty_state.dart';
import 'package:tickora/core/widgets/app_error_view.dart';
import 'package:tickora/core/widgets/app_loading_view.dart';
import 'package:tickora/core/widgets/titled_screen.dart';
import 'package:tickora/features/market/presentation/bloc/markets_cubit.dart';
import 'package:tickora/features/market/presentation/bloc/markets_state.dart';
import 'package:tickora/features/market/presentation/widgets/feed_diagnostics_sheet.dart';
import 'package:tickora/features/market/presentation/widgets/feed_paused_banner.dart';
import 'package:tickora/features/market/presentation/widgets/market_breadth_text.dart';
import 'package:tickora/features/market/presentation/widgets/market_row.dart';
import 'package:tickora/features/market/presentation/widgets/markets_list_header.dart';

/// Live market overview: every simulated stock with its price and change.
///
/// This screen rebuilds only when the list of stocks changes. Prices update
/// inside each row through its own selector, so one tick repaints one row.
class MarketsScreen extends StatelessWidget {
  const MarketsScreen({super.key});

  @override
  Widget build(BuildContext context) => TitledScreen(
    title: AppStrings.marketsTitle,
    simulatedLabel: AppStrings.simulatedMarket,
    body: BlocBuilder<MarketsCubit, MarketsState>(
      builder: (context, state) => switch (state) {
        MarketsLoading() => const AppLoadingView(),
        MarketsEmpty() => AppEmptyState(
          icon: Icons.show_chart,
          title: MarketStrings.emptyTitle,
          message: MarketStrings.emptyMessage,
          actionLabel: AppStrings.retry,
          onAction: context.read<MarketsCubit>().load,
        ),
        MarketsUnavailable() => AppErrorView(
          title: MarketStrings.errorTitle,
          message: MarketStrings.errorMessage,
          actionLabel: AppStrings.retry,
          onAction: context.read<MarketsCubit>().load,
        ),
        MarketsLoaded(:final stocks) => _MarketsList(stocks: stocks),
      },
    ),
  );
}

class _MarketsList extends StatelessWidget {
  const _MarketsList({required this.stocks});

  final List<StockInfo> stocks;

  @override
  Widget build(BuildContext context) {
    final rowDivider = context.tradingTheme.rowDivider;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        const _Toolbar(),
        const SizedBox(height: AppSpacing.xs),
        FeedPausedBanner(onResume: context.read<MarketsCubit>().feedResumed),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const MarketsListHeader(),
              const Divider(),
              for (final (index, stock) in stocks.indexed) ...[
                if (index > 0)
                  Divider(indent: AppSpacing.md, color: rowDivider),
                MarketRow(
                  key: ValueKey(stock.symbol),
                  stock: stock,
                  onTap: () => context.push(AppRoutes.tradeFor(stock.symbol)),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Toolbar extends StatelessWidget {
  const _Toolbar();

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      const MarketBreadthText(),
      TextButton.icon(
        onPressed: () => FeedDiagnosticsSheet.show(context),
        icon: const Icon(Icons.monitor_heart_outlined),
        label: const Text(MarketStrings.openDiagnostics),
      ),
    ],
  );
}

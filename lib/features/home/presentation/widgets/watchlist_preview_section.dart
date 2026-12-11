import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tickora/app/router/app_routes.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/strings/home_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/features/home/presentation/bloc/watchlist_preview_cubit.dart';
import 'package:tickora/features/home/presentation/bloc/watchlist_preview_state.dart';
import 'package:tickora/features/home/presentation/widgets/feed_paused_note.dart';
import 'package:tickora/features/home/presentation/widgets/home_section.dart';
import 'package:tickora/features/home/presentation/widgets/section_loading.dart';
import 'package:tickora/features/home/presentation/widgets/section_message.dart';
import 'package:tickora/features/home/presentation/widgets/watchlist_preview_row.dart';

/// The first stocks of the active watchlist with live prices, and a way to
/// the full Watchlist tab.
///
/// The builder follows the preview state, which changes only when the list
/// does; ticks reach the price cells inside each row and nothing else.
class WatchlistPreviewSection extends StatelessWidget {
  const WatchlistPreviewSection({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<WatchlistPreviewCubit, WatchlistPreviewState>(
        builder: (context, state) {
          void openWatchlist() => context.go(AppRoutes.watchlist);
          return HomeSection(
            title: HomeStrings.watchlistTitle,
            subtitle: switch (state) {
              WatchlistPreviewReady(:final name) ||
              WatchlistPreviewEmptyList(:final name) => name,
              WatchlistPreviewLoading() ||
              WatchlistPreviewFailed() ||
              WatchlistPreviewNoLists() => null,
            },
            actionLabel: HomeStrings.seeAll,
            actionSemanticLabel: HomeStrings.seeWholeWatchlist,
            onAction: openWatchlist,
            child: switch (state) {
              WatchlistPreviewLoading() => const SectionLoading(),
              WatchlistPreviewFailed() => SectionMessage(
                icon: Icons.error_outline,
                title: HomeStrings.watchlistErrorTitle,
                message: HomeStrings.watchlistErrorMessage,
                actionLabel: AppStrings.retry,
                onAction: () => context.read<WatchlistPreviewCubit>().retry(),
              ),
              WatchlistPreviewNoLists() => SectionMessage(
                icon: Icons.bookmark_border,
                title: HomeStrings.noWatchlistsTitle,
                message: HomeStrings.noWatchlistsMessage,
                actionLabel: HomeStrings.openWatchlists,
                onAction: openWatchlist,
              ),
              WatchlistPreviewEmptyList() => SectionMessage(
                icon: Icons.bookmark_border,
                title: HomeStrings.emptyWatchlistTitle,
                message: HomeStrings.emptyWatchlistMessage,
                actionLabel: HomeStrings.openWatchlists,
                onAction: openWatchlist,
              ),
              WatchlistPreviewReady(:final symbols, :final totalCount) =>
                _PreviewRows(symbols: symbols, totalCount: totalCount),
            },
          );
        },
      );
}

class _PreviewRows extends StatelessWidget {
  const _PreviewRows({required this.symbols, required this.totalCount});

  final List<String> symbols;
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    final trading = context.tradingTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const FeedPausedNote(padding: FeedPausedNote.sectionPadding),
        for (final (index, symbol) in symbols.indexed) ...[
          if (index > 0)
            Divider(
              color: trading.rowDivider,
              indent: AppSpacing.md,
              endIndent: AppSpacing.md,
            ),
          WatchlistPreviewRow(key: ValueKey(symbol), symbol: symbol),
        ],
        if (totalCount > symbols.length)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: Text(
              HomeStrings.showingCount(symbols.length, totalCount),
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: trading.muted),
            ),
          ),
      ],
    );
  }
}

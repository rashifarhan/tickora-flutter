import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/strings/screen_guides.dart';
import 'package:tickora/core/strings/watchlist_strings.dart';
import 'package:tickora/core/widgets/app_empty_state.dart';
import 'package:tickora/core/widgets/app_error_view.dart';
import 'package:tickora/core/widgets/app_loading_view.dart';
import 'package:tickora/core/widgets/titled_screen.dart';
import 'package:tickora/features/watchlist/presentation/bloc/watchlist_bloc.dart';
import 'package:tickora/features/watchlist/presentation/watchlist_failure_copy.dart';
import 'package:tickora/features/watchlist/presentation/widgets/watchlist_actions.dart';
import 'package:tickora/features/watchlist/presentation/widgets/watchlist_content.dart';
import 'package:tickora/features/watchlist/presentation/widgets/watchlist_notice_listener.dart';

/// The Watchlist tab: every list the user made, the active one's stocks with
/// live simulated prices, and the controls to edit them.
class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({super.key});

  /// Notices alone change no content, so they never rebuild the rows.
  static bool _contentChanged(
    WatchlistState previous,
    WatchlistState current,
  ) => switch ((previous, current)) {
    (final WatchlistReady p, final WatchlistReady c) =>
      p.lists != c.lists ||
          p.activeId != c.activeId ||
          p.isEditing != c.isEditing,
    _ => true,
  };

  @override
  Widget build(BuildContext context) => TitledScreen(
    guide: ScreenGuides.watchlist,
    title: AppStrings.watchlistsTitle,
    simulatedLabel: AppStrings.simulatedMarket,
    body: WatchlistNoticeListener(
      child: BlocBuilder<WatchlistBloc, WatchlistState>(
        buildWhen: _contentChanged,
        builder: (context, state) => switch (state) {
          WatchlistLoading() => const AppLoadingView(),
          WatchlistLoadFailed(:final failure) => AppErrorView(
            title: WatchlistStrings.loadFailedTitle,
            message: WatchlistFailureCopy.message(failure),
            actionLabel: AppStrings.retry,
            onAction: () =>
                context.read<WatchlistBloc>().add(const WatchlistStarted()),
          ),
          WatchlistReady(
            active: final active?,
            :final lists,
            :final isEditing,
          ) =>
            WatchlistContent(
              lists: lists,
              active: active,
              isEditing: isEditing,
            ),
          WatchlistReady() => AppEmptyState(
            icon: Icons.bookmark_add_outlined,
            title: WatchlistStrings.noListsTitle,
            message: WatchlistStrings.noListsMessage,
            actionLabel: WatchlistStrings.createFirstList,
            onAction: () => unawaited(WatchlistActions.createList(context)),
          ),
        },
      ),
    ),
  );
}

import 'package:equatable/equatable.dart';
import 'package:tickora/features/watchlist/domain/watchlist_failure.dart';
import 'package:tickora/features/watchlist/presentation/bloc/stock_removal.dart';

/// A one-off message for the screen to show (a snackbar), on top of the
/// lists it is already showing.
sealed class WatchlistNotice extends Equatable {
  const WatchlistNotice();
}

/// A stock was removed; the screen offers Undo.
final class StockRemovedNotice extends WatchlistNotice {
  const StockRemovedNotice(this.removal);

  final StockRemoval removal;

  @override
  List<Object> get props => [removal];
}

/// A change was not saved and the lists show the last saved state.
final class WatchlistActionFailed extends WatchlistNotice {
  const WatchlistActionFailed(this.failure);

  final WatchlistFailure failure;

  @override
  List<Object> get props => [failure];
}

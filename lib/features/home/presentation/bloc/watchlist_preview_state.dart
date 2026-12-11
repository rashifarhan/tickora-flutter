import 'package:equatable/equatable.dart';
import 'package:tickora/core/result/failure.dart';

/// What the active-watchlist preview on Home shows. Holds symbols only:
/// each row reads its own live quote, so ticks never reach this state.
sealed class WatchlistPreviewState extends Equatable {
  const WatchlistPreviewState();
}

final class WatchlistPreviewLoading extends WatchlistPreviewState {
  const WatchlistPreviewLoading();

  @override
  List<Object> get props => const [];
}

final class WatchlistPreviewFailed extends WatchlistPreviewState {
  const WatchlistPreviewFailed(this.failure);

  final Failure failure;

  @override
  List<Object> get props => [failure];
}

/// The user has no watchlists at all.
final class WatchlistPreviewNoLists extends WatchlistPreviewState {
  const WatchlistPreviewNoLists();

  @override
  List<Object> get props => const [];
}

/// The active list exists but holds no stocks.
final class WatchlistPreviewEmptyList extends WatchlistPreviewState {
  const WatchlistPreviewEmptyList({required this.name});

  final String name;

  @override
  List<Object> get props => [name];
}

/// The first few stocks of the active list, in its display order.
final class WatchlistPreviewReady extends WatchlistPreviewState {
  WatchlistPreviewReady({
    required this.name,
    required List<String> symbols,
    required this.totalCount,
  }) : symbols = List.unmodifiable(symbols);

  final String name;
  final List<String> symbols;

  /// How many stocks the whole list holds.
  final int totalCount;

  @override
  List<Object> get props => [name, symbols, totalCount];
}

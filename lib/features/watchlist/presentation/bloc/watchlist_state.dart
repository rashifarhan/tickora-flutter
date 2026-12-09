part of 'watchlist_bloc.dart';

sealed class WatchlistState extends Equatable {
  const WatchlistState();

  @override
  List<Object?> get props => const [];
}

final class WatchlistLoading extends WatchlistState {
  const WatchlistLoading();
}

/// The lists could not be read at all.
final class WatchlistLoadFailed extends WatchlistState {
  const WatchlistLoadFailed(this.failure);

  final WatchlistFailure failure;

  @override
  List<Object?> get props => [failure];
}

/// The lists, possibly none. [activeId] is null only when [lists] is empty.
final class WatchlistReady extends WatchlistState {
  WatchlistReady({
    required List<Watchlist> lists,
    required this.activeId,
    this.notice,
    this.noticeId = 0,
  }) : lists = List.unmodifiable(lists);

  final List<Watchlist> lists;
  final String? activeId;

  /// The latest one-off message. [noticeId] increases with each new one, so
  /// the screen shows every notice exactly once.
  final WatchlistNotice? notice;
  final int noticeId;

  Watchlist? get active => lists.where((l) => l.id == activeId).firstOrNull;

  /// Same notice, new lists and selection.
  WatchlistReady withLists(
    List<Watchlist> lists, {
    required String? activeId,
  }) => WatchlistReady(
    lists: lists,
    activeId: activeId,
    notice: notice,
    noticeId: noticeId,
  );

  WatchlistReady withNotice(WatchlistNotice notice) => WatchlistReady(
    lists: lists,
    activeId: activeId,
    notice: notice,
    noticeId: noticeId + 1,
  );

  @override
  List<Object?> get props => [lists, activeId, notice, noticeId];
}

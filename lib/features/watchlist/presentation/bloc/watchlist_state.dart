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
    this.isEditing = false,
    this.notice,
    this.noticeId = 0,
  }) : lists = List.unmodifiable(lists);

  final List<Watchlist> lists;
  final String? activeId;

  /// Whether the active list shows its remove and reorder controls and the
  /// list's rename and delete actions. Editing belongs to one list: opening
  /// another list ends it.
  final bool isEditing;

  /// The latest one-off message. [noticeId] increases with each new one, so
  /// the screen shows every notice exactly once.
  final WatchlistNotice? notice;
  final int noticeId;

  Watchlist? get active => lists.where((l) => l.id == activeId).firstOrNull;

  /// Same notice, new lists and selection. Editing carries over only while
  /// the same list stays open.
  WatchlistReady withLists(
    List<Watchlist> lists, {
    required String? activeId,
  }) => WatchlistReady(
    lists: lists,
    activeId: activeId,
    isEditing: isEditing && activeId == this.activeId,
    notice: notice,
    noticeId: noticeId,
  );

  WatchlistReady withNotice(WatchlistNotice notice) => WatchlistReady(
    lists: lists,
    activeId: activeId,
    isEditing: isEditing,
    notice: notice,
    noticeId: noticeId + 1,
  );

  WatchlistReady withEditing({required bool isEditing}) => WatchlistReady(
    lists: lists,
    activeId: activeId,
    isEditing: isEditing,
    notice: notice,
    noticeId: noticeId,
  );

  @override
  List<Object?> get props => [lists, activeId, isEditing, notice, noticeId];
}

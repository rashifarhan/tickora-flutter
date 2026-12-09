import 'package:equatable/equatable.dart';

/// Base type for every expected failure in the app.
///
/// Failures carry data, never UI copy; presentation maps them to strings.
/// Features declare their own `sealed` hierarchies on top of this (for
/// example an order failure family) so the UI can switch over them
/// exhaustively.
abstract base class Failure extends Equatable {
  const Failure();

  @override
  List<Object?> get props => const [];
}

/// Reading or writing local storage failed. [cause] is kept for logging only.
final class StorageFailure extends Failure {
  const StorageFailure(this.cause);

  final Object cause;

  @override
  List<Object?> get props => [cause];
}

/// A requested record (symbol, order, watchlist) does not exist.
final class NotFoundFailure extends Failure {
  const NotFoundFailure(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}

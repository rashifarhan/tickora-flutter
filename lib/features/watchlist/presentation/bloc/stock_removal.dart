import 'package:equatable/equatable.dart';

/// A stock just removed from a list, with what is needed to undo it.
final class StockRemoval extends Equatable {
  const StockRemoval({
    required this.watchlistId,
    required this.watchlistName,
    required this.symbol,
    required this.index,
  });

  final String watchlistId;
  final String watchlistName;
  final String symbol;

  /// Where the stock was, so Undo puts it back in the same place.
  final int index;

  @override
  List<Object> get props => [watchlistId, watchlistName, symbol, index];
}

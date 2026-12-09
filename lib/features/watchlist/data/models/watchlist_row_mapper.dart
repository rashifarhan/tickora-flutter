import 'package:tickora/core/database/db_schema.dart';
import 'package:tickora/features/watchlist/domain/entities/watchlist.dart';

/// Maps `watchlist` / `watchlist_item` rows to [Watchlist] entities and back,
/// so no `Map` ever reaches the domain.
abstract final class WatchlistRowMapper {
  /// Column alias for the item symbol in [fromJoinedRows] input.
  static const String itemSymbol = 'item_symbol';

  /// Groups rows of `watchlist LEFT JOIN watchlist_item` (already sorted by
  /// list order, then item position) into watchlists, keeping both orders.
  /// A list with no items arrives as one row with a null [itemSymbol].
  static List<Watchlist> fromJoinedRows(List<Map<String, Object?>> rows) {
    final names = <String, String>{};
    final symbols = <String, List<String>>{};
    for (final row in rows) {
      final id = row[DbSchema.colId]! as String;
      names[id] = row[DbSchema.colName]! as String;
      final bucket = symbols.putIfAbsent(id, () => []);
      final symbol = row[itemSymbol] as String?;
      if (symbol != null) bucket.add(symbol);
    }
    // Map literals keep insertion order, so list order survives grouping.
    return List.unmodifiable([
      for (final MapEntry(key: id, value: name) in names.entries)
        Watchlist(id: id, name: name, symbols: symbols[id] ?? const []),
    ]);
  }

  static Map<String, Object?> toWatchlistRow(
    Watchlist watchlist, {
    required int position,
    required DateTime createdAt,
  }) => {
    DbSchema.colId: watchlist.id,
    DbSchema.colName: watchlist.name,
    DbSchema.colPosition: position,
    DbSchema.colCreatedAt: createdAt.toUtc().millisecondsSinceEpoch,
  };

  static Map<String, Object?> toItemRow(
    String watchlistId,
    String symbol, {
    required int position,
  }) => {
    DbSchema.colWatchlistId: watchlistId,
    DbSchema.colSymbol: symbol,
    DbSchema.colPosition: position,
  };
}

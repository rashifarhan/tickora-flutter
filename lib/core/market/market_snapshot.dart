import 'package:equatable/equatable.dart';
import 'package:tickora/core/market/feed_status.dart';
import 'package:tickora/core/market/quote.dart';

/// An immutable, consistent view of every quote at one moment.
///
/// Anything that combines prices (portfolio totals, P&L sort) must read them
/// from a single snapshot, so totals always equal the sum of their rows.
final class MarketSnapshot extends Equatable {
  MarketSnapshot({
    required Map<String, Quote> quotes,
    required this.version,
    required this.status,
  }) : quotes = Map.unmodifiable(quotes);

  final Map<String, Quote> quotes;

  /// Increases with every published snapshot.
  final int version;

  final FeedStatus status;

  /// Null only for a symbol outside the catalog.
  Quote? quoteOf(String symbol) => quotes[symbol];

  bool get isLive => status == FeedStatus.live;

  // Snapshots are compared by version: comparing every quote on each frame
  // would cost more than the rebuild it avoids.
  @override
  List<Object> get props => [version, status];
}

import 'package:equatable/equatable.dart';
import 'package:tickora/core/market/market_snapshot.dart';
import 'package:tickora/core/market/price_direction.dart';

/// How many stocks are up, down and flat against the previous close, derived
/// from one [MarketSnapshot].
///
/// Equatable, so a widget selecting it from `MarketCubit` rebuilds only when
/// a count changes, not on every tick. Pure Dart, so every screen that shows
/// breadth shares this one computation.
final class MarketBreadth extends Equatable {
  const MarketBreadth({
    required this.advancing,
    required this.declining,
    required this.unchanged,
  });

  factory MarketBreadth.of(MarketSnapshot snapshot) {
    var advancing = 0;
    var declining = 0;
    var unchanged = 0;
    for (final quote in snapshot.quotes.values) {
      switch (quote.direction) {
        case PriceDirection.up:
          advancing++;
        case PriceDirection.down:
          declining++;
        case PriceDirection.unchanged:
          unchanged++;
      }
    }
    return MarketBreadth(
      advancing: advancing,
      declining: declining,
      unchanged: unchanged,
    );
  }

  final int advancing;
  final int declining;
  final int unchanged;

  @override
  List<Object> get props => [advancing, declining, unchanged];
}

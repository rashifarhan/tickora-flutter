import 'package:equatable/equatable.dart';
import 'package:tickora/core/market/price_direction.dart';
import 'package:tickora/core/money/bps.dart';
import 'package:tickora/core/money/money.dart';

/// The latest simulated price of one stock.
///
/// Change figures are derived with integer math, never stored. An untouched
/// symbol keeps the same [Quote] instance between snapshots, so a per-row
/// selector only fires for the symbol that actually ticked.
final class Quote extends Equatable {
  const Quote({
    required this.symbol,
    required this.ltp,
    required this.previousClose,
    required this.previousTick,
    required this.seq,
    required this.updatedAt,
  });

  final String symbol;

  /// Last traded price.
  final Money ltp;

  /// Reference for the session's change and change %.
  final Money previousClose;

  /// The price before the latest tick; drives the up/down flash.
  final Money previousTick;

  /// Increases by one on every tick of this symbol.
  final int seq;

  final DateTime updatedAt;

  Money get change => ltp - previousClose;

  Bps get changeBps => Bps.ratio(change, previousClose);

  /// Session direction, against [previousClose].
  PriceDirection get direction => _directionOf(ltp, previousClose);

  /// Direction of the latest tick, against [previousTick].
  PriceDirection get tickDirection => _directionOf(ltp, previousTick);

  static PriceDirection _directionOf(Money price, Money reference) {
    if (price > reference) return PriceDirection.up;
    if (price < reference) return PriceDirection.down;
    return PriceDirection.unchanged;
  }

  @override
  List<Object> get props => [
    symbol,
    ltp,
    previousClose,
    previousTick,
    seq,
    updatedAt,
  ];
}

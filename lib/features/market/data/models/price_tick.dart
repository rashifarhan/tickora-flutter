import 'package:equatable/equatable.dart';
import 'package:tickora/core/money/money.dart';

/// One simulated trade print: [symbol] traded at [price] at [at].
///
/// Raw feed output. The repository folds ticks into `Quote`s; nothing outside
/// the market data layer sees a tick.
final class PriceTick extends Equatable {
  const PriceTick({
    required this.symbol,
    required this.price,
    required this.at,
  });

  final String symbol;
  final Money price;
  final DateTime at;

  @override
  List<Object> get props => [symbol, price, at];
}

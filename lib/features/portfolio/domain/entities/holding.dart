import 'package:equatable/equatable.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/money/rounding.dart';

/// Shares of one stock currently owned. Prices are not part of a holding;
/// valuation combines it with a market snapshot.
final class Holding extends Equatable {
  const Holding({
    required this.symbol,
    required this.quantity,
    required this.costBasis,
  });

  final String symbol;

  /// Whole shares, always > 0 (a fully sold holding no longer exists).
  final int quantity;

  /// Total paid for the shares still held.
  final Money costBasis;

  /// Display only, rounded; never stored or used for further math.
  Money get averageCost => Money(divideRounded(costBasis.paise, quantity));

  @override
  List<Object> get props => [symbol, quantity, costBasis];
}

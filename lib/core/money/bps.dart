import 'package:equatable/equatable.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/money/rounding.dart';

/// A percentage stored as whole basis points (1% = 100 bps).
///
/// Change % and P&L % are computed with integer math, so `+1.25%` is exactly
/// `Bps(125)` and never a binary-float approximation.
final class Bps extends Equatable implements Comparable<Bps> {
  const Bps(this.value);

  const Bps.zero() : value = 0;

  /// `part / whole` as basis points, rounded by the shared rule.
  ///
  /// A zero [whole] yields 0 bps. This is intentional and display-only: Bps
  /// values label prices and P&L but never feed order or balance math, so
  /// showing 0.00% cannot hide an invalid trade.
  factory Bps.ratio(Money part, Money whole) =>
      Bps(divideRounded(part.paise * 10000, whole.paise));

  final int value;

  bool get isNegative => value < 0;
  bool get isPositive => value > 0;

  @override
  int compareTo(Bps other) => value.compareTo(other.value);

  @override
  List<Object> get props => [value];

  @override
  String toString() => 'Bps($value)';
}

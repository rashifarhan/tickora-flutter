import 'package:equatable/equatable.dart';
import 'package:tickora/core/money/rounding.dart';

/// An amount of Indian rupees stored as whole paise (1 ₹ = 100 paise).
///
/// Every price, value, balance and P&L in the app is a [Money]. Using `int`
/// keeps arithmetic exact: `₹245.75 × 3` is `24575 × 3 = 73725` paise, with
/// no floating-point drift. Only multiplication by a whole quantity and the
/// shared [divideRounded] rule are allowed, so rounding happens in one place.
final class Money extends Equatable implements Comparable<Money> {
  const Money(this.paise);

  const Money.zero() : paise = 0;

  /// Builds an amount from rupees and paise, e.g. `Money.fromRupees(1452, 50)`.
  const Money.fromRupees(int rupees, [int paise = 0])
    : paise = rupees * 100 + paise;

  final int paise;

  bool get isZero => paise == 0;
  bool get isNegative => paise < 0;
  bool get isPositive => paise > 0;

  Money operator +(Money other) => Money(paise + other.paise);
  Money operator -(Money other) => Money(paise - other.paise);
  Money operator -() => Money(-paise);

  bool operator <(Money other) => paise < other.paise;
  bool operator <=(Money other) => paise <= other.paise;
  bool operator >(Money other) => paise > other.paise;
  bool operator >=(Money other) => paise >= other.paise;

  /// The value of [quantity] units at this price.
  Money times(int quantity) => Money(paise * quantity);

  /// This amount scaled by `numerator / denominator`, rounded by the shared
  /// rule. Used for proportional cost allocation on partial sells.
  Money proportion(int numerator, int denominator) =>
      Money(divideRounded(paise * numerator, denominator));

  /// How many whole units priced at [unitPrice] this amount can pay for.
  /// Returns 0 for a non-positive [unitPrice].
  int wholeUnitsAt(Money unitPrice) =>
      unitPrice.paise <= 0 || paise <= 0 ? 0 : paise ~/ unitPrice.paise;

  @override
  int compareTo(Money other) => paise.compareTo(other.paise);

  @override
  List<Object> get props => [paise];

  @override
  String toString() => 'Money($paise paise)';
}

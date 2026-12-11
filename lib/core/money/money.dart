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

  /// The share of this amount that belongs to [part] out of [whole] units,
  /// rounded by the shared rule. Used to move cost basis out of a holding on
  /// a partial sell: `costBasis.proportion(sold, held)`.
  ///
  /// Returns null unless `0 <= part <= whole` and `whole > 0`. Selling from
  /// an empty holding, or more shares than are held, is a bug or an invalid
  /// order, so it must not quietly produce ₹0; the nullable result forces the
  /// caller to handle it.
  Money? proportion(int part, int whole) {
    if (whole <= 0 || part < 0 || part > whole) return null;
    return Money(divideRounded(paise * part, whole));
  }

  /// How many whole units priced at [unitPrice] this amount can pay for.
  ///
  /// A non-positive price or balance yields 0. That is fail-safe: it can only
  /// block a purchase, never allow one.
  int wholeUnitsAt(Money unitPrice) =>
      unitPrice.paise <= 0 || paise <= 0 ? 0 : paise ~/ unitPrice.paise;

  @override
  int compareTo(Money other) => paise.compareTo(other.paise);

  @override
  List<Object> get props => [paise];

  @override
  String toString() => 'Money($paise paise)';
}

import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/result/result.dart';
import 'package:tickora/features/trading/domain/entities/ledger_change.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';
import 'package:tickora/features/trading/domain/order_failure.dart';

/// The ledger's money rules for one market order, as a pure function.
///
/// Integer paise only. A partial sell removes cost basis in proportion to the
/// shares sold, rounded by the shared `divideRounded` rule, so the cost
/// removed over a sequence of sells always adds up to the cost paid.
abstract final class OrderRules {
  /// Validates the order against the current [balance] and holding and
  /// returns the resulting ledger values.
  ///
  /// Errs with [InvalidQuantity] unless `1 <= quantity <= maxQuantity`,
  /// [InsufficientFunds] when a buy costs more than [balance] (an exactly
  /// equal balance is allowed), and [InsufficientShares] when a sell asks for
  /// more than [heldQuantity] (0 when there is no holding).
  static Result<LedgerChange> apply({
    required OrderSide side,
    required int quantity,
    required Money price,
    required Money balance,
    required int heldQuantity,
    required Money heldCostBasis,
    required int maxQuantity,
  }) {
    if (quantity < 1 || quantity > maxQuantity) {
      return Err(InvalidQuantity(max: maxQuantity));
    }
    final value = price.times(quantity);
    return switch (side) {
      OrderSide.buy => _buy(
        value: value,
        quantity: quantity,
        balance: balance,
        heldQuantity: heldQuantity,
        heldCostBasis: heldCostBasis,
      ),
      OrderSide.sell => _sell(
        value: value,
        quantity: quantity,
        balance: balance,
        heldQuantity: heldQuantity,
        heldCostBasis: heldCostBasis,
      ),
    };
  }

  static Result<LedgerChange> _buy({
    required Money value,
    required int quantity,
    required Money balance,
    required int heldQuantity,
    required Money heldCostBasis,
  }) {
    if (value > balance) {
      return Err(InsufficientFunds(required: value, available: balance));
    }
    return Ok(
      LedgerChange(
        value: value,
        balanceAfter: balance - value,
        quantityAfter: heldQuantity + quantity,
        costBasisAfter: heldCostBasis + value,
        realizedPnl: null,
      ),
    );
  }

  static Result<LedgerChange> _sell({
    required Money value,
    required int quantity,
    required Money balance,
    required int heldQuantity,
    required Money heldCostBasis,
  }) {
    final removedCost = heldCostBasis.proportion(quantity, heldQuantity);
    // proportion() is null exactly when more shares are sold than are held
    // (including selling from no holding at all).
    if (removedCost == null) {
      return Err(InsufficientShares(requested: quantity, held: heldQuantity));
    }
    return Ok(
      LedgerChange(
        value: value,
        balanceAfter: balance + value,
        quantityAfter: heldQuantity - quantity,
        costBasisAfter: heldCostBasis - removedCost,
        realizedPnl: value - removedCost,
      ),
    );
  }
}

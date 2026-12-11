import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/result/result.dart';
import 'package:tickora/features/trading/domain/entities/ledger_change.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';
import 'package:tickora/features/trading/domain/order_failure.dart';
import 'package:tickora/features/trading/domain/usecases/order_rules.dart';

void main() {
  Result<LedgerChange> apply({
    required OrderSide side,
    required int quantity,
    Money price = const Money(10000),
    Money balance = const Money(100000),
    int heldQuantity = 0,
    Money heldCostBasis = const Money.zero(),
  }) => OrderRules.apply(
    side: side,
    quantity: quantity,
    price: price,
    balance: balance,
    heldQuantity: heldQuantity,
    heldCostBasis: heldCostBasis,
    maxQuantity: 100,
  );

  test('a buy debits the value and adds it to the cost basis', () {
    final result = apply(
      side: OrderSide.buy,
      quantity: 3,
      price: const Money(24575),
      heldQuantity: 1,
      heldCostBasis: const Money(20000),
    );

    expect(
      (result as Ok<LedgerChange>).value,
      const LedgerChange(
        value: Money(73725),
        balanceAfter: Money(26275),
        quantityAfter: 4,
        costBasisAfter: Money(93725),
        realizedPnl: null,
      ),
    );
  });

  test('a buy costing exactly the balance leaves zero', () {
    final result = apply(side: OrderSide.buy, quantity: 10);

    expect((result as Ok<LedgerChange>).value.balanceAfter, const Money.zero());
  });

  test('blocks a buy that exceeds the balance by 1 paisa', () {
    final result = apply(
      side: OrderSide.buy,
      quantity: 10,
      balance: const Money(99999),
    );

    expect(
      (result as Err<LedgerChange>).failure,
      const InsufficientFunds(required: Money(100000), available: Money(99999)),
    );
  });

  test('rejects quantities outside 1..max', () {
    for (final quantity in [0, -3, 101]) {
      expect(
        (apply(side: OrderSide.buy, quantity: quantity) as Err).failure,
        const InvalidQuantity(max: 100),
      );
    }
  });

  test('a partial sell removes cost in proportion, rounded half up', () {
    final result = apply(
      side: OrderSide.sell,
      quantity: 1,
      price: const Money(9000),
      heldQuantity: 2,
      heldCostBasis: const Money(20001),
    );

    expect(
      (result as Ok<LedgerChange>).value,
      const LedgerChange(
        value: Money(9000),
        balanceAfter: Money(109000),
        quantityAfter: 1,
        costBasisAfter: Money(10000),
        realizedPnl: Money(-1001),
      ),
    );
  });

  test('selling everything removes the whole cost basis', () {
    final result = apply(
      side: OrderSide.sell,
      quantity: 3,
      heldQuantity: 3,
      heldCostBasis: const Money(30001),
    );

    final change = (result as Ok<LedgerChange>).value;
    expect(change.quantityAfter, 0);
    expect(change.costBasisAfter, const Money.zero());
    expect(change.realizedPnl, const Money(-1));
  });

  test('blocks selling more than held, reporting what is held', () {
    final result = apply(
      side: OrderSide.sell,
      quantity: 3,
      heldQuantity: 2,
      heldCostBasis: const Money(20000),
    );

    expect(
      (result as Err<LedgerChange>).failure,
      const InsufficientShares(requested: 3, held: 2),
    );
  });

  test('blocks selling with no holding, reporting held 0', () {
    final result = apply(side: OrderSide.sell, quantity: 1);

    expect(
      (result as Err<LedgerChange>).failure,
      const InsufficientShares(requested: 1, held: 0),
    );
  });
}

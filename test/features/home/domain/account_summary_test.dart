import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/money/bps.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/features/home/domain/entities/account_summary.dart';
import 'package:tickora/features/portfolio/domain/entities/holding.dart';
import 'package:tickora/features/portfolio/domain/usecases/value_portfolio.dart';

import '../../../helpers/fake_market_repository.dart';

void main() {
  const valuePortfolio = ValuePortfolio();

  test('account value is virtual funds plus holdings current value', () {
    final market = FakeMarketRepository()
      ..setPrice('TCS', const Money(400000))
      ..setPrice('INFY', const Money(170000));
    addTearDown(market.dispose);
    final valuation = valuePortfolio([
      const Holding(symbol: 'TCS', quantity: 3, costBasis: Money(1151805)),
      const Holding(symbol: 'INFY', quantity: 2, costBasis: Money(345550)),
    ], market.snapshot);

    final summary = AccountSummary.of(
      virtualFunds: const Money(8502645),
      valuation: valuation,
    );

    // 3 × 400000 + 2 × 170000 = 1540000 paise of holdings.
    expect(summary.holdings.currentValue.paise, 1540000);
    expect(summary.accountValue.paise, 8502645 + 1540000);
    expect(summary.holdings.pnl.paise, 1540000 - 1151805 - 345550);
    expect(summary.hasHoldings, isTrue);
  });

  test('with no holdings the account value equals the virtual funds', () {
    final market = FakeMarketRepository();
    addTearDown(market.dispose);

    final summary = AccountSummary.of(
      virtualFunds: const Money(10000000),
      valuation: valuePortfolio(const [], market.snapshot),
    );

    expect(summary.accountValue.paise, 10000000);
    expect(summary.holdings.pnl.paise, 0);
    expect(summary.holdings.pnlBps, const Bps.zero());
    expect(summary.hasHoldings, isFalse);
  });

  test('a loss lowers the account value below funds plus invested', () {
    final market = FakeMarketRepository()..setPrice('SBIN', const Money(80000));
    addTearDown(market.dispose);
    final valuation = valuePortfolio([
      const Holding(symbol: 'SBIN', quantity: 10, costBasis: Money(815450)),
    ], market.snapshot);

    final summary = AccountSummary.of(
      virtualFunds: const Money(9184550),
      valuation: valuation,
    );

    expect(summary.accountValue.paise, 9184550 + 800000);
    expect(summary.holdings.pnl.paise, -15450);
    expect(summary.holdings.pnlBps.isNegative, isTrue);
  });
}

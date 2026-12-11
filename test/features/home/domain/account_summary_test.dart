import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/constants/trading_constants.dart';
import 'package:tickora/core/money/bps.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/features/home/domain/entities/account_summary.dart';
import 'package:tickora/features/portfolio/domain/entities/holding.dart';
import 'package:tickora/features/portfolio/domain/entities/portfolio_totals.dart';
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
      startingFunds: kStartingWallet,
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
      startingFunds: kStartingWallet,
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
      startingFunds: kStartingWallet,
    );

    expect(summary.accountValue.paise, 9184550 + 800000);
    expect(summary.holdings.pnl.paise, -15450);
    expect(summary.holdings.pnlBps.isNegative, isTrue);
  });

  group('overall change since the starting funds', () {
    /// An account of [funds] cash and holdings worth [holdingsValue].
    AccountSummary accountOf({
      required int funds,
      int holdingsValue = 0,
      Money startingFunds = kStartingWallet,
    }) => AccountSummary(
      virtualFunds: Money(funds),
      holdings: PortfolioTotals(
        invested: Money(holdingsValue),
        currentValue: Money(holdingsValue),
        pnl: const Money.zero(),
        pnlBps: const Bps.zero(),
      ),
      hasHoldings: holdingsValue > 0,
      startingFunds: startingFunds,
    );

    test('is zero for an untouched account', () {
      final summary = accountOf(funds: 10000000);

      expect(summary.overallChange.paise, 0);
      expect(summary.overallChangeBps, const Bps.zero());
    });

    test('is the account value minus the starting funds', () {
      // ₹96,150.30 cash + ₹3,857.55 of shares = ₹1,00,007.85.
      final summary = accountOf(funds: 9615030, holdingsValue: 385755);

      expect(summary.overallChange.paise, 785);
      // 785 / 1,00,00,000 = 0.785 bps, rounded half away from zero.
      expect(summary.overallChangeBps, const Bps(1));
    });

    test('is negative when the account is worth less than it started', () {
      final summary = accountOf(funds: 9000000, holdingsValue: 950000);

      expect(summary.overallChange.paise, -50000);
      expect(summary.overallChangeBps, const Bps(-50));
    });

    test('rounds half a basis point away from zero both ways', () {
      // 500 paise of 1,00,00,000 is exactly 0.5 bps.
      expect(accountOf(funds: 10000500).overallChangeBps, const Bps(1));
      expect(accountOf(funds: 9999500).overallChangeBps, const Bps(-1));
      // Just under half a basis point rounds to zero.
      expect(accountOf(funds: 10000499).overallChangeBps, const Bps.zero());
      expect(accountOf(funds: 9999501).overallChangeBps, const Bps.zero());
    });

    test('counts cash from past sells as well as shares still held', () {
      // Sold at a ₹200 gain; still holding shares ₹50 below cost.
      final summary = accountOf(funds: 6020000, holdingsValue: 3995000);

      expect(summary.overallChange.paise, 15000);
      expect(summary.overallChangeBps, const Bps(15));
    });

    test('shows 0% rather than failing when there were no starting funds', () {
      final summary = accountOf(funds: 5000, startingFunds: const Money.zero());

      expect(summary.overallChange.paise, 5000);
      expect(summary.overallChangeBps, const Bps.zero());
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/constants/trading_constants.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/result/failure.dart';
import 'package:tickora/features/home/domain/entities/account_summary.dart';
import 'package:tickora/features/home/presentation/bloc/account_summary_cubit.dart';
import 'package:tickora/features/home/presentation/bloc/account_summary_state.dart';
import 'package:tickora/features/portfolio/domain/entities/holding.dart';
import 'package:tickora/features/portfolio/domain/usecases/value_portfolio.dart';

import '../../../../helpers/fake_market_repository.dart';
import '../../../portfolio/fakes/fake_holdings_repository.dart';
import '../../../portfolio/fakes/fake_wallet_repository.dart';

const _tcsSeed = 383935;

/// Lets the fake streams deliver everything already added.
Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  late FakeMarketRepository market;
  late FakeHoldingsRepository holdings;
  late FakeWalletRepository wallet;

  setUp(() {
    market = FakeMarketRepository();
    holdings = FakeHoldingsRepository();
    wallet = FakeWalletRepository();
  });

  tearDown(() async {
    await market.dispose();
    await holdings.dispose();
    await wallet.dispose();
  });

  AccountSummaryCubit buildCubit() {
    final cubit = AccountSummaryCubit(
      walletRepository: wallet,
      holdingsRepository: holdings,
      marketRepository: market,
      valuePortfolio: const ValuePortfolio(),
    );
    addTearDown(cubit.close);
    return cubit;
  }

  AccountSummary summaryOf(AccountSummaryCubit cubit) => switch (cubit.state) {
    AccountSummaryReady(:final summary) => summary,
    final other => fail('expected a summary, got $other'),
  };

  test('starts loading, then shows the starting funds', () async {
    final cubit = buildCubit();
    expect(cubit.state, const AccountSummaryLoading());

    await _settle();

    final summary = summaryOf(cubit);
    expect(summary.virtualFunds.paise, 10000000);
    expect(summary.accountValue.paise, 10000000);
    expect(summary.hasHoldings, isFalse);
  });

  test('a tick on a held stock revalues the account', () async {
    holdings.commit([
      const Holding(symbol: 'TCS', quantity: 2, costBasis: Money(767870)),
    ]);
    wallet.commit(const Money(9232130));
    final cubit = buildCubit();
    await _settle();
    expect(summaryOf(cubit).accountValue.paise, 9232130 + 2 * _tcsSeed);

    market.setPrice('TCS', const Money(_tcsSeed + 500));
    await _settle();

    final summary = summaryOf(cubit);
    expect(summary.holdings.currentValue.paise, 2 * (_tcsSeed + 500));
    expect(summary.accountValue.paise, 9232130 + 2 * (_tcsSeed + 500));
    expect(summary.holdings.pnl.paise, 1000);
  });

  test('the overall change is measured from the starting wallet', () async {
    holdings.commit([
      const Holding(symbol: 'TCS', quantity: 2, costBasis: Money(767870)),
    ]);
    wallet.commit(const Money(10000000 - 767870));
    final cubit = buildCubit();
    await _settle();
    expect(summaryOf(cubit).startingFunds, kStartingWallet);
    expect(summaryOf(cubit).overallChange.paise, 2 * _tcsSeed - 767870);

    market.setPrice('TCS', const Money(_tcsSeed - 500));
    await _settle();

    expect(summaryOf(cubit).overallChange.paise, 2 * (_tcsSeed - 500) - 767870);
  });

  test('a tick on a stock not held emits nothing', () async {
    holdings.commit([
      const Holding(symbol: 'TCS', quantity: 1, costBasis: Money(_tcsSeed)),
    ]);
    final cubit = buildCubit();
    await _settle();
    final states = <AccountSummaryState>[];
    final subscription = cubit.stream.listen(states.add);
    addTearDown(subscription.cancel);

    market.setPrice('INFY', const Money(180000));
    await _settle();

    expect(states, isEmpty);
  });

  test('a new holding and the debited funds update the summary', () async {
    final cubit = buildCubit();
    await _settle();

    holdings.commit([
      const Holding(symbol: 'TCS', quantity: 1, costBasis: Money(_tcsSeed)),
    ]);
    wallet.commit(const Money(10000000 - _tcsSeed));
    await _settle();

    final summary = summaryOf(cubit);
    expect(summary.hasHoldings, isTrue);
    expect(summary.virtualFunds.paise, 10000000 - _tcsSeed);
    expect(summary.accountValue.paise, 10000000);
  });

  test('a wallet failure shows an error, and retry recovers', () async {
    wallet.fail(StorageFailure(Exception('locked')));
    final cubit = buildCubit();
    await _settle();
    expect(cubit.state, isA<AccountSummaryFailed>());

    wallet.commit(const Money(5000000));
    cubit.retry();
    expect(cubit.state, const AccountSummaryLoading());
    await _settle();

    expect(summaryOf(cubit).virtualFunds.paise, 5000000);
  });

  test('a holdings failure shows an error, and retry recovers', () async {
    holdings.fail(StorageFailure(Exception('locked')));
    final cubit = buildCubit();
    await _settle();
    expect(cubit.state, isA<AccountSummaryFailed>());

    holdings.commit(const []);
    cubit.retry();
    await _settle();

    expect(summaryOf(cubit).hasHoldings, isFalse);
    expect(holdings.listenCount, 2);
  });

  test('a paused feed marks the summary stale and resume clears it', () async {
    final cubit = buildCubit();
    await _settle();
    expect(cubit.state, isA<AccountSummaryReady>());

    market.pause();
    await _settle();
    expect(
      cubit.state,
      isA<AccountSummaryReady>().having((s) => s.pricesPaused, 'paused', true),
    );

    market.resume();
    await _settle();
    expect(
      cubit.state,
      isA<AccountSummaryReady>().having((s) => s.pricesPaused, 'paused', false),
    );
  });

  test('paused prices keep the last valid valuation', () async {
    holdings.commit([
      const Holding(symbol: 'TCS', quantity: 1, costBasis: Money(_tcsSeed)),
    ]);
    market.setPrice('TCS', const Money(_tcsSeed + 100));
    final cubit = buildCubit();
    await _settle();

    market.pause();
    await _settle();

    expect(summaryOf(cubit).holdings.currentValue.paise, _tcsSeed + 100);
  });
}

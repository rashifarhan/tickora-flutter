import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/result/failure.dart';
import 'package:tickora/features/portfolio/domain/entities/holding.dart';
import 'package:tickora/features/portfolio/domain/entities/holdings_sort.dart';
import 'package:tickora/features/portfolio/domain/usecases/value_portfolio.dart';
import 'package:tickora/features/portfolio/presentation/bloc/holdings_cubit.dart';
import 'package:tickora/features/portfolio/presentation/bloc/holdings_state.dart';

import '../../../../helpers/fake_market_repository.dart';
import '../../fakes/fake_holdings_repository.dart';

// Seed prices from StockCatalog, so a holding bought at seed starts at 0 P&L.
const _infySeed = 172775;
const _tcsSeed = 383935;
const _itcSeed = 45535;

Holding _atSeed(String symbol, int quantity, int seedPaise) => Holding(
  symbol: symbol,
  quantity: quantity,
  costBasis: Money(seedPaise * quantity),
);

/// Lets the fake streams deliver everything already added.
Future<void> _settle() => Future<void>.delayed(Duration.zero);

HoldingsLoaded _loaded(HoldingsCubit cubit) {
  final state = cubit.state;
  expect(state, isA<HoldingsLoaded>());
  return state as HoldingsLoaded;
}

void _expectTotalsEqualSumOfRows(HoldingsLoaded state) {
  final rows = state.valuation.rows;
  expect(
    state.totals.invested.paise,
    rows.fold<int>(0, (sum, row) => sum + row.invested.paise),
  );
  expect(
    state.totals.currentValue.paise,
    rows.fold<int>(0, (sum, row) => sum + row.currentValue.paise),
  );
  expect(
    state.totals.pnl.paise,
    rows.fold<int>(0, (sum, row) => sum + row.pnl.paise),
  );
}

void main() {
  late FakeMarketRepository market;
  late FakeHoldingsRepository holdings;

  setUp(() {
    market = FakeMarketRepository();
    holdings = FakeHoldingsRepository();
  });

  tearDown(() async {
    await market.dispose();
    await holdings.dispose();
  });

  HoldingsCubit buildCubit() {
    final cubit = HoldingsCubit(
      holdingsRepository: holdings,
      marketRepository: market,
      valuePortfolio: const ValuePortfolio(),
    );
    addTearDown(cubit.close);
    return cubit;
  }

  test(
    'starts loading, then values holdings at the current snapshot',
    () async {
      holdings.commit([_atSeed('TCS', 2, _tcsSeed)]);
      market.setPrice('TCS', const Money(_tcsSeed + 100));

      final cubit = buildCubit();
      expect(cubit.state, const HoldingsLoading());
      await _settle();

      final row = _loaded(cubit).rowFor('TCS');
      expect(row?.ltp, const Money(_tcsSeed + 100));
      expect(row?.pnl, const Money(200));
    },
  );

  test('no holdings gives the empty state', () async {
    final cubit = buildCubit();
    await _settle();

    expect(cubit.state, const HoldingsEmpty());
  });

  test(
    'scripted crossover reorders the P&L sort; totals equal rows at every step',
    () async {
      holdings.commit([
        _atSeed('INFY', 1, _infySeed),
        _atSeed('TCS', 1, _tcsSeed),
        _atSeed('ITC', 10, _itcSeed),
      ]);
      final cubit = buildCubit();
      await _settle();
      expect(_loaded(cubit).symbols, ['INFY', 'ITC', 'TCS']);

      // (symbol, new LTP in paise) -> expected order, P&L in rupees desc.
      final script = <(String, int, List<String>)>[
        ('TCS', _tcsSeed - 500, ['INFY', 'ITC', 'TCS']), // TCS −500
        ('INFY', _infySeed - 300, ['ITC', 'INFY', 'TCS']), // INFY −300
        ('ITC', _itcSeed - 60, ['INFY', 'TCS', 'ITC']), // ITC −60 × 10
        ('TCS', _tcsSeed + 50, ['TCS', 'INFY', 'ITC']), // TCS crosses 0
        ('ITC', _itcSeed + 10, ['ITC', 'TCS', 'INFY']), // ITC crosses 0
        ('INFY', _infySeed + 100, ['INFY', 'ITC', 'TCS']), // INFY crosses 0
      ];

      for (final (symbol, ltpPaise, expectedOrder) in script) {
        market.setPrice(symbol, Money(ltpPaise));
        await _settle();

        final state = _loaded(cubit);
        expect(state.symbols, expectedOrder, reason: '$symbol at $ltpPaise');
        _expectTotalsEqualSumOfRows(state);
      }
    },
  );

  test('a buy adds a new row and updates an existing one', () async {
    holdings.commit([_atSeed('TCS', 1, _tcsSeed)]);
    final cubit = buildCubit();
    await _settle();

    holdings.commit([
      _atSeed('INFY', 3, _infySeed),
      _atSeed('TCS', 4, _tcsSeed),
    ]);
    await _settle();

    final state = _loaded(cubit);
    expect(state.symbols, unorderedEquals(['INFY', 'TCS']));
    expect(state.rowFor('INFY')?.quantity, 3);
    expect(state.rowFor('TCS')?.quantity, 4);
    expect(state.rowFor('TCS')?.invested, const Money(_tcsSeed * 4));
  });

  test('selling a holding to zero removes its row', () async {
    holdings.commit([
      _atSeed('INFY', 1, _infySeed),
      _atSeed('TCS', 1, _tcsSeed),
    ]);
    final cubit = buildCubit();
    await _settle();

    holdings.commit([_atSeed('INFY', 1, _infySeed)]);
    await _settle();
    expect(_loaded(cubit).symbols, ['INFY']);
    expect(_loaded(cubit).rowFor('TCS'), isNull);

    holdings.commit(const []);
    await _settle();
    expect(cubit.state, const HoldingsEmpty());
  });

  test('changing the sort reorders the rows', () async {
    holdings.commit([
      _atSeed('TCS', 1, _tcsSeed),
      _atSeed('INFY', 1, _infySeed),
      _atSeed('ITC', 1, _itcSeed),
    ]);
    final cubit = buildCubit();
    await _settle();

    cubit.sortChanged(HoldingsSort.currentValue);
    expect(_loaded(cubit).sort, HoldingsSort.currentValue);
    expect(_loaded(cubit).symbols, ['TCS', 'INFY', 'ITC']);

    cubit.sortChanged(HoldingsSort.symbol);
    expect(_loaded(cubit).symbols, ['INFY', 'ITC', 'TCS']);
  });

  test('a tick on a stock that is not held emits nothing', () async {
    holdings.commit([_atSeed('TCS', 1, _tcsSeed)]);
    final cubit = buildCubit();
    await _settle();
    final emitted = <HoldingsState>[];
    final subscription = cubit.stream.listen(emitted.add);
    addTearDown(subscription.cancel);

    market.setPrice('INFY', const Money(_infySeed + 5));
    await _settle();

    expect(emitted, isEmpty);
  });

  test('a ledger failure shows the error, and retry recovers', () async {
    holdings.fail(const StorageFailure('disk'));
    final cubit = buildCubit();
    await _settle();
    expect(cubit.state, const HoldingsFailed(StorageFailure('disk')));

    holdings.commit([_atSeed('TCS', 1, _tcsSeed)]);
    await cubit.retry();
    await _settle();

    expect(_loaded(cubit).symbols, ['TCS']);
    expect(holdings.listenCount, 2);
  });

  test('ticks while the ledger has failed keep the error state', () async {
    holdings.fail(const StorageFailure('disk'));
    final cubit = buildCubit();
    await _settle();

    market.setPrice('TCS', const Money(_tcsSeed + 5));
    await _settle();

    expect(cubit.state, isA<HoldingsFailed>());
  });

  group('hasSameLayoutAs', () {
    test('ignores price changes but not order or sort changes', () async {
      holdings.commit([
        _atSeed('INFY', 1, _infySeed),
        _atSeed('TCS', 1, _tcsSeed),
      ]);
      final cubit = buildCubit();
      await _settle();
      final before = _loaded(cubit);

      market.setPrice('TCS', const Money(_tcsSeed - 1));
      await _settle();
      final priceOnly = _loaded(cubit);
      expect(priceOnly, isNot(before));
      expect(priceOnly.hasSameLayoutAs(before), isTrue);

      market.setPrice('TCS', const Money(_tcsSeed + 1));
      await _settle();
      expect(_loaded(cubit).hasSameLayoutAs(priceOnly), isFalse);

      final reordered = _loaded(cubit);
      cubit.sortChanged(HoldingsSort.symbol);
      expect(_loaded(cubit).hasSameLayoutAs(reordered), isFalse);
      expect(const HoldingsEmpty().hasSameLayoutAs(before), isFalse);
    });
  });
}

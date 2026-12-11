import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/constants/stock_catalog.dart';
import 'package:tickora/core/constants/stock_info.dart';
import 'package:tickora/core/market/feed_status.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/features/market/presentation/bloc/markets_cubit.dart';
import 'package:tickora/features/market/presentation/bloc/markets_state.dart';

import '../../../../helpers/fake_market_repository.dart';

void main() {
  late FakeMarketRepository market;

  setUp(() => market = FakeMarketRepository());
  tearDown(() => market.dispose());

  test('starts in the loading state', () {
    expect(MarketsCubit(market).state, const MarketsLoading());
  });

  blocTest<MarketsCubit, MarketsState>(
    'lists every catalog stock in catalog order',
    build: () => MarketsCubit(market),
    act: (cubit) => cubit.load(),
    expect: () => [MarketsLoaded(StockCatalog.all)],
  );

  blocTest<MarketsCubit, MarketsState>(
    'is empty when no stocks are listed',
    build: () => MarketsCubit(market, stocks: const []),
    act: (cubit) => cubit.load(),
    expect: () => [const MarketsEmpty()],
  );

  blocTest<MarketsCubit, MarketsState>(
    'is unavailable when a listed stock has no quote',
    build: () => MarketsCubit(
      market,
      stocks: const [
        StockInfo(
          symbol: 'UNKNOWN',
          companyName: 'Unknown',
          seedPrice: Money(5),
        ),
      ],
    ),
    act: (cubit) => cubit.load(),
    expect: () => [const MarketsUnavailable()],
  );

  test('resuming from the list resumes the feed', () {
    market.pause();

    MarketsCubit(market).feedResumed();

    expect(market.snapshot.status, FeedStatus.live);
  });
}

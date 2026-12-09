import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/result/failure.dart';
import 'package:tickora/features/home/presentation/bloc/account_summary_cubit.dart';
import 'package:tickora/features/home/presentation/bloc/account_summary_state.dart';
import 'package:tickora/features/home/presentation/bloc/recent_orders_cubit.dart';
import 'package:tickora/features/home/presentation/bloc/recent_orders_state.dart';
import 'package:tickora/features/home/presentation/bloc/watchlist_preview_cubit.dart';
import 'package:tickora/features/home/presentation/bloc/watchlist_preview_state.dart';
import 'package:tickora/features/portfolio/domain/usecases/value_portfolio.dart';
import 'package:tickora/features/watchlist/domain/entities/watchlist.dart';

import '../../../../helpers/fake_market_repository.dart';
import '../../../portfolio/fakes/fake_holdings_repository.dart';
import '../../../portfolio/fakes/fake_order_history_repository.dart';
import '../../../portfolio/fakes/fake_wallet_repository.dart';
import '../../../portfolio/fakes/order_builder.dart';
import '../../../watchlist/helpers/fake_active_watchlist_store.dart';
import '../../../watchlist/helpers/fake_watchlist_repository.dart';

/// Lets the fake streams deliver everything already added.
Future<void> _settle() => Future<void>.delayed(Duration.zero);

/// Each Home section follows its own source, so one failing source never
/// blanks the others, and a retry touches only its own section.
void main() {
  late FakeMarketRepository market;
  late FakeHoldingsRepository holdings;
  late FakeWalletRepository wallet;
  late FakeOrderHistoryRepository history;
  late FakeWatchlistRepository watchlists;
  late AccountSummaryCubit summary;
  late WatchlistPreviewCubit preview;
  late RecentOrdersCubit recent;

  setUp(() async {
    market = FakeMarketRepository();
    holdings = FakeHoldingsRepository();
    wallet = FakeWalletRepository();
    history = FakeOrderHistoryRepository([buildOrder(id: 'o1')]);
    watchlists = FakeWatchlistRepository([
      Watchlist(id: 'w', name: 'Core', symbols: const ['TCS']),
    ]);
    summary = AccountSummaryCubit(
      walletRepository: wallet,
      holdingsRepository: holdings,
      marketRepository: market,
      valuePortfolio: const ValuePortfolio(),
    );
    preview = WatchlistPreviewCubit(
      repository: watchlists,
      activeStore: FakeActiveWatchlistStore(),
    );
    recent = RecentOrdersCubit(history);
    await _settle();
  });

  tearDown(() async {
    await summary.close();
    await preview.close();
    await recent.close();
    await market.dispose();
    await holdings.dispose();
    await wallet.dispose();
    await history.dispose();
    await watchlists.dispose();
  });

  test('a ledger failure in the summary leaves the other sections', () async {
    holdings.fail(StorageFailure(Exception('locked')));
    await _settle();

    expect(summary.state, isA<AccountSummaryFailed>());
    expect(preview.state, isA<WatchlistPreviewReady>());
    expect(recent.state, isA<RecentOrdersReady>());
  });

  test('an order history failure leaves the summary live', () async {
    history.fail(StorageFailure(Exception('locked')));
    await _settle();

    expect(recent.state, isA<RecentOrdersFailed>());
    expect(summary.state, isA<AccountSummaryReady>());
    expect(preview.state, isA<WatchlistPreviewReady>());
  });

  test('retrying one section re-subscribes only that section', () async {
    holdings.fail(StorageFailure(Exception('locked')));
    await _settle();
    holdings.commit(const []);
    final listensBefore = holdings.listenCount;

    await summary.retry();
    await _settle();

    expect(summary.state, isA<AccountSummaryReady>());
    expect(holdings.listenCount, listensBefore + 1);
    expect(recent.state, isA<RecentOrdersReady>());
    expect(preview.state, isA<WatchlistPreviewReady>());
  });
}

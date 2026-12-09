import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/constants/stock_catalog.dart';
import 'package:tickora/features/home/presentation/bloc/watchlist_preview_cubit.dart';
import 'package:tickora/features/home/presentation/bloc/watchlist_preview_state.dart';
import 'package:tickora/features/watchlist/domain/entities/watchlist.dart';
import 'package:tickora/features/watchlist/domain/watchlist_failure.dart';

import '../../../watchlist/helpers/fake_active_watchlist_store.dart';
import '../../../watchlist/helpers/fake_watchlist_repository.dart';

/// Lets the fake streams and store deliver.
Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  final allSymbols = [for (final stock in StockCatalog.all) stock.symbol];
  final everything = Watchlist(id: 'all', name: 'All', symbols: allSymbols);
  final banks = Watchlist(
    id: 'banks',
    name: 'Banks',
    symbols: const ['HDFCBANK', 'SBIN'],
  );
  final empty = Watchlist(id: 'empty', name: 'Later', symbols: const []);

  late FakeWatchlistRepository repository;
  late FakeActiveWatchlistStore store;

  WatchlistPreviewCubit buildCubit({
    List<Watchlist> lists = const [],
    String? activeId,
  }) {
    repository = FakeWatchlistRepository(lists);
    store = FakeActiveWatchlistStore(activeId);
    final cubit = WatchlistPreviewCubit(
      repository: repository,
      activeStore: store,
    );
    addTearDown(() async {
      await cubit.close();
      await repository.dispose();
    });
    return cubit;
  }

  test('previews the first five stocks of the active list', () async {
    final cubit = buildCubit(lists: [banks, everything], activeId: 'all');
    expect(cubit.state, const WatchlistPreviewLoading());

    await _settle();

    expect(
      cubit.state,
      WatchlistPreviewReady(
        name: 'All',
        symbols: allSymbols.take(5).toList(),
        totalCount: 10,
      ),
    );
  });

  test('falls back to the first list when the stored one is gone', () async {
    final cubit = buildCubit(lists: [banks, everything], activeId: 'deleted');
    await _settle();

    expect(
      cubit.state,
      WatchlistPreviewReady(
        name: 'Banks',
        symbols: const ['HDFCBANK', 'SBIN'],
        totalCount: 2,
      ),
    );
  });

  test('no lists at all is its own empty state', () async {
    final cubit = buildCubit();
    await _settle();

    expect(cubit.state, const WatchlistPreviewNoLists());
  });

  test('an active list without stocks is an empty list', () async {
    final cubit = buildCubit(lists: [empty, banks], activeId: 'empty');
    await _settle();

    expect(cubit.state, const WatchlistPreviewEmptyList(name: 'Later'));
  });

  test('follows edits to the active list', () async {
    final cubit = buildCubit(lists: [banks], activeId: 'banks');
    await _settle();

    await repository.addSymbols('banks', ['ICICIBANK']);
    await _settle();

    expect(
      cubit.state,
      WatchlistPreviewReady(
        name: 'Banks',
        symbols: const ['HDFCBANK', 'SBIN', 'ICICIBANK'],
        totalCount: 3,
      ),
    );
  });

  test('picks up a new active list when refreshed', () async {
    final cubit = buildCubit(lists: [banks, everything], activeId: 'banks');
    await _settle();

    await store.writeActiveId('all');
    await cubit.refreshActiveList();

    expect(
      cubit.state,
      isA<WatchlistPreviewReady>().having((s) => s.name, 'name', 'All'),
    );
  });

  test('a read failure shows an error, and retry recovers', () async {
    repository = FakeWatchlistRepository([banks]);
    store = FakeActiveWatchlistStore();
    repository.readFailure = WatchlistStorageFailure(Exception('locked'));
    final cubit = WatchlistPreviewCubit(
      repository: repository,
      activeStore: store,
    );
    addTearDown(() async {
      await cubit.close();
      await repository.dispose();
    });
    await _settle();
    expect(cubit.state, isA<WatchlistPreviewFailed>());

    repository.readFailure = null;
    await cubit.retry();
    expect(cubit.state, const WatchlistPreviewLoading());
    await _settle();

    expect(cubit.state, isA<WatchlistPreviewReady>());
  });
}

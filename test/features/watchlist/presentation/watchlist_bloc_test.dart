import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/features/watchlist/domain/entities/watchlist.dart';
import 'package:tickora/features/watchlist/domain/watchlist_failure.dart';
import 'package:tickora/features/watchlist/presentation/bloc/stock_removal.dart';
import 'package:tickora/features/watchlist/presentation/bloc/watchlist_bloc.dart';
import 'package:tickora/features/watchlist/presentation/bloc/watchlist_notice.dart';

import '../helpers/fake_active_watchlist_store.dart';
import '../helpers/fake_watchlist_repository.dart';

void main() {
  final core = Watchlist(
    id: 'core',
    name: 'Core',
    symbols: const ['RELIANCE', 'TCS', 'INFY'],
  );
  final banks = Watchlist(
    id: 'banks',
    name: 'Banks',
    symbols: const ['SBIN', 'HDFCBANK'],
  );
  final tech = Watchlist(id: 'tech', name: 'Tech', symbols: const ['TCS']);
  const storageFailure = WatchlistStorageFailure('disk full');

  late FakeWatchlistRepository repository;
  late FakeActiveWatchlistStore store;

  setUp(() {
    repository = FakeWatchlistRepository([core, banks, tech]);
    store = FakeActiveWatchlistStore();
  });

  tearDown(() => repository.dispose());

  WatchlistBloc build() =>
      WatchlistBloc(repository: repository, activeStore: store);

  /// Starts the bloc and waits for the first lists, so each test's
  /// expectations begin after the initial ready state.
  Future<void> start(WatchlistBloc bloc) async {
    bloc.add(const WatchlistStarted());
    await pumpEventQueue();
  }

  WatchlistReady ready(
    List<Watchlist> lists, {
    String? activeId,
    bool isEditing = false,
    WatchlistNotice? notice,
    int noticeId = 0,
  }) => WatchlistReady(
    lists: lists,
    activeId: activeId,
    isEditing: isEditing,
    notice: notice,
    noticeId: noticeId,
  );

  group('load', () {
    blocTest<WatchlistBloc, WatchlistState>(
      'shows every list and opens the first one',
      build: build,
      act: (bloc) => bloc.add(const WatchlistStarted()),
      expect: () => [
        ready([core, banks, tech], activeId: 'core'),
      ],
    );

    blocTest<WatchlistBloc, WatchlistState>(
      'reopens the list that was active in the last session',
      setUp: () => store.activeId = 'banks',
      build: build,
      act: (bloc) => bloc.add(const WatchlistStarted()),
      expect: () => [
        ready([core, banks, tech], activeId: 'banks'),
      ],
    );

    blocTest<WatchlistBloc, WatchlistState>(
      'falls back to the first list when the saved one is gone',
      setUp: () => store.activeId = 'deleted',
      build: build,
      act: (bloc) => bloc.add(const WatchlistStarted()),
      expect: () => [
        ready([core, banks, tech], activeId: 'core'),
      ],
    );

    blocTest<WatchlistBloc, WatchlistState>(
      'reports a list read failure as a load failure',
      setUp: () => repository.readFailure = storageFailure,
      build: build,
      act: (bloc) => bloc.add(const WatchlistStarted()),
      expect: () => [const WatchlistLoadFailed(storageFailure)],
    );

    blocTest<WatchlistBloc, WatchlistState>(
      'retrying after a load failure shows the lists',
      setUp: () => repository.readFailure = storageFailure,
      build: build,
      act: (bloc) async {
        await start(bloc);
        repository.readFailure = null;
        bloc.add(const WatchlistStarted());
      },
      expect: () => [
        const WatchlistLoadFailed(storageFailure),
        const WatchlistLoading(),
        ready([core, banks, tech], activeId: 'core'),
      ],
    );

    blocTest<WatchlistBloc, WatchlistState>(
      'shows an empty ready state when there are no lists',
      setUp: () => repository = FakeWatchlistRepository(),
      build: build,
      act: (bloc) => bloc.add(const WatchlistStarted()),
      expect: () => [ready(const [])],
    );
  });

  blocTest<WatchlistBloc, WatchlistState>(
    'selecting a list makes it active and remembers it',
    build: build,
    act: (bloc) async {
      await start(bloc);
      bloc.add(const WatchlistSelected('tech'));
    },
    skip: 1,
    expect: () => [
      ready([core, banks, tech], activeId: 'tech'),
    ],
    verify: (_) => expect(store.activeId, 'tech'),
  );

  group('create', () {
    blocTest<WatchlistBloc, WatchlistState>(
      'adds the list, opens it and remembers it',
      build: build,
      act: (bloc) async {
        await start(bloc);
        bloc.add(const WatchlistCreated('  Energy '));
      },
      skip: 1,
      expect: () => [
        ready([
          core,
          banks,
          tech,
          Watchlist(id: 'new-0', name: 'Energy', symbols: const []),
        ], activeId: 'new-0'),
      ],
      verify: (_) => expect(store.activeId, 'new-0'),
    );

    blocTest<WatchlistBloc, WatchlistState>(
      'reports a duplicate name and changes nothing',
      build: build,
      act: (bloc) async {
        await start(bloc);
        bloc.add(const WatchlistCreated('BANKS'));
      },
      skip: 1,
      expect: () => [
        ready(
          [core, banks, tech],
          activeId: 'core',
          notice: const WatchlistActionFailed(WatchlistNameTaken('BANKS')),
          noticeId: 1,
        ),
      ],
    );
  });

  blocTest<WatchlistBloc, WatchlistState>(
    'renaming shows the new name',
    build: build,
    act: (bloc) async {
      await start(bloc);
      bloc.add(const WatchlistRenamed('tech', 'Technology'));
    },
    skip: 1,
    expect: () => [
      ready([core, banks, tech.copyWith(name: 'Technology')], activeId: 'core'),
    ],
  );

  group('delete', () {
    blocTest<WatchlistBloc, WatchlistState>(
      'deleting the active list opens the next one',
      build: build,
      act: (bloc) async {
        await start(bloc);
        bloc.add(const WatchlistDeleted('core'));
      },
      skip: 1,
      expect: () => [
        ready([banks, tech], activeId: 'banks'),
      ],
      verify: (_) => expect(store.activeId, 'banks'),
    );

    blocTest<WatchlistBloc, WatchlistState>(
      'deleting the active last list opens the previous one',
      setUp: () => store.activeId = 'tech',
      build: build,
      act: (bloc) async {
        await start(bloc);
        bloc.add(const WatchlistDeleted('tech'));
      },
      skip: 1,
      expect: () => [
        ready([core, banks], activeId: 'banks'),
      ],
    );

    blocTest<WatchlistBloc, WatchlistState>(
      'deleting the only list leaves no active list',
      setUp: () => repository = FakeWatchlistRepository([core]),
      build: build,
      act: (bloc) async {
        await start(bloc);
        bloc.add(const WatchlistDeleted('core'));
      },
      skip: 1,
      expect: () => [ready(const [])],
    );
  });

  blocTest<WatchlistBloc, WatchlistState>(
    'adding stocks appends them to the list',
    build: build,
    act: (bloc) async {
      await start(bloc);
      bloc.add(const WatchlistStocksAdded('tech', ['INFY', 'LT']));
    },
    skip: 1,
    expect: () => [
      ready([
        core,
        banks,
        tech.copyWith(symbols: ['TCS', 'INFY', 'LT']),
      ], activeId: 'core'),
    ],
  );

  group('remove and undo', () {
    const removal = StockRemoval(
      watchlistId: 'core',
      watchlistName: 'Core',
      symbol: 'TCS',
      index: 1,
    );
    final withoutTcs = core.copyWith(symbols: ['RELIANCE', 'INFY']);

    blocTest<WatchlistBloc, WatchlistState>(
      'removes the row at once and offers undo',
      build: build,
      act: (bloc) async {
        await start(bloc);
        bloc.add(const WatchlistStockRemoved('core', 'TCS'));
      },
      skip: 1,
      expect: () => [
        ready(
          [withoutTcs, banks, tech],
          activeId: 'core',
          notice: const StockRemovedNotice(removal),
          noticeId: 1,
        ),
      ],
      verify: (_) => expect(repository.lists.first, withoutTcs),
    );

    blocTest<WatchlistBloc, WatchlistState>(
      'undo puts the stock back where it was',
      build: build,
      act: (bloc) async {
        await start(bloc);
        bloc
          ..add(const WatchlistStockRemoved('core', 'TCS'))
          ..add(const WatchlistStockRestored(removal));
      },
      skip: 2,
      expect: () => [
        ready(
          [core, banks, tech],
          activeId: 'core',
          notice: const StockRemovedNotice(removal),
          noticeId: 1,
        ),
      ],
      verify: (_) => expect(repository.lists.first, core),
    );

    blocTest<WatchlistBloc, WatchlistState>(
      'a failed removal brings the row back and reports it',
      build: build,
      act: (bloc) async {
        await start(bloc);
        repository.failNextWrite = storageFailure;
        bloc.add(const WatchlistStockRemoved('core', 'TCS'));
      },
      skip: 1,
      expect: () => [
        ready(
          [withoutTcs, banks, tech],
          activeId: 'core',
          notice: const StockRemovedNotice(removal),
          noticeId: 1,
        ),
        ready(
          [core, banks, tech],
          activeId: 'core',
          notice: const StockRemovedNotice(removal),
          noticeId: 1,
        ),
        ready(
          [core, banks, tech],
          activeId: 'core',
          notice: const WatchlistActionFailed(storageFailure),
          noticeId: 2,
        ),
      ],
    );
  });

  group('reorder', () {
    blocTest<WatchlistBloc, WatchlistState>(
      'moving a row down stores the new order',
      build: build,
      act: (bloc) async {
        await start(bloc);
        bloc.add(const WatchlistReordered('core', from: 0, to: 2));
      },
      skip: 1,
      expect: () => [
        ready([
          core.copyWith(symbols: ['TCS', 'INFY', 'RELIANCE']),
          banks,
          tech,
        ], activeId: 'core'),
      ],
      verify: (_) =>
          expect(repository.lists.first.symbols, ['TCS', 'INFY', 'RELIANCE']),
    );

    blocTest<WatchlistBloc, WatchlistState>(
      'moving a row up stores the new order',
      build: build,
      act: (bloc) async {
        await start(bloc);
        bloc.add(const WatchlistReordered('core', from: 2, to: 0));
      },
      skip: 1,
      expect: () => [
        ready([
          core.copyWith(symbols: ['INFY', 'RELIANCE', 'TCS']),
          banks,
          tech,
        ], activeId: 'core'),
      ],
    );

    blocTest<WatchlistBloc, WatchlistState>(
      'a failed reorder restores the previous order and reports it',
      build: build,
      act: (bloc) async {
        await start(bloc);
        repository.failNextWrite = storageFailure;
        bloc.add(const WatchlistReordered('core', from: 2, to: 0));
      },
      skip: 1,
      expect: () => [
        ready([
          core.copyWith(symbols: ['INFY', 'RELIANCE', 'TCS']),
          banks,
          tech,
        ], activeId: 'core'),
        ready([core, banks, tech], activeId: 'core'),
        ready(
          [core, banks, tech],
          activeId: 'core',
          notice: const WatchlistActionFailed(storageFailure),
          noticeId: 1,
        ),
      ],
      verify: (_) => expect(repository.lists.first, core),
    );
  });

  blocTest<WatchlistBloc, WatchlistState>(
    'a read failure after loading keeps the lists and reports it',
    build: build,
    act: (bloc) async {
      await start(bloc);
      repository.readFailure = storageFailure;
      bloc.add(const WatchlistStocksAdded('tech', ['LT']));
    },
    skip: 1,
    expect: () => [
      ready(
        [core, banks, tech],
        activeId: 'core',
        notice: const WatchlistActionFailed(storageFailure),
        noticeId: 1,
      ),
    ],
  );

  group('edit mode', () {
    /// Starts the bloc and turns editing on, so expectations begin in edit
    /// mode.
    Future<void> startEditing(WatchlistBloc bloc) async {
      await start(bloc);
      bloc.add(const WatchlistEditModeToggled());
      await pumpEventQueue();
    }

    blocTest<WatchlistBloc, WatchlistState>(
      'starts off and toggles on, then off again',
      build: build,
      act: (bloc) async {
        await start(bloc);
        bloc
          ..add(const WatchlistEditModeToggled())
          ..add(const WatchlistEditModeToggled());
      },
      expect: () => [
        ready([core, banks, tech], activeId: 'core'),
        ready([core, banks, tech], activeId: 'core', isEditing: true),
        ready([core, banks, tech], activeId: 'core'),
      ],
    );

    blocTest<WatchlistBloc, WatchlistState>(
      'opening another list ends editing',
      build: build,
      act: (bloc) async {
        await startEditing(bloc);
        bloc.add(const WatchlistSelected('banks'));
      },
      skip: 2,
      expect: () => [
        ready([core, banks, tech], activeId: 'banks'),
      ],
    );

    blocTest<WatchlistBloc, WatchlistState>(
      'creating a list opens it with editing ended',
      build: build,
      act: (bloc) async {
        await startEditing(bloc);
        bloc.add(const WatchlistCreated('Energy'));
      },
      skip: 2,
      expect: () => [
        ready([
          core,
          banks,
          tech,
          Watchlist(id: 'new-0', name: 'Energy', symbols: const []),
        ], activeId: 'new-0'),
      ],
    );

    blocTest<WatchlistBloc, WatchlistState>(
      'deleting the list being edited ends editing',
      build: build,
      act: (bloc) async {
        await startEditing(bloc);
        bloc.add(const WatchlistDeleted('core'));
      },
      skip: 2,
      expect: () => [
        ready([banks, tech], activeId: 'banks'),
      ],
    );

    blocTest<WatchlistBloc, WatchlistState>(
      'removing, reordering and renaming keep editing on',
      build: build,
      act: (bloc) async {
        await startEditing(bloc);
        bloc
          ..add(const WatchlistStockRemoved('core', 'TCS'))
          ..add(const WatchlistReordered('core', from: 1, to: 0))
          ..add(const WatchlistRenamed('core', 'Main'));
        await pumpEventQueue();
      },
      skip: 2,
      verify: (bloc) {
        final state = bloc.state as WatchlistReady;
        expect(state.isEditing, isTrue);
        expect(state.active?.name, 'Main');
        expect(state.active?.symbols, ['INFY', 'RELIANCE']);
      },
    );

    blocTest<WatchlistBloc, WatchlistState>(
      'does nothing when there is no list to edit',
      setUp: () => repository = FakeWatchlistRepository(),
      build: build,
      act: (bloc) async {
        await start(bloc);
        bloc.add(const WatchlistEditModeToggled());
      },
      skip: 1,
      expect: () => <WatchlistState>[],
    );

    blocTest<WatchlistBloc, WatchlistState>(
      'does nothing while the lists are loading',
      build: build,
      act: (bloc) => bloc.add(const WatchlistEditModeToggled()),
      expect: () => <WatchlistState>[],
    );
  });
}

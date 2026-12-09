import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tickora/app/app.dart';
import 'package:tickora/app/router/app_pages.dart';
import 'package:tickora/app/router/app_router.dart';
import 'package:tickora/app/router/app_routes.dart';
import 'package:tickora/core/market/market_cubit.dart';
import 'package:tickora/features/watchlist/domain/entities/watchlist.dart';
import 'package:tickora/features/watchlist/presentation/bloc/watchlist_bloc.dart';
import 'package:tickora/features/watchlist/presentation/screens/watchlist_screen.dart';

import '../../../helpers/fake_market_repository.dart';
import 'fake_active_watchlist_store.dart';
import 'fake_watchlist_repository.dart';

/// The real app shell and router with the Watchlist tab open, backed by an
/// in-memory watchlist repository and a hand-driven market feed. Other tabs
/// and the ticket are placeholders.
final class WatchlistTestApp {
  WatchlistTestApp({List<Watchlist> lists = const [], String? activeId})
    : repository = FakeWatchlistRepository(lists),
      store = FakeActiveWatchlistStore(activeId);

  final FakeWatchlistRepository repository;
  final FakeActiveWatchlistStore store;
  final FakeMarketRepository market = FakeMarketRepository();
  late final MarketCubit marketCubit = MarketCubit(market);
  late final GoRouter router;

  Future<void> pump(WidgetTester tester) async {
    const placeholders = AppPages.placeholders();
    router = createAppRouter(
      AppPages(
        home: placeholders.home,
        watchlist: () => BlocProvider(
          create: (_) =>
              WatchlistBloc(repository: repository, activeStore: store)
                ..add(const WatchlistStarted()),
          child: const WatchlistScreen(),
        ),
        markets: placeholders.markets,
        portfolio: placeholders.portfolio,
        trade: placeholders.trade,
        confirmation: placeholders.confirmation,
        settings: placeholders.settings,
      ),
    )..go(AppRoutes.watchlist);
    addTearDown(() async {
      router.dispose();
      await marketCubit.close();
      await market.dispose();
      await repository.dispose();
    });

    await tester.pumpWidget(
      TickoraApp(
        router: router,
        providers: [BlocProvider<MarketCubit>.value(value: marketCubit)],
      ),
    );
    await tester.pumpAndSettle();
  }

  WatchlistBloc bloc(WidgetTester tester) =>
      tester.element(find.byType(WatchlistScreen)).read<WatchlistBloc>();

  /// The location of the top page, including pushed ones.
  String get location => router.state.uri.toString();
}

import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:tickora/app/di/app_provider.dart';
import 'package:tickora/core/clock/clock.dart';
import 'package:tickora/core/market/market_cubit.dart';
import 'package:tickora/core/market/market_repository.dart';
import 'package:tickora/features/market/data/datasources/mock_market_feed.dart';
import 'package:tickora/features/market/data/repositories/market_repository_impl.dart';
import 'package:tickora/features/market/presentation/lifecycle/feed_lifecycle_binding.dart';

/// Registers the market feed and `MarketRepository` (exactly one
/// instance), and the app-scoped `MarketCubit`.
///
/// [feedRandom] drives the feed's random walk. The app leaves it unseeded;
/// end-to-end tests pass a seeded one so the price walk is repeatable.
void registerMarketModule(GetIt locator, {Random? feedRandom}) {
  final clock = locator<Clock>();
  locator
    ..registerSingleton<MarketRepository>(
      MarketRepositoryImpl(
        // The one feed in the process. Unseeded in the app; tests seed it.
        source: MockMarketFeed(random: feedRandom ?? Random(), clock: clock),
        clock: clock,
      ),
      dispose: (repository) => repository.dispose(),
    )
    // Lazy: the lifecycle listener needs the widgets binding, which exists
    // only once the app is about to run (and not in plain DI tests).
    ..registerLazySingleton<FeedLifecycleBinding>(
      () => FeedLifecycleBinding(locator<MarketRepository>()),
      dispose: (binding) => binding.dispose(),
    );
}

/// Blocs this feature provides above the router. Empty if none.
List<AppProvider> marketAppProviders(GetIt locator) => [
  BlocProvider<MarketCubit>(
    lazy: false,
    create: (_) {
      // Attach the pause-in-background hook together with the app-wide
      // price holder, once the widget tree (and its binding) exists.
      locator<FeedLifecycleBinding>();
      return MarketCubit(locator<MarketRepository>());
    },
  ),
];

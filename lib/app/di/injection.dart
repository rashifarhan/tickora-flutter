import 'dart:math';

import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:tickora/app/di/app_provider.dart';
import 'package:tickora/app/di/modules/home_module.dart';
import 'package:tickora/app/di/modules/market_module.dart';
import 'package:tickora/app/di/modules/portfolio_module.dart';
import 'package:tickora/app/di/modules/settings_module.dart';
import 'package:tickora/app/di/modules/trading_module.dart';
import 'package:tickora/app/di/modules/watchlist_module.dart';
import 'package:tickora/app/router/app_router.dart';
import 'package:tickora/app/router/pages/production_pages.dart';
import 'package:tickora/core/clock/clock.dart';
import 'package:tickora/core/database/app_database.dart';

/// The composition root. This is the only place that touches the service
/// locator; everything else receives its dependencies through constructors.
final GetIt _locator = GetIt.instance;

/// Registers app-wide singletons, then each feature's module. Features add
/// their registrations in `modules/<feature>_module.dart`, not here.
///
/// [feedRandom] seeds the market feed; only end-to-end tests pass it.
Future<void> configureDependencies({
  required AppDatabase database,
  required Clock clock,
  Random? feedRandom,
}) async {
  await _locator.reset();
  _locator
    ..registerSingleton<Clock>(clock)
    ..registerSingleton<AppDatabase>(database, dispose: (db) => db.close());

  // Market first: the ledger captures prices from it.
  registerMarketModule(_locator, feedRandom: feedRandom);
  registerTradingModule(_locator);
  registerWatchlistModule(_locator);
  registerPortfolioModule(_locator);
  registerSettingsModule(_locator);
  registerHomeModule(_locator);

  _locator.registerSingleton<GoRouter>(
    createAppRouter(productionPages),
    dispose: (router) => router.dispose(),
  );
}

/// Blocs shared by every route, provided above the router.
List<AppProvider> appScopedProviders() => [
  ...marketAppProviders(_locator),
  ...tradingAppProviders(_locator),
  ...watchlistAppProviders(_locator),
  ...portfolioAppProviders(_locator),
  ...settingsAppProviders(_locator),
  ...homeAppProviders(_locator),
];

/// Forgets every registration without disposing it. Used to roll back a
/// failed startup, which closes what it opened itself.
Future<void> discardDependencies() => _locator.reset(dispose: false);

/// Disposes every registration (database, router) and clears the locator.
Future<void> disposeDependencies() => _locator.reset();

/// Resolves a registered dependency. Only `app/` may call this.
T resolve<T extends Object>() => _locator<T>();

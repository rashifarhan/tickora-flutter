import 'package:get_it/get_it.dart';
import 'package:tickora/app/di/app_provider.dart';
import 'package:tickora/core/clock/clock.dart';
import 'package:tickora/core/database/app_database.dart';
import 'package:tickora/core/market/market_repository.dart';
import 'package:tickora/features/orders/domain/repositories/order_history_repository.dart';
import 'package:tickora/features/portfolio/domain/repositories/holdings_repository.dart';
import 'package:tickora/features/trading/data/repositories/sqlite_ledger.dart';
import 'package:tickora/features/trading/domain/repositories/trading_repository.dart';
import 'package:tickora/features/trading/domain/repositories/wallet_repository.dart';
import 'package:uuid/uuid.dart';

/// Registers the SQLite ledger: `TradingRepository`, `WalletRepository`,
/// `HoldingsRepository` and `OrderHistoryRepository`.
///
/// All four resolve to the same [SqliteLedger], so an order committed through
/// one is seen by the others at once.
void registerTradingModule(GetIt locator) {
  const uuid = Uuid();
  locator
    ..registerLazySingleton<SqliteLedger>(
      () => SqliteLedger(
        database: locator<AppDatabase>(),
        market: locator<MarketRepository>(),
        clock: locator<Clock>(),
        newId: uuid.v4,
      ),
      dispose: (ledger) => ledger.dispose(),
    )
    ..registerLazySingleton<TradingRepository>(locator.call<SqliteLedger>)
    ..registerLazySingleton<WalletRepository>(locator.call<SqliteLedger>)
    ..registerLazySingleton<HoldingsRepository>(locator.call<SqliteLedger>)
    ..registerLazySingleton<OrderHistoryRepository>(locator.call<SqliteLedger>);
}

/// Blocs this feature provides above the router. Empty if none.
List<AppProvider> tradingAppProviders(GetIt locator) => const [];

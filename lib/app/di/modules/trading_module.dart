import 'package:get_it/get_it.dart';
import 'package:tickora/app/di/app_provider.dart';

/// Registers the SQLite ledger: `TradingRepository`, `WalletRepository`,
/// `HoldingsRepository` and `OrderHistoryRepository`.
void registerTradingModule(GetIt locator) {}

/// Blocs this feature provides above the router. Empty if none.
List<AppProvider> tradingAppProviders(GetIt locator) => const [];

import 'package:get_it/get_it.dart';
import 'package:tickora/app/di/app_provider.dart';

/// Registers the market feed and `MarketRepository` (exactly one
/// instance), and the app-scoped `MarketCubit`.
void registerMarketModule(GetIt locator) {}

/// Blocs this feature provides above the router. Empty if none.
List<AppProvider> marketAppProviders(GetIt locator) => const [];

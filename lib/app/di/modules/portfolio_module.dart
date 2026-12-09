import 'package:get_it/get_it.dart';
import 'package:tickora/app/di/app_provider.dart';
import 'package:tickora/features/portfolio/domain/usecases/value_portfolio.dart';

/// Registers portfolio valuation. Holdings and order history are read from
/// the ledger repositories that the trading module registers.
void registerPortfolioModule(GetIt locator) {
  locator.registerLazySingleton<ValuePortfolio>(ValuePortfolio.new);
}

/// Blocs this feature provides above the router. Empty if none.
List<AppProvider> portfolioAppProviders(GetIt locator) => const [];

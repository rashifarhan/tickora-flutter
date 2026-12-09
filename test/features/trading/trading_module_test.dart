import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:tickora/app/di/modules/trading_module.dart';
import 'package:tickora/core/clock/clock.dart';
import 'package:tickora/core/database/app_database.dart';
import 'package:tickora/core/market/market_repository.dart';
import 'package:tickora/features/orders/domain/repositories/order_history_repository.dart';
import 'package:tickora/features/portfolio/domain/repositories/holdings_repository.dart';
import 'package:tickora/features/trading/domain/repositories/trading_repository.dart';
import 'package:tickora/features/trading/domain/repositories/wallet_repository.dart';

import '../../helpers/fake_clock.dart';
import '../../helpers/fake_market_repository.dart';
import '../../helpers/test_database.dart';

void main() {
  test('one ledger instance serves all four ledger interfaces', () async {
    final database = await openTestDatabase();
    final market = FakeMarketRepository();
    final locator = GetIt.asNewInstance()
      ..registerSingleton<Clock>(FakeClock())
      ..registerSingleton<AppDatabase>(database)
      ..registerSingleton<MarketRepository>(market);
    addTearDown(() async {
      await locator.reset();
      await market.dispose();
      await database.close();
    });

    registerTradingModule(locator);

    final trading = locator<TradingRepository>();
    expect(locator<WalletRepository>(), same(trading));
    expect(locator<HoldingsRepository>(), same(trading));
    expect(locator<OrderHistoryRepository>(), same(trading));
  });
}

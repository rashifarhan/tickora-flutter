import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:tickora/app/di/modules/market_module.dart';
import 'package:tickora/core/clock/clock.dart';
import 'package:tickora/core/market/market_repository.dart';
import 'package:tickora/features/market/data/datasources/mock_market_feed.dart';

import '../../helpers/fake_clock.dart';

void main() {
  test('the module registers one repository backed by one feed, and '
      'disposing the locator releases it', () async {
    final locator = GetIt.asNewInstance()
      ..registerSingleton<Clock>(FakeClock());
    registerMarketModule(locator);

    final repository = locator<MarketRepository>();
    expect(locator<MarketRepository>(), same(repository));
    expect(MockMarketFeed.liveInstances, 1);

    await locator.reset();

    expect(MockMarketFeed.liveInstances, 0);
  });
}

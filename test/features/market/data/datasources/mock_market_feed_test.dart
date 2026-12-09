import 'dart:async';
import 'dart:math';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/constants/stock_catalog.dart';
import 'package:tickora/core/constants/stock_info.dart';
import 'package:tickora/core/constants/tick_rate_preset.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/features/market/data/datasources/mock_market_feed.dart';
import 'package:tickora/features/market/data/models/price_tick.dart';

import '../../fake_async_clock.dart';

void main() {
  /// Runs a feed seeded with [seed] for [duration] of fake time and returns
  /// every tick it emitted.
  List<PriceTick> recordTicks({
    required int seed,
    required Duration duration,
    TickRatePreset rate = TickRatePreset.normal,
    List<StockInfo> stocks = StockCatalog.all,
  }) {
    final ticks = <PriceTick>[];
    fakeAsync((async) {
      final feed = MockMarketFeed(
        random: Random(seed),
        clock: FakeAsyncClock(async),
        stocks: stocks,
        initialRate: rate,
      );
      feed.ticks.listen(ticks.add);
      async.elapse(duration);
      unawaited(feed.dispose());
      async.flushMicrotasks();
    });
    return ticks;
  }

  test('the same seed and clock produce the same tick sequence', () {
    final first = recordTicks(seed: 42, duration: const Duration(seconds: 5));
    final second = recordTicks(seed: 42, duration: const Duration(seconds: 5));

    expect(first, isNotEmpty);
    expect(second, first);
  });

  test('a different seed produces a different sequence', () {
    final first = recordTicks(seed: 1, duration: const Duration(seconds: 5));
    final second = recordTicks(seed: 2, duration: const Duration(seconds: 5));

    expect(second, isNot(first));
  });

  test('every price is a positive multiple of 5 paise', () {
    final ticks = recordTicks(
      seed: 7,
      duration: const Duration(seconds: 30),
      rate: TickRatePreset.extreme,
    );

    expect(ticks.length, greaterThan(1000));
    for (final tick in ticks) {
      expect(tick.price.paise % 5, 0, reason: '$tick');
      expect(tick.price.paise, greaterThan(0), reason: '$tick');
    }
  });

  test('a tick moves the price by at most 0.15% of the previous price', () {
    final ticks = recordTicks(
      seed: 11,
      duration: const Duration(seconds: 30),
      rate: TickRatePreset.extreme,
    );
    final last = {for (final s in StockCatalog.all) s.symbol: s.seedPrice};

    for (final tick in ticks) {
      final previous = last[tick.symbol]!.paise;
      final move = (tick.price.paise - previous).abs();
      expect(move * 10000, lessThanOrEqualTo(previous * 15), reason: '$tick');
      last[tick.symbol] = tick.price;
    }
  });

  test('prices stay within 20% of the previous close', () {
    // A cheap stock walks its whole band quickly, so the clamp is exercised.
    const cheap = StockInfo(
      symbol: 'CHEAP',
      companyName: 'Cheap',
      seedPrice: Money(100),
    );
    final ticks = recordTicks(
      seed: 3,
      duration: const Duration(minutes: 5),
      rate: TickRatePreset.extreme,
      stocks: const [cheap],
    );

    final prices = ticks.map((t) => t.price.paise).toSet();
    expect(prices.reduce(min), 80);
    expect(prices.reduce(max), 120);
  });

  test('a stock priced at one tick never reaches zero', () {
    const penny = StockInfo(
      symbol: 'PENNY',
      companyName: 'Penny',
      seedPrice: Money(5),
    );
    final ticks = recordTicks(
      seed: 5,
      duration: const Duration(seconds: 30),
      rate: TickRatePreset.extreme,
      stocks: const [penny],
    );

    expect(ticks, isNotEmpty);
    expect(ticks.every((t) => t.price.paise == 5), isTrue);
  });

  test('stocks tick at jittered times, not in lockstep', () {
    final ticks = recordTicks(seed: 9, duration: const Duration(seconds: 3));
    final times = ticks.map((t) => t.at).toSet();

    expect(times.length, ticks.length);
  });

  test('each preset delivers its configured rate on average', () {
    for (final preset in TickRatePreset.values) {
      final ticks = recordTicks(
        seed: 13,
        duration: const Duration(seconds: 20),
        rate: preset,
      );
      final perSecond = ticks.length / 20;
      final target = preset.ticksPerSecondTotal;

      expect(perSecond, closeTo(target, target * 0.1), reason: '$preset');
    }
  });

  group('one instance', () {
    test('changing the rate keeps the instance, its prices and one timer '
        'per stock', () {
      fakeAsync((async) {
        final feed = MockMarketFeed(
          random: Random(21),
          clock: FakeAsyncClock(async),
        );
        final ticks = <PriceTick>[];
        feed.ticks.listen(ticks.add);
        async.elapse(const Duration(seconds: 3));
        final before = {
          for (final s in StockCatalog.all) s.symbol: feed.priceOf(s.symbol),
        };

        feed.setTickRate(TickRatePreset.extreme);

        expect(MockMarketFeed.liveInstances, 1);
        expect(feed.instanceCount, 1);
        expect(feed.tickRate, TickRatePreset.extreme);
        expect(feed.activeTimerCount, StockCatalog.all.length);
        expect(async.pendingTimers.length, StockCatalog.all.length);
        for (final s in StockCatalog.all) {
          expect(feed.priceOf(s.symbol), before[s.symbol]);
        }

        ticks.clear();
        async.elapse(const Duration(seconds: 10));
        expect(ticks.length / 10, closeTo(100, 10));

        unawaited(feed.dispose());
        async.flushMicrotasks();
      });
    });

    test('pause stops ticks and keeps prices; resume continues from them', () {
      fakeAsync((async) {
        final feed = MockMarketFeed(
          random: Random(4),
          clock: FakeAsyncClock(async),
        );
        final ticks = <PriceTick>[];
        feed.ticks.listen(ticks.add);
        async.elapse(const Duration(seconds: 2));
        final priceAtPause = feed.priceOf('TCS');

        feed.pause();
        final countAtPause = ticks.length;
        async.elapse(const Duration(seconds: 10));

        expect(feed.isPaused, isTrue);
        expect(ticks.length, countAtPause);
        expect(async.pendingTimers, isEmpty);
        expect(feed.priceOf('TCS'), priceAtPause);

        feed.resume();
        async.elapse(const Duration(seconds: 2));
        expect(ticks.length, greaterThan(countAtPause));

        unawaited(feed.dispose());
        async.flushMicrotasks();
      });
    });

    test('dispose cancels every timer and releases the instance', () {
      fakeAsync((async) {
        final feed = MockMarketFeed(
          random: Random(8),
          clock: FakeAsyncClock(async),
        );
        expect(MockMarketFeed.liveInstances, 1);

        unawaited(feed.dispose());
        async.flushMicrotasks();

        expect(async.pendingTimers, isEmpty);
        expect(MockMarketFeed.liveInstances, 0);
      });
    });
  });
}

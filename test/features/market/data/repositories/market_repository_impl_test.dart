import 'dart:async';
import 'dart:math';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/constants/stock_catalog.dart';
import 'package:tickora/core/constants/tick_rate_preset.dart';
import 'package:tickora/core/market/feed_metrics.dart';
import 'package:tickora/core/market/feed_status.dart';
import 'package:tickora/core/market/market_snapshot.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/features/market/data/datasources/mock_market_feed.dart';
import 'package:tickora/features/market/data/repositories/market_repository_impl.dart';

import '../../fake_async_clock.dart';
import '../../scripted_quote_source.dart';

void main() {
  const frame = MarketRepositoryImpl.defaultFrameInterval;

  group('with a scripted source', () {
    late ScriptedQuoteSource source;
    late MarketRepositoryImpl repository;
    late List<MarketSnapshot> published;

    /// Builds the repository inside [async] so its timers are fake.
    void start(FakeAsync async) {
      source = ScriptedQuoteSource();
      repository = MarketRepositoryImpl(
        source: source,
        clock: FakeAsyncClock(async),
      );
      published = [];
      repository.snapshots.listen(published.add);
    }

    void stop(FakeAsync async) {
      unawaited(repository.dispose());
      async.flushMicrotasks();
    }

    test('a quote for every stock exists before any tick', () {
      fakeAsync((async) {
        start(async);
        final snapshot = repository.snapshot;

        expect(snapshot.version, 0);
        expect(snapshot.status, FeedStatus.live);
        expect(snapshot.quotes.length, StockCatalog.all.length);
        for (final stock in StockCatalog.all) {
          final quote = snapshot.quoteOf(stock.symbol);
          expect(quote?.ltp, stock.seedPrice);
          expect(quote?.previousClose, stock.seedPrice);
          expect(quote?.seq, 0);
        }
        stop(async);
      });
    });

    test('many ticks within one frame publish one snapshot with the latest '
        'price', () {
      fakeAsync((async) {
        start(async);
        for (var paise = 383940; paise <= 384440; paise += 5) {
          source.emit('TCS', Money(paise));
        }
        async.elapse(frame ~/ 2);
        expect(published, isEmpty);

        async.elapse(frame);

        expect(published, hasLength(1));
        final quote = published.single.quoteOf('TCS');
        expect(quote?.ltp, const Money(384440));
        expect(quote?.previousTick, const Money(384435));
        expect(quote?.seq, 101);
        expect(repository.snapshot, same(published.single));
        stop(async);
      });
    });

    test('a steady stream of ticks publishes at most once per frame', () {
      fakeAsync((async) {
        start(async);
        // One tick every millisecond for one second.
        var paise = StockCatalog.all.first.seedPrice.paise;
        for (var ms = 0; ms < 1000; ms++) {
          paise += 5;
          source.emit('RELIANCE', Money(paise));
          async.elapse(const Duration(milliseconds: 1));
        }
        async.elapse(frame);

        expect(published.length, lessThanOrEqualTo(1000 ~/ 16 + 1));
        expect(published.last.quoteOf('RELIANCE')?.ltp, Money(paise));
        final versions = published.map((s) => s.version).toList();
        expect(versions, [for (var v = 1; v <= versions.length; v++) v]);
        stop(async);
      });
    });

    test('a trailing emit delivers a tick that arrives after a publish', () {
      fakeAsync((async) {
        start(async);
        source.emit('INFY', const Money(172780));
        async.elapse(frame);
        source.emit('INFY', const Money(172785));

        async.elapse(frame);

        expect(published, hasLength(2));
        expect(published.last.quoteOf('INFY')?.ltp, const Money(172785));
        stop(async);
      });
    });

    test('a symbol that did not tick keeps the identical quote instance', () {
      fakeAsync((async) {
        start(async);
        final before = repository.snapshot;

        source.emit('TCS', const Money(383940));
        async.elapse(frame);

        final after = repository.snapshot;
        expect(identical(after.quoteOf('TCS'), before.quoteOf('TCS')), false);
        for (final stock in StockCatalog.all.where((s) => s.symbol != 'TCS')) {
          expect(
            identical(
              after.quoteOf(stock.symbol),
              before.quoteOf(stock.symbol),
            ),
            isTrue,
            reason: stock.symbol,
          );
        }
        stop(async);
      });
    });

    test('pause publishes the paused status at once and stops ticks', () {
      fakeAsync((async) {
        start(async);
        source.emit('SBIN', const Money(81550));

        repository.pause();
        async.flushMicrotasks();

        expect(source.isPaused, isTrue);
        expect(published, hasLength(1));
        expect(published.single.status, FeedStatus.paused);
        // The tick that was waiting for the frame is not lost.
        expect(published.single.quoteOf('SBIN')?.ltp, const Money(81550));

        source.emit('SBIN', const Money(81555));
        async.elapse(frame * 4);
        expect(repository.snapshot.quoteOf('SBIN')?.ltp, const Money(81550));
        stop(async);
      });
    });

    test('resume publishes the live status and ticks flow again', () {
      fakeAsync((async) {
        start(async);
        repository.pause();
        async.flushMicrotasks();

        repository.resume();
        async.flushMicrotasks();
        expect(source.isPaused, isFalse);
        expect(published.last.status, FeedStatus.live);

        source.emit('SBIN', const Money(81550));
        async.elapse(frame);
        expect(repository.snapshot.quoteOf('SBIN')?.ltp, const Money(81550));
        stop(async);
      });
    });

    test('dispose disposes the source and closes the streams', () {
      fakeAsync((async) {
        start(async);
        var done = false;
        repository.snapshots.listen(null, onDone: () => done = true);
        source.emit('TCS', const Money(383940));

        stop(async);

        expect(source.disposed, isTrue);
        expect(done, isTrue);
        expect(async.pendingTimers, isEmpty);
      });
    });
  });

  group('with the mock feed', () {
    late MockMarketFeed feed;
    late MarketRepositoryImpl repository;

    void start(FakeAsync async) {
      final clock = FakeAsyncClock(async);
      feed = MockMarketFeed(random: Random(17), clock: clock);
      repository = MarketRepositoryImpl(source: feed, clock: clock);
    }

    test('changing the rate keeps one feed instance and no extra timers', () {
      fakeAsync((async) {
        start(async);
        async.elapse(const Duration(seconds: 1));
        final before = repository.snapshot;

        repository.setTickRate(TickRatePreset.stress);

        expect(repository.tickRate, TickRatePreset.stress);
        expect(MockMarketFeed.liveInstances, 1);
        expect(feed.activeTimerCount, StockCatalog.all.length);
        // The flush timer may also be pending; never a second set of feed
        // timers.
        expect(
          async.pendingTimers.length,
          lessThanOrEqualTo(StockCatalog.all.length + 1),
        );
        expect(repository.snapshot, same(before));
        unawaited(repository.dispose());
        async.flushMicrotasks();
      });
    });

    test('metrics publish once a second with configured and measured rate, '
        'instances and subscribers', () {
      fakeAsync((async) {
        start(async);
        repository.setTickRate(TickRatePreset.stress);
        final subscription = repository.snapshots.listen((_) {});
        final metrics = <FeedMetrics>[];
        repository.metrics.listen(metrics.add);

        async.elapse(const Duration(milliseconds: 999));
        expect(metrics, isEmpty);
        async.elapse(const Duration(seconds: 9, milliseconds: 1));

        expect(metrics, hasLength(10));
        for (final m in metrics) {
          expect(m.configuredTicksPerSecond, 50);
          expect(m.feedInstances, 1);
          expect(m.activeSubscribers, 1);
        }
        final measured = metrics.map((m) => m.measuredTicksPerSecond);
        final average = measured.reduce((a, b) => a + b) / metrics.length;
        expect(average, closeTo(50, 5));

        unawaited(subscription.cancel());
        async.elapse(const Duration(seconds: 1));
        expect(metrics.last.activeSubscribers, 0);
        unawaited(repository.dispose());
        async.flushMicrotasks();
      });
    });

    test('metrics report zero measured ticks while paused', () {
      fakeAsync((async) {
        start(async);
        final metrics = <FeedMetrics>[];
        repository
          ..metrics.listen(metrics.add)
          ..pause();

        async.elapse(const Duration(seconds: 2));

        expect(metrics.map((m) => m.measuredTicksPerSecond), [0, 0]);
        unawaited(repository.dispose());
        async.flushMicrotasks();
      });
    });

    test('the metrics timer runs only while someone listens', () {
      fakeAsync((async) {
        start(async);
        repository.pause();
        expect(async.periodicTimerCount, 0);

        final subscription = repository.metrics.listen((_) {});
        expect(async.periodicTimerCount, 1);

        unawaited(subscription.cancel());
        async.flushMicrotasks();
        expect(async.periodicTimerCount, 0);
        unawaited(repository.dispose());
        async.flushMicrotasks();
      });
    });

    test('dispose cancels every timer and releases the feed', () {
      fakeAsync((async) {
        start(async);
        repository.metrics.listen((_) {});
        async.elapse(const Duration(milliseconds: 1500));

        unawaited(repository.dispose());
        async.flushMicrotasks();

        expect(async.pendingTimers, isEmpty);
        expect(MockMarketFeed.liveInstances, 0);
      });
    });
  });
}

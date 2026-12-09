import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/constants/tick_rate_preset.dart';
import 'package:tickora/core/market/feed_metrics.dart';
import 'package:tickora/core/market/feed_status.dart';
import 'package:tickora/core/strings/market_strings.dart';

import '../../../../helpers/layout_matrix.dart';
import '../../metrics_market_repository.dart';
import '../markets_test_app.dart';

void main() {
  const metrics = FeedMetrics(
    configuredTicksPerSecond: 50,
    measuredTicksPerSecond: 48,
    feedInstances: 1,
    activeSubscribers: 1,
  );

  MetricsMarketRepository startMarket() {
    final repository = MetricsMarketRepository();
    addTearDown(repository.dispose);
    return repository;
  }

  /// [finder] limited to the open sheet (the Markets button has the same
  /// label as the sheet title).
  Finder inSheet(Finder finder) =>
      find.descendant(of: find.byType(BottomSheet), matching: finder);

  Future<void> openSheet(WidgetTester tester) async {
    final button = find.text(MarketStrings.openDiagnostics);
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  testWidgets('opens from the Markets tab and measures before showing '
      'figures', (tester) async {
    final repository = startMarket();
    await pumpMarketsScreen(tester, repository);

    await openSheet(tester);

    expect(inSheet(find.text(MarketStrings.diagnosticsTitle)), findsOneWidget);
    expect(repository.hasMetricsListener, isTrue);
    expect(find.text(MarketStrings.measuring), findsNWidgets(3));
    expect(find.text(MarketStrings.ticksPerSecond(10)), findsOneWidget);
  });

  testWidgets('shows configured vs measured rate, instances and '
      'subscribers', (tester) async {
    final repository = startMarket();
    await pumpMarketsScreen(tester, repository);
    await openSheet(tester);

    repository.emitMetrics(metrics);
    await tester.pump();
    await tester.pump();

    expect(find.text(MarketStrings.ticksPerSecond(48)), findsOneWidget);
    expect(find.text(MarketStrings.count(1)), findsNWidgets(2));
    expect(find.text(MarketStrings.statusLive), findsOneWidget);
  });

  testWidgets('selecting a preset retunes the feed', (tester) async {
    final repository = startMarket();
    await pumpMarketsScreen(tester, repository);
    await openSheet(tester);

    await tester.tap(
      find.text(MarketStrings.presetLabel(TickRatePreset.extreme)),
    );
    await tester.pump();

    expect(repository.tickRate, TickRatePreset.extreme);
    expect(find.text(MarketStrings.ticksPerSecond(100)), findsWidgets);
  });

  testWidgets('pauses and resumes the feed', (tester) async {
    final repository = startMarket();
    await pumpMarketsScreen(tester, repository);
    await openSheet(tester);

    await tester.ensureVisible(find.text(MarketStrings.pauseFeed));
    await tester.tap(find.text(MarketStrings.pauseFeed));
    await tester.pump();
    await tester.pump();
    expect(repository.snapshot.status, FeedStatus.paused);
    expect(find.text(MarketStrings.statusPaused), findsOneWidget);

    final resume = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.text(MarketStrings.resumeFeed),
    );
    await tester.ensureVisible(resume);
    await tester.tap(resume);
    await tester.pump();
    expect(repository.snapshot.status, FeedStatus.live);
  });

  testWidgets('a metrics failure shows a message instead of figures', (
    tester,
  ) async {
    final repository = startMarket();
    await pumpMarketsScreen(tester, repository);
    await openSheet(tester);

    repository.failMetrics();
    await tester.pump();
    await tester.pump();

    expect(find.text(MarketStrings.metricsUnavailable), findsOneWidget);
  });

  testWidgets('closing the sheet stops the metrics stream', (tester) async {
    final repository = startMarket();
    await pumpMarketsScreen(tester, repository);
    await openSheet(tester);

    Navigator.of(
      tester.element(inSheet(find.text(MarketStrings.diagnosticsTitle))),
    ).pop();
    await tester.pumpAndSettle();

    expect(repository.hasMetricsListener, isFalse);
  });

  testLayoutMatrix('diagnostics sheet lays out', (tester, layout) async {
    final repository = startMarket();
    await pumpMarketsScreen(tester, repository);
    await openSheet(tester);

    repository.emitMetrics(metrics);
    await tester.pump();
    await tester.pump();

    expect(inSheet(find.text(MarketStrings.diagnosticsTitle)), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text(MarketStrings.pauseFeed),
      100,
      scrollable: find
          .descendant(
            of: find.byType(BottomSheet),
            matching: find.byType(Scrollable),
          )
          .first,
    );
  });
}

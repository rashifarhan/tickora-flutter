import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/market/feed_status.dart';
import 'package:tickora/features/market/presentation/lifecycle/feed_lifecycle_binding.dart';

import '../../../../helpers/fake_market_repository.dart';

void main() {
  late FakeMarketRepository market;
  late FeedLifecycleBinding lifecycle;

  setUp(() => market = FakeMarketRepository());
  tearDown(() async {
    lifecycle.dispose();
    await market.dispose();
  });

  Future<void> moveTo(WidgetTester tester, AppLifecycleState state) async {
    tester.binding.handleAppLifecycleStateChanged(state);
    await tester.pump();
  }

  testWidgets('the feed pauses when the app goes to the background and '
      'resumes when it returns', (tester) async {
    await moveTo(tester, AppLifecycleState.resumed);
    lifecycle = FeedLifecycleBinding(market, binding: tester.binding);

    await moveTo(tester, AppLifecycleState.inactive);
    expect(market.snapshot.status, FeedStatus.live);
    await moveTo(tester, AppLifecycleState.hidden);
    await moveTo(tester, AppLifecycleState.paused);
    expect(market.snapshot.status, FeedStatus.paused);

    await moveTo(tester, AppLifecycleState.hidden);
    await moveTo(tester, AppLifecycleState.inactive);
    await moveTo(tester, AppLifecycleState.resumed);
    expect(market.snapshot.status, FeedStatus.live);
  });

  testWidgets('a feed paused by the user stays paused after returning', (
    tester,
  ) async {
    await moveTo(tester, AppLifecycleState.resumed);
    lifecycle = FeedLifecycleBinding(market, binding: tester.binding);
    market.pause();

    await moveTo(tester, AppLifecycleState.inactive);
    await moveTo(tester, AppLifecycleState.hidden);
    await moveTo(tester, AppLifecycleState.inactive);
    await moveTo(tester, AppLifecycleState.resumed);

    expect(market.snapshot.status, FeedStatus.paused);
  });
}

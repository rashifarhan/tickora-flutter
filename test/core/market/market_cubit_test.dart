import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/market/feed_status.dart';
import 'package:tickora/core/market/market_cubit.dart';
import 'package:tickora/core/market/widgets/live_change_text.dart';
import 'package:tickora/core/market/widgets/live_price_text.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/theme/app_theme.dart';

import '../../helpers/fake_market_repository.dart';

void main() {
  late FakeMarketRepository market;

  setUp(() => market = FakeMarketRepository());
  tearDown(() => market.dispose());

  test('starts from the current snapshot and follows the feed', () async {
    final cubit = MarketCubit(market);
    addTearDown(cubit.close);
    expect(cubit.state.version, 0);

    market.setPrice('TCS', const Money(400000));
    await Future<void>.delayed(Duration.zero);

    expect(cubit.state.quoteOf('TCS')?.ltp, const Money(400000));
  });

  test('reports a paused feed', () async {
    final cubit = MarketCubit(market);
    addTearDown(cubit.close);

    market.pause();
    await Future<void>.delayed(Duration.zero);

    expect(cubit.state.status, FeedStatus.paused);
    expect(cubit.state.isLive, isFalse);
  });

  testWidgets('live price widgets show and follow one symbol', (tester) async {
    final cubit = MarketCubit(market);
    addTearDown(cubit.close);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: BlocProvider.value(
          value: cubit,
          child: const Scaffold(
            body: Column(
              children: [
                LivePriceText(symbol: 'TCS'),
                LiveChangeText(symbol: 'TCS'),
                LivePriceText(symbol: 'INFY'),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text('₹3,839.35'), findsOneWidget);
    expect(find.text('• ₹0.00 (0.00%)'), findsOneWidget);

    market.setPrice('TCS', const Money(387774));
    await tester.pump();

    expect(find.text('₹3,877.74'), findsOneWidget);
    expect(find.text('▲ +₹38.39 (+1.00%)'), findsOneWidget);
    expect(find.text('₹1,727.75'), findsOneWidget);
  });
}

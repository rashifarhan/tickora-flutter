import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/market/market_cubit.dart';
import 'package:tickora/core/market/widgets/live_price_text.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/theme/app_durations.dart';
import 'package:tickora/core/theme/app_theme.dart';
import 'package:tickora/core/theme/trading_theme.dart';

import '../../helpers/fake_market_repository.dart';

void main() {
  late FakeMarketRepository market;
  late MarketCubit cubit;
  final trading = AppTheme.light().extension<TradingTheme>()!;
  const tcsSeed = 383935;

  // Created inside each test so stream events run in the test's fake zone.
  void startMarket() {
    market = FakeMarketRepository();
    cubit = MarketCubit(market);
    addTearDown(() async {
      await cubit.close();
      await market.dispose();
    });
  }

  Future<void> pumpPrices(
    WidgetTester tester, {
    bool disableAnimations = false,
    List<String> symbols = const ['TCS'],
  }) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: disableAnimations),
        child: BlocProvider.value(
          value: cubit,
          child: Scaffold(
            body: Column(
              children: [
                for (final symbol in symbols)
                  LivePriceText(key: ValueKey(symbol), symbol: symbol),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Color? flashOf(WidgetTester tester, [String symbol = 'TCS']) {
    final box = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byKey(ValueKey(symbol)),
        matching: find.byType(DecoratedBox),
      ),
    );
    return (box.decoration as BoxDecoration).color;
  }

  Future<void> tick(WidgetTester tester, int paise) async {
    market.setPrice('TCS', Money(paise));
    await tester.pump();
    await tester.pump();
  }

  testWidgets('does not flash on first build', (tester) async {
    startMarket();
    market.setPrice('TCS', const Money(tcsSeed + 5));
    await tester.pump();

    await pumpPrices(tester);

    expect(flashOf(tester), isNull);
  });

  testWidgets('flashes the gain colour when a tick moves the price up', (
    tester,
  ) async {
    startMarket();
    await pumpPrices(tester);

    await tick(tester, tcsSeed + 5);

    expect(flashOf(tester), trading.flashGain);
  });

  testWidgets('flashes the loss colour when a tick moves the price down', (
    tester,
  ) async {
    startMarket();
    await pumpPrices(tester);

    await tick(tester, tcsSeed - 5);

    expect(flashOf(tester), trading.flashLoss);
  });

  testWidgets('does not flash when a tick keeps the price', (tester) async {
    startMarket();
    await pumpPrices(tester);

    await tick(tester, tcsSeed);

    expect(flashOf(tester), isNull);
  });

  testWidgets('the flash fades out and ends', (tester) async {
    startMarket();
    await pumpPrices(tester);
    await tick(tester, tcsSeed + 5);

    await tester.pumpAndSettle();

    expect(flashOf(tester), isNull);
  });

  testWidgets('each new tick re-triggers the flash in its own direction', (
    tester,
  ) async {
    startMarket();
    await pumpPrices(tester);
    await tick(tester, tcsSeed + 5);
    await tester.pump(AppDurations.priceFlash ~/ 2);

    await tick(tester, tcsSeed);

    expect(flashOf(tester), trading.flashLoss);
  });

  testWidgets('does not flash when animations are disabled', (tester) async {
    startMarket();
    await pumpPrices(tester, disableAnimations: true);

    await tick(tester, tcsSeed + 5);

    expect(flashOf(tester), isNull);
  });

  testWidgets('does not flash after a reorder', (tester) async {
    startMarket();
    await pumpPrices(tester, symbols: const ['TCS', 'INFY']);
    await tick(tester, tcsSeed + 5);
    await tester.pumpAndSettle();

    await pumpPrices(tester, symbols: const ['INFY', 'TCS']);
    await tester.pump();

    expect(flashOf(tester), isNull);
    expect(flashOf(tester, 'INFY'), isNull);
  });

  testWidgets('does not flash when shown again after missing ticks', (
    tester,
  ) async {
    startMarket();
    await pumpPrices(tester);
    await pumpPrices(tester, symbols: const []);
    await tick(tester, tcsSeed + 5);

    await pumpPrices(tester);

    expect(flashOf(tester), isNull);
  });
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/app/router/app_routes.dart';
import 'package:tickora/core/constants/trading_constants.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/result/result.dart';
import 'package:tickora/core/strings/trading_strings.dart';
import 'package:tickora/features/portfolio/domain/entities/holding.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';
import 'package:tickora/features/trading/domain/entities/trade_order.dart';
import 'package:tickora/features/trading/domain/order_failure.dart';

import '../helpers/fake_ledger.dart';
import '../helpers/ticket_app.dart';

void main() {
  Finder button(String label) => find.widgetWithText(FilledButton, label);

  bool isEnabled(WidgetTester tester, String label) =>
      tester.widget<FilledButton>(button(label)).onPressed != null;

  /// The one submit button, whatever its label says right now.
  bool submitEnabled(WidgetTester tester) =>
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed != null;

  Future<void> enterQuantity(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pump();
  }

  Future<TicketApp> openSell(WidgetTester tester, {int held = 5}) async {
    final app = TicketApp(
      ledger: FakeLedger(
        holdings: [
          Holding(symbol: 'TCS', quantity: held, costBasis: Money(held * 100)),
        ],
      ),
    );
    await app.pump(tester, side: OrderSide.sell);
    return app;
  }

  group('preview', () {
    testWidgets('a buy shows the order value and funds now → after', (
      tester,
    ) async {
      await TicketApp().pump(tester);
      await enterQuantity(tester, '2');

      expect(find.text('Tata Consultancy Services'), findsOneWidget);
      expect(find.text('TCS'), findsOneWidget);
      // The big live price only: the money card does not repeat it.
      expect(find.text('₹3,839.35'), findsOneWidget);
      expect(find.text('₹7,678.70'), findsOneWidget);
      // Available funds now, remaining funds after.
      expect(find.text('₹1,00,000.00'), findsOneWidget);
      expect(find.text('₹92,321.30'), findsOneWidget);
      expect(find.text(TradingStrings.previewMaxBuyable), findsOneWidget);
      expect(find.text('26 shares'), findsOneWidget);
      expect(find.text(TradingStrings.availableFunds), findsOneWidget);
      expect(find.text(TradingStrings.previewNote), findsOneWidget);
    });

    testWidgets('a sell shows shares held now → after and the proceeds', (
      tester,
    ) async {
      await openSell(tester);
      await enterQuantity(tester, '2');

      expect(find.text('5 → 3'), findsOneWidget);
      expect(find.text(TradingStrings.previewProceeds), findsOneWidget);
      expect(find.text('₹7,678.70'), findsOneWidget);
      expect(find.text(TradingStrings.previewFundsAfterSale), findsOneWidget);
      expect(find.text('₹1,07,678.70'), findsOneWidget);
      // Once, in the money card.
      expect(find.text(TradingStrings.sharesYouOwn), findsOneWidget);
    });

    testWidgets('the preview follows the live price', (tester) async {
      final app = TicketApp();
      await app.pump(tester);

      app.market.setPrice('TCS', const Money(400000));
      await tester.pump();

      // Big price and the 1-share order value.
      expect(find.text('₹4,000.00'), findsNWidgets(2));
      expect(find.text('₹96,000.00'), findsOneWidget);
      expect(find.text('25 shares'), findsOneWidget);
    });
  });

  group('inline errors', () {
    final cases = <String, String>{
      '': TradingStrings.quantityEmpty,
      '1.5': TradingStrings.quantityNotWhole,
      'abc': TradingStrings.quantityNotWhole,
      '0': TradingStrings.quantityZero,
      '-1': TradingStrings.quantityNegative,
      '${kMaxOrderQuantity + 1}': TradingStrings.quantityAboveMax(
        kMaxOrderQuantity,
      ),
      '27': TradingStrings.insufficientFunds(
        need: '₹1,03,662.45',
        have: '₹1,00,000.00',
        shortfall: '₹3,662.45',
      ),
    };
    for (final MapEntry(key: input, value: message) in cases.entries) {
      testWidgets('"$input" on a buy shows "$message"', (tester) async {
        await TicketApp().pump(tester);
        await enterQuantity(tester, input);

        expect(find.text(message), findsOneWidget);
        expect(submitEnabled(tester), isFalse);
      });
    }

    testWidgets('selling more than held names the held count', (tester) async {
      await openSell(tester);
      await enterQuantity(tester, '6');

      expect(find.text(TradingStrings.insufficientShares(5)), findsOneWidget);
      expect(isEnabled(tester, TradingStrings.sellShares(6)), isFalse);
      expect(find.text(TradingStrings.blockedShares), findsOneWidget);
    });

    testWidgets('selling with no holding says there is nothing to sell', (
      tester,
    ) async {
      await TicketApp().pump(tester, side: OrderSide.sell);

      expect(find.text(TradingStrings.noHoldingToSell('TCS')), findsOneWidget);
      expect(find.text(TradingStrings.blockedNoHolding), findsOneWidget);
      expect(
        find.text(
          TradingStrings.nowToAfter(
            TradingStrings.count(0),
            TradingStrings.previewNotAvailable,
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('switching to Sell revalidates against held shares', (
      tester,
    ) async {
      await TicketApp().pump(tester);
      await tester.tap(find.text(TradingStrings.sell));
      await tester.pump();

      expect(find.text(TradingStrings.noHoldingToSell('TCS')), findsOneWidget);
      expect(button(TradingStrings.sellShares(null)), findsOneWidget);
    });
  });

  group('submit', () {
    testWidgets('a committed order navigates to its confirmation', (
      tester,
    ) async {
      final app = TicketApp();
      await app.pump(tester);

      await tester.tap(button(TradingStrings.buyShares(1)));
      await tester.pumpAndSettle();

      expect(app.ledger.requests, hasLength(1));
      expect(app.location, AppRoutes.confirmationFor('order-1'));
      expect(find.text(confirmationFor('order-1')), findsOneWidget);
    });

    testWidgets('the button is disabled while the order is placed', (
      tester,
    ) async {
      final app = TicketApp();
      final pending = Completer<Result<TradeOrder>>();
      app.ledger.onPlaceOrder = (_) => pending.future;
      await app.pump(tester);

      await tester.tap(button(TradingStrings.buyShares(1)));
      await tester.pump();

      expect(find.text(TradingStrings.placingOrder), findsOneWidget);
      expect(isEnabled(tester, TradingStrings.placingOrder), isFalse);

      pending.complete(Ok(FakeLedger.filled(app.ledger.requests.single)));
      await tester.pumpAndSettle();
      expect(app.ledger.requests, hasLength(1));
    });

    testWidgets('a fault in the ledger shows why and stays on the ticket', (
      tester,
    ) async {
      final app = TicketApp();
      app.ledger.onPlaceOrder = (_) async =>
          const Err(OrderNotSaved('injected fault'));
      await app.pump(tester);

      await tester.tap(button(TradingStrings.buyShares(1)));
      await tester.pumpAndSettle();

      expect(find.text(TradingStrings.rejectedNotSaved), findsOneWidget);
      expect(app.location, AppRoutes.tradeFor('TCS'));
      expect(isEnabled(tester, TradingStrings.buyShares(1)), isTrue);
    });

    testWidgets('a paused market explains why submit is unavailable', (
      tester,
    ) async {
      final app = TicketApp();
      await app.pump(tester);

      app.market.pause();
      await tester.pump();

      expect(find.text(TradingStrings.marketPaused), findsOneWidget);
      expect(isEnabled(tester, TradingStrings.buyShares(1)), isFalse);
    });

    testWidgets('a tick that makes the order unaffordable says so once', (
      tester,
    ) async {
      final app = TicketApp();
      await app.pump(tester);
      await enterQuantity(tester, '26');

      app.market.setPrice('TCS', const Money(400000));
      await tester.pump();

      expect(find.text(TradingStrings.priceChanged), findsOneWidget);
    });
  });

  testWidgets('an unknown symbol shows an error with a way back', (
    tester,
  ) async {
    await TicketApp().pump(tester, symbol: 'NOPE');

    expect(find.text(TradingStrings.unknownSymbolTitle), findsOneWidget);
    expect(find.byType(OutlinedButton), findsOneWidget);
  });

  testWidgets('with the keyboard open the field and submit stay visible', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1
      ..viewInsets = const FakeViewPadding(bottom: 336);
    addTearDown(tester.view.reset);
    await TicketApp().pump(tester);

    await tester.showKeyboard(find.byType(TextField));
    await tester.pumpAndSettle();

    const visibleBottom = 844 - 336;
    final submit = tester.getRect(button(TradingStrings.buyShares(1)));
    final field = tester.getRect(find.byType(TextField));
    expect(submit.bottom, lessThanOrEqualTo(visibleBottom));
    expect(field.top, greaterThanOrEqualTo(0));
    expect(field.bottom, lessThanOrEqualTo(submit.top));
  });
}

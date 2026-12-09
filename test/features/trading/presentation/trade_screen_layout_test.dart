import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/result/result.dart';
import 'package:tickora/core/strings/trading_strings.dart';
import 'package:tickora/features/portfolio/domain/entities/holding.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';
import 'package:tickora/features/trading/domain/order_failure.dart';

import '../../../helpers/layout_matrix.dart';
import '../helpers/fake_ledger.dart';
import '../helpers/ticket_app.dart';

/// Root rule 15 for the ticket: every size, text scale and brightness, on
/// both sides and with the longest messages showing.
void main() {
  testLayoutMatrix('buy ticket lays out', (tester, layout) async {
    await TicketApp().pump(tester);

    expect(find.text(TradingStrings.previewTitle), findsOneWidget);
    expect(find.text(TradingStrings.placeBuyOrder), findsOneWidget);
  });

  testLayoutMatrix('sell ticket lays out', (tester, layout) async {
    final app = TicketApp(
      ledger: FakeLedger(
        holdings: const [
          Holding(symbol: 'TCS', quantity: 12, costBasis: Money(4607220)),
        ],
      ),
    );
    await app.pump(tester, side: OrderSide.sell);

    expect(find.text(TradingStrings.youHold(12)), findsOneWidget);
    expect(find.text(TradingStrings.placeSellOrder), findsOneWidget);
  });

  testLayoutMatrix('ticket with an inline error and a rejection lays out', (
    tester,
    layout,
  ) async {
    final app = TicketApp();
    app.ledger.onPlaceOrder = (_) async =>
        const Err(OrderNotSaved('injected fault'));
    await app.pump(tester);

    final submit = find.text(TradingStrings.placeBuyOrder);
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pump();
    await tester.enterText(find.byType(TextField), '27');
    app.market.pause();
    await tester.pump();

    expect(find.textContaining('₹3,662.45 short'), findsOneWidget);
    expect(find.text(TradingStrings.marketPaused), findsOneWidget);
  });
}

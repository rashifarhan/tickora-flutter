import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/strings/trading_strings.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/features/portfolio/domain/entities/holding.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';

import '../helpers/fake_ledger.dart';
import '../helpers/ticket_app.dart';

/// The ticket's controls: Buy/Sell colours, the stepper, Max and the
/// submit label. TCS trades at ₹3,839.35, so ₹1,00,000 buys 26 shares.
void main() {
  Finder submit() => find.byType(FilledButton);

  String fieldText(WidgetTester tester) =>
      tester.widget<TextField>(find.byType(TextField)).controller?.text ?? '';

  bool iconEnabled(WidgetTester tester, IconData icon) =>
      tester
          .widget<IconButton>(find.widgetWithIcon(IconButton, icon))
          .onPressed !=
      null;

  Color? segmentFill(WidgetTester tester, String label) => tester
      .widget<Material>(
        find
            .ancestor(of: find.text(label), matching: find.byType(Material))
            .first,
      )
      .color;

  TradingTheme trading(WidgetTester tester) =>
      tester.element(submit()).tradingTheme;

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pump();
  }

  group('side toggle', () {
    testWidgets('selected Buy is filled with the accent green', (tester) async {
      await TicketApp().pump(tester);

      expect(segmentFill(tester, TradingStrings.buy), trading(tester).accent);
      expect(segmentFill(tester, TradingStrings.sell), Colors.transparent);
    });

    testWidgets('selected Sell is filled with the loss red, as is submit', (
      tester,
    ) async {
      await TicketApp().pump(tester);
      await tapVisible(tester, find.text(TradingStrings.sell));

      final theme = trading(tester);
      expect(segmentFill(tester, TradingStrings.sell), theme.loss);
      expect(segmentFill(tester, TradingStrings.buy), Colors.transparent);
      final style = tester.widget<FilledButton>(submit()).style;
      expect(style?.backgroundColor?.resolve({}), theme.loss);
      expect(style?.foregroundColor?.resolve({}), theme.onLossFill);
    });

    testWidgets('the options are a mutually exclusive, checkable group', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await TicketApp().pump(tester);

      expect(
        tester.getSemantics(find.text(TradingStrings.buy)),
        matchesSemantics(
          label: TradingStrings.buy,
          isInMutuallyExclusiveGroup: true,
          hasCheckedState: true,
          isChecked: true,
          hasEnabledState: true,
          isEnabled: true,
        ),
      );
      handle.dispose();
    });
  });

  group('submit label', () {
    testWidgets('names one share in the singular', (tester) async {
      await TicketApp().pump(tester);

      expect(find.text('Buy 1 share'), findsOneWidget);
    });

    testWidgets('names several shares in the plural', (tester) async {
      await TicketApp().pump(tester);
      await tester.enterText(find.byType(TextField), '10');
      await tester.pump();

      expect(find.text('Buy 10 shares'), findsOneWidget);
    });

    testWidgets('says Sell on the sell side', (tester) async {
      final app = TicketApp(
        ledger: FakeLedger(
          holdings: const [
            Holding(symbol: 'TCS', quantity: 3, costBasis: Money(300)),
          ],
        ),
      );
      await app.pump(tester, side: OrderSide.sell);

      expect(find.text('Sell 1 share'), findsOneWidget);
    });

    testWidgets('without a valid number it is disabled and says why', (
      tester,
    ) async {
      await TicketApp().pump(tester);
      await tester.enterText(find.byType(TextField), 'abc');
      await tester.pump();

      expect(find.text('Buy shares'), findsOneWidget);
      expect(tester.widget<FilledButton>(submit()).onPressed, isNull);
      expect(find.text(TradingStrings.blockedQuantity), findsOneWidget);
    });
  });

  group('stepper', () {
    testWidgets('+ adds a share and − is disabled at 1', (tester) async {
      await TicketApp().pump(tester);
      expect(iconEnabled(tester, Icons.remove), isFalse);

      await tapVisible(tester, find.byIcon(Icons.add));

      expect(fieldText(tester), '2');
      expect(find.text('Buy 2 shares'), findsOneWidget);
      expect(iconEnabled(tester, Icons.remove), isTrue);
    });

    testWidgets('Max fills the most affordable shares and stops +', (
      tester,
    ) async {
      await TicketApp().pump(tester);
      await tapVisible(tester, find.text(TradingStrings.max));

      expect(fieldText(tester), '26');
      expect(find.text('Buy 26 shares'), findsOneWidget);
      expect(iconEnabled(tester, Icons.add), isFalse);
    });

    testWidgets('Max is disabled with no shares to sell', (tester) async {
      await TicketApp().pump(tester, side: OrderSide.sell);

      final max = tester.widget<TextButton>(
        find.widgetWithText(TextButton, TradingStrings.max),
      );
      expect(max.onPressed, isNull);
      expect(iconEnabled(tester, Icons.add), isFalse);
    });
  });
}

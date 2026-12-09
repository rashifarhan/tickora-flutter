import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/money/money_format.dart';
import 'package:tickora/core/strings/home_strings.dart';
import 'package:tickora/features/home/presentation/screens/home_screen.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';
import 'package:tickora/features/trading/domain/entities/trade_order.dart';

import '../../../portfolio/fakes/order_builder.dart';
import '../../helpers/home_test_app.dart';

void main() {
  final buy = buildOrder(id: 'buy');
  final sell = buildOrder(
    id: 'sell',
    symbol: 'INFY',
    side: OrderSide.sell,
    quantity: 2,
    pricePaise: 172750,
  );

  Finder inRow(String id, Finder finder) =>
      find.descendant(of: find.byKey(ValueKey(id)), matching: finder);

  String timeOf(TradeOrder order) =>
      DateFormat.yMMMd().add_jm().format(order.executedAt.toLocal());

  testWidgets('a buy shows a cart, "Bought", and the order amount', (
    tester,
  ) async {
    await HomeTestApp(orders: [buy]).pump(tester);

    expect(
      inRow('buy', find.byIcon(Icons.shopping_cart_outlined)),
      findsOneWidget,
    );
    expect(inRow('buy', find.byIcon(Icons.sell_outlined)), findsNothing);
    expect(inRow('buy', find.text(HomeStrings.bought(1))), findsOneWidget);
    expect(
      inRow('buy', find.text(MoneyFormat.rupees(const Money(383935)))),
      findsOneWidget,
    );
  });

  testWidgets('a sell shows a price tag, "Sold", and the order amount', (
    tester,
  ) async {
    await HomeTestApp(orders: [sell]).pump(tester);

    expect(inRow('sell', find.byIcon(Icons.sell_outlined)), findsOneWidget);
    expect(
      inRow('sell', find.byIcon(Icons.shopping_cart_outlined)),
      findsNothing,
    );
    expect(inRow('sell', find.text(HomeStrings.sold(2))), findsOneWidget);
    expect(
      inRow('sell', find.text(MoneyFormat.rupees(const Money(2 * 172750)))),
      findsOneWidget,
    );
  });

  testWidgets('the time lines up with the amount when the row is wide', (
    tester,
  ) async {
    await HomeTestApp(orders: [buy]).pump(tester);

    final amount = inRow('buy', find.text(MoneyFormat.rupees(buy.value)));
    final time = inRow('buy', find.text(timeOf(buy)));
    expect(tester.getTopRight(time).dx, tester.getTopRight(amount).dx);
    expect(
      tester.getTopLeft(inRow('buy', find.text(HomeStrings.bought(1)))).dx,
      tester.getTopLeft(inRow('buy', find.text('TCS'))).dx,
    );
  });

  // Regression: the time used to sit indented under the side pill once the
  // row wrapped, out of line with the text above it.
  testWidgets('a wrapped time lines up with the symbol, not the icon', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(320, 640)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    await HomeTestApp(orders: [buy]).pump(tester, sizeWindow: false);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('buy')),
      200,
      scrollable: find
          .descendant(
            of: find.byType(HomeScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );

    final symbolLeft = tester.getTopLeft(inRow('buy', find.text('TCS'))).dx;
    final action = inRow('buy', find.text(HomeStrings.bought(1)));
    final time = inRow('buy', find.text(timeOf(buy)));
    final icon = inRow('buy', find.byIcon(Icons.shopping_cart_outlined));
    expect(
      tester.getTopLeft(time).dy,
      greaterThan(tester.getTopLeft(action).dy),
    );
    expect(tester.getTopLeft(time).dx, symbolLeft);
    expect(tester.getTopLeft(icon).dx, lessThan(symbolLeft));
    expect(tester.takeException(), isNull);
  });
}

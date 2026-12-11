import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/app/router/app_routes.dart';
import 'package:tickora/core/market/widgets/live_price_text.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/money/money_format.dart';
import 'package:tickora/core/strings/watchlist_strings.dart';
import 'package:tickora/features/watchlist/domain/entities/watchlist.dart';
import 'package:tickora/features/watchlist/presentation/bloc/watchlist_bloc.dart';
import 'package:tickora/features/watchlist/presentation/widgets/watchlist_row.dart';

import '../helpers/watchlist_test_app.dart';

void main() {
  final core = Watchlist(
    id: 'core',
    name: 'Core',
    symbols: const ['RELIANCE', 'TCS', 'INFY'],
  );
  final tech = Watchlist(
    id: 'tech',
    name: 'Tech',
    symbols: const ['INFY', 'TCS'],
  );

  /// Lets the tick travel feed → MarketCubit → row selector, then draws
  /// one frame (a zero-duration pump flushes microtasks before the frame).
  Future<void> deliverTick(WidgetTester tester) => tester.pump(Duration.zero);

  Finder rowOf(String symbol) => find.byKey(ValueKey(symbol));

  Finder priceTextIn(String symbol) => find.descendant(
    of: find.byWidgetPredicate((w) => w is LivePriceText && w.symbol == symbol),
    matching: find.byType(Text),
  );

  String? shownPrice(WidgetTester tester, String symbol) =>
      tester.widget<Text>(priceTextIn(symbol)).data;

  /// What the single market feed currently says for [symbol].
  String feedPrice(WatchlistTestApp app, String symbol) =>
      MoneyFormat.rupees(app.market.snapshot.quoteOf(symbol)!.ltp);

  List<String> rowOrder(WidgetTester tester) => [
    for (final row in tester.widgetList<WatchlistRow>(
      find.byType(WatchlistRow),
    ))
      row.symbol,
  ];

  /// The − and ≡ controls appear only in edit mode.
  Future<void> startEditing(WidgetTester tester) async {
    await tester.tap(find.text(WatchlistStrings.edit));
    await tester.pumpAndSettle();
  }

  testWidgets('rows show symbol, company and the live price', (tester) async {
    final app = WatchlistTestApp(lists: [core]);
    await app.pump(tester);

    expect(rowOrder(tester), core.symbols);
    expect(find.text('Tata Consultancy Services'), findsOneWidget);
    for (final symbol in core.symbols) {
      expect(shownPrice(tester, symbol), feedPrice(app, symbol));
    }
  });

  testWidgets('a tick updates the price in place', (tester) async {
    final app = WatchlistTestApp(lists: [core]);
    await app.pump(tester);
    final rowBefore = tester.element(rowOf('TCS'));

    app.market.setPrice('TCS', const Money(390000));
    await deliverTick(tester);

    expect(shownPrice(tester, 'TCS'), feedPrice(app, 'TCS'));
    expect(tester.element(rowOf('TCS')), same(rowBefore));
  });

  testWidgets('only the ticked row rebuilds', (tester) async {
    final app = WatchlistTestApp(lists: [core]);
    await app.pump(tester);
    // A widget instance is replaced only when its parent rebuilds, so an
    // identical instance after the tick proves nothing above it rebuilt.
    final rowsBefore = {
      for (final s in core.symbols) s: tester.widget(rowOf(s)),
    };
    final pricesBefore = {
      for (final s in core.symbols) s: tester.widget(priceTextIn(s)),
    };

    app.market.setPrice('TCS', const Money(390000));
    await deliverTick(tester);

    for (final symbol in core.symbols) {
      expect(tester.widget(rowOf(symbol)), same(rowsBefore[symbol]));
    }
    expect(tester.widget(priceTextIn('TCS')), isNot(same(pricesBefore['TCS'])));
    expect(tester.widget(priceTextIn('INFY')), same(pricesBefore['INFY']));
    expect(
      tester.widget(priceTextIn('RELIANCE')),
      same(pricesBefore['RELIANCE']),
    );
  });

  testWidgets('the same stock in two lists shows the identical price', (
    tester,
  ) async {
    final app = WatchlistTestApp(lists: [core, tech]);
    await app.pump(tester);
    app.market.setPrice('TCS', const Money(401005));
    await deliverTick(tester);
    final inCore = shownPrice(tester, 'TCS');

    await tester.tap(find.widgetWithText(ChoiceChip, 'Tech'));
    await tester.pumpAndSettle();

    expect(rowOrder(tester), tech.symbols);
    expect(shownPrice(tester, 'TCS'), inCore);
    expect(inCore, feedPrice(app, 'TCS'));
  });

  testWidgets('reordered rows keep the right live price', (tester) async {
    final app = WatchlistTestApp(lists: [core]);
    await app.pump(tester);

    app.bloc(tester).add(const WatchlistReordered('core', from: 0, to: 2));
    await tester.pumpAndSettle();
    app.market
      ..setPrice('RELIANCE', const Money(150000))
      ..setPrice('INFY', const Money(170000));
    await deliverTick(tester);

    expect(rowOrder(tester), ['TCS', 'INFY', 'RELIANCE']);
    expect(app.repository.lists.single.symbols, ['TCS', 'INFY', 'RELIANCE']);
    for (final symbol in core.symbols) {
      expect(
        find.descendant(of: rowOf(symbol), matching: priceTextIn(symbol)),
        findsOneWidget,
      );
      expect(shownPrice(tester, symbol), feedPrice(app, symbol));
    }
  });

  testWidgets('dragging the handle reorders the list', (tester) async {
    final app = WatchlistTestApp(lists: [core]);
    await app.pump(tester);
    await startEditing(tester);
    final handle = find.descendant(
      of: rowOf('RELIANCE'),
      matching: find.byIcon(Icons.drag_handle),
    );
    final rowHeight = tester.getSize(rowOf('RELIANCE')).height;

    final gesture = await tester.startGesture(tester.getCenter(handle));
    await tester.pump();
    // Move in steps so the list sees the row cross each neighbour.
    for (var step = 0; step < 5; step++) {
      await gesture.moveBy(Offset(0, rowHeight / 2));
      await tester.pump();
    }
    await gesture.up();
    await tester.pumpAndSettle();

    expect(rowOrder(tester), ['TCS', 'INFY', 'RELIANCE']);
    expect(app.repository.lists.single.symbols, ['TCS', 'INFY', 'RELIANCE']);
  });

  testWidgets('a removed stock disappears and gets no updates; undo restores', (
    tester,
  ) async {
    final app = WatchlistTestApp(lists: [core]);
    await app.pump(tester);
    await startEditing(tester);

    await tester.tap(find.byTooltip(WatchlistStrings.removeStock('INFY')));
    await tester.pumpAndSettle();
    app.market.setPrice('INFY', const Money(180000));
    await deliverTick(tester);

    expect(rowOrder(tester), ['RELIANCE', 'TCS']);
    expect(priceTextIn('INFY'), findsNothing);
    expect(app.repository.lists.single.symbols, ['RELIANCE', 'TCS']);
    expect(find.text(WatchlistStrings.removed('INFY', 'Core')), findsOneWidget);

    await tester.tap(find.text(WatchlistStrings.undo));
    await tester.pumpAndSettle();

    expect(rowOrder(tester), core.symbols);
    expect(shownPrice(tester, 'INFY'), feedPrice(app, 'INFY'));

    // Leaving edit mode keeps every row bound to its own live price.
    await tester.tap(find.text(WatchlistStrings.done));
    await tester.pumpAndSettle();
    app.market.setPrice('INFY', const Money(181000));
    await deliverTick(tester);
    for (final symbol in core.symbols) {
      expect(shownPrice(tester, symbol), feedPrice(app, symbol));
    }
  });

  testWidgets('tapping a row opens the ticket for that stock', (tester) async {
    final app = WatchlistTestApp(lists: [core]);
    await app.pump(tester);

    await tester.tap(find.text('TCS'));
    await tester.pumpAndSettle();

    expect(app.location, AppRoutes.tradeFor('TCS'));
  });
}

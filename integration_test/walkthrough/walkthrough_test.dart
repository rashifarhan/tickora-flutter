// Scripted walkthrough of every feature, recorded for the submission video.
// Run on a freshly installed app; walkthrough_relaunch_test.dart continues it.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:tickora/core/constants/tick_rate_preset.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/strings/home_strings.dart';
import 'package:tickora/core/strings/market_strings.dart';
import 'package:tickora/core/strings/portfolio_strings.dart';
import 'package:tickora/core/strings/trading_strings.dart';
import 'package:tickora/core/strings/watchlist_strings.dart';
import 'package:tickora/features/home/presentation/widgets/market_breadth_section.dart';
import 'package:tickora/features/market/presentation/widgets/market_row.dart';
import 'package:tickora/features/portfolio/presentation/widgets/holding_row.dart';
import 'package:tickora/features/portfolio/presentation/widgets/order_row.dart';

import 'walkthrough_driver.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized().framePolicy =
      LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('walkthrough: every feature end to end', (tester) async {
    final d = WalkthroughDriver(tester);
    await d.launch();
    await _firstLaunch(d);
    await _watchlists(d);
    await _marketFeed(d);
    await _trading(d);
    await _holdings(d);
    await _home(d);
    d.finish();
  }, timeout: const Timeout(Duration(minutes: 20)));
}

Future<void> _firstLaunch(WalkthroughDriver d) async {
  d
    ..scene('First launch')
    ..caption(
      'First launch: ₹1,00,000 in virtual funds. Every screen is marked '
      'as a simulated market.',
    );
  await d.wait(5);
  await d.tapText(HomeStrings.welcomeDismiss, after: 1.5);
}

Future<void> _watchlists(WalkthroughDriver d) async {
  d.scene('Feature 1 · Watchlists');
  await d.navTo(AppStrings.navWatchlist);
  d.caption(
    'A default watchlist is created on first launch. Each row shows the '
    'live price and change.',
  );
  await d.wait(4.5);

  d.caption(
    'Create a watchlist. Names are checked: empty, too long or duplicate '
    'names (ignoring case) are refused.',
  );
  await d.tapTooltip(WatchlistStrings.newList);
  await d.type('my watchlist', after: 0.6);
  await d.tapText(WatchlistStrings.create, after: 3);
  await d.type('Banks', after: 0.8);
  await d.tapText(WatchlistStrings.create, after: 1.5);

  d.caption('A new list starts empty, with a clear next step.');
  await d.wait(2.5);

  d.caption(
    'Add stocks from the 10 listed stocks. Adding a stock does not buy it.',
  );
  await d.tapText(WatchlistStrings.addStocks, after: 1.5);
  for (final symbol in ['HDFCBANK', 'ICICIBANK', 'SBIN']) {
    await d.tapText(symbol, after: 0.6);
  }
  await d.tapText(WatchlistStrings.addSelected(3), after: 3);

  d.caption('Edit mode: drag the handle to reorder.');
  await d.tapText(WatchlistStrings.edit, after: 1.5);
  final handle = find.descendant(
    of: find.byKey(const ValueKey('SBIN')),
    matching: find.byIcon(Icons.drag_handle),
  );
  final topRow = d.tester.getCenter(find.byKey(const ValueKey('HDFCBANK')));
  final bottomRow = d.tester.getCenter(handle);
  await d.drag(handle, Offset(0, topRow.dy - bottomRow.dy - 12));
  await d.wait(1.5);

  d.caption('Remove a stock, with Undo.');
  await d.tapTooltip(WatchlistStrings.removeStock('ICICIBANK'), after: 2);
  await d.tapText(WatchlistStrings.undo, after: 2.5);

  d.caption('Rename the list. Deleting asks for confirmation first.');
  await d.tapText(WatchlistStrings.renameList, after: 1);
  await d.type('Bank stocks', after: 0.6);
  await d.tapText(WatchlistStrings.save, after: 2);
  await d.tapText(WatchlistStrings.deleteList, after: 3);
  await d.tapText(WatchlistStrings.cancel, after: 1);
  await d.tapText(WatchlistStrings.done, after: 2);
}

Future<void> _marketFeed(WalkthroughDriver d) async {
  d.scene('Feature 2 · Live market feed');
  await d.navTo(AppStrings.navMarkets);
  d.caption(
    'One simulated feed drives every screen. A row flashes green when its '
    'price rises and red when it falls.',
  );
  await d.wait(6);

  d.caption(
    'Feed diagnostics: configured and measured tick rate, one feed '
    'instance, live subscriber count.',
  );
  await d.tapTooltip(MarketStrings.openDiagnostics, after: 4.5);

  d.caption(
    'Stress: 50 ticks per second. The same feed is reconfigured, never '
    'recreated.',
  );
  await d.tapChip(MarketStrings.presetLabel(TickRatePreset.stress), after: 4);
  await d.closeSheet();
  d.caption(
    '50 ticks per second across 10 stocks. Only the rows whose price '
    'changed rebuild.',
  );
  await d.wait(6);

  await d.tapTooltip(MarketStrings.openDiagnostics, after: 1);
  d.caption('Extreme: 100 ticks per second.');
  await d.tapChip(MarketStrings.presetLabel(TickRatePreset.extreme), after: 4);
  d.caption(
    'Pause stops the feed (as when the app goes to the background); '
    'Resume restarts it.',
  );
  await d.tapText(MarketStrings.pauseFeed, after: 3);
  // The paused banner behind the sheet has a Resume button too; tap the
  // sheet's, which is the last one built.
  await d.tap(find.text(MarketStrings.resumeFeed).last, after: 2);
  expect(find.text(MarketStrings.statusLive), findsOneWidget);
  await d.tapChip(MarketStrings.presetLabel(TickRatePreset.normal), after: 2);
  await d.closeSheet();
}

Future<void> _trading(WalkthroughDriver d) async {
  d
    ..scene('Feature 3 · Buy and sell')
    ..caption('Tap a stock to open its order ticket, already filled in.');
  await d.tapRow(MarketRow, 'TCS', after: 2.5);

  d.caption('The price and the order estimate update on every tick.');
  await d.wait(4);

  d.caption('Checked as you type: parts of a share are refused…');
  await d.type('2.5', after: 3);
  d.caption('…and so is an order you cannot afford, with the exact shortfall.');
  await d.type('30', after: 4);
  d.caption('Max fills in the most shares the virtual funds can buy.');
  await d.tapText(TradingStrings.max, after: 2.5);

  d.caption(
    'Buy 10 shares. Funds, holding and order are saved in one database '
    'transaction, or not at all.',
  );
  await d.type('10', after: 1.5);
  await d.tapText(TradingStrings.buyShares(10), after: 3);
  d.caption(
    'The result shows the execution price, amount paid and funds left. '
    'Back cannot submit it again.',
  );
  await d.wait(4.5);
  await d.tapText(PortfolioStrings.done, after: 1.5);

  d.caption('Two more buys, so the portfolio has three holdings.');
  await _buy(d, 'RELIANCE', 20);
  await _buy(d, 'INFY', 15);

  d.caption('Selling a stock you do not own is refused.');
  await d.tapRow(MarketRow, 'SBIN', after: 1.5);
  await d.tapText(TradingStrings.sell, after: 3);
  await d.back();

  d.caption('Selling more shares than you own is refused too.');
  await d.tapRow(MarketRow, 'TCS', after: 1.5);
  await d.tapText(TradingStrings.sell, after: 1);
  await d.type('15', after: 3.5);
  d.caption('Sell 4 of the 10 TCS shares.');
  await d.type('4', after: 1.5);
  await d.tapText(TradingStrings.sellShares(4), after: 3);
  d.caption(
    'A sale adds the money back and shows the realised profit or loss.',
  );
  await d.wait(4.5);
  await d.tapText(PortfolioStrings.done, after: 1.5);
}

Future<void> _buy(WalkthroughDriver d, String symbol, int quantity) async {
  await d.tapRow(MarketRow, symbol, after: 1.5);
  await d.type('$quantity');
  await d.tapText(TradingStrings.buyShares(quantity), after: 2.5);
  await d.tapText(PortfolioStrings.done, after: 1.5);
}

Future<void> _holdings(WalkthroughDriver d) async {
  d.scene('Feature 4 · Holdings and live P&L');
  await d.navTo(AppStrings.navPortfolio);
  d.caption(
    'Each holding: quantity, average cost, live price, current value and '
    'P&L in rupees and percent.',
  );
  await d.wait(1.5);
  await d.scroll(find.byType(HoldingRow), 330);
  await d.wait(3.5);
  d.caption(
    'The summary is worked out in the same pass as the rows, so it always '
    'equals their total.',
  );
  await d.scroll(find.byType(HoldingRow), -330);
  await d.wait(3.5);

  d.caption(
    'Sorted by P&L, highest first. A row moves when its P&L crosses zero.',
  );
  await d.scroll(find.byType(HoldingRow), 330);
  await d.wait(4);
  d.caption('Sort by current value or by symbol.');
  await d.scroll(find.byType(HoldingRow), -170);
  await d.tapChip(PortfolioStrings.sortCurrentValue, after: 2.5);
  await d.tapChip(PortfolioStrings.sortSymbol, after: 2.5);

  d.caption(
    'Tap a holding to sell it. Selling every share removes the holding.',
  );
  await d.tapRow(HoldingRow, 'INFY', after: 2);
  await d.tapText(TradingStrings.max, after: 1.5);
  await d.tapText(TradingStrings.sellShares(15), after: 2.5);
  await d.tapText(PortfolioStrings.done, after: 3.5);

  d.caption('Orders: every order, newest first, with Buy and Sell filters.');
  await d.tapText(PortfolioStrings.ordersSegment, after: 3);
  await d.tapChip(PortfolioStrings.filterSell, after: 2);
  await d.tapChip(PortfolioStrings.filterBuy, after: 2);
  await d.tapChip(PortfolioStrings.filterAll, after: 1.5);
  d.caption('Each order opens its full details.');
  await d.tapRow(OrderRow, 'INFY', after: 4);
  await d.back();
}

/// Something always shown on Home, to find its scrolling list.
final Finder _homeSection = find.byKey(const ValueKey(MarketBreadthSection));

Future<void> _home(WalkthroughDriver d) async {
  d.scene('Home');
  await d.navTo(AppStrings.navHome);
  d.caption(
    'Home brings it together: account value, market pulse, a watchlist '
    'preview and recent orders.',
  );
  await d.wait(3.5);
  await d.scroll(_homeSection, 420);
  await d.wait(3);
  await d.scroll(_homeSection, -420);

  d.caption(
    'The ? button explains the terms used on each screen, in plain '
    'language.',
  );
  await d.tapTooltip(AppStrings.openHelp, after: 4.5);
  await d.closeSheet();
  await d.wait(1.5);
}

// Long copy is split across lines with adjacent strings; each list item
// still ends with a comma, so no two items can merge by accident.
// ignore_for_file: no_adjacent_strings_in_list

import 'package:tickora/core/strings/glossary.dart';
import 'package:tickora/core/strings/screen_guide.dart';

/// The beginner guide behind each screen's ? button. Presentation only: it
/// describes what a screen does and never changes trading behaviour.
abstract final class ScreenGuides {
  static const ScreenGuide home = ScreenGuide(
    title: 'About Home',
    summary:
        'Your simulated account at a glance: what it is worth, how the '
        'market is moving and what you did last.',
    actions: [
      'Total account value is your virtual funds plus what your shares are '
          'worth at the latest price.',
      'The market line counts how many stocks are rising, unchanged or '
          'falling. Tap it to open Markets.',
      'My watchlist shows the first stocks of your list with live prices.',
      'Recent orders shows what you did last. Tap one to see its details.',
    ],
    terms: [Glossary.currentValue, Glossary.availableFunds, Glossary.change],
  );

  static const ScreenGuide watchlist = ScreenGuide(
    title: 'About Watchlist',
    summary:
        'A watchlist is a list of stocks you want to follow. Adding a stock '
        'does not buy it.',
    actions: [
      'Keep several lists, for example one per idea. Switch between them '
          'with the chips at the top.',
      'Add stocks to the open list with +.',
      'Tap Edit to remove stocks, change their order, or rename or delete '
          'the list. A removed stock can be brought back with Undo.',
      'Tap a stock to open its order screen and buy or sell it.',
    ],
    terms: [Glossary.ltp, Glossary.change],
  );

  static const ScreenGuide markets = ScreenGuide(
    title: 'About Markets',
    summary:
        'Every stock in the simulated market, with prices that update live.',
    actions: [
      'Watch prices move. A short flash shows whether a price went up or '
          'down.',
      'Change shows how far each price has moved since the previous close.',
      'Tap a stock to open its order screen and buy or sell it.',
    ],
    terms: [Glossary.ltp, Glossary.change],
  );

  static const ScreenGuide portfolio = ScreenGuide(
    title: 'About Portfolio',
    summary: 'The shares you own and every order you have placed.',
    actions: [
      'Holdings lists each stock you own: what you paid, what it is worth '
          'now and your profit or loss.',
      'Sort holdings by profit or loss, by name or by value.',
      'Orders lists every order, newest first. Filter by Buy or Sell. An '
          'order that was not placed says why.',
      'Tap a holding to buy more or sell, or an order to see its details.',
    ],
    terms: [
      Glossary.averageCost,
      Glossary.invested,
      Glossary.currentValue,
      Glossary.unrealisedPnl,
    ],
  );

  static const ScreenGuide trade = ScreenGuide(
    title: 'About placing an order',
    summary:
        'Buy or sell shares of one stock with virtual funds, at the live '
        'simulated price.',
    actions: [
      'Choose Buy or Sell, then the number of shares. Max fills in the most '
          'you can.',
      'The card shows what the order would do to your funds and shares. It '
          'updates as the price moves.',
      'The final price is the price at the moment you submit.',
      'If an order cannot be placed you will see why, and nothing changes.',
    ],
    terms: [Glossary.marketOrder, Glossary.ltp, Glossary.availableFunds],
  );

  static const ScreenGuide orderDetails = ScreenGuide(
    title: 'About order details',
    summary: 'The record of one order and what it did to your account.',
    actions: [
      'An executed order shows the price per share and the total amount.',
      'A sell also shows the realised profit or loss: the gain or loss fixed '
          'when you sold.',
      'An order that was not placed shows why. Nothing in your account '
          'changed.',
    ],
    terms: [Glossary.marketOrder],
  );
}

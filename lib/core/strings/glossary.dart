import 'package:tickora/core/strings/glossary_entry.dart';

/// Plain-language explanations shown behind the ⓘ buttons.
abstract final class Glossary {
  static const GlossaryEntry ltp = GlossaryEntry(
    term: 'Price per share (LTP)',
    explanation:
        'Last traded price: the latest simulated price for one share. It '
        'updates as the market moves.',
  );

  static const GlossaryEntry change = GlossaryEntry(
    term: 'Change and change %',
    explanation:
        'How much the price has moved since the previous closing price, in '
        'rupees and as a percentage.',
  );

  static const GlossaryEntry marketOrder = GlossaryEntry(
    term: 'Market order',
    explanation:
        'A simulated buy or sell at the live price at the moment you submit.',
  );

  static const GlossaryEntry averageCost = GlossaryEntry(
    term: 'Average cost per share',
    explanation:
        'What you paid per share, on average, for the shares you still hold.',
  );

  static const GlossaryEntry invested = GlossaryEntry(
    term: 'Invested',
    explanation: 'The total amount you paid for the shares you still hold.',
  );

  static const GlossaryEntry currentValue = GlossaryEntry(
    term: 'Current value',
    explanation:
        'What your shares are worth at the latest price: shares × price.',
  );

  static const GlossaryEntry unrealisedPnl = GlossaryEntry(
    term: 'Unrealised profit or loss (P&L)',
    explanation:
        'How much your holding has gained or lost compared with what you '
        'paid. It keeps changing until you sell.',
  );

  static const GlossaryEntry availableFunds = GlossaryEntry(
    term: 'Available virtual funds',
    explanation:
        'Simulated money you can use for purchases. No real money is involved.',
  );

  static const GlossaryEntry totalAccountValue = GlossaryEntry(
    term: 'Total account value',
    explanation:
        'Your virtual funds plus the current value of the shares you own.',
  );

  static const GlossaryEntry overallReturn = GlossaryEntry(
    term: 'Overall',
    explanation:
        'How much your total account value is up or down against the '
        'virtual funds you started with.',
  );

  static const GlossaryEntry holdingsValue = GlossaryEntry(
    term: 'Holdings value',
    explanation: 'What all the shares you own are worth at the latest prices.',
  );

  static const GlossaryEntry marketBreadth = GlossaryEntry(
    term: 'Rising, unchanged, falling',
    explanation:
        'How many stocks are trading above, at or below their previous '
        'closing price right now.',
  );

  static const GlossaryEntry watchlist = GlossaryEntry(
    term: 'Watchlist',
    explanation:
        'Stocks you follow. Adding a stock to a watchlist does not buy it.',
  );

  static const GlossaryEntry priceFlash = GlossaryEntry(
    term: 'Price flash',
    explanation:
        'A brief green or red highlight when a price ticks up or down.',
  );

  static const GlossaryEntry quantity = GlossaryEntry(
    term: 'Quantity (Qty)',
    explanation: 'The number of shares in a holding or an order.',
  );

  static const GlossaryEntry realisedPnl = GlossaryEntry(
    term: 'Realised profit or loss',
    explanation:
        'The gain or loss fixed when you sell: the sale amount minus what '
        'you paid for those shares.',
  );

  static const GlossaryEntry executed = GlossaryEntry(
    term: 'Executed',
    explanation:
        'The order went through. Your virtual funds and shares were updated.',
  );

  static const GlossaryEntry rejected = GlossaryEntry(
    term: 'Rejected',
    explanation:
        'The order was not placed, for example because funds or shares were '
        'not enough. Nothing in your account changed.',
  );

  static const GlossaryEntry orderTotal = GlossaryEntry(
    term: 'Total',
    explanation: 'Quantity × price per share for that order.',
  );

  static const GlossaryEntry estimatedOrderValue = GlossaryEntry(
    term: 'Estimated order value',
    explanation:
        'Shares × the live price. The final value uses the price at the '
        'moment you submit.',
  );

  static const GlossaryEntry remainingFunds = GlossaryEntry(
    term: 'Remaining virtual funds',
    explanation: 'What your virtual funds would be after this order.',
  );

  static const GlossaryEntry maxQuantity = GlossaryEntry(
    term: 'Max',
    explanation:
        'The most shares you can buy with your funds, or sell from what you '
        'own.',
  );

  static const GlossaryEntry estimatedProceeds = GlossaryEntry(
    term: 'Estimated proceeds',
    explanation: 'What you would receive for the shares at the live price.',
  );

  /// Every entry, in the order the help sheet lists them.
  static const List<GlossaryEntry> all = [
    ltp,
    change,
    marketOrder,
    averageCost,
    invested,
    currentValue,
    unrealisedPnl,
    availableFunds,
  ];
}

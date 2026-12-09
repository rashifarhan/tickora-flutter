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

import 'package:tickora/core/strings/glossary.dart';
import 'package:tickora/core/strings/glossary_entry.dart';

/// The terms behind each screen's ? button: only the labels and figures that
/// screen shows, in the order they appear on it.
abstract final class ScreenTerms {
  static const List<GlossaryEntry> home = [
    Glossary.totalAccountValue,
    Glossary.overallReturn,
    Glossary.availableFunds,
    Glossary.holdingsValue,
    Glossary.marketBreadth,
    Glossary.ltp,
    Glossary.change,
  ];

  static const List<GlossaryEntry> watchlist = [
    Glossary.watchlist,
    Glossary.ltp,
    Glossary.change,
    Glossary.priceFlash,
  ];

  static const List<GlossaryEntry> markets = [
    Glossary.marketBreadth,
    Glossary.ltp,
    Glossary.change,
    Glossary.priceFlash,
  ];

  static const List<GlossaryEntry> portfolio = [
    Glossary.quantity,
    Glossary.averageCost,
    Glossary.invested,
    Glossary.currentValue,
    Glossary.unrealisedPnl,
    Glossary.realisedPnl,
    Glossary.executed,
    Glossary.rejected,
  ];

  static const List<GlossaryEntry> trade = [
    Glossary.marketOrder,
    Glossary.ltp,
    Glossary.change,
    Glossary.availableFunds,
    Glossary.estimatedOrderValue,
    Glossary.remainingFunds,
    Glossary.maxQuantity,
    Glossary.estimatedProceeds,
  ];

  static const List<GlossaryEntry> orderDetails = [
    Glossary.executed,
    Glossary.rejected,
    Glossary.orderTotal,
    Glossary.realisedPnl,
    Glossary.marketOrder,
  ];
}

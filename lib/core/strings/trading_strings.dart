import 'package:intl/intl.dart';

/// Copy for the buy/sell ticket feature.
///
/// Shared copy stays in `AppStrings`. Messages that mention amounts take
/// already formatted values, so they always show the real numbers.
abstract final class TradingStrings {
  static final NumberFormat _count = NumberFormat('#,##,##0', 'en_IN');

  /// `1,00,000`: whole-share counts with Indian grouping.
  static String count(int value) => _count.format(value);

  static String shares(int value) =>
      value == 1 ? '1 share' : '${count(value)} shares';

  // Side
  static const String buy = 'Buy';
  static const String sell = 'Sell';
  static const String sideLabel = 'Order side';
  static const String marketOrder = 'Market order';

  // Price
  static const String pricePerShare = 'Price per share';
  static const String feedPausedPrice = 'Last price · market paused';

  // Quantity
  static const String quantityLabel = 'Quantity (whole shares)';
  static String maxBuyable(int value) => 'Max buyable: ${count(value)}';
  static String youHold(int value) => 'You hold: ${count(value)}';

  // Inline validation
  static const String quantityEmpty =
      'Enter how many shares you want, as a whole number such as 1 or 10.';
  static const String quantityNotWhole =
      'Enter a whole number of shares, such as 1 or 10. Parts of a share and '
      'other characters are not allowed.';
  static const String quantityZero =
      'Quantity must be at least 1 share. Enter 1 or more.';
  static const String quantityNegative =
      'Quantity cannot be negative. Enter a whole number from 1 upward.';
  static String quantityAboveMax(int max) =>
      'One order can be for at most ${count(max)} shares. Enter a smaller '
      'number.';
  static String insufficientFunds({
    required String need,
    required String have,
    required String shortfall,
  }) =>
      'You need $need but have $have in virtual funds ($shortfall short). '
      'Reduce quantity to continue.';
  static String insufficientShares(int held) =>
      'You own ${shares(held)}. Enter a whole number from 1 to ${count(held)} '
      'to sell.';
  static String noHoldingToSell(String symbol) =>
      'You do not own any $symbol shares, so there is nothing to sell.';

  // Notices
  static const String priceChanged =
      'Price changed while you were entering your order. Review the updated '
      'estimate.';
  static const String marketPaused =
      'The simulated market is paused, so orders cannot be placed right now. '
      'You can submit again when prices resume.';

  // Rejections from the ledger
  static String rejectedInvalidQuantity(int max) => quantityAboveMax(max);
  static const String rejectedUnknownSymbol =
      'This stock is not available in the simulated market.';
  static const String rejectedDuplicate =
      'This order was already placed. Check your orders before trying again.';
  static const String rejectedNotSaved =
      'The order could not be saved, so nothing changed. Try again.';

  // Preview
  static const String previewTitle = 'What this order does';
  static const String simulatedOrder = 'Simulated order';
  static const String previewQuantity = 'Quantity';
  static const String previewTotal = 'Estimated total';
  static const String previewFunds = 'Virtual funds';
  static const String previewHeld = 'Shares held';
  static const String previewProceeds = 'Estimated proceeds';
  static const String previewNotAvailable = '—';
  static const String previewNote =
      'The final price is the live price at the moment you submit, so the '
      'total can differ slightly from this estimate.';
  static String nowToAfter(String now, String after) => '$now → $after';

  // Submit
  static const String placeBuyOrder = 'Place buy order';
  static const String placeSellOrder = 'Place sell order';
  static const String placingOrder = 'Placing order…';

  // Unavailable ticket
  static const String unknownSymbolTitle = 'Stock not found';
  static const String unknownSymbolMessage =
      'This stock is not part of the simulated market. Go back and pick '
      'another one.';
  static const String ledgerUnavailableTitle = 'Your balance could not be read';
  static const String ledgerUnavailableMessage =
      'Virtual funds and holdings could not be loaded, so no order can be '
      'placed. Nothing has changed.';
}

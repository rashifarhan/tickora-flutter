/// Copy for the portfolio, orders and confirmation feature.
///
/// Shared copy stays in `AppStrings`.
abstract final class PortfolioStrings {
  // Segments
  static const String holdingsSegment = 'Holdings';
  static const String ordersSegment = 'Orders';

  // Summary
  static const String holdingsValue = 'Current holdings value';
  static const String virtualFunds = 'Virtual funds';
  static const String invested = 'Invested';
  static const String unrealisedPnl = 'Unrealised P&L';
  static const String valueUnavailable = 'Unavailable';

  // Holdings list
  static const String sortBy = 'Sort by';
  static const String sortPnl = 'P&L ↓';
  static const String sortSymbol = 'Symbol';
  static const String sortCurrentValue = 'Value';
  static const String averageCostTerm = 'What does “Avg. cost” mean?';
  static const String quantityShort = 'Qty';
  static const String averageCost = 'Avg. cost';
  static const String ltp = 'LTP';
  static const String currentValue = 'Current value';

  static const String unrealisedPnlTipTitle = 'What is unrealised P&L?';
  static const String simulatedAccountNote =
      'Simulated account. No real money is involved.';

  static const String holdingsEmptyTitle = 'No holdings yet';
  static const String holdingsEmptyMessage =
      'Shares you buy with virtual funds appear here with their live, '
      'simulated profit or loss.';
  static const String browseMarkets = 'Browse markets';
  static const String holdingsErrorTitle = 'Holdings could not be loaded';
  static const String holdingsErrorMessage =
      'Your saved holdings have not been changed. Try again.';

  // Orders list
  static const String filterAll = 'All';
  static const String filterBuy = 'Buy';
  static const String filterSell = 'Sell';
  static const String sideBuy = 'Buy';
  static const String sideSell = 'Sell';
  static const String statusExecuted = 'Executed';
  static const String price = 'Price';
  static const String total = 'Total';
  static const String realisedPnl = 'Realised P&L';

  /// A label set before its value on the same line, e.g. `Qty: `.
  static String inlineLabel(String label) => '$label: ';

  static const String ordersIntro =
      'Your simulated orders and execution history.';
  static const String today = 'Today';
  static const String yesterday = 'Yesterday';
  static const String ordersFooterNote =
      'Orders execute instantly at the live simulated price. Tap an order to '
      'see its details.';

  static const String ordersEmptyTitle = 'No orders yet';
  static const String ordersEmptyMessage =
      'Orders you place in the simulated market are listed here, newest '
      'first.';
  static const String noBuyOrders = 'No buy orders yet.';
  static const String noSellOrders = 'No sell orders yet.';
  static const String ordersErrorTitle = 'Orders could not be loaded';
  static const String ordersErrorMessage =
      'Your order history has not been changed. Try again.';

  // Confirmation
  static String shareCount(int quantity) =>
      quantity == 1 ? '1 share' : '$quantity shares';
  static String boughtHeadline(int quantity, String symbol) =>
      'Bought ${shareCount(quantity)} of $symbol';
  static String soldHeadline(int quantity, String symbol) =>
      'Sold ${shareCount(quantity)} of $symbol';
  static const String simulatedOrderNote =
      'Simulated order, executed at the live simulated price when you '
      'submitted it.';
  static const String quantity = 'Quantity';
  static const String executionPrice = 'Price per share (execution)';
  static const String orderValue = 'Order value';
  static const String amountDebited = 'Amount debited';
  static const String amountCredited = 'Amount credited';
  static const String sharesAdded = 'Shares added';
  static const String sharesRemoved = 'Shares removed';
  static const String realisedPnlLong = 'Realised profit or loss (P&L)';

  /// `+3` for shares added, `−3` (true minus) for shares removed.
  static String signedShares(int delta) => delta < 0 ? '−${-delta}' : '+$delta';

  static const String executedAt = 'Time';
  static const String virtualFundsNow = 'Virtual funds now';

  static const String viewHoldings = 'View holdings';
  static const String viewOrders = 'View orders';
  static const String backToMarkets = 'Back to markets';

  static const String orderNotFoundTitle = 'Order not found';
  static const String orderNotFoundMessage =
      'This order does not exist. It may have been opened from an old link.';
  static const String orderErrorTitle = 'Order could not be loaded';
  static const String orderErrorMessage =
      'Your order history has not been changed. Try again.';
}

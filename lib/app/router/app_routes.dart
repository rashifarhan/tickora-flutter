/// Route paths. Widgets navigate with these constants and builders, never
/// string literals. Routes carry IDs only, never objects.
abstract final class AppRoutes {
  // Tabs (navigation B).
  static const String home = '/home';
  static const String watchlist = '/watchlist';
  static const String markets = '/markets';
  static const String portfolio = '/portfolio';

  static const String settings = '/settings';

  static const String symbolParam = 'symbol';
  static const String orderIdParam = 'orderId';
  static const String trade = '/trade/:$symbolParam';
  static const String confirmation = '/confirmation/:$orderIdParam';

  /// Query parameter on [portfolio] that opens the Orders segment.
  static const String portfolioViewParam = 'view';
  static const String portfolioOrdersValue = 'orders';

  /// Portfolio tab opened on the Orders segment.
  static const String portfolioOrders =
      '$portfolio?$portfolioViewParam=$portfolioOrdersValue';

  static const String initial = home;

  /// Query parameter on [trade] that opens the ticket on the Sell side.
  static const String sideParam = 'side';
  static const String sellValue = 'sell';

  /// The ticket for [symbol], on Buy unless [sell] (for example from a
  /// holding).
  static String tradeFor(String symbol, {bool sell = false}) =>
      '/trade/${Uri.encodeComponent(symbol)}'
      '${sell ? '?$sideParam=$sellValue' : ''}';

  /// Query parameter on [confirmation] marking a result shown right after
  /// the order, rather than opened later from the history.
  static const String placedParam = 'placed';
  static const String placedValue = '1';

  static String confirmationFor(String orderId, {bool placed = false}) =>
      '/confirmation/${Uri.encodeComponent(orderId)}'
      '${placed ? '?$placedParam=$placedValue' : ''}';
}

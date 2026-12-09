/// Route paths. Widgets navigate with these constants and builders, never
/// string literals. Routes carry IDs only, never objects.
abstract final class AppRoutes {
  static const String watchlist = '/watchlist';
  static const String markets = '/markets';
  static const String holdings = '/holdings';
  static const String orders = '/orders';
  static const String settings = '/settings';

  static const String symbolParam = 'symbol';
  static const String orderIdParam = 'orderId';
  static const String trade = '/trade/:$symbolParam';
  static const String confirmation = '/confirmation/:$orderIdParam';

  static const String initial = watchlist;

  static String tradeFor(String symbol) =>
      '/trade/${Uri.encodeComponent(symbol)}';

  static String confirmationFor(String orderId) =>
      '/confirmation/${Uri.encodeComponent(orderId)}';
}

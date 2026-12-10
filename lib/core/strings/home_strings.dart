/// Copy for the home dashboard feature.
///
/// Shared copy stays in `AppStrings`. Neutral and factual: Home explains the
/// simulation, it never suggests what or when to trade.
abstract final class HomeStrings {
  // Welcome card (beginner guidance)
  static const String welcomeTitle = 'Welcome to Tickora';
  static String welcomeMessage(String startingFunds) =>
      'This is a simulated market. Prices are simulated, and you trade with '
      '$startingFunds in virtual funds. No real money or orders are involved.';
  static const String welcomeDismiss = 'Got it';
  static const String welcomeDismissHint = 'Hide this welcome message';

  // Account summary
  static const String accountValue = 'Total account value';

  /// The hero's small caps label; screen readers get [accountValue].
  static const String accountValueLabel = 'TOTAL ACCOUNT VALUE';
  static String overallLine(String arrow, String amount, String percent) =>
      '$arrow\u00A0$amount ($percent) overall';
  static String overallSemantics(
    String amount,
    String percent,
    String startingFunds,
  ) =>
      'Overall change $amount ($percent) since you started with '
      '$startingFunds';
  static const String virtualFunds = 'Virtual funds';
  static const String holdingsValue = 'Holdings value';
  static const String openPortfolio = 'Open portfolio';
  static const String accountErrorTitle = 'Your account could not be loaded';
  static const String accountErrorMessage =
      'Your virtual funds and holdings have not been changed. Try again.';

  // Paused feed
  static const String pricesPaused =
      'Prices paused. Showing the last simulated prices.';

  // Market pulse
  // En spaces: a little more air between the three counts than a plain
  // space gives, while still allowing a wrap at large text sizes.
  static const String pulseSeparator = '\u2002·\u2002';
  static const String openMarkets = 'Open markets';

  // Watchlist preview
  static const String watchlistTitle = 'My watchlist';
  static const String seeAll = 'See all';
  static const String seeWholeWatchlist = 'See the whole watchlist';
  static String showingCount(int shown, int total) =>
      'Showing $shown of $total stocks';
  static const String noWatchlistsTitle = 'No watchlists yet';
  static const String noWatchlistsMessage =
      'A watchlist is a list of stocks you follow. Adding a stock does not '
      'buy it.';
  static const String emptyWatchlistTitle = 'This list has no stocks';
  static const String emptyWatchlistMessage =
      'Add stocks to follow their simulated prices here.';
  static const String openWatchlists = 'Open watchlists';
  static const String watchlistErrorTitle = 'Watchlist could not be loaded';
  static const String watchlistErrorMessage =
      'Your saved lists have not been changed. Try again.';

  // Recent activity
  static const String recentActivityTitle = 'Recent activity';
  static const String seeAllOrders = 'See all orders';
  static const String noOrders = 'No orders yet. Orders you place appear here.';
  static String bought(int quantity) =>
      quantity == 1 ? 'Bought 1 share' : 'Bought $quantity shares';
  static String sold(int quantity) =>
      quantity == 1 ? 'Sold 1 share' : 'Sold $quantity shares';
  static String triedToBuy(int quantity) =>
      quantity == 1 ? 'Tried to buy 1 share' : 'Tried to buy $quantity shares';
  static String triedToSell(int quantity) => quantity == 1
      ? 'Tried to sell 1 share'
      : 'Tried to sell $quantity shares';
  static const String rejected = 'Rejected';
  static const String ordersErrorTitle = 'Orders could not be loaded';
  static const String ordersErrorMessage =
      'Your order history has not been changed. Try again.';
}

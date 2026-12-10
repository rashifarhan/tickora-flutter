/// All user-facing copy. Widgets never contain string literals.
///
/// Plain language first, then the trading term. Neutral tone: no advice,
/// predictions or urgency.
abstract final class AppStrings {
  static const String appTitle = 'Tickora';

  // Navigation
  static const String navHome = 'Home';
  static const String navWatchlist = 'Watchlist';
  static const String navMarkets = 'Markets';
  static const String navPortfolio = 'Portfolio';

  // Screen titles
  static const String homeTitle = 'Home';

  /// The app's name as Home's header shows it.
  static const String wordmark = 'tickora.';
  static const String watchlistsTitle = 'Watchlists';
  static const String marketsTitle = 'Markets';
  static const String portfolioTitle = 'Portfolio';
  static const String holdingsTitle = 'Holdings';
  static const String ordersTitle = 'Orders';
  static const String orderConfirmationTitle = 'Order placed';
  static const String settingsTitle = 'Settings';

  // Seed data
  static const String defaultWatchlistName = 'My Watchlist';

  // Simulation labels
  static const String simulatedMarket = 'Simulated market';
  static const String virtualFunds = 'Virtual funds';
  static const String simulatedMarketAndFunds =
      'Simulated market · Virtual funds';

  // Guidance
  static String explainTerm(String term) => 'What is $term?';
  static const String close = 'Close';
  static const String openHelp = 'Help: about this screen';
  static const String helpWhatYouCanDo = 'What you can do here';
  static const String helpWords = 'Words on this screen';
  static const String helpSimulated =
      'Prices and funds in Tickora are simulated. No real money is involved.';
  static const String loading = 'Loading';

  // Prices
  static const String priceUnavailable = '—';
  static const String arrowUp = '▲';
  static const String arrowDown = '▼';
  static const String arrowFlat = '•';

  // Generic states
  static const String retry = 'Try again';
  static const String goHome = 'Go to watchlist';
  static const String somethingWentWrong = 'Something went wrong';
  static const String pageNotFoundTitle = 'Page not found';
  static const String pageNotFoundMessage =
      'This screen does not exist. It may have been opened from an old link.';

  // Startup
  static const String startupFailedTitle = 'Tickora could not start';
  static const String startupFailedMessage =
      'Local storage could not be opened. Your saved data has not been '
      'changed. Try again, and restart the device if this keeps happening.';

  // Placeholders until each feature lands (tracked in issues #2–#6).
  static const String comingSoonTitle = 'On its way';
  static const String comingSoonMessage =
      'This screen is being built. The rest of the app already works.';
}

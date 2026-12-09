import 'package:tickora/app/router/app_pages.dart';
import 'package:tickora/app/router/pages/home_pages.dart';
import 'package:tickora/app/router/pages/market_pages.dart';
import 'package:tickora/app/router/pages/portfolio_pages.dart';
import 'package:tickora/app/router/pages/settings_pages.dart';
import 'package:tickora/app/router/pages/trading_pages.dart';
import 'package:tickora/app/router/pages/watchlist_pages.dart';

/// The real screens. Features change their own `*_pages.dart`, not this file.
const AppPages productionPages = AppPages(
  home: homePage,
  watchlist: watchlistPage,
  markets: marketsPage,
  portfolio: portfolioPage,
  trade: tradePage,
  confirmation: confirmationPage,
  settings: settingsPage,
);

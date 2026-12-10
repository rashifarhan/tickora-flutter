import 'package:flutter/widgets.dart';
import 'package:tickora/app/router/placeholder_page.dart';
import 'package:tickora/core/strings/app_strings.dart';

/// Builds the widget for one route. Each feature supplies its builders in
/// `pages/<feature>_pages.dart`, which is where it wires its blocs.
///
/// App-level tests use [AppPages.placeholders] so they test routing and the
/// shell without depending on any feature's data.
final class AppPages {
  const AppPages({
    required this.home,
    required this.watchlist,
    required this.markets,
    required this.portfolio,
    required this.trade,
    required this.confirmation,
    required this.settings,
  });

  const AppPages.placeholders()
    : home = _home,
      watchlist = _watchlist,
      markets = _markets,
      portfolio = _portfolio,
      trade = _trade,
      confirmation = _confirmation,
      settings = _settings;

  final Widget Function() home;
  final Widget Function() watchlist;
  final Widget Function() markets;

  /// `showOrders` opens the Orders segment instead of Holdings.
  final Widget Function({required bool showOrders}) portfolio;

  /// The symbol is already validated against the catalog. `sell` opens the
  /// ticket on the Sell side.
  final Widget Function(String symbol, {required bool sell}) trade;

  final Widget Function(String orderId, {required bool placed}) confirmation;
  final Widget Function() settings;

  static Widget _home() => const PlaceholderPage(title: AppStrings.homeTitle);

  static Widget _watchlist() =>
      const PlaceholderPage(title: AppStrings.watchlistsTitle);

  static Widget _markets() =>
      const PlaceholderPage(title: AppStrings.marketsTitle);

  static Widget _portfolio({required bool showOrders}) => PlaceholderPage(
    title: showOrders ? AppStrings.ordersTitle : AppStrings.portfolioTitle,
  );

  static Widget _trade(String symbol, {required bool sell}) =>
      PlaceholderPage(title: symbol);

  static Widget _confirmation(String orderId, {required bool placed}) =>
      const PlaceholderPage(title: AppStrings.orderConfirmationTitle);

  static Widget _settings() =>
      const PlaceholderPage(title: AppStrings.settingsTitle);
}

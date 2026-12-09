import 'package:tickora/core/constants/stock_info.dart';
import 'package:tickora/core/money/money.dart';

/// The single source of truth for the ten tradable stocks.
///
/// The feed, the database seed and the stock picker all read this list, so a
/// symbol can never exist in one place and not another. Seed prices are
/// illustrative and sit on the NSE ₹0.05 tick grid.
abstract final class StockCatalog {
  static const List<StockInfo> all = [
    StockInfo(
      symbol: 'RELIANCE',
      companyName: 'Reliance Industries',
      seedPrice: Money(143460),
    ),
    StockInfo(
      symbol: 'TCS',
      companyName: 'Tata Consultancy Services',
      seedPrice: Money(383935),
    ),
    StockInfo(symbol: 'INFY', companyName: 'Infosys', seedPrice: Money(172775)),
    StockInfo(
      symbol: 'HDFCBANK',
      companyName: 'HDFC Bank',
      seedPrice: Money(179480),
    ),
    StockInfo(
      symbol: 'ICICIBANK',
      companyName: 'ICICI Bank',
      seedPrice: Money(131910),
    ),
    StockInfo(
      symbol: 'SBIN',
      companyName: 'State Bank of India',
      seedPrice: Money(81545),
    ),
    StockInfo(symbol: 'ITC', companyName: 'ITC', seedPrice: Money(45535)),
    StockInfo(
      symbol: 'LT',
      companyName: 'Larsen & Toubro',
      seedPrice: Money(363350),
    ),
    StockInfo(
      symbol: 'BHARTIARTL',
      companyName: 'Bharti Airtel',
      seedPrice: Money(166655),
    ),
    StockInfo(
      symbol: 'AXISBANK',
      companyName: 'Axis Bank',
      seedPrice: Money(112685),
    ),
  ];

  /// Symbols seeded into the first-launch watchlist.
  static const List<String> defaultWatchlistSymbols = [
    'RELIANCE',
    'TCS',
    'INFY',
    'HDFCBANK',
    'SBIN',
  ];

  static final Map<String, StockInfo> _bySymbol = {
    for (final stock in all) stock.symbol: stock,
  };

  static StockInfo? bySymbol(String symbol) => _bySymbol[symbol];

  static bool contains(String symbol) => _bySymbol.containsKey(symbol);
}

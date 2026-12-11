import 'package:tickora/core/market/market_snapshot.dart';
import 'package:tickora/core/money/bps.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/features/portfolio/domain/entities/holding.dart';
import 'package:tickora/features/portfolio/domain/entities/holding_valuation.dart';
import 'package:tickora/features/portfolio/domain/entities/holdings_sort.dart';
import 'package:tickora/features/portfolio/domain/entities/portfolio_totals.dart';
import 'package:tickora/features/portfolio/domain/entities/portfolio_valuation.dart';

/// Values holdings against a single [MarketSnapshot] in one pass.
///
/// Rows and totals read the same prices, and the totals are accumulated from
/// the rows themselves, so the summary always equals the sum of the rows even
/// while prices tick.
final class ValuePortfolio {
  const ValuePortfolio();

  PortfolioValuation call(
    Iterable<Holding> holdings,
    MarketSnapshot snapshot, {
    HoldingsSort sort = HoldingsSort.pnl,
  }) {
    final rows = <HoldingValuation>[];
    var investedPaise = 0;
    var currentValuePaise = 0;

    for (final holding in holdings) {
      final row = _value(holding, snapshot.quoteOf(holding.symbol)?.ltp);
      rows.add(row);
      investedPaise += row.invested.paise;
      currentValuePaise += row.currentValue.paise;
    }
    rows.sort(sort.compare);

    final invested = Money(investedPaise);
    final pnl = Money(currentValuePaise - investedPaise);
    return PortfolioValuation(
      rows: rows,
      totals: PortfolioTotals(
        invested: invested,
        currentValue: Money(currentValuePaise),
        pnl: pnl,
        pnlBps: Bps.ratio(pnl, invested),
      ),
    );
  }

  static HoldingValuation _value(Holding holding, Money? ltp) {
    final invested = holding.costBasis;
    // Without a price the holding is shown at cost rather than at zero, so a
    // missing quote never reads as a total loss.
    final currentValue = ltp?.times(holding.quantity) ?? invested;
    final pnl = currentValue - invested;
    return HoldingValuation(
      symbol: holding.symbol,
      quantity: holding.quantity,
      averageCost: holding.averageCost,
      ltp: ltp,
      invested: invested,
      currentValue: currentValue,
      pnl: pnl,
      pnlBps: Bps.ratio(pnl, invested),
    );
  }
}

import 'package:equatable/equatable.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/features/portfolio/domain/entities/portfolio_totals.dart';
import 'package:tickora/features/portfolio/domain/entities/portfolio_valuation.dart';

/// The whole simulated account at one moment: virtual funds plus the
/// holdings valued at one market snapshot.
///
/// The holdings figures are the totals of one `ValuePortfolio` pass, so Home
/// and the Portfolio tab always agree to the paisa.
final class AccountSummary extends Equatable {
  const AccountSummary({
    required this.virtualFunds,
    required this.holdings,
    required this.hasHoldings,
  });

  factory AccountSummary.of({
    required Money virtualFunds,
    required PortfolioValuation valuation,
  }) => AccountSummary(
    virtualFunds: virtualFunds,
    holdings: valuation.totals,
    hasHoldings: !valuation.isEmpty,
  );

  /// Cash available for simulated purchases.
  final Money virtualFunds;

  /// Invested, current value and unrealised P&L of every holding.
  final PortfolioTotals holdings;

  final bool hasHoldings;

  /// Virtual funds plus what the holdings are worth at the latest price.
  Money get accountValue => virtualFunds + holdings.currentValue;

  @override
  List<Object> get props => [virtualFunds, holdings, hasHoldings];
}

import 'package:equatable/equatable.dart';
import 'package:tickora/core/money/bps.dart';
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
    required this.startingFunds,
  });

  factory AccountSummary.of({
    required Money virtualFunds,
    required PortfolioValuation valuation,
    required Money startingFunds,
  }) => AccountSummary(
    virtualFunds: virtualFunds,
    holdings: valuation.totals,
    hasHoldings: !valuation.isEmpty,
    startingFunds: startingFunds,
  );

  /// Cash available for simulated purchases.
  final Money virtualFunds;

  /// Invested, current value and unrealised P&L of every holding.
  final PortfolioTotals holdings;

  final bool hasHoldings;

  /// The virtual funds the account was opened with. The overall change is
  /// measured against it.
  final Money startingFunds;

  /// Virtual funds plus what the holdings are worth at the latest price.
  Money get accountValue => virtualFunds + holdings.currentValue;

  /// How far the account value is from [startingFunds]: realised P&L of
  /// past sells plus the unrealised P&L of what is still held.
  Money get overallChange => accountValue - startingFunds;

  /// [overallChange] as a share of [startingFunds], rounded by the shared
  /// rule. Display only; 0 when there were no starting funds.
  Bps get overallChangeBps => Bps.ratio(overallChange, startingFunds);

  @override
  List<Object> get props => [
    virtualFunds,
    holdings,
    hasHoldings,
    startingFunds,
  ];
}

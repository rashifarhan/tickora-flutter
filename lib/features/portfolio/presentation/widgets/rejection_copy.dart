import 'package:tickora/core/money/money_format.dart';
import 'package:tickora/core/strings/portfolio_strings.dart';
import 'package:tickora/features/trading/domain/entities/rejected_order.dart';
import 'package:tickora/features/trading/domain/entities/rejection_reason.dart';

/// Plain-language copy for a rejected order, built from its real amounts.
abstract final class RejectionCopy {
  /// The full reason on the result screen.
  static String reason(RejectedOrder order) => switch (order.reason) {
    NotEnoughFunds(:final required, :final available, :final shortfall) =>
      PortfolioStrings.notEnoughFundsReason(
        needed: MoneyFormat.rupees(required),
        available: MoneyFormat.rupees(available),
        shortfall: MoneyFormat.rupees(shortfall),
      ),
    NotEnoughShares(held: 0) => PortfolioStrings.noSharesReason(order.symbol),
    NotEnoughShares(:final held) => PortfolioStrings.notEnoughSharesReason(
      held,
      order.quantity,
    ),
    MarketWasPaused() => PortfolioStrings.marketPausedReason,
  };

  /// The short reason on an order card.
  static String short(RejectionReason reason) => switch (reason) {
    NotEnoughFunds() => PortfolioStrings.notEnoughFundsShort,
    NotEnoughShares() => PortfolioStrings.notEnoughSharesShort,
    MarketWasPaused() => PortfolioStrings.marketPausedShort,
  };
}

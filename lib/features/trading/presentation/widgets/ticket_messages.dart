import 'package:tickora/core/money/money_format.dart';
import 'package:tickora/core/result/failure.dart';
import 'package:tickora/core/strings/trading_strings.dart';
import 'package:tickora/features/trading/domain/entities/rejection_reason.dart';
import 'package:tickora/features/trading/domain/order_failure.dart';
import 'package:tickora/features/trading/presentation/bloc/ticket_validation.dart';

/// Turns validation results and ledger failures into actionable copy built
/// from the real amounts.
abstract final class TicketMessages {
  /// Null when the input is valid.
  static String? validation(TicketValidation validation, String symbol) =>
      switch (validation) {
        TicketValid() => null,
        QuantityEmpty() => TradingStrings.quantityEmpty,
        QuantityNotWhole() => TradingStrings.quantityNotWhole,
        QuantityZero() => TradingStrings.quantityZero,
        QuantityNegative() => TradingStrings.quantityNegative,
        QuantityAboveMax(:final max) => TradingStrings.quantityAboveMax(max),
        FundsShort(:final required, :final available, :final shortfall) =>
          TradingStrings.insufficientFunds(
            need: MoneyFormat.rupees(required),
            have: MoneyFormat.rupees(available),
            shortfall: MoneyFormat.rupees(shortfall),
          ),
        SharesShort(:final held) => TradingStrings.insufficientShares(held),
        NoHoldingToSell() => TradingStrings.noHoldingToSell(symbol),
      };

  /// A short reason beside the disabled submit button; the full message
  /// stays under the quantity field. Null when the input is valid.
  static String? blockedReason(TicketValidation validation) =>
      switch (validation) {
        TicketValid() => null,
        QuantityEmpty() ||
        QuantityNotWhole() ||
        QuantityZero() ||
        QuantityNegative() ||
        QuantityAboveMax() => TradingStrings.blockedQuantity,
        FundsShort() => TradingStrings.blockedFunds,
        SharesShort() => TradingStrings.blockedShares,
        NoHoldingToSell() => TradingStrings.blockedNoHolding,
      };

  /// Why the ledger did not execute the order. Nothing changed in any case.
  static String rejection(Failure failure, String symbol) => switch (failure) {
    final OrderFailure orderFailure => switch (orderFailure) {
      InvalidQuantity(:final max) => TradingStrings.quantityAboveMax(max),
      InsufficientFunds(:final required, :final available, :final shortfall) =>
        TradingStrings.insufficientFunds(
          need: MoneyFormat.rupees(required),
          have: MoneyFormat.rupees(available),
          shortfall: MoneyFormat.rupees(shortfall),
        ),
      InsufficientShares(held: 0) => TradingStrings.noHoldingToSell(symbol),
      InsufficientShares(:final held) => TradingStrings.insufficientShares(
        held,
      ),
      UnknownSymbol() => TradingStrings.rejectedUnknownSymbol,
      MarketPaused() => TradingStrings.marketPaused,
      DuplicateOrder() => TradingStrings.rejectedDuplicate,
      OrderNotSaved() => TradingStrings.rejectedNotSaved,
      OrderRejected(:final order) => switch (order.reason) {
        NotEnoughFunds(:final required, :final available, :final shortfall) =>
          TradingStrings.insufficientFunds(
            need: MoneyFormat.rupees(required),
            have: MoneyFormat.rupees(available),
            shortfall: MoneyFormat.rupees(shortfall),
          ),
        NotEnoughShares(held: 0) => TradingStrings.noHoldingToSell(symbol),
        NotEnoughShares(:final held) => TradingStrings.insufficientShares(held),
        MarketWasPaused() => TradingStrings.marketPaused,
      },
    },
    _ => TradingStrings.rejectedNotSaved,
  };
}

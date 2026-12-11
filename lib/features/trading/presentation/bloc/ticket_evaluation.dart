import 'package:equatable/equatable.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/result/result.dart';
import 'package:tickora/features/trading/domain/entities/ledger_change.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';
import 'package:tickora/features/trading/domain/order_failure.dart';
import 'package:tickora/features/trading/domain/usecases/order_rules.dart';
import 'package:tickora/features/trading/domain/usecases/quantity_limits.dart';
import 'package:tickora/features/trading/presentation/bloc/ticket_validation.dart';

/// The ticket's validation and preview for one input at one price.
///
/// It runs the same [OrderRules] the ledger runs, so the preview shows
/// exactly what the order would do if it executed at this price.
final class TicketEvaluation extends Equatable {
  const TicketEvaluation({
    required this.validation,
    required this.quantity,
    required this.estimatedTotal,
    required this.change,
    required this.maxBuyable,
    required this.maxForSide,
    required this.stepUp,
    required this.stepDown,
  });

  /// Evaluates [input] (the raw text of the quantity field).
  factory TicketEvaluation.of({
    required OrderSide side,
    required String input,
    required Money price,
    required Money balance,
    required int heldQuantity,
    required Money heldCostBasis,
    required int maxQuantity,
  }) {
    int maxOn(OrderSide side) => QuantityLimits.maxFor(
      side: side,
      price: price,
      balance: balance,
      heldQuantity: heldQuantity,
      maxQuantity: maxQuantity,
    );
    final maxBuyable = maxOn(OrderSide.buy);
    final maxForSide = maxOn(side);
    final typed = _typedWholeNumber(input, maxQuantity);
    TicketEvaluation build({
      required TicketValidation validation,
      required int? quantity,
      required Money? estimatedTotal,
      required LedgerChange? change,
    }) => TicketEvaluation(
      validation: validation,
      quantity: quantity,
      estimatedTotal: estimatedTotal,
      change: change,
      maxBuyable: maxBuyable,
      maxForSide: maxForSide,
      stepUp: QuantityLimits.stepUp(typed, limit: maxForSide),
      stepDown: QuantityLimits.stepDown(typed, limit: maxForSide),
    );
    TicketEvaluation invalid(TicketValidation validation, {int? quantity}) =>
        build(
          validation: validation,
          quantity: quantity,
          estimatedTotal: quantity == null ? null : price.times(quantity),
          change: null,
        );

    if (side == OrderSide.sell && heldQuantity == 0) {
      return invalid(const NoHoldingToSell());
    }
    final (:quantity, :problem) = _parse(input, maxQuantity);
    if (quantity == null) return invalid(problem);

    final outcome = OrderRules.apply(
      side: side,
      quantity: quantity,
      price: price,
      balance: balance,
      heldQuantity: heldQuantity,
      heldCostBasis: heldCostBasis,
      maxQuantity: maxQuantity,
    );
    return switch (outcome) {
      Ok(value: final change) => build(
        validation: const TicketValid(),
        quantity: quantity,
        estimatedTotal: change.value,
        change: change,
      ),
      Err(failure: InsufficientFunds(:final required, :final available)) =>
        invalid(
          FundsShort(required: required, available: available),
          quantity: quantity,
        ),
      Err(failure: InsufficientShares(:final requested, :final held)) =>
        invalid(
          SharesShort(requested: requested, held: held),
          quantity: quantity,
        ),
      // Parsing already enforced 1..max; any other rule failure means the
      // quantity cannot be accepted as entered.
      Err() => invalid(QuantityAboveMax(maxQuantity)),
    };
  }

  static final RegExp _digits = RegExp(r'^\d+$');
  static final RegExp _negativeNumber = RegExp(r'^-\d+([.,]\d+)?$');
  static final RegExp _zeroDigits = RegExp(r'^[0.,-]+$');

  /// The whole number in [input] for the stepper to count from, or null
  /// when there is none. Digits too long for an int count as above [max].
  static int? _typedWholeNumber(String input, int max) {
    final text = input.trim();
    if (!_digits.hasMatch(text)) return null;
    return int.tryParse(text) ?? max + 1;
  }

  /// A whole quantity in 1..[max], or null with the reason it is not one.
  static ({int? quantity, TicketValidation problem}) _parse(
    String input,
    int max,
  ) {
    ({int? quantity, TicketValidation problem}) reject(
      TicketValidation problem,
    ) => (quantity: null, problem: problem);

    final text = input.trim();
    if (text.isEmpty) return reject(const QuantityEmpty());
    if (_negativeNumber.hasMatch(text)) {
      return reject(
        _zeroDigits.hasMatch(text)
            ? const QuantityZero()
            : const QuantityNegative(),
      );
    }
    if (!_digits.hasMatch(text)) return reject(const QuantityNotWhole());
    // All digits but too long for an int: certainly above the maximum.
    final quantity = int.tryParse(text);
    if (quantity == null || quantity > max) {
      return reject(QuantityAboveMax(max));
    }
    if (quantity == 0) return reject(const QuantityZero());
    return (quantity: quantity, problem: const TicketValid());
  }

  final TicketValidation validation;

  /// The parsed whole quantity, when the input is one in range.
  final int? quantity;

  /// `price × quantity`, shown even when funds or shares fall short.
  final Money? estimatedTotal;

  /// What the order would do; null unless [validation] is valid.
  final LedgerChange? change;

  /// Whole shares the balance can pay for at this price, capped at the
  /// per-order maximum.
  final int maxBuyable;

  /// What the Max control fills in: [maxBuyable] on a buy, the shares held
  /// on a sell (capped the same way). 0 when nothing can be traded.
  final int maxForSide;

  /// The quantity one tap on + sets, or null when + is unavailable.
  final int? stepUp;

  /// The quantity one tap on − sets, or null when − is unavailable.
  final int? stepDown;

  @override
  List<Object?> get props => [
    validation,
    quantity,
    estimatedTotal,
    change,
    maxBuyable,
    maxForSide,
    stepUp,
    stepDown,
  ];
}

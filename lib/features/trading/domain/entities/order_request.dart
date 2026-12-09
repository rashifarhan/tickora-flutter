import 'package:equatable/equatable.dart';
import 'package:tickora/features/trading/domain/entities/order_side.dart';

/// What the user asked for. The execution price is not part of the request:
/// the repository reads it from the single market feed at submission.
final class OrderRequest extends Equatable {
  const OrderRequest({
    required this.clientOrderId,
    required this.symbol,
    required this.side,
    required this.quantity,
  });

  /// Generated once when the ticket opens; a repeat submit with the same id
  /// is rejected as a duplicate instead of executing twice.
  final String clientOrderId;

  final String symbol;
  final OrderSide side;

  /// Whole shares.
  final int quantity;

  @override
  List<Object> get props => [clientOrderId, symbol, side, quantity];
}

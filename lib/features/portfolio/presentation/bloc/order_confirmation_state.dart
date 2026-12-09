import 'package:equatable/equatable.dart';
import 'package:tickora/core/result/failure.dart';
import 'package:tickora/features/trading/domain/entities/trade_order.dart';

/// The executed order the confirmation screen describes.
sealed class OrderConfirmationState extends Equatable {
  const OrderConfirmationState();
}

final class OrderConfirmationLoading extends OrderConfirmationState {
  const OrderConfirmationLoading();

  @override
  List<Object> get props => const [];
}

final class OrderConfirmationLoaded extends OrderConfirmationState {
  const OrderConfirmationLoaded(this.order);

  final TradeOrder order;

  @override
  List<Object> get props => [order];
}

/// No order has this id (an old or mistyped link).
final class OrderConfirmationNotFound extends OrderConfirmationState {
  const OrderConfirmationNotFound();

  @override
  List<Object> get props => const [];
}

/// The ledger could not be read; retrying may help.
final class OrderConfirmationFailed extends OrderConfirmationState {
  const OrderConfirmationFailed(this.failure);

  final Failure failure;

  @override
  List<Object> get props => [failure];
}

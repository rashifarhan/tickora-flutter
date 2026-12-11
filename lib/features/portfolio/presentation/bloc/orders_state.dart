import 'package:equatable/equatable.dart';
import 'package:tickora/core/result/failure.dart';
import 'package:tickora/features/orders/domain/entities/order_history_entry.dart';
import 'package:tickora/features/portfolio/domain/entities/order_day_group.dart';
import 'package:tickora/features/portfolio/domain/entities/order_filter.dart';

/// What the Orders segment shows.
sealed class OrdersState extends Equatable {
  const OrdersState();
}

final class OrdersLoading extends OrdersState {
  const OrdersLoading();

  @override
  List<Object> get props => const [];
}

/// No order has ever been placed.
final class OrdersEmpty extends OrdersState {
  const OrdersEmpty();

  @override
  List<Object> get props => const [];
}

final class OrdersFailed extends OrdersState {
  const OrdersFailed(this.failure);

  final Failure failure;

  @override
  List<Object> get props => [failure];
}

/// At least one order exists. [orders] holds those matching [filter],
/// newest first, and may be empty when none match; [days] holds the same
/// orders split by local calendar day.
final class OrdersLoaded extends OrdersState {
  OrdersLoaded({
    required this.filter,
    required List<OrderHistoryEntry> orders,
    required List<OrderDayGroup> days,
  }) : orders = List.unmodifiable(orders),
       days = List.unmodifiable(days);

  final OrderFilter filter;
  final List<OrderHistoryEntry> orders;
  final List<OrderDayGroup> days;

  @override
  List<Object> get props => [filter, orders, days];
}

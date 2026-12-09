import 'package:equatable/equatable.dart';
import 'package:tickora/core/result/failure.dart';
import 'package:tickora/features/trading/domain/entities/trade_order.dart';

/// What the recent-orders section on Home shows.
sealed class RecentOrdersState extends Equatable {
  const RecentOrdersState();
}

final class RecentOrdersLoading extends RecentOrdersState {
  const RecentOrdersLoading();

  @override
  List<Object> get props => const [];
}

final class RecentOrdersFailed extends RecentOrdersState {
  const RecentOrdersFailed(this.failure);

  final Failure failure;

  @override
  List<Object> get props => [failure];
}

/// No order has ever been placed.
final class RecentOrdersEmpty extends RecentOrdersState {
  const RecentOrdersEmpty();

  @override
  List<Object> get props => const [];
}

/// The newest executed orders, newest first.
final class RecentOrdersReady extends RecentOrdersState {
  RecentOrdersReady(List<TradeOrder> orders)
    : orders = List.unmodifiable(orders);

  final List<TradeOrder> orders;

  @override
  List<Object> get props => [orders];
}

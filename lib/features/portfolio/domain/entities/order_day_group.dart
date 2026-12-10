import 'package:equatable/equatable.dart';
import 'package:tickora/features/orders/domain/entities/order_history_entry.dart';
import 'package:tickora/features/portfolio/domain/entities/order_day.dart';

/// The history entries (executed or rejected) of one local calendar date,
/// newest first.
final class OrderDayGroup extends Equatable {
  OrderDayGroup({
    required this.date,
    required this.day,
    required List<OrderHistoryEntry> orders,
  }) : orders = List.unmodifiable(orders);

  /// Local midnight of the date the orders were executed on.
  final DateTime date;

  /// How [date] relates to today, which decides its heading.
  final OrderDay day;

  final List<OrderHistoryEntry> orders;

  @override
  List<Object> get props => [date, day, orders];
}

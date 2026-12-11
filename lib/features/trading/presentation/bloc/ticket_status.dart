import 'package:equatable/equatable.dart';
import 'package:tickora/core/result/failure.dart';

/// Where the ticket is in its submit cycle.
sealed class TicketStatus extends Equatable {
  const TicketStatus();

  @override
  List<Object> get props => const [];
}

final class TicketEditing extends TicketStatus {
  const TicketEditing();
}

final class TicketSubmitting extends TicketStatus {
  const TicketSubmitting();
}

/// Committed. The screen navigates to the confirmation for [orderId].
final class TicketSucceeded extends TicketStatus {
  const TicketSucceeded(this.orderId);

  final String orderId;

  @override
  List<Object> get props => [orderId];
}

/// The ledger rejected the order or could not save it. Nothing changed.
final class TicketRejected extends TicketStatus {
  const TicketRejected(this.failure);

  final Failure failure;

  @override
  List<Object> get props => [failure];
}

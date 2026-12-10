import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/core/result/failure.dart';
import 'package:tickora/core/result/result.dart';
import 'package:tickora/features/orders/domain/repositories/order_history_repository.dart';
import 'package:tickora/features/portfolio/presentation/bloc/order_confirmation_state.dart';

/// Reads one order result (executed or rejected) by id. The route carries
/// only the id, so the screen always shows what the ledger recorded.
class OrderConfirmationCubit extends Cubit<OrderConfirmationState> {
  OrderConfirmationCubit({required this._orderId, required this._repository})
    : super(const OrderConfirmationLoading()) {
    unawaited(load());
  }

  final String _orderId;
  final OrderHistoryRepository _repository;

  /// Reads the order; also used to retry after a storage failure.
  Future<void> load() async {
    if (state is! OrderConfirmationLoading) {
      emit(const OrderConfirmationLoading());
    }
    final result = await _repository.entryById(_orderId);
    if (isClosed) return;
    emit(switch (result) {
      Ok(:final value) => OrderConfirmationLoaded(value),
      Err(failure: NotFoundFailure()) => const OrderConfirmationNotFound(),
      Err(:final failure) => OrderConfirmationFailed(failure),
    });
  }
}

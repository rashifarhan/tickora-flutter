import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/core/logging/app_logger.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/result/failure.dart';
import 'package:tickora/core/result/result.dart';
import 'package:tickora/features/portfolio/presentation/bloc/virtual_funds_state.dart';
import 'package:tickora/features/trading/domain/repositories/wallet_repository.dart';

/// Follows the committed virtual-funds balance.
class VirtualFundsCubit extends Cubit<VirtualFundsState> {
  VirtualFundsCubit(WalletRepository walletRepository)
    : super(const VirtualFundsLoading()) {
    _subscription = walletRepository.watchBalance().listen(
      _onBalance,
      onError: _onStreamError,
    );
  }

  late final StreamSubscription<Result<Money>> _subscription;

  void _onBalance(Result<Money> result) => emit(switch (result) {
    Ok(:final value) => VirtualFundsLoaded(value),
    Err(:final failure) => VirtualFundsFailed(failure),
  });

  // Errors are expected as Err values; this guards a broken implementation.
  void _onStreamError(Object error, StackTrace stackTrace) {
    AppLogger.error('Wallet stream failed', error, stackTrace);
    emit(VirtualFundsFailed(StorageFailure(error)));
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    await super.close();
  }
}

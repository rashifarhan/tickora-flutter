import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/core/result/result.dart';
import 'package:tickora/features/portfolio/domain/entities/holding.dart';
import 'package:tickora/features/portfolio/domain/repositories/holdings_repository.dart';
import 'package:tickora/features/portfolio/presentation/bloc/held_shares_state.dart';

/// Shares held per symbol right now, for the order result's "you own now"
/// line. Changes only when an order commits, never on a tick.
class HeldSharesCubit extends Cubit<HeldSharesState> {
  HeldSharesCubit(this._repository) : super(const HeldSharesLoading()) {
    _subscription = _repository.watchHoldings().listen(
      _onHoldings,
      onError: (Object _) => _show(const HeldSharesUnavailable()),
    );
  }

  final HoldingsRepository _repository;
  StreamSubscription<Result<List<Holding>>>? _subscription;

  void _onHoldings(Result<List<Holding>> result) => _show(switch (result) {
    Ok(:final value) => HeldSharesKnown({
      for (final holding in value) holding.symbol: holding.quantity,
    }),
    Err() => const HeldSharesUnavailable(),
  });

  void _show(HeldSharesState state) {
    if (!isClosed) emit(state);
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}

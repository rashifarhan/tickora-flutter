import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/core/market/market_repository.dart';
import 'package:tickora/core/market/market_snapshot.dart';

/// App-scoped holder of the latest [MarketSnapshot].
///
/// Never wrap a list or screen in a builder on this cubit: rows select their
/// own quote (see `LivePriceText`), so a tick rebuilds only that row.
class MarketCubit extends Cubit<MarketSnapshot> {
  MarketCubit(this._repository) : super(_repository.snapshot) {
    _subscription = _repository.snapshots.listen(emit);
  }

  final MarketRepository _repository;
  late final StreamSubscription<MarketSnapshot> _subscription;

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}

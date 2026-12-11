import 'package:tickora/core/result/result.dart';
import 'package:tickora/features/portfolio/domain/entities/holding.dart';

/// Read side of the ledger's holdings.
abstract interface class HoldingsRepository {
  /// Emits every holding (sorted by symbol) on listen, then again after every
  /// committed order. Errs with a `StorageFailure` if it cannot be read.
  Stream<Result<List<Holding>>> watchHoldings();
}

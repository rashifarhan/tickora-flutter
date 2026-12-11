import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/result/result.dart';

/// The virtual-funds balance.
abstract interface class WalletRepository {
  /// Emits the current balance on listen, then again after every committed
  /// order. Errs with a `StorageFailure` if it cannot be read.
  Stream<Result<Money>> watchBalance();
}

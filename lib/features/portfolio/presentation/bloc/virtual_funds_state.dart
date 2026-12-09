import 'package:equatable/equatable.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/result/failure.dart';

/// The virtual-funds balance as the portfolio screens show it.
sealed class VirtualFundsState extends Equatable {
  const VirtualFundsState();
}

final class VirtualFundsLoading extends VirtualFundsState {
  const VirtualFundsLoading();

  @override
  List<Object> get props => const [];
}

final class VirtualFundsLoaded extends VirtualFundsState {
  const VirtualFundsLoaded(this.balance);

  final Money balance;

  @override
  List<Object> get props => [balance];
}

final class VirtualFundsFailed extends VirtualFundsState {
  const VirtualFundsFailed(this.failure);

  final Failure failure;

  @override
  List<Object> get props => [failure];
}

import 'package:equatable/equatable.dart';
import 'package:tickora/core/result/failure.dart';
import 'package:tickora/features/home/domain/entities/account_summary.dart';

/// What the account summary on Home shows.
sealed class AccountSummaryState extends Equatable {
  const AccountSummaryState();
}

final class AccountSummaryLoading extends AccountSummaryState {
  const AccountSummaryLoading();

  @override
  List<Object> get props => const [];
}

/// The wallet or the holdings could not be read.
final class AccountSummaryFailed extends AccountSummaryState {
  const AccountSummaryFailed(this.failure);

  final Failure failure;

  @override
  List<Object> get props => [failure];
}

/// The account valued at the latest market snapshot.
final class AccountSummaryReady extends AccountSummaryState {
  const AccountSummaryReady({
    required this.summary,
    required this.pricesPaused,
  });

  final AccountSummary summary;

  /// The feed is paused, so holdings are valued at their last valid prices.
  final bool pricesPaused;

  @override
  List<Object> get props => [summary, pricesPaused];
}

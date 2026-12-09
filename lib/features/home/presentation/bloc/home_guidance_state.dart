import 'package:equatable/equatable.dart';
import 'package:tickora/features/home/domain/entities/home_audience.dart';

/// Which beginner guidance Home shows, and for whom. Presentation only:
/// nothing here changes a figure, a rule or an order.
sealed class HomeGuidanceState extends Equatable {
  const HomeGuidanceState();
}

/// The dismissal flag or the ledger has not answered yet.
final class HomeGuidanceLoading extends HomeGuidanceState {
  const HomeGuidanceLoading();

  @override
  List<Object> get props => const [];
}

final class HomeGuidanceReady extends HomeGuidanceState {
  const HomeGuidanceReady({required this.audience, required this.showWelcome});

  final HomeAudience audience;

  /// False once the user dismissed the welcome card.
  final bool showWelcome;

  @override
  List<Object> get props => [audience, showWelcome];
}

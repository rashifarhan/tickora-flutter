import 'package:equatable/equatable.dart';

/// Live numbers for the diagnostics screen. Published at most once a second.
final class FeedMetrics extends Equatable {
  const FeedMetrics({
    required this.configuredTicksPerSecond,
    required this.measuredTicksPerSecond,
    required this.feedInstances,
    required this.activeSubscribers,
  });

  final int configuredTicksPerSecond;

  /// Ticks counted over the last rolling second.
  final int measuredTicksPerSecond;

  /// Must always be 1; anything else is a bug.
  final int feedInstances;

  final int activeSubscribers;

  @override
  List<Object> get props => [
    configuredTicksPerSecond,
    measuredTicksPerSecond,
    feedInstances,
    activeSubscribers,
  ];
}

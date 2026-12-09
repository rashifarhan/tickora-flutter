import 'package:tickora/core/result/result.dart';

/// Remembers which beginner guidance on Home the user has dismissed, across
/// restarts. Guidance is presentation only: nothing here affects trading.
abstract interface class HomeGuidanceStore {
  /// True once the welcome card was dismissed; false if never.
  Future<Result<bool>> readWelcomeDismissed();

  Future<Result<void>> dismissWelcome();
}

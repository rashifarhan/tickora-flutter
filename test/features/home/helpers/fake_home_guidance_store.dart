import 'package:tickora/core/result/failure.dart';
import 'package:tickora/core/result/result.dart';
import 'package:tickora/features/home/domain/repositories/home_guidance_store.dart';

/// In-memory [HomeGuidanceStore]. Survives a rebuilt screen, like the real
/// preferences survive a restart.
final class FakeHomeGuidanceStore implements HomeGuidanceStore {
  FakeHomeGuidanceStore({this.welcomeDismissed = false});

  bool welcomeDismissed;

  /// When set, reads and writes err with this and change nothing.
  Failure? failure;

  @override
  Future<Result<bool>> readWelcomeDismissed() async => switch (failure) {
    final failure? => Err(failure),
    null => Ok(welcomeDismissed),
  };

  @override
  Future<Result<void>> dismissWelcome() async {
    if (failure case final failure?) return Err(failure);
    welcomeDismissed = true;
    return const Ok(null);
  }
}

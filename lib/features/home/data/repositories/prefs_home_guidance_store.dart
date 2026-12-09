import 'package:shared_preferences/shared_preferences.dart';
import 'package:tickora/core/logging/app_logger.dart';
import 'package:tickora/core/result/failure.dart';
import 'package:tickora/core/result/result.dart';
import 'package:tickora/features/home/domain/repositories/home_guidance_store.dart';

/// [HomeGuidanceStore] in shared preferences.
///
/// The instance is fetched lazily, so registering this store needs no async
/// startup step.
final class PrefsHomeGuidanceStore implements HomeGuidanceStore {
  PrefsHomeGuidanceStore({this._preferences = SharedPreferences.getInstance});

  static const String _welcomeDismissedKey = 'home.welcomeDismissed';

  final Future<SharedPreferences> Function() _preferences;

  @override
  Future<Result<bool>> readWelcomeDismissed() async {
    try {
      final preferences = await _preferences();
      return Ok(preferences.getBool(_welcomeDismissedKey) ?? false);
    } on Exception catch (error, stackTrace) {
      AppLogger.error('Home guidance could not be read', error, stackTrace);
      return Err(StorageFailure(error));
    }
  }

  @override
  Future<Result<void>> dismissWelcome() async {
    try {
      final preferences = await _preferences();
      final saved = await preferences.setBool(_welcomeDismissedKey, true);
      return saved
          ? const Ok(null)
          : Err(StorageFailure(StateError('Preference not saved')));
    } on Exception catch (error, stackTrace) {
      AppLogger.error('Home guidance could not be saved', error, stackTrace);
      return Err(StorageFailure(error));
    }
  }
}

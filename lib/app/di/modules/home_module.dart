import 'package:get_it/get_it.dart';
import 'package:tickora/app/di/app_provider.dart';
import 'package:tickora/features/home/data/repositories/prefs_home_guidance_store.dart';
import 'package:tickora/features/home/domain/repositories/home_guidance_store.dart';

/// Registers the home dashboard's own store. Everything else Home shows is
/// read through repositories the other modules already register.
void registerHomeModule(GetIt locator) {
  locator.registerLazySingleton<HomeGuidanceStore>(PrefsHomeGuidanceStore.new);
}

/// Blocs this feature provides above the router. Empty if none.
List<AppProvider> homeAppProviders(GetIt locator) => const [];

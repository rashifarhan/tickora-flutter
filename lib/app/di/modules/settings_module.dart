import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:tickora/app/di/app_provider.dart';
import 'package:tickora/features/settings/data/repositories/prefs_settings_repository.dart';
import 'package:tickora/features/settings/domain/repositories/settings_repository.dart';
import 'package:tickora/features/settings/presentation/bloc/settings_cubit.dart';

/// Registers preferences and the app-scoped settings cubit.
void registerSettingsModule(GetIt locator) {
  locator.registerLazySingleton<SettingsRepository>(
    PrefsSettingsRepository.new,
  );
}

/// The settings cubit sits above the router: the app root reads the theme
/// mode from it and the Settings screen changes it.
List<AppProvider> settingsAppProviders(GetIt locator) => [
  BlocProvider<SettingsCubit>(
    lazy: false,
    create: (_) {
      final cubit = SettingsCubit(locator<SettingsRepository>());
      unawaited(cubit.load());
      return cubit;
    },
  ),
];

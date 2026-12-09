import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:tickora/app/router/app_router.dart';
import 'package:tickora/core/clock/clock.dart';
import 'package:tickora/core/database/app_database.dart';

/// The composition root. This is the only place that touches the service
/// locator; everything else receives its dependencies through constructors.
final GetIt _locator = GetIt.instance;

/// Registers app-wide singletons. Feature repositories and the market feed
/// are added here as their issues land.
Future<void> configureDependencies({
  required AppDatabase database,
  required Clock clock,
}) async {
  await _locator.reset();
  _locator
    ..registerSingleton<Clock>(clock)
    ..registerSingleton<AppDatabase>(database, dispose: (db) => db.close())
    ..registerSingleton<GoRouter>(
      createAppRouter(),
      dispose: (router) => router.dispose(),
    );
}

/// Forgets every registration without disposing it. Used to roll back a
/// failed startup, which closes what it opened itself.
Future<void> discardDependencies() => _locator.reset(dispose: false);

/// Disposes every registration (database, router) and clears the locator.
Future<void> disposeDependencies() => _locator.reset();

/// Resolves a registered dependency. Only `app/` may call this.
T resolve<T extends Object>() => _locator<T>();

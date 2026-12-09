import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tickora/app/app.dart';
import 'package:tickora/app/app_bloc_observer.dart';
import 'package:tickora/app/di/injection.dart';
import 'package:tickora/app/startup_failure_app.dart';
import 'package:tickora/core/clock/system_clock.dart';
import 'package:tickora/core/database/app_database.dart';
import 'package:tickora/core/database/database_factory_provider.dart';
import 'package:tickora/core/logging/app_logger.dart';
import 'package:uuid/uuid.dart';

/// Starts the app: global error handlers, storage, dependencies, first frame.
///
/// If the database cannot be opened the user sees a retry screen instead of
/// a crash, and nothing on disk is deleted.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  _installErrorHandlers();

  const clock = SystemClock();
  const uuid = Uuid();

  try {
    final factory = DatabaseFactoryProvider.forCurrentPlatform();
    final database = await AppDatabase.open(
      factory: factory,
      path: await DatabaseFactoryProvider.databasePath(factory),
      clock: clock,
      newId: uuid.v4,
    );
    await configureDependencies(database: database, clock: clock);
  } on Object catch (error, stackTrace) {
    AppLogger.error(
      'Startup failed: database could not be opened',
      error,
      stackTrace,
    );
    runApp(StartupFailureApp(onRetry: () => unawaited(bootstrap())));
    return;
  }

  runApp(TickoraApp(router: resolve<GoRouter>()));
}

void _installErrorHandlers() {
  if (kDebugMode) Bloc.observer = const AppBlocObserver();

  FlutterError.onError = (details) {
    AppLogger.error('Flutter error', details.exception, details.stack);
    if (kDebugMode) FlutterError.presentError(details);
  };

  PlatformDispatcher.instance.onError = (error, stackTrace) {
    AppLogger.error('Uncaught async error', error, stackTrace);
    return true;
  };
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tickora/app/di/app_provider.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/theme/app_theme.dart';

/// Root widget: app-scoped blocs, theming (light/dark from the system for
/// now; the settings feature adds a user choice) and routing.
class TickoraApp extends StatelessWidget {
  const TickoraApp({
    required this.router,
    this.providers = const [],
    super.key,
  });

  final GoRouter router;

  /// Blocs every route shares, such as the market cubit.
  final List<AppProvider> providers;

  @override
  Widget build(BuildContext context) {
    final app = MaterialApp.router(
      title: AppStrings.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      routerConfig: router,
    );
    return providers.isEmpty
        ? app
        : MultiBlocProvider(providers: providers, child: app);
  }
}

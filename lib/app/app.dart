import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tickora/app/di/app_provider.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/theme/app_theme.dart';

/// Root widget: app-scoped blocs, theming (light, dark or the device
/// setting, as chosen in Settings) and routing.
class TickoraApp extends StatelessWidget {
  const TickoraApp({
    required this.router,
    this.providers = const [],
    this.themeMode,
    super.key,
  });

  final GoRouter router;

  /// Blocs every route shares, such as the market and settings cubits.
  final List<AppProvider> providers;

  /// Reads the user's theme choice from a provided bloc. Without it the app
  /// follows the device setting.
  final ThemeMode Function(BuildContext context)? themeMode;

  @override
  Widget build(BuildContext context) {
    final app = Builder(
      builder: (context) => MaterialApp.router(
        title: AppStrings.appTitle,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: themeMode?.call(context) ?? ThemeMode.system,
        routerConfig: router,
      ),
    );
    return providers.isEmpty
        ? app
        : MultiBlocProvider(providers: providers, child: app);
  }
}

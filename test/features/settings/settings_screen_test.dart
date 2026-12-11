import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tickora/app/app.dart';
import 'package:tickora/core/strings/settings_strings.dart';
import 'package:tickora/features/settings/domain/entities/theme_preference.dart';
import 'package:tickora/features/settings/presentation/bloc/settings_cubit.dart';
import 'package:tickora/features/settings/presentation/screens/settings_screen.dart';

import '../../helpers/layout_matrix.dart';
import 'settings_cubit_test.dart' show FakeSettingsRepository;

void main() {
  Future<SettingsCubit> pumpSettings(
    WidgetTester tester, {
    FakeSettingsRepository? repository,
  }) async {
    final cubit = SettingsCubit(repository ?? FakeSettingsRepository());
    addTearDown(cubit.close);
    final router = GoRouter(
      routes: [GoRoute(path: '/', builder: (_, _) => const SettingsScreen())],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      TickoraApp(
        router: router,
        providers: [BlocProvider<SettingsCubit>.value(value: cubit)],
        themeMode: selectThemeMode,
      ),
    );
    await tester.pumpAndSettle();
    return cubit;
  }

  Brightness brightnessOf(WidgetTester tester) =>
      Theme.of(tester.element(find.byType(SettingsScreen))).brightness;

  testWidgets('starts dark even when the device is light', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await pumpSettings(tester);

    expect(brightnessOf(tester), Brightness.dark);
    final selected = tester.widget<RadioGroup<ThemePreference>>(
      find.byType(RadioGroup<ThemePreference>),
    );
    expect(selected.groupValue, ThemePreference.dark);
  });

  testWidgets('choosing Light and Dark switches the whole app', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final repository = FakeSettingsRepository();
    await pumpSettings(tester, repository: repository);

    await tester.tap(find.text(SettingsStrings.themeLight));
    await tester.pumpAndSettle();
    expect(brightnessOf(tester), Brightness.light);
    expect(repository.stored, ThemePreference.light);

    await tester.tap(find.text(SettingsStrings.themeDark));
    await tester.pumpAndSettle();
    expect(brightnessOf(tester), Brightness.dark);
    expect(repository.stored, ThemePreference.dark);
  });

  testWidgets('Match device follows the system brightness', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final repository = FakeSettingsRepository(stored: ThemePreference.dark);
    await pumpSettings(tester, repository: repository);

    await tester.tap(find.text(SettingsStrings.themeSystem));
    await tester.pumpAndSettle();

    expect(brightnessOf(tester), Brightness.light);
    expect(repository.stored, ThemePreference.system);
  });

  testWidgets('a failed save tells the user once', (tester) async {
    await pumpSettings(
      tester,
      repository: FakeSettingsRepository()..failWrites = true,
    );

    await tester.tap(find.text(SettingsStrings.themeLight));
    await tester.pump();
    await tester.pump();

    expect(find.text(SettingsStrings.saveFailed), findsOneWidget);
  });

  testLayoutMatrix('settings screen lays out', (tester, layout) async {
    await pumpSettings(tester);
    expect(find.text(SettingsStrings.appearanceTitle), findsOneWidget);
  });
}

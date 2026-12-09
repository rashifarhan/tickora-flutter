import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/strings/settings_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/core/widgets/titled_screen.dart';
import 'package:tickora/features/settings/domain/entities/theme_preference.dart';
import 'package:tickora/features/settings/presentation/bloc/settings_cubit.dart';
import 'package:tickora/features/settings/presentation/bloc/settings_state.dart';

/// App preferences. Reads and writes the app-scoped [SettingsCubit].
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocListener<SettingsCubit, SettingsState>(
        listenWhen: (previous, current) =>
            current.saveFailed && !previous.saveFailed,
        listener: (context, state) => ScaffoldMessenger.of(context)
            .showSnackBar(
              const SnackBar(content: Text(SettingsStrings.saveFailed)),
            ),
        child: const TitledScreen(
          title: AppStrings.settingsTitle,
          simulatedLabel: AppStrings.simulatedMarketAndFunds,
          showHelp: false,
          body: _SettingsList(),
        ),
      );
}

class _SettingsList extends StatelessWidget {
  const _SettingsList();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Text(
            SettingsStrings.appearanceTitle,
            style: textTheme.titleMedium,
          ),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Text(
            SettingsStrings.appearanceHint,
            style: textTheme.bodyMedium?.copyWith(
              color: context.tradingTheme.secondaryText,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        const _ThemeChoices(),
      ],
    );
  }
}

class _ThemeChoices extends StatelessWidget {
  const _ThemeChoices();

  @override
  Widget build(BuildContext context) {
    final selected = context.select<SettingsCubit, ThemePreference>(
      (cubit) => cubit.state.themePreference,
    );
    return RadioGroup<ThemePreference>(
      groupValue: selected,
      onChanged: (preference) {
        if (preference != null) {
          unawaited(context.read<SettingsCubit>().selectTheme(preference));
        }
      },
      child: const Column(
        children: [
          RadioListTile<ThemePreference>(
            value: ThemePreference.system,
            title: Text(SettingsStrings.themeSystem),
            subtitle: Text(SettingsStrings.themeSystemDetail),
          ),
          RadioListTile<ThemePreference>(
            value: ThemePreference.light,
            title: Text(SettingsStrings.themeLight),
          ),
          RadioListTile<ThemePreference>(
            value: ThemePreference.dark,
            title: Text(SettingsStrings.themeDark),
          ),
        ],
      ),
    );
  }
}

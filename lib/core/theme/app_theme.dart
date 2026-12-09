import 'package:flutter/material.dart';
import 'package:tickora/core/theme/app_palette.dart';
import 'package:tickora/core/theme/app_radii.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/app_typography.dart';
import 'package:tickora/core/theme/trading_theme.dart';

/// Builds the light and dark [ThemeData] from the Ledger tokens.
abstract final class AppTheme {
  static ThemeData light({bool colorBlindSafe = false}) => _build(
    AppPalette.light,
    Brightness.light,
    colorBlindSafe: colorBlindSafe,
  );

  static ThemeData dark({bool colorBlindSafe = false}) =>
      _build(AppPalette.dark, Brightness.dark, colorBlindSafe: colorBlindSafe);

  static ThemeData _build(
    AppPalette p,
    Brightness brightness, {
    required bool colorBlindSafe,
  }) {
    final scheme = ColorScheme(
      brightness: brightness,
      // The primary action is an ink pill whose text is the background colour,
      // so it inverts naturally between light and dark.
      primary: p.ink,
      onPrimary: p.background,
      secondary: p.accent,
      onSecondary: p.background,
      error: p.loss,
      onError: p.onLossFill,
      surface: p.background,
      onSurface: p.ink,
      onSurfaceVariant: p.muted,
      surfaceContainerLowest: p.surface,
      surfaceContainerLow: p.surface,
      surfaceContainer: p.surface,
      surfaceContainerHigh: p.segmentFill,
      surfaceContainerHighest: p.segmentFill,
      outline: p.border,
      outlineVariant: p.divider,
    );
    final textTheme = AppTypography.textTheme(p.ink);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: p.background,
      fontFamily: AppTypography.bodyFamily,
      textTheme: textTheme,
      dividerTheme: DividerThemeData(color: p.divider, thickness: 1, space: 1),
      appBarTheme: AppBarTheme(
        backgroundColor: p.background,
        foregroundColor: p.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.headlineMedium,
      ),
      cardTheme: CardThemeData(
        color: p.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.card,
          side: BorderSide(color: p.divider),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.ink,
          foregroundColor: p.background,
          minimumSize: const Size.fromHeight(52),
          shape: const RoundedRectangleBorder(borderRadius: AppRadii.pill),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.ink,
          minimumSize: const Size(
            AppSpacing.minTouchTarget,
            AppSpacing.minTouchTarget,
          ),
          side: BorderSide(color: p.border),
          shape: const RoundedRectangleBorder(borderRadius: AppRadii.pill),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.accent,
          textStyle: textTheme.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surface,
        border: OutlineInputBorder(
          borderRadius: AppRadii.input,
          borderSide: BorderSide(color: p.inputBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadii.input,
          borderSide: BorderSide(color: p.inputBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadii.input,
          borderSide: BorderSide(color: p.accent, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadii.input,
          borderSide: BorderSide(color: p.loss, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadii.input,
          borderSide: BorderSide(color: p.loss, width: 2),
        ),
        errorStyle: textTheme.bodySmall?.copyWith(color: p.loss),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: p.background,
        surfaceTintColor: Colors.transparent,
        indicatorColor: p.segmentFill,
        elevation: 0,
        labelTextStyle: WidgetStatePropertyAll(textTheme.labelMedium),
        // Material's default selected icon colour (onSecondaryContainer) is
        // not part of the Ledger scheme and vanishes on the indicator pill.
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? p.ink : p.muted,
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: p.background,
        indicatorColor: p.segmentFill,
        elevation: 0,
        labelType: NavigationRailLabelType.all,
        selectedIconTheme: IconThemeData(color: p.ink),
        unselectedIconTheme: IconThemeData(color: p.muted),
        selectedLabelTextStyle: textTheme.labelMedium,
        unselectedLabelTextStyle: textTheme.labelMedium,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: p.ink,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: p.background),
        actionTextColor: p.background,
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(borderRadius: AppRadii.input),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadii.cardValue),
          ),
        ),
      ),
      extensions: [TradingTheme.fromPalette(p, colorBlindSafe: colorBlindSafe)],
    );
  }
}

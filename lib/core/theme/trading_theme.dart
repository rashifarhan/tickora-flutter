import 'package:flutter/material.dart';
import 'package:tickora/core/theme/app_palette.dart';

/// Semantic colours Material's [ColorScheme] has no slot for: gain/loss,
/// tick flashes and the Ledger neutrals.
///
/// Screens read gain/loss only from here, so the colour-blind-safe palette
/// (blue ▲ / orange ▼) is a single switch in [TradingTheme.fromPalette].
@immutable
final class TradingTheme extends ThemeExtension<TradingTheme> {
  const TradingTheme({
    required this.gain,
    required this.loss,
    required this.onLossFill,
    required this.flashGain,
    required this.flashLoss,
    required this.muted,
    required this.secondaryText,
    required this.rowDivider,
    required this.segmentFill,
    required this.accent,
    required this.onAccent,
    required this.accentTint,
    required this.heroFill,
    required this.onHeroFill,
    required this.heroPillFill,
  });

  factory TradingTheme.fromPalette(
    AppPalette palette, {
    bool colorBlindSafe = false,
  }) => TradingTheme(
    gain: colorBlindSafe ? palette.colorBlindGain : palette.gain,
    loss: colorBlindSafe ? palette.colorBlindLoss : palette.loss,
    onLossFill: palette.onLossFill,
    flashGain: palette.flashGain,
    flashLoss: palette.flashLoss,
    muted: palette.muted,
    secondaryText: palette.secondaryText,
    rowDivider: palette.rowDivider,
    segmentFill: palette.segmentFill,
    accent: palette.accent,
    onAccent: palette.onAccent,
    accentTint: palette.accentTint,
    heroFill: palette.heroFill,
    onHeroFill: palette.onHeroFill,
    heroPillFill: palette.heroPillFill,
  );

  final Color gain;
  final Color loss;
  final Color onLossFill;
  final Color flashGain;
  final Color flashLoss;
  final Color muted;
  final Color secondaryText;
  final Color rowDivider;
  final Color segmentFill;
  final Color accent;
  final Color onAccent;
  final Color accentTint;
  final Color heroFill;
  final Color onHeroFill;
  final Color heroPillFill;

  @override
  TradingTheme copyWith({
    Color? gain,
    Color? loss,
    Color? onLossFill,
    Color? flashGain,
    Color? flashLoss,
    Color? muted,
    Color? secondaryText,
    Color? rowDivider,
    Color? segmentFill,
    Color? accent,
    Color? onAccent,
    Color? accentTint,
    Color? heroFill,
    Color? onHeroFill,
    Color? heroPillFill,
  }) => TradingTheme(
    gain: gain ?? this.gain,
    loss: loss ?? this.loss,
    onLossFill: onLossFill ?? this.onLossFill,
    flashGain: flashGain ?? this.flashGain,
    flashLoss: flashLoss ?? this.flashLoss,
    muted: muted ?? this.muted,
    secondaryText: secondaryText ?? this.secondaryText,
    rowDivider: rowDivider ?? this.rowDivider,
    segmentFill: segmentFill ?? this.segmentFill,
    accent: accent ?? this.accent,
    onAccent: onAccent ?? this.onAccent,
    accentTint: accentTint ?? this.accentTint,
    heroFill: heroFill ?? this.heroFill,
    onHeroFill: onHeroFill ?? this.onHeroFill,
    heroPillFill: heroPillFill ?? this.heroPillFill,
  );

  @override
  TradingTheme lerp(TradingTheme? other, double t) {
    if (other == null) return this;
    return TradingTheme(
      gain: Color.lerp(gain, other.gain, t) ?? gain,
      loss: Color.lerp(loss, other.loss, t) ?? loss,
      onLossFill: Color.lerp(onLossFill, other.onLossFill, t) ?? onLossFill,
      flashGain: Color.lerp(flashGain, other.flashGain, t) ?? flashGain,
      flashLoss: Color.lerp(flashLoss, other.flashLoss, t) ?? flashLoss,
      muted: Color.lerp(muted, other.muted, t) ?? muted,
      secondaryText:
          Color.lerp(secondaryText, other.secondaryText, t) ?? secondaryText,
      rowDivider: Color.lerp(rowDivider, other.rowDivider, t) ?? rowDivider,
      segmentFill: Color.lerp(segmentFill, other.segmentFill, t) ?? segmentFill,
      accent: Color.lerp(accent, other.accent, t) ?? accent,
      onAccent: Color.lerp(onAccent, other.onAccent, t) ?? onAccent,
      accentTint: Color.lerp(accentTint, other.accentTint, t) ?? accentTint,
      heroFill: Color.lerp(heroFill, other.heroFill, t) ?? heroFill,
      onHeroFill: Color.lerp(onHeroFill, other.onHeroFill, t) ?? onHeroFill,
      heroPillFill:
          Color.lerp(heroPillFill, other.heroPillFill, t) ?? heroPillFill,
    );
  }
}

extension TradingThemeContext on BuildContext {
  /// The app's [TradingTheme]. Always registered by `AppTheme`.
  TradingTheme get tradingTheme {
    final theme = Theme.of(this).extension<TradingTheme>();
    assert(theme != null, 'TradingTheme missing: build ThemeData via AppTheme');
    return theme ?? TradingTheme.fromPalette(AppPalette.light);
  }
}

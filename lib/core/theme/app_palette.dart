import 'dart:ui';

/// The Ledger colour tokens for one brightness. Values mirror the table in
/// `lib/core/CLAUDE.md`; change both together.
final class AppPalette {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.ink,
    required this.muted,
    required this.secondaryText,
    required this.border,
    required this.inputBorder,
    required this.divider,
    required this.rowDivider,
    required this.segmentFill,
    required this.accent,
    required this.gain,
    required this.loss,
    required this.onLossFill,
    required this.flashGain,
    required this.flashLoss,
    required this.colorBlindGain,
    required this.colorBlindLoss,
  });

  static const AppPalette light = AppPalette(
    background: Color(0xFFF6F3EC),
    surface: Color(0xFFFFFFFF),
    ink: Color(0xFF1B1A17),
    muted: Color(0xFF5E5A52),
    secondaryText: Color(0xFF4A463F),
    border: Color(0xFFD9D2C3),
    inputBorder: Color(0xFF8C8578),
    divider: Color(0xFFE3DED2),
    rowDivider: Color(0xFFEFEBE2),
    segmentFill: Color(0xFFE7E1D4),
    accent: Color(0xFF0F5C4C),
    gain: Color(0xFF127A4B),
    loss: Color(0xFFB3261E),
    onLossFill: Color(0xFFFFFFFF),
    flashGain: Color(0xFFE4F2EA),
    flashLoss: Color(0xFFFBE7E5),
    colorBlindGain: Color(0xFF0B63CE),
    colorBlindLoss: Color(0xFFC2410C),
  );

  static const AppPalette dark = AppPalette(
    background: Color(0xFF171512),
    surface: Color(0xFF211F1B),
    ink: Color(0xFFF1ECE2),
    muted: Color(0xFFADA699),
    secondaryText: Color(0xFFC9C2B4),
    border: Color(0xFF3A362F),
    inputBorder: Color(0xFF746D61),
    divider: Color(0xFF2E2B26),
    rowDivider: Color(0xFF2A2722),
    segmentFill: Color(0xFF26231F),
    accent: Color(0xFF6CC4AA),
    gain: Color(0xFF4CC38A),
    loss: Color(0xFFF2766B),
    onLossFill: Color(0xFF1A0A08),
    flashGain: Color(0xFF1B2E24),
    flashLoss: Color(0xFF36201D),
    colorBlindGain: Color(0xFF5AA6FF),
    colorBlindLoss: Color(0xFFFB923C),
  );

  final Color background;
  final Color surface;
  final Color ink;
  final Color muted;
  final Color secondaryText;
  final Color border;

  /// Outline of text inputs. Darker than [border] so the field boundary
  /// meets WCAG 1.4.11 (at least 3:1 against both surface and background).
  final Color inputBorder;
  final Color divider;
  final Color rowDivider;
  final Color segmentFill;
  final Color accent;
  final Color gain;
  final Color loss;

  /// Text colour on a filled loss/sell surface.
  final Color onLossFill;
  final Color flashGain;
  final Color flashLoss;
  final Color colorBlindGain;
  final Color colorBlindLoss;
}

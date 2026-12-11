import 'package:flutter/material.dart';

/// Type system: Fraunces for headings only, Inter for everything else.
///
/// Both fonts are variable, so each style sets the `wght` axis explicitly
/// alongside [FontWeight]. Every Inter style uses tabular, lining figures so
/// digits keep their width while prices tick.
abstract final class AppTypography {
  static const String headingFamily = 'Fraunces';
  static const String bodyFamily = 'Inter';

  static const List<FontFeature> _numericFeatures = [
    FontFeature.tabularFigures(),
    FontFeature.liningFigures(),
  ];

  static TextTheme textTheme(Color ink) => TextTheme(
    // Fraunces: screen titles, section titles, empty-state headlines.
    headlineMedium: _heading(28, 1.15, ink),
    headlineSmall: _heading(22, 1.2, ink),
    titleMedium: _heading(17, 1.3, ink),
    // Inter: big figures, body, labels. All tabular.
    displaySmall: _body(34, FontWeight.w600, 1.1, ink, letterSpacing: -0.6),
    titleLarge: _body(20, FontWeight.w600, 1.25, ink),
    titleSmall: _body(15, FontWeight.w600, 1.3, ink),
    bodyLarge: _body(15, FontWeight.w400, 1.4, ink),
    bodyMedium: _body(14, FontWeight.w400, 1.4, ink),
    bodySmall: _body(12, FontWeight.w400, 1.35, ink),
    labelLarge: _body(14, FontWeight.w600, 1.2, ink),
    labelMedium: _body(12, FontWeight.w500, 1.2, ink),
    labelSmall: _body(11, FontWeight.w600, 1.2, ink, letterSpacing: 0.2),
  );

  /// Returns [style] at [weight], keeping the variable-font axis in sync.
  /// Use this instead of `copyWith(fontWeight: …)`.
  static TextStyle withWeight(TextStyle style, FontWeight weight) =>
      style.copyWith(
        fontWeight: weight,
        fontVariations: [FontVariation.weight(weight.value.toDouble())],
      );

  static TextStyle _heading(double size, double height, Color color) =>
      TextStyle(
        fontFamily: headingFamily,
        fontSize: size,
        height: height,
        fontWeight: FontWeight.w600,
        fontVariations: const [FontVariation.weight(600)],
        color: color,
      );

  static TextStyle _body(
    double size,
    FontWeight weight,
    double height,
    Color color, {
    double letterSpacing = 0,
  }) => TextStyle(
    fontFamily: bodyFamily,
    fontSize: size,
    height: height,
    fontWeight: weight,
    fontVariations: [FontVariation.weight(weight.value.toDouble())],
    fontFeatures: _numericFeatures,
    letterSpacing: letterSpacing,
    color: color,
  );
}

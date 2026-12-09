import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/theme/app_palette.dart';
import 'package:tickora/core/theme/app_theme.dart';

/// WCAG 2.x contrast ratio between two opaque colours.
double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  for (final (name, palette, theme) in [
    ('light', AppPalette.light, AppTheme.light()),
    ('dark', AppPalette.dark, AppTheme.dark()),
  ]) {
    group('$name input boundary', () {
      test('meets 3:1 against the input fill (surface)', () {
        expect(
          contrastRatio(palette.inputBorder, palette.surface),
          greaterThanOrEqualTo(3),
        );
      });

      test('meets 3:1 against the screen background', () {
        expect(
          contrastRatio(palette.inputBorder, palette.background),
          greaterThanOrEqualTo(3),
        );
      });

      test('is the colour the theme draws around enabled inputs', () {
        final border = theme.inputDecorationTheme.enabledBorder;
        expect(border, isA<OutlineInputBorder>());
        expect(border?.borderSide.color, palette.inputBorder);
      });
    });
  }
}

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
    group('$name navigation bar', () {
      Color? iconColor(Set<WidgetState> states) =>
          theme.navigationBarTheme.iconTheme?.resolve(states)?.color;

      test('selected icon is accent and stands out on the indicator', () {
        final selected = iconColor({WidgetState.selected});
        expect(selected, palette.accent);
        expect(
          contrastRatio(
            palette.accent,
            theme.navigationBarTheme.indicatorColor ?? palette.accentTint,
          ),
          greaterThanOrEqualTo(3),
        );
      });

      test('unselected icons use the muted colour', () {
        expect(iconColor({}), palette.muted);
      });
    });

    group('$name filled surfaces', () {
      test('primary button text meets 4.5:1 on the accent fill', () {
        expect(
          contrastRatio(palette.onAccent, palette.accent),
          greaterThanOrEqualTo(4.5),
        );
        final style = theme.filledButtonTheme.style;
        expect(style?.backgroundColor?.resolve({}), palette.accent);
        expect(style?.foregroundColor?.resolve({}), palette.onAccent);
      });

      test('hero text meets 4.5:1 on the hero fill', () {
        expect(
          contrastRatio(palette.onHeroFill, palette.heroFill),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrastRatio(palette.onHeroMuted, palette.heroFill),
          greaterThanOrEqualTo(4.5),
        );
      });

      test('accent text meets 4.5:1 on the accent tint', () {
        expect(
          contrastRatio(palette.accent, palette.accentTint),
          greaterThanOrEqualTo(4.5),
        );
      });
    });

    test('$name breadth bar segments meet 3:1 on the card', () {
      for (final segment in [
        palette.gain,
        palette.loss,
        palette.neutralSegment,
      ]) {
        expect(
          contrastRatio(segment, palette.surface),
          greaterThanOrEqualTo(3),
        );
      }
    });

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

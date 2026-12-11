import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/strings/portfolio_strings.dart';
import 'package:tickora/core/theme/app_theme.dart';
import 'package:tickora/core/theme/trading_theme.dart';
import 'package:tickora/features/portfolio/presentation/widgets/portfolio_segment.dart';
import 'package:tickora/features/portfolio/presentation/widgets/portfolio_segment_control.dart';

void main() {
  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    testWidgets(
      'the selected segment is solid accent, like the chips ($name)',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Scaffold(
              body: PortfolioSegmentControl(
                selected: PortfolioSegment.holdings,
                onChanged: (_) {},
              ),
            ),
          ),
        );
        final trading = theme.extension<TradingTheme>()!;

        Material fillOf(String label) => tester.widget<Material>(
          find
              .ancestor(of: find.text(label), matching: find.byType(Material))
              .first,
        );
        Color? textColorOf(String label) =>
            tester.widget<Text>(find.text(label)).style?.color;

        expect(fillOf(PortfolioStrings.holdingsSegment).color, trading.accent);
        expect(textColorOf(PortfolioStrings.holdingsSegment), trading.onAccent);
        expect(
          fillOf(PortfolioStrings.ordersSegment).color,
          Colors.transparent,
        );
        expect(
          textColorOf(PortfolioStrings.ordersSegment),
          trading.secondaryText,
        );
      },
    );
  }
}

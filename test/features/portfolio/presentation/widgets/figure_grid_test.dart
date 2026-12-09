import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/theme/app_theme.dart';
import 'package:tickora/features/portfolio/presentation/widgets/figure_grid.dart';
import 'package:tickora/features/portfolio/presentation/widgets/labeled_figure.dart';

const _labels = ['Qty', 'Avg. cost', 'LTP', 'Current value'];

Future<void> _pumpGrid(
  WidgetTester tester, {
  required double width,
  double textScale = 1,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: width,
              child: FigureGrid(
                minColumnEms: 5,
                dividers: true,
                flex: const [1, 2, 2, 2],
                children: [
                  for (final label in _labels)
                    LabeledFigure.text(label: label, value: '₹3,849.70'),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// How many distinct rows the figures sit on, from their top edges.
int _lineCount(WidgetTester tester) =>
    {for (final label in _labels) tester.getTopLeft(find.text(label)).dy}
        .length;

void main() {
  testWidgets('all four figures share one line when they fit', (tester) async {
    await _pumpGrid(tester, width: 334);

    expect(_lineCount(tester), 1);
    expect(find.byType(VerticalDivider), findsNWidgets(3));
    // The share count column is narrower than the rupee columns.
    expect(
      tester.getSize(find.byType(LabeledFigure).first).width,
      lessThan(tester.getSize(find.byType(LabeledFigure).last).width),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a narrow phone reflows the figures into a 2×2 grid', (
    tester,
  ) async {
    await _pumpGrid(tester, width: 264);

    expect(_lineCount(tester), 2);
    expect(find.byType(VerticalDivider), findsNWidgets(2));
    expect(
      tester.getTopLeft(find.text('Qty')).dy,
      tester.getTopLeft(find.text('Avg. cost')).dy,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('large text on a narrow phone stacks one figure per line', (
    tester,
  ) async {
    await _pumpGrid(tester, width: 264, textScale: 2);

    expect(_lineCount(tester), 4);
    expect(find.byType(VerticalDivider), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

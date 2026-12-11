import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/strings/glossary.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/core/theme/app_theme.dart';
import 'package:tickora/core/widgets/info_button.dart';

void main() {
  Future<void> pump(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: const Scaffold(
        body: Center(child: InfoButton(entry: Glossary.ltp)),
      ),
    ),
  );

  testWidgets('has a touch target of at least the minimum', (tester) async {
    await pump(tester);
    final size = tester.getSize(find.byType(IconButton));
    expect(size.width, greaterThanOrEqualTo(AppSpacing.minTouchTarget));
    expect(size.height, greaterThanOrEqualTo(AppSpacing.minTouchTarget));
  });

  testWidgets('is labelled for screen readers', (tester) async {
    await pump(tester);
    expect(
      find.bySemanticsLabel(AppStrings.explainTerm(Glossary.ltp.term)),
      findsOneWidget,
    );
  });

  testWidgets('opens and closes the explanation sheet', (tester) async {
    await pump(tester);

    await tester.tap(find.byType(InfoButton));
    await tester.pumpAndSettle();
    expect(find.text(Glossary.ltp.term), findsOneWidget);
    expect(find.text(Glossary.ltp.explanation), findsOneWidget);

    await tester.tap(find.text(AppStrings.close));
    await tester.pumpAndSettle();
    expect(find.text(Glossary.ltp.explanation), findsNothing);
  });
}

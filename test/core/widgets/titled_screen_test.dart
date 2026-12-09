import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/strings/glossary.dart';
import 'package:tickora/core/strings/settings_strings.dart';
import 'package:tickora/core/theme/app_theme.dart';
import 'package:tickora/core/widgets/header_actions_scope.dart';
import 'package:tickora/core/widgets/titled_screen.dart';

import '../../helpers/layout_matrix.dart';

void main() {
  Widget app({VoidCallback? onOpenSettings, String title = 'Markets'}) {
    const screen = TitledScreen(
      title: 'Markets',
      simulatedLabel: AppStrings.simulatedMarket,
      body: SizedBox.shrink(),
    );
    final home = title == 'Markets'
        ? screen
        : TitledScreen(
            title: title,
            simulatedLabel: AppStrings.simulatedMarketAndFunds,
            body: const SizedBox.shrink(),
          );
    return MaterialApp(
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: onOpenSettings == null
          ? home
          : HeaderActionsScope(onOpenSettings: onOpenSettings, child: home),
    );
  }

  testWidgets('shows the simulated label under the title', (tester) async {
    await tester.pumpWidget(app());

    final title = tester.getRect(find.text('Markets'));
    final label = tester.getRect(find.text(AppStrings.simulatedMarket));
    expect(label.top, greaterThanOrEqualTo(title.bottom));
  });

  testWidgets('help opens the glossary of trading terms', (tester) async {
    await tester.pumpWidget(app());

    await tester.tap(find.byTooltip(AppStrings.openHelp));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.helpTitle), findsOneWidget);
    expect(find.text(Glossary.ltp.term), findsOneWidget);
  });

  testWidgets('offers settings only inside a header actions scope', (
    tester,
  ) async {
    await tester.pumpWidget(app());
    expect(find.byTooltip(SettingsStrings.openSettings), findsNothing);

    var opened = 0;
    await tester.pumpWidget(app(onOpenSettings: () => opened++));
    await tester.tap(find.byTooltip(SettingsStrings.openSettings));
    expect(opened, 1);
  });

  testLayoutMatrix('a long title and both actions fit', (tester, _) async {
    await tester.pumpWidget(
      app(onOpenSettings: () {}, title: 'Bought 120 shares of BHARTIARTL'),
    );
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.simulatedMarketAndFunds), findsOneWidget);
  });
}

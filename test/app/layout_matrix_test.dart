import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/app/app.dart';
import 'package:tickora/app/router/app_pages.dart';
import 'package:tickora/app/router/app_router.dart';
import 'package:tickora/app/router/app_routes.dart';
import 'package:tickora/app/startup_failure_app.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/theme/app_breakpoints.dart';

import '../helpers/layout_matrix.dart';

/// Root rule 15: every screen at every size, text scale and brightness.
void main() {
  final routes = <String, String>{
    AppRoutes.home: AppStrings.homeTitle,
    AppRoutes.watchlist: AppStrings.watchlistsTitle,
    AppRoutes.markets: AppStrings.marketsTitle,
    AppRoutes.portfolio: AppStrings.portfolioTitle,
    AppRoutes.portfolioOrders: AppStrings.ordersTitle,
    AppRoutes.tradeFor('BHARTIARTL'): 'BHARTIARTL',
    AppRoutes.confirmationFor('order-1'): AppStrings.orderConfirmationTitle,
    AppRoutes.settings: AppStrings.settingsTitle,
    '/does-not-exist': AppStrings.pageNotFoundTitle,
  };

  for (final MapEntry(key: location, value: title) in routes.entries) {
    testLayoutMatrix('$location lays out', (tester, layout) async {
      final router = createAppRouter(const AppPages.placeholders())
        ..go(location);
      addTearDown(router.dispose);
      await tester.pumpWidget(TickoraApp(router: router));
      await tester.pumpAndSettle();

      expect(find.text(title), findsWidgets);
    });
  }

  testLayoutMatrix('shell uses a bar on compact and a rail from 600 dp', (
    tester,
    layout,
  ) async {
    final router = createAppRouter(const AppPages.placeholders());
    addTearDown(router.dispose);
    await tester.pumpWidget(TickoraApp(router: router));
    await tester.pumpAndSettle();

    final compact =
        AppBreakpoints.classOf(layout.size.width) == WindowClass.compact;
    expect(find.byType(NavigationBar), compact ? findsOneWidget : findsNothing);
    expect(
      find.byType(NavigationRail),
      compact ? findsNothing : findsOneWidget,
    );
  });

  testLayoutMatrix('startup failure screen lays out', (tester, layout) async {
    await tester.pumpWidget(StartupFailureApp(onRetry: () async {}));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.startupFailedTitle), findsOneWidget);
  });

  testWidgets('content is capped at the max width on a desktop window', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(1280, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = createAppRouter(const AppPages.placeholders());
    addTearDown(router.dispose);

    await tester.pumpWidget(TickoraApp(router: router));
    await tester.pumpAndSettle();

    final message = tester.getRect(find.text(AppStrings.comingSoonMessage));
    expect(message.width, lessThanOrEqualTo(AppBreakpoints.contentMaxWidth));
  });

  testWidgets('the rail switches tabs on a tablet', (tester) async {
    tester.view
      ..physicalSize = const Size(1024, 768)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = createAppRouter(const AppPages.placeholders());
    addTearDown(router.dispose);

    await tester.pumpWidget(TickoraApp(router: router));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationRail),
        matching: find.text(AppStrings.navPortfolio),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      AppRoutes.portfolio,
    );
  });
}

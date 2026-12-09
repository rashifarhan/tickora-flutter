import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/app/app.dart';
import 'package:tickora/app/router/app_pages.dart';
import 'package:tickora/app/router/app_router.dart';
import 'package:tickora/app/router/app_routes.dart';
import 'package:tickora/core/strings/app_strings.dart';

/// Routing and the shell, with placeholder pages so no feature data is
/// needed. Each feature tests its own screens.
void main() {
  Future<void> pumpAt(WidgetTester tester, [String? location]) async {
    final router = createAppRouter(const AppPages.placeholders());
    addTearDown(router.dispose);
    if (location != null) router.go(location);
    await tester.pumpWidget(TickoraApp(router: router));
    await tester.pumpAndSettle();
  }

  Finder appBarTitle(String title) =>
      find.descendant(of: find.byType(AppBar), matching: find.text(title));

  testWidgets('opens on Home with the simulated label', (tester) async {
    await pumpAt(tester);

    expect(appBarTitle(AppStrings.homeTitle), findsOneWidget);
    expect(find.text(AppStrings.simulatedMarket), findsOneWidget);
  });

  testWidgets('switches between the four tabs on a phone', (tester) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpAt(tester);

    for (final (tab, title) in [
      (AppStrings.navWatchlist, AppStrings.watchlistsTitle),
      (AppStrings.navMarkets, AppStrings.marketsTitle),
      (AppStrings.navPortfolio, AppStrings.portfolioTitle),
      (AppStrings.navHome, AppStrings.homeTitle),
    ]) {
      await tester.tap(find.widgetWithText(NavigationDestination, tab));
      await tester.pumpAndSettle();
      expect(appBarTitle(title), findsOneWidget, reason: tab);
    }
  });

  testWidgets('the portfolio orders link opens the orders view', (
    tester,
  ) async {
    await pumpAt(tester, AppRoutes.portfolioOrders);
    expect(appBarTitle(AppStrings.ordersTitle), findsOneWidget);
  });

  testWidgets('an unknown route shows not found with a way home', (
    tester,
  ) async {
    await pumpAt(tester, '/does-not-exist');
    expect(find.text(AppStrings.pageNotFoundTitle), findsOneWidget);

    await tester.tap(find.text(AppStrings.goHome));
    await tester.pumpAndSettle();
    expect(appBarTitle(AppStrings.homeTitle), findsOneWidget);
  });

  group('full-screen routes', () {
    testWidgets('trade opens for a catalog symbol', (tester) async {
      await pumpAt(tester, AppRoutes.tradeFor('TCS'));
      expect(appBarTitle('TCS'), findsOneWidget);
    });

    testWidgets('trade opens on the sell side for a holding', (tester) async {
      await pumpAt(tester, AppRoutes.tradeFor('TCS', sell: true));
      expect(appBarTitle('TCS'), findsOneWidget);
      expect(AppRoutes.tradeFor('TCS', sell: true), '/trade/TCS?side=sell');
    });

    testWidgets('trade for an unknown symbol shows not found', (tester) async {
      await pumpAt(tester, AppRoutes.tradeFor('NOTASTOCK'));
      expect(find.text(AppStrings.pageNotFoundTitle), findsOneWidget);
    });

    testWidgets('order confirmation opens by order id', (tester) async {
      await pumpAt(tester, AppRoutes.confirmationFor('order-1'));
      expect(appBarTitle(AppStrings.orderConfirmationTitle), findsOneWidget);
    });

    testWidgets('settings opens', (tester) async {
      await pumpAt(tester, AppRoutes.settings);
      expect(appBarTitle(AppStrings.settingsTitle), findsOneWidget);
    });
  });
}

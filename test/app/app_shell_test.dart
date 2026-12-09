import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/app/app.dart';
import 'package:tickora/app/router/app_router.dart';
import 'package:tickora/app/router/app_routes.dart';
import 'package:tickora/core/strings/app_strings.dart';

void main() {
  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(TickoraApp(router: createAppRouter()));
    await tester.pumpAndSettle();
  }

  testWidgets('opens on the watchlist tab with the simulated label', (
    tester,
  ) async {
    await pumpApp(tester);

    expect(find.text(AppStrings.watchlistsTitle), findsOneWidget);
    expect(find.text(AppStrings.simulatedMarket), findsOneWidget);
  });

  testWidgets('switches between the four tabs on a phone', (tester) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpApp(tester);

    for (final (tab, title) in [
      (AppStrings.navMarkets, AppStrings.marketsTitle),
      (AppStrings.navHoldings, AppStrings.holdingsTitle),
      (AppStrings.navOrders, AppStrings.ordersTitle),
      (AppStrings.navWatchlist, AppStrings.watchlistsTitle),
    ]) {
      await tester.tap(find.widgetWithText(NavigationDestination, tab));
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text(title)),
        findsOneWidget,
        reason: tab,
      );
    }
  });

  testWidgets('an unknown route shows a not-found screen with a way back', (
    tester,
  ) async {
    final router = createAppRouter();
    await tester.pumpWidget(TickoraApp(router: router));
    router.go('/does-not-exist');
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.pageNotFoundTitle), findsOneWidget);

    await tester.tap(find.text(AppStrings.goHome));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.watchlistsTitle), findsOneWidget);
  });

  testWidgets('renders in dark mode at text scale 2.0 without overflow', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    await pumpApp(tester);

    expect(tester.takeException(), isNull);
    expect(find.text(AppStrings.watchlistsTitle), findsOneWidget);
  });

  group('full-screen routes', () {
    Future<void> goTo(WidgetTester tester, String location) async {
      final router = createAppRouter();
      await tester.pumpWidget(TickoraApp(router: router));
      router.go(location);
      await tester.pumpAndSettle();
    }

    testWidgets('trade opens for a catalog symbol', (tester) async {
      await goTo(tester, AppRoutes.tradeFor('TCS'));
      expect(find.text('TCS'), findsOneWidget);
      expect(find.text(AppStrings.virtualFunds), findsOneWidget);
    });

    testWidgets('trade for an unknown symbol shows not found', (tester) async {
      await goTo(tester, AppRoutes.tradeFor('NOTASTOCK'));
      expect(find.text(AppStrings.pageNotFoundTitle), findsOneWidget);
    });

    testWidgets('order confirmation opens by order id', (tester) async {
      await goTo(tester, AppRoutes.confirmationFor('order-1'));
      expect(find.text(AppStrings.orderConfirmationTitle), findsOneWidget);
    });

    testWidgets('settings opens', (tester) async {
      await goTo(tester, AppRoutes.settings);
      expect(find.text(AppStrings.settingsTitle), findsOneWidget);
    });
  });
}

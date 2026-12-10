import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/constants/trading_constants.dart';
import 'package:tickora/core/money/bps.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/money/money_format.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/strings/home_strings.dart';
import 'package:tickora/features/home/presentation/widgets/account_hero_card.dart';
import 'package:tickora/features/portfolio/domain/entities/holding.dart';

import '../../helpers/home_test_app.dart';

void main() {
  const tcsSeed = 383935;
  const twoTcs = Holding(
    symbol: 'TCS',
    quantity: 2,
    costBasis: Money(2 * tcsSeed),
  );

  Finder inHero(Finder finder) =>
      find.descendant(of: find.byType(AccountHeroCard), matching: finder);

  /// The overall line shows `arrow amount (percent) overall` exactly.
  void expectOverall(String arrow, int paise, int bps) {
    expect(
      inHero(
        find.text(
          HomeStrings.overallLine(
            arrow,
            MoneyFormat.rupees(Money(paise), signed: true),
            MoneyFormat.percent(Bps(bps)),
          ),
        ),
      ),
      findsOneWidget,
    );
  }

  testWidgets('one hero card holds the total, funds and holdings value', (
    tester,
  ) async {
    await HomeTestApp(
      holdings: const [twoTcs],
      balance: const Money(10000000 - 2 * tcsSeed),
    ).pump(tester);

    expect(inHero(find.text(HomeStrings.accountValueLabel)), findsOneWidget);
    expect(
      inHero(find.text(MoneyFormat.rupees(kStartingWallet))),
      findsOneWidget,
    );
    expect(
      inHero(
        find.text(MoneyFormat.rupees(const Money(10000000 - 2 * tcsSeed))),
      ),
      findsOneWidget,
    );
    expect(
      inHero(find.text(MoneyFormat.rupees(const Money(2 * tcsSeed)))),
      findsOneWidget,
    );
    expect(
      find.ancestor(
        of: find.text(HomeStrings.virtualFunds),
        matching: find.byType(Card),
      ),
      findsNothing,
      reason: 'funds and holdings sit inside the hero, not a second card',
    );
  });

  testWidgets('screen readers hear the starting funds behind the change', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await HomeTestApp().pump(tester);

    expect(
      find.bySemanticsLabel(
        RegExp(
          RegExp.escape(
            HomeStrings.overallSemantics(
              MoneyFormat.rupees(const Money(0), signed: true),
              MoneyFormat.percent(const Bps(0)),
              MoneyFormat.rupees(kStartingWallet),
            ),
          ),
        ),
      ),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('an untouched account shows a flat overall change', (
    tester,
  ) async {
    await HomeTestApp().pump(tester);

    expectOverall(AppStrings.arrowFlat, 0, 0);
  });

  testWidgets('a gain shows an up arrow and a plus sign', (tester) async {
    // ₹7.85 more than the starting wallet: 0.785 bps rounds to 1.
    await HomeTestApp(balance: const Money(10000785)).pump(tester);

    expectOverall(AppStrings.arrowUp, 785, 1);
  });

  testWidgets('a falling held stock turns the overall change negative', (
    tester,
  ) async {
    final app = HomeTestApp(
      holdings: const [twoTcs],
      balance: const Money(10000000 - 2 * tcsSeed),
    );
    await app.pump(tester);

    app.market.setPrice('TCS', const Money(tcsSeed - 50000));
    await tester.pump(Duration.zero);

    // −₹1,000.00 of ₹1,00,000: exactly −100 bps.
    expectOverall(AppStrings.arrowDown, -100000, -100);
  });

  testWidgets('funds and holdings sit side by side when wide', (tester) async {
    await HomeTestApp().pump(tester);

    expect(
      tester.getTopLeft(find.text(HomeStrings.holdingsValue)).dy,
      tester.getTopLeft(find.text(HomeStrings.virtualFunds)).dy,
    );
  });

  testWidgets('funds and holdings stack at 320 dp with 2x text', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(320, 1600)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    await HomeTestApp().pump(tester, sizeWindow: false);

    expect(
      tester.getTopLeft(find.text(HomeStrings.holdingsValue)).dy,
      greaterThan(tester.getTopLeft(find.text(HomeStrings.virtualFunds)).dy),
    );
    expect(tester.takeException(), isNull);
  });
}

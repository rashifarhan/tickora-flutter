import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/constants/trading_constants.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/core/money/money_format.dart';
import 'package:tickora/core/strings/home_strings.dart';
import 'package:tickora/features/home/presentation/widgets/account_summary_section.dart';
import 'package:tickora/features/home/presentation/widgets/welcome_card.dart';
import 'package:tickora/features/portfolio/domain/entities/holding.dart';
import 'package:tickora/features/watchlist/domain/entities/watchlist.dart';

import '../../../portfolio/fakes/order_builder.dart';
import '../../helpers/fake_home_guidance_store.dart';
import '../../helpers/home_test_app.dart';

void main() {
  const tcsSeed = 383935;
  const tcsHolding = Holding(
    symbol: 'TCS',
    quantity: 2,
    costBasis: Money(2 * tcsSeed),
  );

  double topOf(WidgetTester tester, Finder finder) =>
      tester.getTopLeft(finder).dy;

  group('first-time and returning users', () {
    testWidgets('a first-time user sees the welcome card first', (
      tester,
    ) async {
      final app = HomeTestApp();
      await app.pump(tester);

      expect(find.byType(WelcomeCard), findsOneWidget);
      expect(
        topOf(tester, find.byType(WelcomeCard)),
        lessThan(topOf(tester, find.byType(AccountSummarySection))),
      );
      final startingFunds = MoneyFormat.rupees(kStartingWallet);
      expect(
        find.text(HomeStrings.firstTimeFundsNote(startingFunds)),
        findsOneWidget,
      );
      expect(find.text(HomeStrings.unrealisedPnl), findsNothing);
    });

    testWidgets('a returning user sees the summary first, then the welcome', (
      tester,
    ) async {
      final app = HomeTestApp(
        holdings: const [tcsHolding],
        orders: [buildOrder(id: 'o1', quantity: 2)],
        balance: const Money(10000000 - 2 * tcsSeed),
      );
      await app.pump(tester);

      expect(
        topOf(tester, find.byType(AccountSummarySection)),
        lessThan(topOf(tester, find.byType(WelcomeCard))),
      );
      expect(find.text(HomeStrings.unrealisedPnl), findsOneWidget);
      expect(find.text(MoneyFormat.rupees(kStartingWallet)), findsOneWidget);
    });

    testWidgets('a returning user who sold everything sees no P&L line', (
      tester,
    ) async {
      final app = HomeTestApp(
        orders: [
          buildOrder(id: 'o1'),
          buildOrder(id: 'o0'),
        ],
      );
      await app.pump(tester);

      expect(find.text(HomeStrings.noHoldingsNote), findsOneWidget);
      expect(find.text(HomeStrings.unrealisedPnl), findsNothing);
    });
  });

  group('welcome card', () {
    testWidgets('dismissal hides the card and survives a restart', (
      tester,
    ) async {
      final store = FakeHomeGuidanceStore();
      await HomeTestApp(guidanceStore: store).pump(tester);

      await tester.tap(find.text(HomeStrings.welcomeDismiss));
      await tester.pumpAndSettle();

      expect(find.byType(WelcomeCard), findsNothing);
      expect(store.welcomeDismissed, isTrue);

      // A new app over the same store, as after a restart.
      await tester.pumpWidget(const SizedBox.shrink());
      await HomeTestApp(guidanceStore: store).pump(tester);

      expect(find.byType(WelcomeCard), findsNothing);
      expect(find.byType(AccountSummarySection), findsOneWidget);
    });

    testWidgets('dismissing never changes a figure', (tester) async {
      final app = HomeTestApp(holdings: const [tcsHolding]);
      await app.pump(tester);
      final valueBefore = find.text(
        MoneyFormat.rupees(const Money(10000000 + 2 * tcsSeed)),
      );
      expect(valueBefore, findsOneWidget);

      await tester.tap(find.text(HomeStrings.welcomeDismiss));
      await tester.pumpAndSettle();

      expect(valueBefore, findsOneWidget);
    });
  });

  group('navigation', () {
    final core = Watchlist(
      id: 'core',
      name: 'Core',
      symbols: const ['RELIANCE', 'TCS', 'INFY'],
    );

    testWidgets('watchlist See all opens the Watchlist tab', (tester) async {
      final app = HomeTestApp(watchlists: [core]);
      await app.pump(tester);

      await tester.tap(find.bySemanticsLabel(HomeStrings.seeWholeWatchlist));
      await tester.pumpAndSettle();

      expect(app.location, '/watchlist');
    });

    testWidgets('a watchlist row opens the ticket for its stock', (
      tester,
    ) async {
      final app = HomeTestApp(watchlists: [core]);
      await app.pump(tester);

      await tester.tap(find.byKey(const ValueKey('INFY')));
      await tester.pumpAndSettle();

      expect(app.location, '/trade/INFY');
    });

    testWidgets('orders See all opens the Orders segment', (tester) async {
      final app = HomeTestApp(orders: [buildOrder(id: 'o1')]);
      await app.pump(tester);

      await tester.tap(find.bySemanticsLabel(HomeStrings.seeAllOrders));
      await tester.pumpAndSettle();

      expect(app.location, '/portfolio?view=orders');
    });

    testWidgets('an order row opens its confirmation', (tester) async {
      final app = HomeTestApp(orders: [buildOrder(id: 'o7')]);
      await app.pump(tester);

      await tester.tap(find.byKey(const ValueKey('o7')));
      await tester.pumpAndSettle();

      expect(app.location, '/confirmation/o7');
    });

    testWidgets('the summary opens the Portfolio tab', (tester) async {
      final app = HomeTestApp();
      await app.pump(tester);

      await tester.tap(find.text(HomeStrings.accountValue));
      await tester.pumpAndSettle();

      expect(app.location, '/portfolio');
    });

    testWidgets('the breadth line opens the Markets tab', (tester) async {
      final app = HomeTestApp();
      await app.pump(tester);

      await tester.tap(find.text(HomeStrings.breadthCaption));
      await tester.pumpAndSettle();

      expect(app.location, '/markets');
    });

    testWidgets('an empty watchlist offers a way to the Watchlist tab', (
      tester,
    ) async {
      final app = HomeTestApp();
      await app.pump(tester);
      expect(find.text(HomeStrings.noWatchlistsTitle), findsOneWidget);

      await tester.tap(find.text(HomeStrings.openWatchlists));
      await tester.pumpAndSettle();

      expect(app.location, '/watchlist');
    });
  });
}

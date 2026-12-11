import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/strings/watchlist_strings.dart';
import 'package:tickora/core/theme/app_breakpoints.dart';
import 'package:tickora/features/watchlist/domain/entities/watchlist.dart';
import 'package:tickora/features/watchlist/presentation/widgets/watchlist_row.dart';

import '../../../helpers/layout_matrix.dart';
import '../helpers/watchlist_test_app.dart';

/// Root rule 15 for the Watchlist tab: every window size, text scale and
/// brightness, with data, with no lists, and with its dialog and sheet open.
void main() {
  final lists = [
    Watchlist(
      id: 'core',
      name: 'My Watchlist',
      symbols: const ['BHARTIARTL', 'HDFCBANK', 'TCS', 'ICICIBANK', 'SBIN'],
    ),
    Watchlist(
      id: 'long',
      name: 'A thirty character list name!',
      symbols: const [],
    ),
    Watchlist(id: 'banks', name: 'Banks', symbols: const ['AXISBANK']),
  ];

  void expectNavigationFor(LayoutCase layout) {
    final compact =
        AppBreakpoints.classOf(layout.size.width) == WindowClass.compact;
    expect(find.byType(NavigationBar), compact ? findsOneWidget : findsNothing);
    expect(
      find.byType(NavigationRail),
      compact ? findsNothing : findsOneWidget,
    );
  }

  testLayoutMatrix('watchlist with data lays out', (tester, layout) async {
    await WatchlistTestApp(lists: lists).pump(tester);

    expect(find.byType(WatchlistRow), findsWidgets);
    expectNavigationFor(layout);
  });

  testLayoutMatrix('watchlist in edit mode lays out', (tester, layout) async {
    await WatchlistTestApp(lists: lists).pump(tester);
    await tester.tap(find.text(WatchlistStrings.edit));
    await tester.pumpAndSettle();

    // Short windows may build only the first rows; the matrix checks they
    // lay out, the edit-mode tests check every control.
    expect(find.text(WatchlistStrings.done), findsOneWidget);
    expectNavigationFor(layout);
  });

  testLayoutMatrix('watchlist with no lists lays out', (tester, layout) async {
    await WatchlistTestApp().pump(tester);

    expect(find.text(WatchlistStrings.noListsTitle), findsOneWidget);
    expectNavigationFor(layout);
  });

  testLayoutMatrix('an empty list lays out', (tester, layout) async {
    await WatchlistTestApp(lists: lists, activeId: 'long').pump(tester);

    expect(find.text(WatchlistStrings.emptyListTitle), findsOneWidget);
    expectNavigationFor(layout);
  });

  testLayoutMatrix('an empty list in edit mode lays out', (
    tester,
    layout,
  ) async {
    await WatchlistTestApp(lists: lists, activeId: 'long').pump(tester);
    await tester.tap(find.text(WatchlistStrings.edit));
    await tester.pumpAndSettle();

    expect(find.text(WatchlistStrings.deleteList), findsOneWidget);
    expect(find.text(WatchlistStrings.emptyListTitle), findsOneWidget);
  });

  testLayoutMatrix('name dialog with an error lays out', (
    tester,
    layout,
  ) async {
    await WatchlistTestApp(lists: lists).pump(tester);
    await tester.tap(find.text(WatchlistStrings.edit));
    await tester.pumpAndSettle();
    await tester.tap(find.text(WatchlistStrings.renameList));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'banks');
    await tester.pump();

    expect(find.text(WatchlistStrings.nameTaken('banks')), findsOneWidget);
  });

  testLayoutMatrix('stock picker lays out', (tester, layout) async {
    await WatchlistTestApp(lists: lists).pump(tester);
    // The button follows the rows, so short windows scroll to it.
    final addStocks = find.text(WatchlistStrings.addStocks);
    await tester.scrollUntilVisible(
      addStocks,
      100,
      scrollable: find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(addStocks);
    await tester.pumpAndSettle();
    await tester.tap(addStocks);
    await tester.pumpAndSettle();

    expect(find.text(WatchlistStrings.pickerHint), findsOneWidget);
  });
}

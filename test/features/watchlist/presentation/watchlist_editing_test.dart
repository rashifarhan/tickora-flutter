import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/strings/watchlist_strings.dart';
import 'package:tickora/features/watchlist/domain/entities/watchlist.dart';
import 'package:tickora/features/watchlist/domain/watchlist_failure.dart';
import 'package:tickora/features/watchlist/presentation/widgets/watchlist_row.dart';

import '../helpers/watchlist_test_app.dart';

void main() {
  final core = Watchlist(
    id: 'core',
    name: 'Core',
    symbols: const ['RELIANCE', 'TCS'],
  );
  final tech = Watchlist(id: 'tech', name: 'Tech', symbols: const ['INFY']);

  List<String> rowOrder(WidgetTester tester) => [
    for (final row in tester.widgetList<WatchlistRow>(
      find.byType(WatchlistRow),
    ))
      row.symbol,
  ];

  Finder chip(String name) => find.widgetWithText(ChoiceChip, name);

  /// Rename and delete live in edit mode.
  Future<void> openListAction(WidgetTester tester, String action) async {
    await tester.tap(find.text(WatchlistStrings.edit));
    await tester.pumpAndSettle();
    await tester.tap(find.text(action));
    await tester.pumpAndSettle();
  }

  testWidgets('with no lists, the empty state creates the first one', (
    tester,
  ) async {
    final app = WatchlistTestApp();
    await app.pump(tester);
    expect(find.text(WatchlistStrings.noListsTitle), findsOneWidget);

    await tester.tap(find.text(WatchlistStrings.createFirstList));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '  Energy ');
    await tester.tap(find.text(WatchlistStrings.create));
    await tester.pumpAndSettle();

    expect(chip('Energy'), findsOneWidget);
    expect(find.text(WatchlistStrings.emptyListTitle), findsOneWidget);
    expect(app.store.activeId, app.repository.lists.single.id);
  });

  testWidgets('the name field validates as the user types', (tester) async {
    final app = WatchlistTestApp(lists: [core]);
    await app.pump(tester);
    await tester.tap(find.byTooltip(WatchlistStrings.newList));
    await tester.pumpAndSettle();

    await tester.tap(find.text(WatchlistStrings.create));
    await tester.pump();
    expect(find.text(WatchlistStrings.nameEmpty), findsOneWidget);

    await tester.enterText(find.byType(TextField), ' CORE ');
    await tester.pump();
    expect(find.text(WatchlistStrings.nameTaken('CORE')), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'a' * 31);
    await tester.pump();
    expect(find.text(WatchlistStrings.nameTooLong(30)), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'a' * 30);
    await tester.tap(find.text(WatchlistStrings.create));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
    expect(chip('a' * 30), findsOneWidget);
  });

  testWidgets('rename keeps the list and shows the new name', (tester) async {
    final app = WatchlistTestApp(lists: [core]);
    await app.pump(tester);

    await openListAction(tester, WatchlistStrings.renameList);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller?.text,
      'Core',
    );
    await tester.enterText(find.byType(TextField), 'Main');
    await tester.tap(find.text(WatchlistStrings.save));
    await tester.pumpAndSettle();

    expect(chip('Main'), findsOneWidget);
    expect(rowOrder(tester), core.symbols);
  });

  testWidgets('delete asks first, then opens the neighbouring list', (
    tester,
  ) async {
    final app = WatchlistTestApp(lists: [core, tech]);
    await app.pump(tester);

    await openListAction(tester, WatchlistStrings.deleteList);
    expect(find.text(WatchlistStrings.deleteTitle('Core')), findsOneWidget);
    await tester.tap(find.text(WatchlistStrings.cancel));
    await tester.pumpAndSettle();
    expect(chip('Core'), findsOneWidget);

    // Still editing after Cancel, so the action is still there.
    await tester.tap(find.text(WatchlistStrings.deleteList));
    await tester.pumpAndSettle();
    await tester.tap(find.text(WatchlistStrings.delete));
    await tester.pumpAndSettle();

    expect(chip('Core'), findsNothing);
    expect(rowOrder(tester), tech.symbols);
    expect(app.store.activeId, 'tech');
    // The neighbour opens in normal mode.
    expect(find.text(WatchlistStrings.edit), findsOneWidget);
  });

  testWidgets('the picker marks added stocks and adds the selected ones', (
    tester,
  ) async {
    // Tall enough for the sheet to show all ten stocks at once.
    tester.view
      ..physicalSize = const Size(800, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final app = WatchlistTestApp(lists: [core]);
    await app.pump(tester);

    await tester.tap(find.text(WatchlistStrings.addStocks));
    await tester.pumpAndSettle();
    final reliance = tester.widget<CheckboxListTile>(
      find.widgetWithText(CheckboxListTile, 'RELIANCE'),
    );
    expect(reliance.value, isTrue);
    expect(reliance.onChanged, isNull);
    expect(
      find.text(WatchlistStrings.alreadyAdded('Reliance Industries')),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(CheckboxListTile, 'LT'));
    // ITC's company name is also ITC, so the tile matches twice.
    await tester.tap(find.widgetWithText(CheckboxListTile, 'ITC').first);
    await tester.pump();
    await tester.tap(find.text(WatchlistStrings.addSelected(2)));
    await tester.pumpAndSettle();

    // Catalog order, after the stocks already in the list.
    expect(rowOrder(tester), ['RELIANCE', 'TCS', 'ITC', 'LT']);
  });

  testWidgets('an empty list offers to add stocks', (tester) async {
    final app = WatchlistTestApp(
      lists: [Watchlist(id: 'e', name: 'Empty', symbols: const [])],
    );
    await app.pump(tester);
    expect(find.text(WatchlistStrings.emptyListTitle), findsOneWidget);

    await tester.tap(find.text(WatchlistStrings.addStocks));
    await tester.pumpAndSettle();

    expect(find.text(WatchlistStrings.pickerHint), findsOneWidget);
  });

  testWidgets('a load failure shows a retry that recovers', (tester) async {
    final app = WatchlistTestApp(lists: [core]);
    app.repository.readFailure = const WatchlistStorageFailure('locked');
    await app.pump(tester);
    expect(find.text(WatchlistStrings.loadFailedTitle), findsOneWidget);
    expect(find.text(WatchlistStrings.storageFailed), findsOneWidget);

    app.repository.readFailure = null;
    await tester.tap(find.text(AppStrings.retry));
    await tester.pumpAndSettle();

    expect(rowOrder(tester), core.symbols);
  });

  testWidgets('a failed save is reported and the row comes back', (
    tester,
  ) async {
    final app = WatchlistTestApp(lists: [core]);
    await app.pump(tester);
    await tester.tap(find.text(WatchlistStrings.edit));
    await tester.pumpAndSettle();
    app.repository.failNextWrite = const WatchlistStorageFailure('disk full');

    await tester.tap(find.byTooltip(WatchlistStrings.removeStock('TCS')));
    await tester.pumpAndSettle();

    expect(rowOrder(tester), core.symbols);
    expect(find.text(WatchlistStrings.storageFailed), findsOneWidget);
  });
}

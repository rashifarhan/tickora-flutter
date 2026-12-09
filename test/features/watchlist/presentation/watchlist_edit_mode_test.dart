import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/app/router/app_routes.dart';
import 'package:tickora/core/strings/watchlist_strings.dart';
import 'package:tickora/core/theme/app_spacing.dart';
import 'package:tickora/features/watchlist/domain/entities/watchlist.dart';
import 'package:tickora/features/watchlist/presentation/bloc/watchlist_bloc.dart';
import 'package:tickora/features/watchlist/presentation/widgets/watchlist_row.dart';

import '../helpers/watchlist_test_app.dart';

/// The Edit toggle: everyday rows stay clean; editing reveals − to remove,
/// ≡ to reorder and the list's rename and delete actions.
void main() {
  final core = Watchlist(
    id: 'core',
    name: 'Core',
    symbols: const ['RELIANCE', 'TCS'],
  );
  final tech = Watchlist(id: 'tech', name: 'Tech', symbols: const ['INFY']);

  Finder chip(String name) => find.widgetWithText(ChoiceChip, name);
  final removeButtons = find.byIcon(Icons.remove_circle);
  final dragHandles = find.byIcon(Icons.drag_handle);

  List<String> rowOrder(WidgetTester tester) => [
    for (final row in tester.widgetList<WatchlistRow>(
      find.byType(WatchlistRow),
    ))
      row.symbol,
  ];

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  testWidgets('normal mode shows clean rows under a column header', (
    tester,
  ) async {
    await WatchlistTestApp(lists: [core]).pump(tester);

    expect(removeButtons, findsNothing);
    expect(dragHandles, findsNothing);
    expect(find.text(WatchlistStrings.renameList), findsNothing);
    expect(find.text(WatchlistStrings.deleteList), findsNothing);
    expect(find.text(WatchlistStrings.columnStock), findsOneWidget);
    expect(find.text(WatchlistStrings.columnPrice), findsOneWidget);
    expect(find.text(WatchlistStrings.columnChange), findsOneWidget);
    expect(find.text(WatchlistStrings.edit), findsOneWidget);
  });

  testWidgets('Edit shows remove, reorder and list actions; Done hides them', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final app = WatchlistTestApp(lists: [core]);
    await app.pump(tester);

    await tapText(tester, WatchlistStrings.edit);
    expect(removeButtons, findsNWidgets(core.symbols.length));
    expect(dragHandles, findsNWidgets(core.symbols.length));
    expect(find.byTooltip(WatchlistStrings.removeStock('TCS')), findsOneWidget);
    expect(
      find.bySemanticsLabel(WatchlistStrings.reorderStock('TCS')),
      findsOneWidget,
    );
    expect(find.text(WatchlistStrings.renameList), findsOneWidget);
    expect(find.text(WatchlistStrings.deleteList), findsOneWidget);
    expect(find.text(WatchlistStrings.done), findsOneWidget);
    expect((app.bloc(tester).state as WatchlistReady).isEditing, isTrue);

    await tapText(tester, WatchlistStrings.done);
    expect(removeButtons, findsNothing);
    expect(dragHandles, findsNothing);
    expect(find.text(WatchlistStrings.deleteList), findsNothing);
    expect(find.text(WatchlistStrings.edit), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('remove targets are at least the minimum touch size', (
    tester,
  ) async {
    await WatchlistTestApp(lists: [core]).pump(tester);
    await tapText(tester, WatchlistStrings.edit);

    final remove = tester.getSize(
      find.byTooltip(WatchlistStrings.removeStock('TCS')),
    );
    expect(remove.width, greaterThanOrEqualTo(AppSpacing.minTouchTarget));
    expect(remove.height, greaterThanOrEqualTo(AppSpacing.minTouchTarget));
  });

  testWidgets('tapping a list chip switches lists and ends editing', (
    tester,
  ) async {
    final app = WatchlistTestApp(lists: [core, tech]);
    await app.pump(tester);
    expect(tester.widget<ChoiceChip>(chip('Core')).selected, isTrue);
    await tapText(tester, WatchlistStrings.edit);

    await tester.tap(chip('Tech'));
    await tester.pumpAndSettle();

    expect(tester.widget<ChoiceChip>(chip('Tech')).selected, isTrue);
    expect(tester.widget<ChoiceChip>(chip('Core')).selected, isFalse);
    expect(rowOrder(tester), tech.symbols);
    expect(removeButtons, findsNothing);
    expect(find.text(WatchlistStrings.edit), findsOneWidget);
    expect(app.store.activeId, 'tech');
  });

  testWidgets('while editing, tapping a row does not open the ticket', (
    tester,
  ) async {
    final app = WatchlistTestApp(lists: [core]);
    await app.pump(tester);
    await tapText(tester, WatchlistStrings.edit);

    await tester.tap(find.text('TCS'));
    await tester.pumpAndSettle();

    expect(app.location, AppRoutes.watchlist);
  });

  testWidgets('Add stocks after the rows opens the stock picker', (
    tester,
  ) async {
    await WatchlistTestApp(lists: [core]).pump(tester);
    final button = find.ancestor(
      of: find.text(WatchlistStrings.addStocks),
      matching: find.byWidgetPredicate((widget) => widget is FilledButton),
    );
    expect(button, findsOneWidget);
    // It follows the last row instead of floating over the list.
    expect(
      tester.getTopLeft(button).dy,
      greaterThan(tester.getBottomLeft(find.byKey(const ValueKey('TCS'))).dy),
    );

    await tester.tap(button);
    await tester.pumpAndSettle();

    expect(find.text(WatchlistStrings.pickerHint), findsOneWidget);
  });

  testWidgets('the + chip opens the new list flow', (tester) async {
    await WatchlistTestApp(lists: [core]).pump(tester);

    await tester.tap(find.byTooltip(WatchlistStrings.newList));
    await tester.pumpAndSettle();

    expect(find.text(WatchlistStrings.createTitle), findsOneWidget);
  });
}

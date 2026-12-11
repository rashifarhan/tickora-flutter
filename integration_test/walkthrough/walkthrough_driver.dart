import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/app/bootstrap.dart';

/// Drives the real app at a human pace for the walkthrough recording.
///
/// Every step waits long enough to be seen on video. Scene and caption
/// markers go to the log with a wall-clock time, so the editing script can
/// line captions up with the screen recording.
class WalkthroughDriver {
  WalkthroughDriver(this.tester);

  final WidgetTester tester;

  void Function(FlutterErrorDetails)? _testErrorHandler;

  /// Starts the app exactly as `main()` does, on the real database.
  Future<void> launch() async {
    // Integration tests do not fake the keyboard by default; typing on
    // camera needs it.
    tester.testTextInput.register();
    _testErrorHandler = FlutterError.onError;
    await bootstrap();
    // Let the test framework see errors, so a failed step stops the run
    // with a readable message instead of hanging.
    finish();
    await wait(2.5);
  }

  /// Gives the test framework back the error handler `bootstrap` replaced.
  void finish() => FlutterError.onError = _testErrorHandler;

  void scene(String title) => _mark('SCENE', title);

  void caption(String text) => _mark('CAPTION', text);

  void _mark(String kind, String text) => debugPrint(
    'WALKTHROUGH|$kind|${DateTime.now().millisecondsSinceEpoch}|$text',
  );

  /// Multiplies every pause; a dry run uses
  /// `--dart-define=WALKTHROUGH_PACE=0.25` to check the script quickly.
  static final double _pace =
      double.tryParse(const String.fromEnvironment('WALKTHROUGH_PACE')) ?? 1;

  Future<void> wait(double seconds) =>
      tester.pump(Duration(milliseconds: (seconds * 1000 * _pace).round()));

  Future<void> tap(Finder finder, {double after = 1.2}) async {
    if (finder.evaluate().isEmpty) _dumpScreen();
    expect(finder, findsAtLeastNWidgets(1));
    await tester.tap(finder.first);
    await wait(after);
  }

  /// Logs the text on screen, so a failed step shows where the app was.
  void _dumpScreen() {
    final texts = find
        .byType(Text)
        .evaluate()
        .map((element) => (element.widget as Text).data)
        .whereType<String>()
        .join(' | ');
    _mark('SCREEN', texts);
  }

  Future<void> tapText(String text, {double after = 1.2}) =>
      tap(find.text(text), after: after);

  /// Taps [symbol] inside a [row] widget. Tab screens stay alive behind
  /// the visible one, so a bare text finder can match a hidden screen.
  Future<void> tapRow(Type row, String symbol, {double after = 1.2}) => tap(
    find.descendant(of: find.byType(row), matching: find.text(symbol)),
    after: after,
  );

  Future<void> tapTooltip(String tooltip, {double after = 1.2}) =>
      tap(find.byTooltip(tooltip), after: after);

  Future<void> tapChip(String label, {double after = 1.2}) =>
      tap(find.widgetWithText(ChoiceChip, label), after: after);

  Future<void> navTo(String label) => tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
    after: 1.5,
  );

  /// Types [text] one character at a time into the only text field shown,
  /// replacing what was there.
  Future<void> type(String text, {Finder? field, double after = 1}) async {
    final target = (field ?? find.byType(TextField)).first;
    for (var i = 1; i <= text.length; i++) {
      await tester.enterText(target, text.substring(0, i));
      await wait(0.14);
    }
    await wait(after);
  }

  Future<void> drag(Finder from, Offset by, {double seconds = 1.4}) async {
    await tester.timedDrag(
      from.first,
      by,
      Duration(milliseconds: (seconds * 1000).round()),
    );
    await wait(1.2);
  }

  /// Smoothly scrolls the list that contains [inside] by [dy] logical
  /// pixels. Animating the position (instead of a drag) leaves no fling, so
  /// the next tap lands on a list that has stopped.
  Future<void> scroll(Finder inside, double dy) async {
    final list = find.ancestor(
      of: inside.first,
      matching: find.byType(Scrollable),
    );
    final position = tester.state<ScrollableState>(list.first).position;
    final target = (position.pixels + dy).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    await position.animateTo(
      target,
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeInOut,
    );
    await wait(0.6);
  }

  /// Closes a modal bottom sheet by tapping the dimmed area above it.
  Future<void> closeSheet() async {
    await tester.tapAt(const Offset(200, 90));
    await wait(1.2);
  }

  Future<void> back() async {
    await tester.pageBack();
    await wait(1.5);
  }
}

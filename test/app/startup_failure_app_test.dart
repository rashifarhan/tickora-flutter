import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tickora/app/startup_failure_app.dart';
import 'package:tickora/core/strings/app_strings.dart';

void main() {
  OutlinedButton retryButton(WidgetTester tester) =>
      tester.widget<OutlinedButton>(
        find.widgetWithText(OutlinedButton, AppStrings.retry),
      );

  testWidgets('Retry is disabled while an attempt runs and runs only once', (
    tester,
  ) async {
    var calls = 0;
    final attempt = Completer<void>();
    await tester.pumpWidget(
      StartupFailureApp(
        onRetry: () {
          calls++;
          return attempt.future;
        },
      ),
    );

    await tester.tap(find.text(AppStrings.retry));
    await tester.pump();
    expect(retryButton(tester).onPressed, isNull);

    await tester.tap(find.text(AppStrings.retry), warnIfMissed: false);
    await tester.pump();
    expect(calls, 1);

    attempt.complete();
    await tester.pumpAndSettle();
    expect(retryButton(tester).onPressed, isNotNull);
  });

  testWidgets('Retry is enabled again after an attempt throws', (tester) async {
    await tester.pumpWidget(
      StartupFailureApp(onRetry: () async => throw StateError('still failing')),
    );

    await tester.tap(find.text(AppStrings.retry));
    await tester.pumpAndSettle();

    expect(retryButton(tester).onPressed, isNotNull);
  });
}

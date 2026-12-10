// Second half of the recorded walkthrough: run after walkthrough_test.dart,
// in a new app process, to show that everything was saved.
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:tickora/core/strings/app_strings.dart';
import 'package:tickora/core/strings/portfolio_strings.dart';
import 'package:tickora/core/strings/settings_strings.dart';

import 'walkthrough_driver.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized().framePolicy =
      LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('walkthrough: data survives a restart', (tester) async {
    final d = WalkthroughDriver(tester);
    await d.launch();

    d
      ..scene('After a restart')
      ..caption(
        'The app was closed and opened again. Funds and account value are '
        'read back from the local SQLite database.',
      );
    await d.wait(4.5);

    d.caption('Watchlists keep their stocks, their order and their names.');
    await d.navTo(AppStrings.navWatchlist);
    await d.tapText('Bank stocks', after: 3.5);

    d.caption('Holdings and the full order history are restored.');
    await d.navTo(AppStrings.navPortfolio);
    await d.wait(3);
    await d.tapText(PortfolioStrings.ordersSegment, after: 3.5);

    d.caption(
      'Tickora starts in dark. Settings switches to light, or to follow '
      'the device.',
    );
    await d.navTo(AppStrings.navHome);
    await d.tapTooltip(SettingsStrings.openSettings, after: 2);
    await d.tapText(SettingsStrings.themeLight, after: 2.5);
    await d.back();
    await d.wait(3.5);
    await d.tapTooltip(SettingsStrings.openSettings, after: 1.5);
    await d.tapText(SettingsStrings.themeDark, after: 2);
    await d.back();
    await d.wait(3);
    d
      ..caption('END')
      ..finish();
  }, timeout: const Timeout(Duration(minutes: 10)));
}

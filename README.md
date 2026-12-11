# Tickora

**Every tick. Every trade.** A simulated Indian stock trading app in Flutter: live mock prices, watchlists,
a Buy/Sell ticket and a portfolio with live P&L. Simulated market · Virtual funds · No real money.

## Run it

- Install Flutter **stable** (built with Flutter 3.47.9 / Dart 3.13.7).
- Run `flutter pub get`, then `flutter run`.
- No API keys, accounts, backend or network needed. You start with ₹1,00,000 of virtual funds.
- Run the tests with `flutter test`. Run the end-to-end flow with
  `flutter test integration_test/app_flow_test.dart -d <device>`.

## Walkthrough video

[`walkthrough/tickora_walkthrough.mp4`](walkthrough/tickora_walkthrough.mp4) is 3:10 long and has captions. It
shows every feature on the iPhone 17 Pro simulator, including an app restart.

## Features

| Feature | What it does | Main tests | Video |
|---|---|---|---|
| Watchlists | Several lists: create, rename, delete, add stocks, drag to reorder, remove with Undo. Kept after a restart. | `test/features/watchlist/` | 0:13–0:33 |
| Live prices | One mock feed drives every screen. Rows flash green or red. 10 / 50 / 100 ticks/s presets. | `test/features/market/` | 0:39–1:02 |
| Buy/Sell | Live price and estimate, inline errors. Wallet, holding and order change in one SQLite transaction. | `test/features/trading/` | 1:08–1:53 |
| Holdings | Live P&L per stock and in total. Sort by P&L, value or symbol. Order history with filters. | `test/features/portfolio/` | 1:58–2:26 |
| Restart | Lists, wallet, holdings and orders are restored. | `integration_test/app_flow_test.dart` | 2:43–2:57 |

Every requirement, with the exact test name and code location, is listed in [`docs/evidence.md`](docs/evidence.md).

## How it is built

- Clean layers per feature (`presentation → domain ← data`), BLoC for state, GoRouter for navigation, SQLite for storage.
- One market feed is the only source of prices. Each row rebuilds only when its own stock ticks.
- Money is stored as whole paise (`int`), never `double`.

More in [`docs/architecture.md`](docs/architecture.md), [`docs/testing.md`](docs/testing.md),
[`docs/performance.md`](docs/performance.md) and the decision records in [`docs/adr/`](docs/adr/).

## Assumptions

- No brokerage or taxes. The market is always open. Market orders only, in whole shares.
- Prices restart from fixed starting values on each launch. They move in ₹0.05 steps.
- The feed pauses when the app is in the background.
- The default watchlist is created once and is not recreated after you delete it.
- The P&L sort puts the highest P&L in rupees first, so a row moves when it crosses zero.

## Tested platforms and limitations

- **iOS simulator:** every feature checked by hand, and the end-to-end test passes.
- **Android:** the debug APK builds in CI, but it has not been run on a device.
- **macOS, Windows, Linux:** the code supports them, but they have not been run. Web is not supported.
- **Smooth under load:** the feed publishes at most one update per frame and only the ticked row rebuilds (tested).
  On the iOS simulator (debug build) the Extreme preset delivered about 96 ticks/s from one feed. No frame-time figures are claimed.

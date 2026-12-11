# Testing

## How to run

```bash
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze                       # expected: No issues found
flutter test                          # unit, BLoC and widget tests (offline, deterministic)
flutter test --coverage               # same, plus coverage/lcov.info
flutter test integration_test/app_flow_test.dart -d <device-id>   # end-to-end on a simulator or device
```

`flutter devices` lists device ids. The unit and widget tests need no device: they use an in-memory SQLite
database through `sqflite_common_ffi`, a seeded `Random` and a fake clock.

CI (`.github/workflows/ci.yml`) runs format, analyze, `flutter test --coverage` and `flutter build apk --debug` on
every pull request. The integration tests need a device or simulator, so they run locally.

## Principles

- **Deterministic.** No real timers or waits in `test/`: `fake_async`, an injected `Clock` and `Random(seed)`.
  The same seed always gives the same tick sequence.
- **Real database where money is involved.** Repository tests use a real SQLite database (in memory, or a temp
  file when a test reopens it), not mocks. Mocks (`mocktail`) are only used at repository interfaces in BLoC and
  widget tests.
- **Exact paise.** Money assertions compare `int` paise, not formatted strings (except in formatter tests).
- **One behaviour per test**, named as a sentence after the scenario it proves. The evidence matrix in
  [`evidence.md`](evidence.md) quotes these names.

Shared helpers live in `test/helpers/`: `FakeClock`, `FakeMarketRepository`, `openTestDatabase()` and the
layout matrix driver.

## What each suite proves

| Suite | Proves |
|---|---|
| `test/core/money/` | `Money` and `Bps` arithmetic is exact: `3 × ₹245.75 = 73725` paise, `0.1 + 0.2` rupees is 30 paise, one round-half-away-from-zero rule, cost-basis allocation refuses invalid inputs, Indian digit grouping and signs. |
| `test/core/database/` | First-launch seed (10 stocks, ₹1,00,000 once, default watchlist), every constraint (no negative balance, one wallet row, unique client order id, integer-only money, unique watchlist names ignoring case), cascade deletes, no re-seeding on reopen, and the version 1 → 2 upgrade keeping existing orders. |
| `test/core/market/` | `Quote` change and basis points use integer math; `MarketCubit` follows the feed; `LivePriceText` flashes up/down against the previous tick and not on equal price, first build, reorder or with animations off; market breadth counts. |
| `test/features/market/` | The feed is deterministic for a seed, stays on the ₹0.05 grid and within its bounds, delivers each preset's rate, keeps one instance and one timer per stock when the rate changes, pauses and resumes without losing prices, and disposes every timer. The repository publishes at most one snapshot per frame with a trailing emit, keeps untouched quotes identical, publishes metrics once a second only while listened to, and pauses in the background. The Markets screen rebuilds only the ticked row. |
| `test/features/watchlist/` | Name rules (trim, 1–30, unique ignoring case), create / rename / delete / add / remove / reorder in one transaction with rollback, restore after reopening the file, the deleted default is not recreated, the same stock in two lists, live rows (only the ticked row rebuilds, reordered rows keep their price, removed rows stop updating), edit mode, Undo, empty and error states. |
| `test/features/trading/` | `OrderRules` and `QuantityLimits` (pure), and `SqliteLedger` against a real database: weighted cost on buys, proportional cost removal on sells, selling to zero deletes the row, exact-balance buys, 1-paisa overdraws refused, rollback of all three tables on an injected fault, duplicate client ids, rapid submits, competing orders serialised, price captured before the first await, rejected orders recorded, and restore after reopening the file. Ticket BLoC and screen: every inline error, live revalidation on ticks, one "price changed" notice, `droppable()` submit, navigation only after commit, keyboard-safe layout. |
| `test/features/portfolio/` | `ValuePortfolio`: totals equal the sum of rows, signed P&L sort with tie-break, a scripted loss-to-gain crossover reorders the list with totals equal at every step. Holdings and orders cubits and screens: add/update/remove rows, sort chips, newest-first history with filters and day groups, confirmation read by id (executed, rejected, not found, storage error). |
| `test/features/home/`, `test/features/settings/` | Home sections fail independently and retry on their own; account summary maths; the theme starts dark, is saved and read back after a restart, and a failed save is reported. |
| `test/app/` | Dependency injection wires one of everything; the startup failure screen retries without deleting data; the app shell switches tabs; the **layout matrix** renders every screen at 320, 390, 768 and 1280 dp, text scale 0.85 / 1.0 / 2.0, light and dark, with no overflow, a bottom bar below 600 dp and a rail from 600 dp. |
| `integration_test/app_flow_test.dart` | The whole app on a real device: create a list, add RELIANCE, buy, check the wallet and holding, sell all, check the order history, then reopen the database and app and check everything is restored. Uses a seeded feed and a temporary database file. |
| `integration_test/walkthrough/` | Not a correctness suite: it drives the app slowly for the walkthrough video recording. |

## What is not covered by automated tests

- Frame timings under load: not measured by a test; the design and how to profile it are in
  [`performance.md`](performance.md).
- Running on Android, macOS, Windows or Linux devices: only the iOS simulator has been used for manual and
  integration runs (see README, Tested platforms).

# Tickora

**Every tick. Every trade.** A simulated, real-time Indian stock trading app built with Flutter for the
021 Trading App assignment. A mock market feed (no backend) drives watchlists, a live Buy/Sell ticket and a
portfolio with live P&L, paid for with virtual funds.

Simulated market · Virtual funds · No real money, no real orders.

## Run it

Requires the Flutter **stable** channel. Developed and tested with **Flutter 3.47.9 / Dart 3.13.7**.

```bash
flutter pub get
flutter run
```

No API keys, accounts or extra setup. Everything runs on the device; nothing needs the network at runtime.

## Walkthrough video

[`walkthrough/tickora_walkthrough.mp4`](walkthrough/tickora_walkthrough.mp4) (3:10, 1920×1080, captions, no audio)
shows every feature end to end on the iPhone 17 Pro simulator, including an app restart.
The caption timeline is in [`walkthrough/captions.md`](walkthrough/captions.md).

## Features

| Feature | What it does |
|---|---|
| 1. Watchlists | Several named lists (create, rename, delete with confirmation). Add any of the 10 stocks from a picker, drag to reorder, remove with Undo. Lists, contents and order are stored in SQLite and restored after a restart. |
| 2. Live prices | One mock feed (bounded random walk on the ₹0.05 grid) drives every screen. Rows flash green or red against the previous tick. Normal / Stress / Extreme = 10 / 50 / 100 ticks per second in total, switchable at runtime in Feed diagnostics. Pauses in the background. |
| 3. Buy/Sell ticket | Market order ticket with the live price, live order estimate and inline validation (fractional, zero, above max, not enough funds with the exact shortfall, not enough shares). Wallet, holding and order change in one SQLite transaction. |
| 4. Holdings | Quantity, average cost, live price, current value and P&L (₹ and %) per holding, plus totals that always equal the sum of the rows. Sort by P&L, current value or symbol. |
| Orders | Full history (executed and rejected), newest first, with All / Buy / Sell filters and a detail screen per order. |
| Home | Account value, market pulse, a watchlist preview and recent orders. |
| Settings | Theme: dark by default, light, or follow the device. |
| Feed diagnostics | Opened from Markets: configured and measured tick rate, feed instances and subscribers, rate presets, pause and resume. |

## Requirement → evidence matrix

Each row is an acceptance criterion from the requirement issues (#2–#6). Test paths are under `test/`
unless they start with `integration_test/`; the test name is quoted exactly. Code paths are under `lib/`.
Video times refer to the walkthrough above.

### Feature 1: Watchlists

| Requirement / scenario | Test | Code | Video |
|---|---|---|---|
| Create, rename and delete lists; names trimmed, 1–30 characters, unique ignoring case | `features/watchlist/domain/watchlist_name_rules_test.dart` › "rejects a name taken by another list, ignoring case", "accepts exactly 30 characters", "rejects 31 characters"; `features/watchlist/data/sqflite_watchlist_repository_test.dart` › "rejects a duplicate name that differs only in case" | `features/watchlist/domain/watchlist_name_rules.dart`, `features/watchlist/data/repositories/sqflite_watchlist_repository.dart` | 0:13, 0:33 |
| Delete asks for confirmation, then opens a neighbouring list | `features/watchlist/presentation/watchlist_editing_test.dart` › "delete asks first, then opens the neighbouring list" | `features/watchlist/presentation/widgets/delete_watchlist_dialog.dart`, `features/watchlist/presentation/bloc/watchlist_bloc.dart` | 0:33 |
| Add stocks from a picker of the 10 stocks; added ones are marked | `features/watchlist/presentation/watchlist_editing_test.dart` › "the picker marks added stocks and adds the selected ones" | `features/watchlist/presentation/widgets/stock_picker_sheet.dart` | 0:22 |
| Reorder by drag handle, stored in one transaction | `features/watchlist/presentation/watchlist_live_rows_test.dart` › "dragging the handle reorders the list"; `features/watchlist/data/sqflite_watchlist_repository_test.dart` › "stores the new order", "rolls back every position when the transaction fails" | `features/watchlist/data/repositories/sqflite_watchlist_repository.dart` | 0:27 |
| Remove a stock with Undo; a removed stock gets no updates | `features/watchlist/presentation/watchlist_live_rows_test.dart` › "a removed stock disappears and gets no updates; undo restores" | `features/watchlist/presentation/bloc/stock_removal.dart` | 0:30 |
| Rows show symbol, company, live price and change; a tick updates the price in place | `features/watchlist/presentation/watchlist_live_rows_test.dart` › "rows show symbol, company and the live price", "a tick updates the price in place" | `features/watchlist/presentation/widgets/watchlist_row.dart`, `core/market/widgets/live_price_text.dart` | 0:09 |
| Reordered rows keep the right live price | `features/watchlist/presentation/watchlist_live_rows_test.dart` › "reordered rows keep the right live price" | `features/watchlist/presentation/widgets/watchlist_rows_sliver.dart` | 0:27 |
| The same stock in two lists shows the identical price | `features/watchlist/presentation/watchlist_live_rows_test.dart` › "the same stock in two lists shows the identical price"; `features/watchlist/data/sqflite_watchlist_repository_test.dart` › "the same stock can be in two lists" | `core/market/market_cubit.dart` (rows select by symbol) | — |
| A restart restores lists, contents and order | `features/watchlist/data/sqflite_watchlist_repository_test.dart` › "lists, contents and order are restored"; `integration_test/app_flow_test.dart` | `core/database/app_database.dart` | 2:50 |
| A deleted default list is not recreated | `features/watchlist/data/sqflite_watchlist_repository_test.dart` › "a deleted default list is not recreated"; `core/database/app_database_test.dart` › "does not recreate a default watchlist the user deleted" | `core/database/app_database.dart` (seeding only in `onCreate`) | — |
| Empty state with an action | `features/watchlist/presentation/watchlist_editing_test.dart` › "an empty list offers to add stocks", "with no lists, the empty state creates the first one" | `features/watchlist/presentation/widgets/watchlist_empty_list.dart` | 0:19 |
| Tapping a row opens the ticket for that stock | `features/watchlist/presentation/watchlist_live_rows_test.dart` › "tapping a row opens the ticket for that stock" | `app/router/` | — |

### Feature 2: Live prices (mock market feed)

| Requirement / scenario | Test | Code | Video |
|---|---|---|---|
| One feed instance; changing the rate reconfigures the same feed | `features/market/data/datasources/mock_market_feed_test.dart` › "changing the rate keeps the instance, its prices and one timer per stock"; `features/market/data/repositories/market_repository_impl_test.dart` › "changing the rate keeps one feed instance and no extra timers" | `features/market/data/datasources/mock_market_feed.dart`, `app/di/modules/market_module.dart` | 0:50 |
| Bounded random walk on the ₹0.05 grid, deterministic with a seed | `features/market/data/datasources/mock_market_feed_test.dart` › "the same seed and clock produce the same tick sequence", "every price is a positive multiple of 5 paise", "a tick moves the price by at most 0.15% of the previous price", "prices stay within 20% of the previous close" | `features/market/data/datasources/mock_market_feed.dart` | — |
| Normal / Stress / Extreme presets (1 / 5 / 10 per stock) | `features/market/data/datasources/mock_market_feed_test.dart` › "each preset delivers its configured rate on average"; `features/market/presentation/bloc/feed_diagnostics_cubit_test.dart` › "selecting a preset reconfigures the feed and keeps the metrics" | `core/constants/tick_rate_preset.dart`, `features/market/presentation/widgets/feed_diagnostics_sheet.dart` | 0:50, 1:00 |
| Ticks are coalesced to at most one snapshot per frame; a quote exists for every stock before the first tick | `features/market/data/repositories/market_repository_impl_test.dart` › "many ticks within one frame publish one snapshot with the latest price", "a steady stream of ticks publishes at most once per frame", "a quote for every stock exists before any tick" | `features/market/data/repositories/market_repository_impl.dart` | — |
| Only the ticked row rebuilds | `features/market/presentation/screens/markets_screen_test.dart` › "a tick for one symbol rebuilds only that row"; `features/watchlist/presentation/watchlist_live_rows_test.dart` › "only the ticked row rebuilds" | `features/market/presentation/widgets/market_row.dart` (`BlocSelector` per row) | 0:54 |
| Flash green on a rise, red on a fall; no flash on an equal price, first build or after a reorder | `core/market/live_price_text_test.dart` › "flashes the gain colour when a tick moves the price up", "flashes the loss colour when a tick moves the price down", "does not flash when a tick keeps the price", "does not flash on first build", "does not flash after a reorder" | `core/market/widgets/live_price_text.dart` | 0:39 |
| Feed pauses in the background and resumes | `features/market/presentation/lifecycle/feed_lifecycle_binding_test.dart` › "the feed pauses when the app goes to the background and resumes when it returns" | `features/market/presentation/lifecycle/feed_lifecycle_binding.dart` | 1:02 |
| Diagnostics: configured vs measured rate, feed instances, subscribers, at most one update a second | `features/market/data/repositories/market_repository_impl_test.dart` › "metrics publish once a second with configured and measured rate, instances and subscribers" | `core/market/feed_metrics.dart`, `features/market/presentation/bloc/feed_diagnostics_cubit.dart` | 0:45 |
| Stress run at 50 ticks/s profiled on a device | Pending (see [`docs/performance.md`](docs/performance.md)) | — | — |

### Feature 3: Buy/Sell ticket and order execution

| Requirement / scenario | Test | Code | Video |
|---|---|---|---|
| Ticket opens pre-filled for the stock, on the side it was given | `features/trading/presentation/trade_ticket_bloc_test.dart` › "loads, then shows 1 share priced from the live quote", "opens on the side it was given" | `features/trading/presentation/bloc/trade_ticket_bloc.dart` | 1:08 |
| Live price and estimate update on every tick; validation re-runs | `features/trading/presentation/trade_ticket_bloc_test.dart` › "a quote change updates the projected value and validation"; `features/trading/presentation/trade_screen_test.dart` › "the preview follows the live price", "a tick that makes the order unaffordable says so once" | `features/trading/presentation/bloc/ticket_evaluation.dart` | 1:10 |
| Inline errors: not a whole number, zero, above max | `features/trading/presentation/trade_ticket_bloc_test.dart` › "not a whole number", "above max, including numbers too long for an int"; `features/trading/domain/order_rules_test.dart` › "rejects quantities outside 1..max" | `features/trading/presentation/bloc/ticket_validation.dart` | 1:14 |
| Not enough funds, with the exact shortfall (a buy of exactly the balance is allowed) | `features/trading/presentation/trade_ticket_bloc_test.dart` › "insufficient funds reports what is needed and what is held", "a buy costing exactly the whole balance is valid"; `features/trading/data/sqlite_ledger_orders_test.dart` › "blocks a buy whose value exceeds the balance by 1 paisa" | `features/trading/domain/usecases/order_rules.dart` | 1:18 |
| Selling more than held, or with no holding, is refused | `features/trading/data/sqlite_ledger_orders_test.dart` › "sell more than held is rejected and changes nothing", "sell with no holding is rejected with held 0" | `features/trading/domain/usecases/order_rules.dart` | 1:43, 1:46 |
| Max fills in the most shares possible | `features/trading/domain/quantity_limits_test.dart` › "funds that are an exact multiple buy every share they cover", "is the shares held, whatever the funds" | `features/trading/domain/usecases/quantity_limits.dart` | 1:22 |
| Wallet, holding and order change in one transaction; a failure rolls back all three | `features/trading/data/sqlite_ledger_safety_test.dart` › "a failure mid-transaction on a buy rolls back all three tables", "a failure mid-transaction on a sell rolls back all three tables" | `features/trading/data/repositories/sqlite_ledger.dart` | 1:25 |
| The execution price is captured before any await | `features/trading/data/sqlite_ledger_safety_test.dart` › "the price captured before the first await is the one recorded", "an order queued behind another keeps its own captured price" | `features/trading/data/repositories/sqlite_ledger.dart` (`placeOrder`) | — |
| Rapid taps place exactly one order; competing orders never overdraw | `features/trading/presentation/trade_ticket_bloc_test.dart` › "rapid repeated submits place exactly one order"; `features/trading/data/sqlite_ledger_safety_test.dart` › "duplicate clientOrderId executes once and then is rejected", "two orders competing for the same funds are serialized and the balance never goes negative" | `trade_ticket_bloc.dart` (`droppable()`), `features/trading/data/datasources/async_mutex.dart` | — |
| Money precision: integer paise | `core/money/money_test.dart` › "3 shares at ₹245.75 cost exactly 73725 paise"; `features/trading/data/sqlite_ledger_orders_test.dart` › "precision: buy 3 at ₹245.75 records exactly 73725 paise" | `core/money/money.dart` | — |
| Buy creates or adds to a holding (weighted average) | `features/trading/data/sqlite_ledger_orders_test.dart` › "buy new creates the holding, debits the wallet and records the order", "buy existing adds to the cost basis (weighted average)" | `features/trading/domain/usecases/order_rules.dart` | 1:25, 1:36 |
| Sell reduces the holding; selling to zero deletes it; realised P&L | `features/trading/data/sqlite_ledger_orders_test.dart` › "sell partial removes cost in proportion, rounded half up", "sell all deletes the holding row and credits the proceeds", "several buys, partial sells and a final close leave cost basis exact and delete the row" | `features/trading/domain/usecases/order_rules.dart` | 1:50, 1:53 |
| Confirmation only after commit; reads the order by id; Back cannot resubmit | `features/trading/presentation/trade_screen_test.dart` › "a committed order navigates to its confirmation", "a fault in the ledger shows why and stays on the ticket"; `features/portfolio/presentation/bloc/order_confirmation_cubit_test.dart` › "reads the order by id from the ledger" | `features/portfolio/presentation/screens/order_confirmation_screen.dart` | 1:30 |
| Wallet, holdings and orders survive a restart | `features/trading/data/sqlite_ledger_safety_test.dart` › "reopening the database file after commit restores order, wallet and holding together"; `integration_test/app_flow_test.dart` | `core/database/app_database.dart` | 2:43 |
| Unknown symbol shows an error with a way back | `features/trading/presentation/trade_screen_test.dart` › "an unknown symbol shows an error with a way back" | `features/trading/presentation/screens/trade_screen.dart` | — |

### Feature 4: Holdings with live P&L

| Requirement / scenario | Test | Code | Video |
|---|---|---|---|
| Rows: symbol, quantity, average cost, live price, current value, P&L ₹ and % | `features/portfolio/domain/usecases/value_portfolio_test.dart` › "values a holding at the snapshot price"; `features/portfolio/presentation/screens/portfolio_screen_test.dart` › "P&L shows a sign and an arrow, not colour alone" | `features/portfolio/domain/usecases/value_portfolio.dart`, `features/portfolio/presentation/widgets/holding_row.dart` | 1:58 |
| Totals always equal the sum of the rows | `features/portfolio/domain/usecases/value_portfolio_test.dart` › "totals equal the sum of the rows, gains and losses mixed"; `features/portfolio/presentation/screens/portfolio_screen_test.dart` › "the summary follows ticks and equals the rows" | `features/portfolio/domain/usecases/value_portfolio.dart` (one valuation pass) | 2:04 |
| Sort by P&L (default, highest first), symbol, current value; a row crossing zero moves | `features/portfolio/domain/usecases/value_portfolio_test.dart` › "defaults to P&L in rupees, highest first, symbol tie-break", "sorts by symbol A to Z", "sorts by current value, largest first, symbol tie-break", "a row that crosses zero moves past the rows it crossed"; `features/portfolio/presentation/bloc/holdings_cubit_test.dart` › "scripted crossover reorders the P&L sort; totals equal rows at every step" | `features/portfolio/domain/entities/holdings_sort.dart` | 2:09, 2:14 |
| P&L updates without rebuilding the whole list | `features/portfolio/presentation/screens/portfolio_screen_test.dart` › "only the ticked row rebuilds; the list does not" | `features/portfolio/presentation/bloc/holdings_cubit.dart` | — |
| A buy adds or updates a row; selling to zero removes it | `features/portfolio/presentation/bloc/holdings_cubit_test.dart` › "a buy adds a new row and updates an existing one", "selling a holding to zero removes its row" | `features/portfolio/presentation/bloc/holdings_cubit.dart` | 2:17 |
| Empty state; tapping a row opens the ticket on Sell | `features/portfolio/presentation/screens/portfolio_screen_test.dart` › "no holdings shows the empty state with a way to markets", "tapping a row opens the ticket on the Sell side" | `features/portfolio/presentation/widgets/holdings_view.dart` | 2:17 |
| Order history newest first with Buy/Sell filters | `features/portfolio/presentation/bloc/orders_cubit_test.dart` › "shows every order newest first", "the buy and sell filters keep newest first" | `features/portfolio/presentation/bloc/orders_cubit.dart` | 2:22, 2:26 |
| Holdings and history survive a restart | `integration_test/app_flow_test.dart` | `features/trading/data/repositories/sqlite_ledger.dart` | 2:53 |

### Across the app

| Requirement / scenario | Test | Code | Video |
|---|---|---|---|
| End-to-end: create a list, add RELIANCE, buy, sell all, check history, reopen | `integration_test/app_flow_test.dart` | — | — |
| Every screen at 320–1280 dp, text scale 0.85–2.0, light and dark, without overflow | `app/layout_matrix_test.dart` and each feature's `*_layout_test.dart` | `core/theme/app_breakpoints.dart` | — |
| Database constraints as the last line of defence | `core/database/app_database_test.dart` › "wallet balance can never go negative", "a client order id can only be used once", "money and quantity columns reject non-integer values" | `core/database/db_schema.dart` | — |
| Starts in dark; theme switch in Settings | `features/settings/settings_screen_test.dart` › "starts dark even when the device is light", "choosing Light and Dark switches the whole app" | `features/settings/presentation/screens/settings_screen.dart` | 2:57 |

## Architecture

Clean layers per feature (`presentation → domain ← data`), BLoC for state, GoRouter for navigation, get_it only
in the composition root (`lib/app/di/`), SQLite for everything that must survive a restart.

- **One market feed.** `MockMarketFeed` is created once. `MarketRepositoryImpl` folds its ticks into immutable
  `MarketSnapshot`s, at most one per frame, and the app-wide `MarketCubit` hands each row only its own quote
  through a `BlocSelector`. Nothing else creates or caches prices.
- **One ledger.** `SqliteLedger` implements the trading, wallet, holdings and order-history interfaces over one
  database. An order captures its price before any `await`, runs behind an async mutex, and changes the wallet,
  holding and order row in one transaction. Watchers hear about it only after the commit.
- **Money is `int` paise**, percentages are integer basis points; no `double` in domain or data code.
- **Errors are values.** Repositories return `Result<T>` with a sealed `Failure`; screens switch over it exhaustively.

Details: [`docs/architecture.md`](docs/architecture.md) and the decision records in [`docs/adr/`](docs/adr/).

## Testing

```bash
flutter analyze
flutter test                                  # unit, BLoC and widget tests
flutter test integration_test/app_flow_test.dart -d <device>   # end-to-end flow on a device or simulator
```

What each suite proves is in [`docs/testing.md`](docs/testing.md). CI (`.github/workflows/ci.yml`) runs format,
analyze, the full test suite and a debug APK build on every pull request.

## Performance

Profile-mode measurements on a physical device are **Pending**. The method, and a clearly labelled
debug-build observation from the simulator, are in [`docs/performance.md`](docs/performance.md).

## Assumptions

- Zero brokerage and taxes.
- The market is always open.
- Prices restart from their seed values on launch; live prices are not persisted.
- The feed pauses when the app is in the background and continues on resume.
- NSE tick size ₹0.05: every price is a multiple of 5 paise.
- The starting wallet is ₹1,00,000 (`kStartingWallet = Money(10000000)`).
- Tick-rate presets Normal / Stress / Extreme = 1 / 5 / 10 per stock (10 / 50 / 100 total).
- The default watchlist is seeded only when the database is first created, never recreated after the user deletes it.
- P&L sort is by P&L in rupees, signed, highest first (gains above losses, so a row moves when it crosses zero),
  with a symbol tie-break.
- Market orders only, whole shares, at most 1,00,000 shares per order.

## Tested platforms

| Platform | Status |
|---|---|
| iOS (iPhone 17 Pro simulator, iOS 26.5) | Every feature and scenario checked by hand in a debug build, including restart; `integration_test/app_flow_test.dart` passes; walkthrough recorded here |
| Android | Debug APK builds in CI (Ubuntu, GitHub Actions). Not built locally and not yet run on a device or emulator |
| macOS, Windows, Linux | Not verified |
| Unit, BLoC and widget tests | Run on macOS locally and on Ubuntu in CI |

## Known limitations

- **Performance is not yet measured** in profile mode on a physical device; no frame-time figures are claimed.
- **Android** has only been built in CI (debug APK), never run on a device or emulator. Local builds on the
  development Mac did not finish: first Gradle timed out downloading its wrapper, then the disk ran out of space
  while Gradle downloaded its dependencies.
- **macOS, Windows and Linux** are supported by the code (sqflite ffi on desktop) but have not been run.
- **Web is not supported**: the app stores its ledger in SQLite through `sqflite`.
- Prices are simulated and restart from their seed values on every launch, so holdings values differ slightly
  after a restart. Funds, holdings and orders themselves are restored exactly.
- No charts, accounts, backend or limit orders; these were out of scope for the assignment deadline.

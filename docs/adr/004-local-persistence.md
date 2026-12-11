# ADR 004: SQLite for the ledger and watchlists, shared_preferences for settings

Status: accepted (2026-12-09)

## Context

Watchlists (with their order), the wallet balance, holdings and order history must survive an app restart. An
order changes three things at once (balance, holding, order record), and they must change together or not at
all, even if the process dies mid-order. The app must run after `flutter pub get && flutter run` with no setup
and no network.

## Alternatives

- **shared_preferences / JSON files for everything:** no transactions; an order could save the balance but not
  the holding.
- **Hive / Isar:** fast key-value or object stores, but multi-record atomic updates and relational constraints are
  weaker, and some setups rely on code generation, which the project excludes.
- **drift:** a typed SQLite layer, but it needs code generation (`build_runner`).
- **sqflite (plus sqflite_common_ffi on desktop):** real SQLite transactions, foreign keys, CHECK and UNIQUE
  constraints, and an in-memory database for tests.

## Decision

- One SQLite database owned by `AppDatabase` (`lib/core/database/app_database.dart`), opened once at startup and
  handed to repositories. Tables and constraints are in `DbSchema`: stock, watchlist, watchlist_item, wallet,
  holding, trade_order and (version 2) rejected_order.
- `PRAGMA foreign_keys = ON` in `onConfigure`. Seeding (10 stocks, the ₹1,00,000 wallet, the default watchlist)
  happens only in `onCreate`, so a deleted default list is never recreated. Each schema change is a new
  `onUpgrade` step.
- Constraints are the last line of defence: non-negative balance, one wallet row, positive integer quantities,
  integer money, `side IN ('BUY','SELL')`, unique client order id, unique watchlist names ignoring case.
- `SqliteLedger` performs every order in one transaction behind an async mutex and publishes to watchers only
  after the commit. Watchlist edits, including a reorder of all positions, are also one transaction each.
- Small preferences (theme, active watchlist id, Home welcome-card state) use `shared_preferences`.
- Windows and Linux use `sqflite_common_ffi`; tests use its in-memory database.
- If the database cannot be opened, the app shows a retry screen and never deletes the file.

## Reasons

- Atomic multi-table updates are exactly what an order needs; a test injects a failure mid-transaction and checks
  that all three tables are unchanged.
- A test reopens the database file after a commit and finds the order, wallet and holding restored together.
- Constraints catch bugs that would otherwise corrupt money state silently.
- No code generation and no network; the tests run the real SQL.

## Consequences and limits

- SQL and row mapping are written by hand (`models/` mappers), with tests on the real database.
- The web is not supported, because `sqflite` has no web backend.
- Live prices are deliberately not stored (ticks would be constant disk writes); they restart from the seed.

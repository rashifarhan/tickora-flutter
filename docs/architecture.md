# Architecture

Tickora is a Flutter app with no backend. A mock market feed runs on the device, and everything that must
survive a restart (watchlists, wallet, holdings, orders) lives in one local SQLite database.

## Layers

Every feature (`lib/features/<feature>/`) has the same three layers, and dependencies point inwards:

```
presentation  ──►  domain  ◄──  data
 (widgets,         (entities,     (sqflite, shared_preferences,
  BLoCs/Cubits)     repository     mock feed, row mappers,
                    interfaces,    repository implementations)
                    use cases)
```

- **domain** is pure Dart. It imports only `core/money`, `core/result` and `core/clock`: no Flutter, no sqflite,
  no flutter_bloc.
- **presentation** depends on domain interfaces only and never imports `data/`.
- **data** implements the domain interfaces.
- Features never import another feature's `data/` or `presentation/`. They share through a domain interface,
  injected at the composition root, or through `lib/core/`.
- **Composition root:** `lib/app/di/`. Each feature registers itself in `modules/<feature>_module.dart`; this is
  the only place that touches `get_it`. BLoCs receive repositories through their constructors.
- **Routing:** GoRouter, declared only in `lib/app/router/`. Routes carry ids (`symbol`, `orderId`), never objects,
  so every screen reads current data from a repository.
- **Errors are values:** repositories return `Result<T>` (`Ok` / `Err(Failure)`) and never throw across a layer.
  Each feature has a sealed failure family that screens map to copy with an exhaustive `switch`.

| Folder | Holds |
|---|---|
| `lib/core/money/` | `Money` (int paise), `Bps` (int basis points), the one rounding rule, formatting |
| `lib/core/market/` | The shared market kernel: `Quote`, `MarketSnapshot`, `MarketRepository` interface, `MarketCubit`, live price widgets |
| `lib/core/database/` | `AppDatabase` (open, foreign keys, create, seed, migrate) and `DbSchema` (tables, constraints) |
| `lib/features/market/` | `MockMarketFeed`, `MarketRepositoryImpl`, Markets screen, Feed diagnostics |
| `lib/features/watchlist/` | Watchlists over SQLite, the active list in shared_preferences |
| `lib/features/trading/` | Order ticket, `OrderRules`, `QuantityLimits`, and `SqliteLedger` |
| `lib/features/portfolio/` | Holdings valuation, order history, order confirmation |
| `lib/features/home/`, `lib/features/settings/` | Dashboard; theme setting |

## Data flow: prices

```mermaid
flowchart LR
  Feed["MockMarketFeed<br/>(one instance)"] -- PriceTick --> Repo["MarketRepositoryImpl<br/>coalesces ≤ 1 snapshot / frame"]
  Repo -- MarketSnapshot --> Cubit["MarketCubit<br/>(app-scoped)"]
  Cubit -- "BlocSelector(symbol)" --> Rows["Watchlist / Markets / Holdings rows<br/>LivePriceText"]
  Repo -- snapshot --> Ticket["TradeTicketBloc"]
  Repo -- snapshot --> Value["HoldingsCubit → ValuePortfolio"]
  Repo -- snapshot at submit --> Ledger["SqliteLedger.placeOrder"]
```

### The single market feed

- `MockMarketFeed` (`features/market/data/datasources/mock_market_feed.dart`) is registered once in
  `app/di/modules/market_module.dart`. It is a bounded random walk per stock: at most ±0.15% a tick, within
  ±20% of the previous close, always a positive multiple of 5 paise. Each stock has its own one-shot timer with
  jitter, so ticks do not arrive in lockstep.
- The random source and the clock are injected. The app uses an unseeded `Random`; tests pass a seed and a fake
  clock, so the same seed gives the same tick sequence.
- Normal / Stress / Extreme are 1 / 5 / 10 ticks a second per stock. `setTickRate` re-arms the timers of the
  **same** instance and keeps its prices. The feed counts its live instances, and Feed diagnostics shows that
  count, so a second feed would be visible.
- `MarketRepositoryImpl` seeds a quote for every stock at construction, folds ticks into a working map, and
  publishes an immutable `MarketSnapshot` at most once per frame interval (16 ms) with a trailing emit. A stock that
  did not tick keeps the same `Quote` instance, so a `BlocSelector` for it does not fire.
- `MarketCubit` is provided once above the router. Each row selects only its own `Quote` with
  `BlocSelector<MarketCubit, MarketState, Quote>`, keyed by `ValueKey(symbol)` and wrapped in a `RepaintBoundary`.
  No list or screen is wrapped in a builder that changes on every tick.
- `LivePriceText` flashes against the previous tick (not the previous close), re-triggers on a new sequence number,
  and does not flash on first build, after a reorder, when shown again, or when animations are disabled.
- `FeedLifecycleBinding` pauses the feed when the app goes to the background and resumes it on return. Metrics for
  diagnostics publish at most once a second, and only while someone listens.

## Data flow: orders

```mermaid
sequenceDiagram
  participant UI as TradeScreen
  participant B as TradeTicketBloc
  participant L as SqliteLedger
  participant M as MarketRepository
  participant DB as SQLite
  UI->>B: TicketSubmitted (droppable)
  B->>L: placeOrder(clientOrderId, side, qty)
  L->>M: snapshot.quoteOf(symbol) (synchronous, before any await)
  L->>L: async mutex (one order at a time)
  L->>DB: BEGIN
  L->>DB: duplicate check, read wallet and holding
  L->>L: OrderRules.apply (pure)
  L->>DB: write wallet, holding, trade_order
  L->>DB: COMMIT
  L-->>B: Ok(order) — then watchers re-read
  B-->>UI: success(orderId) → go to confirmation
```

### The atomic ledger transaction

`SqliteLedger` (`features/trading/data/repositories/sqlite_ledger.dart`) is the only writer of money state. One
instance implements `TradingRepository`, `WalletRepository`, `HoldingsRepository` and `OrderHistoryRepository`.

1. **Price capture.** `placeOrder` reads the quote from `MarketRepository.snapshot` synchronously, before any
   `await`. That price is the execution price, even if the order waits behind another one.
2. **Serialisation.** An `AsyncMutex` runs one order at a time, so two orders can never both spend the same funds.
   The ticket also uses `droppable()` on submit, so rapid taps create one request.
3. **One transaction.** Inside `db.transaction` the ledger checks the `client_order_id`, re-reads the wallet and
   holding (never trusting BLoC state), and applies `OrderRules`, a pure domain function:
   - **Buy:** balance −= value; holding quantity += q and cost basis += value (inserted if absent).
   - **Sell:** removed cost = `costBasis.proportion(q, held)` (round half away from zero); balance += value;
     quantity −= q and cost basis −= removed cost; the row is deleted when quantity reaches 0. Realised P&L is
     value − removed cost.
   - It then writes the wallet, the holding and the `trade_order` row. Average cost is never stored; it is
     derived from cost basis ÷ quantity for display.
4. **Rejections.** A rejection the user can act on (not enough funds or shares, paused market) writes only a
   `rejected_order` row, so it appears in the history. Guard failures (invalid quantity, unknown symbol,
   duplicate) write nothing.
5. **Failure.** Any exception rolls back the whole transaction and returns `Err(OrderNotSaved)`. The cause is
   logged; balances and order payloads are not.
6. **Publish after commit.** Watchers (`watchBalance`, `watchHoldings`, `watchOrders`, `watchHistory`) re-read only
   after the transaction commits, in commit order. The ticket navigates to the confirmation (by order id, with
   `pushReplacement`, so the ticket is gone and Back cannot resubmit) only after `Ok`.

The schema is the last line of defence: `CHECK (balance_paise >= 0)`, integer-only money and quantity columns,
`quantity > 0` on holdings, `side IN ('BUY','SELL')`, one wallet row, `UNIQUE (client_order_id)` and
case-insensitive unique watchlist names (`core/database/db_schema.dart`).

## Portfolio valuation

`ValuePortfolio` (`features/portfolio/domain/usecases/value_portfolio.dart`) values every holding and the totals
in one pass over one snapshot, so the summary always equals the sum of the rows. It sorts by P&L in rupees (signed,
highest first), current value or symbol, with a symbol tie-break. `HoldingsCubit` emits a new row order only when
the sorted symbols change; rows then select their own valuation, so a tick does not rebuild the list.

## Persistence

- **SQLite** (`sqflite`; `sqflite_common_ffi` on Windows and Linux): stocks, watchlists and items, wallet,
  holdings, executed orders, rejected orders. Schema version 2, with `onUpgrade` steps that never edit an old
  migration. Seeding (stocks, ₹1,00,000 wallet, default watchlist) happens only in `onCreate`.
- **shared_preferences:** the theme setting, the active watchlist id and the Home welcome-card state.
- **Not persisted:** live prices. They restart from the seed on every launch.

If the database cannot be opened, the app shows a retry screen; it never deletes the file to recover.

## Decision records

- [ADR 001: State management](adr/001-state-management.md)
- [ADR 002: Market data architecture](adr/002-market-data-architecture.md)
- [ADR 003: Money representation](adr/003-money-representation.md)
- [ADR 004: Local persistence](adr/004-local-persistence.md)

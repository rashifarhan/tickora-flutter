# ADR 002: One mock market feed behind one repository

Status: accepted (2026-12-09)

## Context

There is no backend; prices come from a simulated feed. Every screen must show the same price for the same stock
at the same moment, an order must execute at a price the user could see, and the app must stay smooth at the
Stress rate (50 ticks a second in total) and ideally at Extreme (100). Tests need exact, repeatable price
sequences.

## Alternatives

- **A feed (or timer) per screen or per widget:** simple locally, but two screens would show different prices
  and timers multiply as screens open.
- **Push every tick straight to the UI:** at 100 ticks/s that can be several updates per frame, most of them
  never seen.
- **Prices in the database:** ticks would be disk writes and would compete with order transactions.
- **A background isolate for the feed:** adds message passing for a workload of a few map updates per tick.

## Decision

- One `MockMarketFeed`, registered once in `app/di/modules/market_module.dart`. It is a bounded random walk per
  stock (at most ±0.15% a tick, within ±20% of the previous close, multiples of 5 paise), with a jittered one-shot
  timer per stock. The random source and the clock are injected.
- Rate presets Normal / Stress / Extreme = 1 / 5 / 10 ticks a second per stock. `setTickRate`, `pause` and `resume`
  reconfigure the **same** instance and keep its prices. The feed counts live instances; diagnostics shows the count.
- `MarketRepositoryImpl` is the only source of prices. It seeds a quote for every stock at construction, folds
  ticks into a working map and publishes an immutable `MarketSnapshot` at most once per 16 ms, with a trailing
  emit so the newest price is never dropped. Untouched quotes keep their instance.
- The app-scoped `MarketCubit` exposes snapshots; rows select their own quote. The ticket, holdings valuation and
  the ledger read the same repository. Routes pass a symbol, never a price.
- `FeedLifecycleBinding` pauses the feed in the background and resumes it on return. Live prices are not
  persisted; they restart from the seed on launch.
- No isolate.

## Reasons

- One source means identical prices everywhere, which the "same stock in two watchlists" test checks.
- Coalescing caps UI work at one snapshot per frame regardless of tick rate.
- Identical `Quote` instances for untouched stocks let `BlocSelector` skip rows that did not change.
- Injected `Random` and `Clock` make the feed deterministic: the same seed and fake clock give the same sequence,
  and a scripted quote source can play exact sequences (used for the P&L crossover test).
- The ledger reads the snapshot synchronously before any `await`, so the execution price is the one on screen when
  the order was submitted.

## Consequences and limits

- Prices are not realistic market data and restart from the seed on every launch (a documented assumption).
- At most one snapshot per frame means a stock that ticks twice inside 16 ms shows only the later price. That is
  intended: the earlier one would never have been visible.
- The feed runs on the main isolate. For 10 stocks that is a few map updates per tick; if profiling ever shows
  feed work on the UI thread, move the feed to an isolate (see `docs/performance.md`).

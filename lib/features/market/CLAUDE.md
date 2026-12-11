# market — mock feed and realtime rules

This feature is the single source of price data for the whole app. Performance here is graded.

## Pipeline

```
MockMarketFeed (data)  --Tick-->  MarketRepositoryImpl  --MarketSnapshot (≤ 1 per frame)-->  MarketCubit (core/market)  --> BlocSelector per row
```

## Feed (`MockMarketFeed`)

- Constructor takes `Random`, `Clock`, `StockCatalog`, and initial `TickRate`; no hidden globals.
- Per-stock bounded random walk: max ±0.15% per tick, clamped to ±20% of previous close, never ≤ 0.
- Prices are always multiples of 5 paise (NSE tick size ₹0.05).
- Jitter timing per stock so ticks don't arrive in lockstep.
- Rate presets: `TickRatePreset.normal` 1, `.stress` 5, `.extreme` 10 ticks/s per stock (10 / 50 / 100 total).
- `setTickRate(rate)` **reconfigures the same feed instance**: it never creates a second feed or leaves an old timer
  running, and it keeps prices. `pause()` / `resume()` keep state.
- Exactly one feed instance per app process (registered once in DI). Diagnostics shows the instance count;
  anything other than 1 is a bug.
- Emits on a broadcast stream; disposes all timers in `dispose()`.
- Deterministic: same seed + same clock = same tick sequence. Tests and demos can swap in a
  `ScriptedQuoteSource` (implements the same interface) to play exact sequences, e.g. a holding crossing from
  loss to gain for the P&L-sort proof.
- *(optional, after mandatory scope)* bull / bear / volatile drift modes: a parameter of the same walk, not a new feed.

## Feed metrics (for Diagnostics)

- `FeedMetrics` counts emitted ticks in a rolling 1 s window and exposes configured vs measured rate,
  instance count and active subscriber count.
- It publishes at most once per second, on its own stream; only the diagnostics screen listens to it.
- Frame timing (`SchedulerBinding.addTimingsCallback`) is registered only while measurement is switched on,
  and removed when it is switched off.

## Repository

- Seeds a quote for every symbol **synchronously at construction** (from `StockCatalog`). `quoteOf(symbol)`
  never returns "not loaded" for a known symbol.
- Folds ticks into an immutable `MarketSnapshot` (`Map<String, Quote>` + `version`). Publishes at most once
  per frame interval (injectable, default 16 ms) with a trailing emit, so nothing is lost and the latest price always wins.
- `Quote` fields: `symbol`, `ltpPaise`, `prevClosePaise`, `prevTickPaise`, `seq`, `updatedAt`.
  `change`/`changeBps`/`direction` are derived getters (int math only).
- Hooks into app lifecycle: pause on `paused`, resume on `resumed`.

## UI rules

- Never put a `BlocBuilder<MarketCubit>` around a list or screen. Each row uses
  `BlocSelector<MarketCubit, MarketState, Quote>` selecting only its symbol, with `ValueKey(symbol)`.
- `Quote` is `Equatable`; an untouched symbol keeps the same instance between snapshots so its selector doesn't fire.
- Each row is wrapped in `RepaintBoundary`. The price cell owns one `AnimationController` for the flash.
- Flash rules: compare to `prevTickPaise` (not prev close); no flash if equal; re-trigger on new `seq`;
  never flash on first build, after reorder or on tab return (track `lastSeenSeq`); skip when animations are disabled.
- Header aggregates (advancing/declining, ticks/s) are their own small selectors.
- Don't mark ticking text as a `liveRegion`.
- Price rows never read `SettingsCubit` or guidance state. A guidance/ⓘ widget near a price is a sibling, not
  a wrapper of the ticking widget.
- No isolates unless profiling shows they are needed (they aren't expected at this scale); say so in an ADR.

## Must be proven (tests + profile run → `docs/performance.md`)

- One tick for symbol X rebuilds only X's row (build-counter widget test).
- Protocol, each in `--profile` on a named physical device, 30–60 s:
  - 10/s baseline: markets list + open ticket;
  - 50/s required stress: scroll markets and holdings, reorder a watchlist, open the ticket;
  - 100/s optional extreme: all ten stocks held, tab switching, scrolling;
  - lifecycle: background/resume and repeated navigation; feed instances stay 1, subscribers don't grow.
- Record device, OS, refresh rate, build mode, duration, measured throughput, UI/raster frame times and slow
  frames, plus a DevTools screenshot. Leave out figures that were not measured; targets are not results.
- Navigating away and back shows current prices immediately.

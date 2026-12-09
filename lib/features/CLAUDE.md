# lib/features — feature modules

Features: `market`, `watchlist`, `trading` (ticket, wallet, order execution), `portfolio` (holdings),
`orders` (history + confirmation), `settings`.

## Every feature has the same shape

```
<feature>/
  domain/
    entities/        immutable Equatable classes, pure Dart
    repositories/    abstract interfaces (contracts)
    usecases/        only for real business rules (PlaceOrder, ValuePortfolio); no pass-through use cases
    failures.dart    feature failures extending core Failure
  data/
    datasources/     sqflite / prefs / feed implementations
    models/          row <-> entity mapping (toMap/fromMap); never leak a Map to domain
    repositories/    implementations of domain interfaces
  presentation/
    bloc/            bloc/cubit + sealed state/event files
    screens/         one route-level widget per file
    widgets/         feature widgets (rows, sheets, dialogs)
```

## Dependency rules

- `presentation` → `domain` (+ `core`). Never → `data`.
- `data` → `domain` (+ `core`).
- `domain` → `core/money`, `core/result`, `core/clock` only. No Flutter.
- Cross-feature: depend on the other feature's **domain interface**, injected at the composition root
  (`lib/app/di/`). Example: `portfolio` uses `MarketRepository` and `TradingRepository` interfaces.
- Repositories expose `Stream<T>` of committed state plus command methods returning `Future<Result<…>>`.

## Every screen must

- Render loading / empty / error / data from a sealed state, with an exhaustive `switch`.
- Be stateless where possible; local UI state (text controllers, animation) only in small `StatefulWidget`s.
- Dispatch intents as named events or cubit methods (`watchlistRenamed(id, name)`), not generic setters.
- Be responsive (root rule 15): 320 dp phone to tablet and desktop widths, portrait and landscape, text scale
  0.85×–2.0×, light and dark. Use `AppBreakpoints` and the max content width; adapt the layout at breakpoints
  rather than scaling it down. Decide the compact, medium and expanded layout when the screen is designed.

## Feature-specific behaviour (acceptance rules)

### cross-cutting (all features)
- Rows show the company name under the symbol (from `StockCatalog`); it costs almost no space and helps beginners.
- Empty states have a useful action, e.g. "Add a stock to track its simulated price", not a blank screen.
- The selected tab, the active watchlist and the scroll position are preserved where feasible.
- Help appears only as ⓘ → `TermExplanationSheet` and dismissible `ContextualHint`s; it must never block trading,
  screen readers or large text.

### watchlist
- Hint (guidance on): "A watchlist is a list of stocks you follow. Adding a stock does not buy it."
- Multiple lists: create / rename / delete with inline validation (trim, 1–30 chars, unique case-insensitive).
- Delete asks for confirmation; deleting the active list selects a neighbour; none left → empty state with CTA.
- Active watchlist ID persisted in prefs.
- Picker lists the 10 stocks; already-added ones show as checked/disabled; multi-select.
- Reorder via drag handle; persist all positions in one transaction; optimistic UI with rollback on failure.
- Remove via swipe/menu with Undo. Removed rows stop selecting quotes, so they get no updates.
- Rows select the quote by `symbol` from `MarketCubit`, so the same stock in two lists shows the same price.
- Row tap → `/trade/:symbol`.

### portfolio
- Valuation (rows + totals) is computed in **one pass from one market snapshot**. Rows select their own
  entry; they never read MarketCubit directly. Totals therefore always equal the sum of the rows.
- Sort: P&L ₹ desc (default), symbol, current value; tie-break by symbol. Emit a new order only when the
  sorted symbol list changes.
- Empty state when no holdings. Row tap → `/trade/:symbol` (default side may be Sell).

- Summary has ⓘ on invested, current value, average cost and unrealised P&L.

### orders
- History is newest first, filter All/Buy/Sell, empty state.
- Confirmation screen reads the order by ID from the repository, not from route extras. It shows the
  execution price, shares added/removed, amount debited/credited and the resulting virtual balance.

### settings
- Theme (system / light / dark), colour-blind-safe gain/loss palette, beginner guidance on/off
  (default on, persisted in prefs), reset demo data (confirm first, never automatic; resets DB to seed state).
- **Developer diagnostics** section (visible, clearly labelled, not required for normal use):
  - rate presets Normal / Stress / Extreme (1 / 5 / 10 per stock → 10 / 50 / 100 total) and pause feed;
  - tiles: tracked stocks, **configured** rate, **measured** rate (rolling 1 s window), feed instances,
    active quote subscribers, frame timing (only while measurement is switched on), performance overlay toggle;
  - metrics update at most once per second and must not rebuild anything outside the diagnostics screen.
- Settings live in `SettingsCubit` (prefs-backed). Price rows never read `SettingsCubit`; theme/palette changes
  reach them only through `Theme`.

### first run (optional, after mandatory scope)
- Dismissible welcome card: "This is a simulated market. No real money or orders are involved." Skip and
  revisit from Settings. Dismissal persisted.

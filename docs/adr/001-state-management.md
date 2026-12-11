# ADR 001: State management with BLoC

Status: accepted (2026-12-09)

## Context

Prices change up to 100 times a second across 10 stocks, and the same price appears on several screens at once
(Markets, watchlists, holdings, the ticket, Home). The order ticket must never submit twice, and money state must
come from the database, not from a widget. Reviewers judge clean architecture and realtime correctness, so state
changes need to be explicit and testable without a device.

## Alternatives

- **setState / InheritedWidget:** no structure for async streams, hard to test, and easy to rebuild a whole list
  on every tick.
- **Provider / ChangeNotifier:** simple, but notification is all-or-nothing unless every consumer adds its own
  selector, and there are no event transformers for submit.
- **Riverpod:** fine-grained and testable, but its common setup relies on code generation, which the project
  rules exclude.
- **BLoC (flutter_bloc + bloc_concurrency):** explicit events and states, `BlocSelector` for per-row rebuilds,
  `bloc_test` for tests, and transformers such as `droppable()`.

## Decision

Use flutter_bloc. Cubits for state holders driven by repository streams (`MarketCubit`, `HoldingsCubit`,
`OrdersCubit`, `SettingsCubit`, Home's cubits and others). A Bloc where events need a transformer:

- `TradeTicketBloc`: `droppable()` on `TicketSubmitted`, so taps during a submit are ignored.
- `WatchlistBloc`: `restartable()` on start and `sequential()` for commands, so edits apply in order.

BLoCs depend on repository interfaces through their constructors; `get_it` is used only in `lib/app/di/`. BLoCs
never reference each other: features stay in sync through repository streams that publish committed state.

## Reasons

- `BlocSelector<MarketCubit, MarketState, Quote>` per row, keyed by symbol, rebuilds only the row whose quote
  changed. Combined with the repository keeping untouched `Quote` instances identical, one tick rebuilds one row;
  widget tests count builds to prove it.
- `droppable()` plus a client order id and the ledger's mutex give three layers against duplicate orders.
- Sealed states with exhaustive `switch` make loading, empty, error and data states impossible to forget.
- Everything is testable with `bloc_test` and fakes, with no device and no real timers.

## Consequences and limits

- More files per feature (state, event, bloc) than setState would need.
- `MarketCubit` is app-scoped and always alive; a list must never be wrapped in a `BlocBuilder<MarketCubit>`. The
  rule is written in `lib/features/market/CLAUDE.md` and covered by build-counter tests.
- Cross-feature updates go through the database and repository streams, which adds one read after each commit.
  For a local SQLite file with a handful of rows this cost is small; it has not been profiled (see
  `docs/performance.md`).

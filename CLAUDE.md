# Tickora — project rules

Simulated Indian stock trading app (Flutter, stable). Assignment deliverable: judged on clean code,
architecture, realtime correctness under load, money precision, edge cases, dense-data UI and commit history.
Treat it as production code. When a rule here conflicts with speed, the rule wins.

Nested CLAUDE.md files add rules for their area: `lib/core/`, `lib/features/`, `lib/features/market/`,
`lib/features/trading/`, `test/`. Read the one for the folder you are editing.

## Commands

```bash
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze            # must report 0 issues
flutter test --coverage
flutter test integration_test
flutter build apk --debug  # CI gate; must succeed
flutter run --profile      # for any performance claim
```

Before saying a task is done: format, analyze, test and the debug APK build must all pass. Report actual output,
never assume. A check is "passing" only after it has actually run.

## Non-negotiable rules

1. **Money is `int` paise, always.** No `double` for prices, values, balances, P&L or percentages in domain or
   data code. Percentages are integer basis points. Doubles may appear only inside a formatter at the
   display edge, and preferably not even there. See `lib/core/CLAUDE.md`.
2. **One market feed.** `MarketRepository` is the only source of prices. No widget, BLoC or use case may
   create prices, cache its own copy, or read a price from a navigation argument. Pass a `symbol`, look up the quote.
3. **Layering:** `presentation → domain ← data`. Domain is pure Dart: no `package:flutter`, no `sqflite`,
   no `flutter_bloc` imports. Presentation never imports from `data/`. Features never import another
   feature's `data/` or `presentation/`; share through a domain contract or `core/`.
4. **Order execution is atomic.** Balance, holding and order row change in one SQLite transaction or not at all.
   Publish new state only after commit. See `lib/features/trading/CLAUDE.md`.
5. **No business logic in widgets.** Widgets render state and dispatch intents. Validation, math, sorting and
   persistence live in domain/BLoC.
6. **No hardcoded design values in screens.** Colours, text styles, spacing, radii, durations come from
   `core/theme` (`AppPalette`, `AppTypography`, `AppSpacing`, `TradingTheme` extension).
   The design is decided: **Ledger, font option A** (Fraunces for headings only, Inter for everything else and all
   numbers), light and dark. Tokens and usage are in `lib/core/CLAUDE.md`. Don't redesign without the user's say-so.
7. **Errors are values.** Repositories return `Result<T>` with a sealed `Failure`; never throw across a layer
   boundary. UI maps failures with an exhaustive `switch`. No empty `catch`, no `catch (e) {}` that swallows.
8. **Every screen handles loading, empty, error and data states.** No screen may show a raw exception.
9. **No new dependency without a reason** written in the PR description. Approved set: `flutter_bloc`,
   `bloc_concurrency`, `go_router`, `get_it`, `sqflite`, `sqflite_common_ffi`, `shared_preferences`,
   `equatable`, `intl`, `uuid`; dev: `bloc_test`, `mocktail`, `fake_async`, `very_good_analysis`.
   Forbidden: anything needing runtime network, codegen (`freezed`, `json_serializable`, `build_runner`),
   `flutter_secure_storage`, `google_fonts` (bundle fonts instead).
10. **`flutter pub get && flutter run` must work on a fresh clone** on Android, iOS and macOS (Windows and Linux via
    sqflite ffi). Never add a step that needs manual setup.
11. **No unproven claims.** README, docs, commit messages and UI never state a performance number, coverage figure
    or capability that was not measured or tested. Leave out any figure that was not measured. No fake badges.
12. **Always clearly simulated.** "Simulated market" and "Virtual funds" must be visible on the relevant
    screens. Neutral language only: no recommendations, profit promises, streaks or urgency to trade.
13. **Guidance is presentation only.** Beginner guidance (ⓘ hints, glossary, welcome card) never changes trading
    rules, balances or order semantics, and never causes a high-frequency price row to rebuild.
14. **Scope rule.** Add something beyond the four required features only if it strengthens a stated assessment
    criterion or removes reviewer friction, and only after the mandatory features and their tests are done.
    Out of scope for this deadline: charts/sparklines, auth, backend, AI, learning hub.
    **Decided additions (2026-12-09):** a Home dashboard (built after the four features) and navigation **B**:
    four destinations **Home / Watchlist / Markets / Portfolio**; Orders lives inside Portfolio.
15. **Responsive and text-scale safe, on every screen.** Each screen works from a 320 dp phone to tablet and
    desktop windows, in portrait and landscape, and with system text from small (0.85×) to large (2.0×).
    Layout adapts at the breakpoints in `core/theme` (`AppBreakpoints`), never with fixed widths or device-type
    checks: content keeps a readable max width on wide screens, and navigation becomes a rail from 600 dp.
    Text never shrinks to fit; wrap, reflow or ellipsize instead. Design each screen this way from the start,
    not as a retrofit. See `lib/core/CLAUDE.md` (Responsive layout) and `test/CLAUDE.md` (layout matrix).

## Dart style

- `final` by default; `const` constructors and widgets wherever possible.
- No `dynamic`, no `late` without a guaranteed init path, no `!` unless the invariant is proven on the
  line above (prefer pattern matching / early return).
- State and entity classes are immutable (`final` fields, `copyWith`, `Equatable`). Collections in state
  are unmodifiable (`List.unmodifiable`, `Map.unmodifiable`).
- Use `sealed` classes for states, events and failures, and exhaustive `switch` expressions over them.
- Name things by domain meaning: `ltpPaise`, `costBasisPaise`, `changeBps`, not `price2`, `val`, `data`.
- One public class per file (small private helper widgets allowed). File names `snake_case`, match the class.
- Keep files under ~250 lines and `build` methods under ~60 lines. Extract private widgets
  (classes, not helper methods returning `Widget`).
- No `print`. Use `AppLogger` (`core/logging`). Never log balances or full order payloads in release.
- No barrel files that re-export whole layers; import what you use.
- **No user-facing string literals in widgets.** All copy (labels, errors, glossary, guidance) lives in
  `core/strings/` (`AppStrings`, `Glossary`) so it stays consistent and can be localised later.
  Copy uses plain language first, then the trading term (e.g. "Average cost per share").
- Haptics (`HapticFeedback` from `flutter/services`) only for intentional actions: order success, order
  rejection, reorder drop. Never on ticks.
- Comments explain *why*, not *what*. No commented-out code, no TODO without an issue reference.

## State management (BLoC)

- Cubit for simple state holders (`MarketCubit`, `SettingsCubit`, `WalletCubit`);
  Bloc when events need transformers (`TradeTicketBloc` uses `droppable()` on submit).
- BLoCs depend on repository **interfaces** via constructor injection. Never call `GetIt.I` / `sl()`
  outside `lib/app/di/`.
- BLoCs never reference other BLoCs. Cross-feature sync happens through repository streams.
- Cancel every `StreamSubscription` and `Timer` in `close()` / `dispose()`.
- Rebuild granularity: lists use `BlocSelector` per row keyed by `ValueKey(symbol)`; never wrap a whole list
  in a `BlocBuilder` that changes on every tick.

## Navigation (GoRouter)

- Routes are declared only in `lib/app/router/`. Use typed route-name constants; no string paths in widgets.
- Pass IDs (`symbol`, `orderId`) through routes, never objects. Unknown symbol or ID → error screen with a way back.
- After a successful order use `go`/replace to the confirmation so Back cannot resubmit.

## Git

- Branch per feature (`feature/…`, `fix/…`, `test/…`, `docs/…`), PR into `main`, no squash, so history stays visible.
- One GitHub issue per requirement row of the evidence matrix, with acceptance criteria; each PR says
  `Closes #n` and has a "How tested" section.
- Conventional commits, small and atomic: `feat(watchlist): persist reorder in one transaction`.
- Commit `pubspec.lock` (this is an app). Never commit failing analyze/tests, secrets, build output or IDE files.

## Reviewer evidence (part of the deliverable, not an afterthought)

```
docs/
  architecture.md       layers, data flow diagram, single feed
  performance.md        device, OS, build mode, rate, duration, frame timings; real numbers only; leave out what was not measured
  testing.md            how to run, what each suite proves
  adr/001-state-management.md  002-market-data-architecture.md
      003-money-representation.md  004-local-persistence.md
```

- ADR format: context → alternatives → decision → reasons → consequences/limits. Short; must match the code.
- `docs/evidence.md` has the full **requirement → evidence matrix**: each assignment requirement/scenario → test
  file(s), code location, walkthrough timestamp. The README keeps it short (a few points per section, one row per
  feature) and links there. Update both in the same PR that adds the evidence.
- README lists tested platforms and known limitations honestly (planned vs verified).

## Assumptions (keep README in sync)

Zero brokerage/taxes · market always open · prices restart from seed on launch (live prices not persisted) ·
feed pauses when app is backgrounded and refreshes on resume · NSE tick size ₹0.05 ·
starting wallet is one constant `kStartingWallet` = ₹1,00,000 (`Money(10000000)`) ·
tick-rate presets Normal / Stress / Extreme = 1 / 5 / 10 per stock (10 / 50 / 100 total) ·
default watchlist seeded only on first DB creation, never recreated after the user deletes it ·
P&L sort is by P&L in rupees, signed, highest first (gains above losses, so a row moves when it crosses zero), with a symbol tie-break.

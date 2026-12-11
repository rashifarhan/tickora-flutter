# test — testing rules

## Structure

Mirror `lib/`: `test/core/money/money_test.dart` tests `lib/core/money/money.dart`.
Shared fakes and builders live in `test/helpers/` (`FakeClock`, `FakeMarketRepository`, `QuoteBuilder`,
`openTestDatabase()`).

## Rules

- Write the test with (or before) the code. Every bug fix gets a regression test first.
- Priority: domain/money (unit) → repositories with real in-memory DB (sqflite ffi) → BLoCs (`bloc_test`)
  → widgets → a short `integration_test/` end-to-end flow.
- No real timers or `Future.delayed` waits: use `fake_async` and the injected `Clock`/`Random(seed)`.
- Mock only at boundaries you own (repository interfaces) with `mocktail`. Don't mock `Money` or entities.
- One behaviour per test; name it as a sentence: `'blocks buy when value exceeds balance by 1 paisa'`.
- Assert on exact paise ints, not formatted strings (except in formatter tests).
- **Layout matrix:** every screen's widget test runs widths 320, 390, 768 and 1280 dp (plus a landscape phone
  for screens with forms), text scale 0.85 / 1.0 / 2.0, and light and dark. It asserts no overflow or exception
  (`tester.takeException()` is null) and the right navigation (bar below 600 dp, rail from 600 dp). One shared
  helper in `test/helpers/` drives the matrix, so screens don't hand-roll it.
- Tests must be deterministic and run offline in < 60 s total.

## Must-have scenarios (map to assignment)

- Watchlist: restore after re-open DB; reorder keeps quote binding; removed symbol gets no updates;
  same symbol in two lists shows identical price; empty state.
- Market: only the ticked row rebuilds (build counter); flash direction up vs down; no flash on equal price.
- Ticket: every validation case in `lib/features/trading/CLAUDE.md`.
- Holdings: weighted average, partial/full sell, sort crossing zero reorders, totals == sum of rows.
- Watchlist: a deleted default watchlist is **not** recreated after reopening the DB.
- Market: rate change reuses the same feed (instance count stays 1, no extra timers); same seed → same sequence;
  metrics stream emits ≤ 1/s.
- Holdings: scripted crossover via `ScriptedQuoteSource` reorders the P&L sort; at every step totals == Σ rows.
- Settings: guidance and palette preferences survive restart; toggling guidance doesn't rebuild price rows.
- Integration: create list → add RELIANCE → buy → verify wallet + holding → sell all → verify history →
  reopen app/DB → state restored.

## Evidence matrix

Every test that proves an assignment scenario is listed in the requirement → evidence matrix, `docs/evidence.md`
(requirement, test path, code path, video timestamp). Adding or renaming such a test means updating that row
in the same PR. Name these tests after the scenario they prove.

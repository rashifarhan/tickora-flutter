# Order result screens: implementation plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans. Steps use checkbox syntax.

**Goal:** a calm success screen after an order, a clear "Order not placed" screen when it fails, rejected
attempts recorded in Orders, and prominent Executed and Rejected pills.

**Architecture:**
- The ledger keeps executing atomically, and it now also records rules rejections in a `rejected_order`
  table (schema v2).
- `OrderHistoryRepository` gains `watchHistory()` and `entryById()`, which return the sealed
  `OrderHistoryEntry` (`ExecutedEntry` or `RejectedEntry`).
- One confirmation route renders either result, with a `placed` flag for "just happened".

**Tech stack:** Flutter, flutter_bloc, sqflite (ffi in tests), go_router.

**Spec:** `docs/superpowers/specs/2026-12-10-order-success-design.md`

## Global constraints

- Money is int paise.
- Copy lives in `PortfolioStrings` and `TradingStrings`.
- Colours come from `TradingTheme`.
- No new dependencies.
- Layout-matrix safe.
- Domain stays pure Dart.

## Review focus

1. A rejection retried with the same client order id must not fail on a UNIQUE constraint. The rejected
   table has no UNIQUE on `client_order_id`.
2. Upgrading a v1 database keeps every existing order and creates the new table.
3. A recorded rejection changes no balance, holding or `trade_order` row.
4. Done with nothing to pop (a deep link) goes Home and does not crash.
5. Reduce-motion shows a static mark.

### Task 1: Rejected orders in the ledger

**Files:**
- Create: `lib/features/orders/domain/entities/rejected_order.dart`
- Create: `lib/features/orders/domain/entities/order_history_entry.dart`
- Create: `lib/features/trading/data/models/rejected_order_model.dart`
- Modify:
  - `lib/core/database/db_schema.dart` (version 2, `createV2`)
  - `lib/core/database/app_database.dart` (`onUpgrade`)
  - `lib/features/trading/domain/order_failure.dart` (`OrderRejected`)
  - `ledger_dao.dart`
  - `sqlite_ledger.dart`
  - `order_history_repository.dart`
  - the test fakes

**Interfaces it produces:**
- `RejectedOrder({id, clientOrderId, symbol, side, quantity, Money? price, OrderFailure reason, DateTime rejectedAt})`
- `sealed OrderHistoryEntry {String id; String symbol; OrderSide side; int quantity; DateTime at}`, with
  `ExecutedEntry(TradeOrder order)` and `RejectedEntry(RejectedOrder order)`
- `OrderRejected(RejectedOrder order) extends OrderFailure`
- `watchHistory(): Stream<Result<List<OrderHistoryEntry>>>`
- `entryById(String): Future<Result<OrderHistoryEntry>>`

**Tests** (`test/features/trading/data/`):
- `'a buy the funds cannot cover is recorded as rejected and changes nothing else'`
- `'a paused market records a rejection without a price'`
- `'retrying a rejected order with the same client id records a second rejection'`
- `'history lists executed and rejected newest first'`
- `'upgrading a v1 database keeps orders and adds rejected_order'`

### Task 2: Success screen

Covers the mark, sentence, amount, receipt and Done, as in the spec.

**Files:**
- Create: `lib/features/portfolio/presentation/widgets/order_result_mark.dart`
- Create: `order_success_view.dart`
- Modify:
  - `order_confirmation_*` (cubit and state use `entryById`; the screen gets `placed`)
  - `confirmation_actions.dart`
  - `app_routes.dart` (`confirmationFor(id, {placed})`)
  - `trade_screen.dart` (`pushReplacement`)
  - `portfolio_strings.dart`
  - `portfolio_pages.dart`

**Tests:**
- A fresh buy shows "Order executed", the sentence, the amount and the shares owned now.
- From history it shows "Order details" with no headline.
- Reduce-motion gives a static mark.
- Done pops to the previous route.
- The layout matrix passes.

### Task 3: Failure screen

**Files:**
- Create: `order_rejected_view.dart`
- Modify:
  - `trade_screen.dart` (on `OrderRejected`, push the result; others stay inline)
  - `ticket_messages.dart`
  - strings

**Tests:**
- An insufficient-funds rejection opens "Order not placed" with the reason and "Nothing changed".
- Change order returns to the ticket with its quantity kept.
- Market paused shows its reason.

### Task 4: History pills and rejected cards

**Files:**
- Create: `order_status_pill.dart`
- Modify:
  - `order_row.dart`
  - `orders_cubit/state`
  - `group_orders_by_day`
  - `order_filter`
  - `recent_orders_cubit/state`
  - the recent-order row

**Tests:**
- The Executed pill uses the accent ink on accentTint with a check icon.
- A rejected card shows the Rejected pill and the reason, with no money.
- The filter applies to rejected entries.

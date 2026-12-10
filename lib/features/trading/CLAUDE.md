# trading — ticket, wallet, order execution

Money moves here. Correctness beats everything else in this folder.

## Invariant

Wallet balance, holding and order history change **together in one SQLite transaction, or not at all**.
New state is published only after commit. Never navigate to confirmation unless the commit succeeded.

## `PlaceOrder` flow (TradingRepository.placeOrder)

1. Capture the quote (`ltpPaise`) from `MarketRepository` **before** any `await`. That is the execution price.
2. Acquire the repository's async mutex (one order at a time).
3. Inside `db.transaction`:
   - re-read wallet and holding (never trust BLoC state);
   - validate: qty is a positive int ≤ `maxOrderQuantity`; Buy: `qty * ltp ≤ balance`; Sell: `qty ≤ heldQty`;
   - Buy: `balance -= value`; holding `qty += q`, `costBasis += value` (insert if absent);
   - Sell: `removedCost = divideRounded(costBasis * q, heldQty)`; `balance += value`;
     `qty -= q`, `costBasis -= removedCost`; delete the row when qty hits 0;
   - insert `trade_order` with `client_order_id` (UNIQUE), side, qty, price, value, realized P&L (sell), UTC ms.
4. Commit → emit updated wallet/holdings/orders streams → return `Ok(order)`.
   A rules rejection the user can act on (not enough funds or shares, market paused) writes only a
   `rejected_order` row (schema v2) in the same transaction, then returns `Err(OrderRejected(rejected))`
   so the ticket can open the "Order not placed" result by id. Guards (invalid quantity, unknown symbol,
   duplicate) and storage errors record nothing and stay inline on the ticket.
5. Any exception → rollback → `Err(StorageFailure | DuplicateOrder | …)`. Log it; never rethrow to UI.

## Ticket BLoC

- State: `symbol`, `side`, `quantityInput` (raw string), parsed `quantity?`, live `quote`, `available`
  (balance or held qty), `validation` (sealed), `status` (editing / submitting / success(orderId) / failure).
- Projected value and validation are **recomputed on every quote change**. A Buy that becomes unaffordable
  while the form is open shows the error live.
- `clientOrderId` is generated once when the ticket opens.
- `OrderSubmitted` uses the `droppable()` transformer; the button is disabled while submitting as well.
- Validation messages (inline under the field): empty, not a whole number, zero, negative, above max,
  insufficient funds (show shortfall), insufficient shares (show held), no holding to sell.
- Quantity is a − field + stepper with a **Max** action; `QuantityLimits` (domain) decides the max (Buy: whole
  shares the funds pay for; Sell: shares held; both capped at `kMaxOrderQuantity`) and the step bounds.
- **Grouping (decided 2026-12-10):** inputs (side toggle, stepper, Max) sit on the page like a form; every
  money effect sits in **one white card** under them, always visible and live. Buy: available virtual funds,
  estimated order value, remaining virtual funds, maximum you can buy. Sell: shares you own now → after,
  estimated proceeds, virtual funds after the sale. The price per share is the header's big live price, so the
  card does not repeat it or the quantity. The screen's simulated pill marks it as simulated, so the card has no
  badge. The submit pill names the action ("Buy 10 shares"): green for Buy, loss fill for Sell.
  The note says the final price is the one at submission. Every number comes from the same quote and `Money` math.
- Error copy comes from `AppStrings` and is actionable (shortfall / held quantity / "price changed, review the estimate").
- If validation flips because of a tick while the user is editing, show the "price changed" notice once; don't spam.
- Keyboard-safe layout: the quantity field and submit button stay visible with the keyboard open.
- Haptic feedback on success and on rejection only.
- Unknown symbol in route → error state with a way back; do not crash.

## Tests required before merge

Buy new / buy existing (weighted cost) / insufficient funds (incl. exactly-equal balance) / sell partial
(cost allocation rounding) / sell all (row deleted, cost 0) / sell more than held / sell with no holding /
duplicate clientOrderId / DB failure rolls back all three tables / price captured before await is the one
recorded / quote change updates projected value and validation.

Also required (Standout list):
- precision: buy 3 at ₹245.75 → order value exactly 73725 paise;
- rapid repeated Buy taps → exactly one committed order;
- two orders competing for the same funds → serialized, balance never negative;
- several buys then several partial sells then a final close → cost basis exact, ends at 0, row deleted;
- a fault injected via a test fake mid-transaction → nothing persisted and no navigation to confirmation;
- process terminated after commit (integration: reopen DB) → order, wallet and holding restored together;
- guidance on vs off → identical financial results.

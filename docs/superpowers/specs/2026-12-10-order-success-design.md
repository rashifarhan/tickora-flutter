# Order success screen: design

Status: approved 2026-12-10 (success screen from the mockup; failure screen and Rejected history added the same day).

## Why

After a Buy or Sell, the confirmation page opens with the title "Order placed", a plain sentence, a grey note,
an eight-row table and three buttons. Nothing says "it worked" at a glance, so the user is unsure what they
bought or sold and for how much. The fix is a calm success moment that answers four questions in one glance:
did it work, what did I trade, how much money moved, and what do I own now.

## Goals, non-goals, anti-goals

- **Goal:** clear, reassuring feedback right after an order, the same on Buy and Sell, in light and dark,
  from 320 dp to tablet, and at text sizes from 0.85× to 2.0×.
- **Non-goal:** changing order rules, balances or the order history.
- **Anti-goals:**
  - No confetti, streaks, "great trade!" or nudges to trade again (root rule 12). Regulators criticised
    Robinhood's confetti in 2021, and it was removed.
  - No red success mark on Sell, because it would read as an error.

## Approaches

The user picked A.

- **A. Full success screen** (chosen). It follows the global pattern used by Groww, Robinhood and the
  payment apps: an animated mark, one sentence, a big amount, a short receipt and one main button. It
  reworks the screen we already have.
- **B. Bottom sheet over the ticket.** It feels lighter, but the ticket stays underneath, which needs extra
  guarding against a double submit and reads worse at 2× text.
- **C. Pop-up message, then return (Zerodha Kite style).** It is easy to miss, which is the confusion the
  user reports.

## Design

**Right after an order**

```
            ( ✓ )             mark draws in once (≤ 400 ms); still when reduce-motion is on
       Order executed
   You bought 2 shares of TCS
         ₹7,680.50
   Paid from virtual funds    (Sell: "Added to virtual funds")
 ┌──────────────────────────────┐
 │ Price per share   ₹3,840.25  │
 │ Realised P&L      +₹12.40    │  Sell only, green or red
 │ TCS shares you own now    3  │
 │ Virtual funds now ₹87,033.45 │
 └──────────────────────────────┘
   Simulated order · 10:51 am
 [            Done            ]
   View holdings · View orders
```

**Colour and type**
- The mark is an accent tick on an accentTint circle, the same on Buy and Sell, because it means
  "completed".
- The amount is in ink, and the sentence and amount use Inter with tabular figures. Red and green are
  used only for realised P&L.
- Everything that describes the result sits on the page background. The receipt sits in one white card,
  because it is the reference data the user may check, the same rule as the ticket's money card.

**Rows dropped from today's table**
- Quantity and shares added: the sentence says them.
- Order value: the big amount shows it.
- Debited/credited: the caption under the amount says it.
- Time: the footer shows it.

**"Now" rows are live.** "Shares you own now" and "Virtual funds now" read the live repositories, so they
are always true, even when the order is reopened later.

**Navigation**
- The ticket opens the confirmation with `pushReplacement`, so the ticket is gone and Back cannot resubmit.
- Done pops back to the screen the user traded from (Watchlist, Markets, Home or Portfolio), keeping its
  scroll position. When nothing can be popped (a deep link), Done goes Home.

**Opened from history** (Home's recent orders)
- The title becomes "Order details", with the same layout.
- There is no animation and no "Order executed" headline, so an old order is not celebrated again.
- A route flag tells the two cases apart.

**Feedback and accessibility**
- The existing success haptic stays, and nothing is added.
- The headline area is a live region, so screen readers announce "Order executed. You bought 2 shares
  of TCS for ₹7,680.50".
- All copy lives in `PortfolioStrings`, and the animation length comes from `AppDurations`.

## Tests

- **Fresh vs history:** a fresh order shows the mark and "Order executed"; opened from history, it shows
  "Order details" with no animation.
- **Reduce motion:** the mark is static.
- **Buy vs Sell:**
  - The sentence and caption match the side.
  - Realised P&L appears only on Sell.
  - "Shares you own now" follows the holdings stream.
- **Done:** returns to the screen the ticket came from, and Back never reaches the ticket again.
- **Layout matrix:** passes for the screen.

## Left to the builder

- The exact mark animation curve.
- The spacing within the AppSpacing scale.
- How the confirmation cubit gets the holding for the symbol: through `HoldingsRepository.watchHoldings`,
  filtered by symbol.

## Order statuses in the history (approved 2026-12-10)

- **Executed** is the main fact on an order card, so it shows as a prominent pill: accentTint fill, accent text
  and a check icon. This is the same green as the success tick.
- **Rejected** uses the same pill shape with a red tint, `loss` ink and a cross icon. Both statuses carry a
  label and an icon, so colour is never the only signal.

## When an order fails (approved 2026-12-10: result screen and "Rejected" in Orders)

- **Which rejections are recorded.** The ledger records rejected attempts in their own `rejected_order`
  table (schema v2). That way the executed-order constraints, holdings and P&L are untouched. It records
  rejections the user can understand and act on:
  - not enough virtual funds at the execution price;
  - not enough shares;
  - market paused.

  Programming guards (invalid quantity, unknown symbol, duplicate) and storage failures stay inline on the
  ticket, as today, because there is nothing meaningful to record.
- **Writes.** A rules rejection is written inside the same transaction that read the balance. No balance,
  holding or `trade_order` row changes. Watchers are told after the commit.
- **Ledger result.** The ledger answers `Err(OrderRejected(rejectedOrder))`, so the ticket can open the
  result screen by the rejection's id.
- **Result screen** ("Order not placed"):
  - a red-tint circle with a cross;
  - "You tried to buy 30 shares of TCS";
  - a white card with the reason in plain words and, in bold, "Nothing changed: your virtual funds and
    shares are the same";
  - a primary "Change order" button, which pops back to the ticket with its inputs kept;
  - "Done", which goes back to where you traded from.
- **Heavy haptic.** It stays, as today.
- **History.** Orders and Home's recent orders list executed and rejected entries together, newest first,
  and the Buy/Sell filter applies to both. A rejected card shows no money figures, only shares and the
  reason. Opening one shows the same result screen without the "just happened" framing ("Order details").

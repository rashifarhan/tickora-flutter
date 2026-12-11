# ADR 003: Money as integer paise

Status: accepted (2026-12-09)

## Context

The app moves virtual money: buys debit the wallet, sells credit it, holdings keep a cost basis and P&L is shown
in rupees and percent. Binary floating point cannot represent most rupee amounts exactly (`0.1 + 0.2 != 0.3`), and
small errors would make the summary disagree with its rows or let a balance drift below zero. Money precision is
an assessment criterion.

## Alternatives

- **`double` rupees:** convenient, but inexact; rounding would be scattered and platform-dependent.
- **`Decimal` / big-decimal package:** exact, but a new dependency and slower arithmetic for a domain that never
  needs more than two decimal places.
- **`int` paise with one rounding rule:** exact for all prices on the ₹0.05 grid and every value of whole shares.

## Decision

- `Money` (`lib/core/money/money.dart`) wraps `int paise`. It allows `+`, `-`, negation, comparison and
  `times(int quantity)`; there is no `Money * double`.
- Every division goes through one function, `divideRounded` (`lib/core/money/rounding.dart`), which rounds half
  away from zero using integers only.
- Moving cost basis on a partial sell uses `Money.proportion(part, whole)`, which returns `null` unless
  `0 <= part <= whole` and `whole > 0`; the caller turns that into a failure instead of silently using ₹0.
- Percentages are `Bps`, integer basis points (`+1.25%` is `Bps(125)`).
- Average cost is derived (`costBasis / quantity`) for display and never stored.
- The database stores paise in `INTEGER` columns with `CHECK (typeof(...) = 'integer')`.
- Formatting builds strings from integers (`paise ~/ 100`, `paise % 100`) with Indian digit grouping.

## Reasons

- `3 × ₹245.75` is exactly `73725` paise, and a test checks it at both the `Money` and ledger level.
- One rounding rule means a value rounds the same way everywhere, so totals equal the sum of the rows.
- No new dependency, and arithmetic is plain `int`.

## Consequences and limits

- Every amount must be on whole paise. That holds because prices are multiples of 5 paise and quantities are
  whole shares.
- Dart `int` is 64-bit on native platforms, far above any balance or order value here. On the web `int` is a
  JavaScript number with 53-bit precision, but the web is not a supported target (see README).
- Display code must not convert to `double`; formatters work from the integer parts.

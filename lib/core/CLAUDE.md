# lib/core — shared foundations

Code here is used by every feature. It must not import anything from `lib/features/`.

## Layout

```
core/
  money/        Money value object, Bps (basis points), rounding, formatting
  result/       Result<T> (sealed Ok/Err), Failure base class
  database/     AppDatabase (open, onConfigure, onCreate, migrations), table/column constants
  storage/      PreferencesStore wrapper over shared_preferences
  theme/        AppTheme, AppPalette (colour tokens), AppTypography, AppSpacing, AppRadii, AppDurations, TradingTheme
  widgets/      design-system widgets only (AppButton, AppEmptyState, AppErrorView, PriceText, ChangeBadge…)
  logging/      AppLogger
  clock/        Clock abstraction (inject; never call DateTime.now() in domain/data)
  constants/    StockCatalog — the single const list of the 10 symbols, company names, seed prices;
                kStartingWallet, kTickSize, kMaxOrderQuantity; TickRatePreset (normal 1 / stress 5 / extreme 10 per stock)
  strings/      AppStrings (all UI copy), Glossary (term → plain-language explanation)
```

## Strings and glossary (`core/strings`)

- Every user-facing string comes from here. Widgets never contain string literals (keys/semantics included).
- Error copy is **actionable** and built from real values, never hardcoded amounts:
  "You need ₹{need} but have ₹{have} in virtual funds. Reduce quantity to continue." /
  "You own {held} shares. Enter a whole number from 1 to {held} to sell." /
  "Price changed while you were entering your order. Review the updated estimate."
- `Glossary` covers at least: LTP, change / change %, market order, average cost, invested, current value,
  unrealised P&L, available funds. One sentence each, plain language.
- Tone: neutral and factual. No advice, predictions, praise for trading or urgency.

## Money (`core/money`)

- `Money` wraps an `int paise`. Arithmetic: `+`, `-`, `* int qty`, comparison. No `Money * double`.
- Division and ratios go through **one** helper: `divideRounded(numerator, denominator)` using
  round-half-up away from zero. It returns 0 for a zero denominator and never throws; that default is for
  display ratios (`Bps`) only. Anything that moves money validates its inputs first: `Money.proportion(part, whole)`
  returns `null` unless `0 <= part <= whole` and `whole > 0`, and callers turn that into a `Failure`.
- Percentages are `Bps` (int basis points): `changeBps = divideRounded(change * 10000, base)`.
  Display `Bps(125)` as `+1.25%`.
- Average cost is **derived** (`costBasisPaise / quantity`, rounded) for display only; never stored.
- Formatting builds strings from integers: `paise ~/ 100`, `(paise % 100).abs()`, Indian grouping
  (`1,00,000.00`) via `NumberFormat('#,##,##0', 'en_IN')` on the integer rupee part. Sign handled explicitly
  (`+₹1,234.50`, `−₹12.05`). Never `toStringAsFixed` on a double.
- Parsing user input: digits only, `int.tryParse`, reject empty/zero/negative/over-limit. Return `Result`.
- Every Money/Bps function has unit tests including negatives, zero, rounding boundaries (x.5) and large values.

## Result and failures (`core/result`)

- `sealed class Result<T>` with `Ok<T>` and `Err<T>(Failure)`.
- `abstract base class Failure` (not `sealed`: Dart forbids extending a sealed class from another library)
  with feature-agnostic subtypes `StorageFailure` and `NotFoundFailure`. Each feature declares its own
  `sealed` family on top of it in its domain (e.g. `sealed class OrderFailure extends Failure` with
  `InsufficientFunds`, `InvalidQuantity`), and the UI switches exhaustively over that family.
- Failures carry data, not UI strings. Presentation turns them into copy.

## Database (`core/database`)

- `onConfigure`: `PRAGMA foreign_keys = ON`. Required, because SQLite ignores FKs otherwise.
- `onCreate`: create tables with constraints, then seed `stock` from `StockCatalog`, the wallet row, and one
  default watchlist. All in one batch. Seeding happens **only** here, so a default the user deleted is never recreated.
- Open failure is surfaced (fatal-startup screen with Retry). Never delete or recreate the DB file automatically
  to "recover": that silently wipes the user's trades.
- Schema version is a constant; every change adds an `onUpgrade` step (never edit an old migration).
- Constraints are the last line of defence: `CHECK (balance_paise >= 0)`, `CHECK (quantity > 0)`,
  `CHECK (side IN ('BUY','SELL'))`, `CHECK (id = 1)` on wallet, `UNIQUE (watchlist_id, symbol)`,
  `UNIQUE (name COLLATE NOCASE)` on watchlist, `UNIQUE (client_order_id)` on trade_order.
- Always use parameterized queries (`whereArgs`), never string-interpolated SQL.
- Desktop: initialise `sqflite_common_ffi` in bootstrap for Windows/Linux. Tests use an in-memory ffi DB.
- Never write market ticks to the database.

## Design direction (decided): Ledger, font option A

Reference mockups: https://claude.ai/artifact/AinfCuD62X45tPYNUzVwt1 (rows "02 · Ledger" and "Ledger font A").
These values are the tokens. Change them here and in `core/theme` together, never in a screen.

**Type**
- Headings: **Fraunces SemiBold (600)**, used only for screen titles, section titles ("What this order does"),
  the company name on the ticket, and empty-state headlines.
- Everything else, and **every number** (prices, totals, P&L, quantities, balances), uses **Inter** 400/500/600/700
  with `FontFeature.tabularFigures()` and lining figures. Never use Fraunces for a number.
- Bundle the font files in `assets/fonts/` with their OFL licence files (static TTFs are fine; no `google_fonts`).

**Colour tokens**

| Token | Light | Dark |
|---|---|---|
| background | `#F6F3EC` | `#171512` |
| surface / card | `#FFFFFF` | `#211F1B` |
| onSurface (ink) | `#1B1A17` | `#F1ECE2` |
| muted text | `#5E5A52` | `#ADA699` |
| secondary text | `#4A463F` | `#C9C2B4` |
| border | `#D9D2C3` | `#3A362F` |
| input border (text fields; ≥ 3:1 on surface and background) | `#8C8578` | `#746D61` |
| divider | `#E3DED2` | `#2E2B26` |
| row divider | `#EFEBE2` | `#2A2722` |
| segment / badge fill | `#E7E1D4` | `#26231F` |
| neutral segment (unchanged share of the breadth bar; 3:1 on surface) | `#9A9488` | `#7A7468` |
| accent | `#0F5C4C` | `#6CC4AA` |
| onAccent (text on accent fill) | `#FFFFFF` | `#07211B` |
| accentTint (selected wash, soft callouts) | `#E3EFEA` | `#1D332C` |
| heroFill / onHeroFill (Home hero card) | `#0F5C4C` / `#FFFFFF` | `#134A3E` / `#F1ECE2` |
| onHeroMuted / heroDivider (hero labels, rule) | `#CFE3DA` / `#FFFFFF` 20% | `#B9D3C8` / `#FFFFFF` 15% |
| gain | `#127A4B` | `#4CC38A` |
| loss | `#B3261E` | `#F2766B` |
| flash gain bg | `#E4F2EA` | `#1B2E24` |
| flash loss bg | `#FBE7E5` | `#36201D` |
| colour-blind gain / loss | `#0B63CE` / `#C2410C` | `#5AA6FF` / `#FB923C` |

**Refresh (decided 2026-12-09 from the user's mockups):** primary buttons and selected states (chips,
segments such as Holdings/Orders) are filled **accent green** with `onAccent` text, so tappable things read as
tappable. Only the bottom navigation keeps the platform's tinted indicator (`accentTint`).
A selected Sell is filled with loss red. Home's account card is the **only** green card (`heroFill`; Portfolio's summary stays white so red/green P&L stays readable): total value, the overall change line, a
rule, then virtual funds and holdings value inside it. Everything else on Home is a white card. Home's header is
the `tickora.` wordmark. Home's market pulse is one calm row (`▲ 6 rising · 1 unchanged · 3 falling ▼`, tabular digits, opens
Markets); the proportional bar lives only on Markets, where watching movement is the point. Screen headers put
"● Simulated market" under the title (`SimulatedLabel`), with help (glossary) and Settings icons on the right.
On the loss/sell fill in dark mode, use dark text (`#1A0A08`), not white.

**Shape and components**
- Pills (radius 999) for chips, segmented Buy/Sell, primary buttons and badges. Radius 20 for cards and list
  groups, 12 for inputs. Rows sit inside a rounded card group, not edge to edge.
- `SimulatedLabel` (accent dot + accent text in an accent-tint pill, under the title) marks every screen; `SimulatedBadge`, a pill in the
  segment fill with an accent dot, is for inline notices only; don't repeat the header pill inside a card. `InfoButton` is a 15px outline ⓘ inside a 44px target.
- Watchlist editing borrows Signal's pattern behind an **Edit** toggle: rows stay clean until Edit reveals
  − to remove and ≡ drag handles; Undo bar on removal. Lists switch with chips.
- Spacing scale: 4, 8, 12, 16, 20, 24, 32.

## Responsive layout (`core/theme/app_breakpoints.dart`, shared shell)

- Breakpoints follow Material window size classes on the **available width** (`MediaQuery.sizeOf` or
  `LayoutBuilder`), never on device type or platform: **compact** < 600 dp, **medium** 600–839 dp,
  **expanded** ≥ 840 dp. Names and values live only in `AppBreakpoints`.
- Navigation: bottom `NavigationBar` when compact; `NavigationRail` (labels always visible) when medium or
  expanded. The same destinations and order in both.
- Content width: lists, forms and the ticket are centred and capped at `AppBreakpoints.contentMaxWidth`
  (720 dp) so rows never stretch across a desktop window. Optional two-pane (list + detail) only at expanded,
  only after the mandatory features, and only if it adds value.
- Landscape and short heights: forms and the ticket scroll; the submit action stays reachable above the keyboard.
- Text scale: support 0.85× to 2.0×. Never clamp or override `TextScaler`. At large scale, reflow
  (stack the label above the value, let rows grow taller) instead of shrinking. `FittedBox` is allowed only for
  a single numeric value that would otherwise clip, never for labels or body copy.
- No fixed heights on anything that contains text. Fixed sizes are allowed only for icons, dots and dividers.

## Theme (`core/theme`)

- Screens use `Theme.of(context)` and `context.tradingTheme` (ThemeExtension) only. Never `Color(0x…)`,
  `TextStyle(fontSize: …)` or magic `EdgeInsets` numbers in a feature.
- All numeric text uses `AppTypography` styles with `FontFeature.tabularFigures()` so digits don't shift on tick.
- Light and dark themes are both complete from the first commit (tokens + `ThemeExtension`), not retrofitted.
  Gain/loss are never colour-only (sign/arrow too).
- `TradingTheme` supports a **colour-blind-safe gain/loss palette** (blue ▲ / orange ▼) as an alternative to
  green/red; screens read gain/loss colours only from the extension, so the switch is one setting.
- Flash colours and durations live in `TradingTheme` / `AppDurations`. Respect
  `MediaQuery.disableAnimationsOf(context)`.
- Fonts are bundled assets; no runtime font fetching.

## Shared widgets (`core/widgets`)

- Only generic, feature-agnostic widgets. If it knows what a holding or watchlist is, it belongs in a feature.
- Must work at 320 dp to desktop widths and text scale 0.85×–2.0× without overflow (reflow or ellipsis;
  `FittedBox` only on a lone number).
- Guidance widgets live here and are reused everywhere: `InfoButton` (ⓘ, ≥44px target, semantic label),
  `TermExplanationSheet` (bottom sheet fed by `Glossary`), `ContextualHint` (dismissible, hidden when guidance
  is off), `SimulatedBadge` ("Simulated market · Virtual funds").
- Help is progressive disclosure only: never put explanatory paragraphs inside list rows or tables.

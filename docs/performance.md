# Performance

Status: **profile measurements Pending.** No frame-time figures are claimed until a profile build has been
measured on a physical device.

## What the design does for performance

These are design facts with tests, not measurements:

- One feed instance for the whole app; changing the rate reconfigures it (tested).
- Ticks are coalesced to at most one `MarketSnapshot` per 16 ms frame interval, with a trailing emit (tested).
- A stock that did not tick keeps the identical `Quote` instance, so its row's `BlocSelector` does not fire (tested).
- One tick rebuilds only that stock's row on Markets, Watchlist and Portfolio (build-counter widget tests).
- Rows are wrapped in `RepaintBoundary`; numbers use tabular figures so digits do not shift.
- No isolates: the feed and snapshot work are a few map updates per tick for 10 stocks. This should be revisited
  only if profiling shows main-isolate time from the feed.

## Method (to be run)

Build: `flutter run --profile` on a named physical device, DevTools Performance view open, Feed diagnostics showing
configured rate, measured rate, feed instances and subscribers. 30–60 s per scenario.

| Scenario | Rate (total) | Actions |
|---|---|---|
| Baseline | 10 ticks/s (Normal) | Markets list, then open the ticket |
| Required stress | 50 ticks/s (Stress) | Scroll Markets and Holdings, reorder a watchlist, open the ticket |
| Optional extreme | 100 ticks/s (Extreme) | All ten stocks held, switch tabs, scroll |
| Lifecycle | any | Background and resume, repeated navigation; feed instances stay 1, subscribers do not grow |

Record for each: device, OS version, display refresh rate, build mode, duration, measured ticks/s, UI and raster
frame times (average and worst), number of slow frames, and a DevTools screenshot.

## Results

| Scenario | Device / OS | Build | Measured ticks/s | UI / raster frame time | Slow frames |
|---|---|---|---|---|---|
| Baseline | Pending | profile | Pending | Pending | Pending |
| Required stress (50/s) | Pending | profile | Pending | Pending | Pending |
| Optional extreme (100/s) | Pending | profile | Pending | Pending | Pending |
| Lifecycle | Pending | profile | Pending | Pending | Pending |

## Observation (not a profile measurement)

On 2026-12-10, during a manual check on the **iPhone 17 Pro simulator (iOS 26.5) with a debug build**, Feed
diagnostics on Extreme (configured 100 ticks/s) showed a measured rate of about **96 ticks/s** with **1 feed
instance**. This only shows the feed delivers close to its configured rate and stays a single instance under the
Extreme preset. A debug build on a simulator says nothing reliable about frame times, so no frame figures are
taken from it.

# Tickora

**Every tick. Every trade.** A simulated, real-time Indian stock trading app built with Flutter for the
021 Trading App assignment. It has a mock market feed (no backend), virtual funds, watchlists, a live Buy/Sell
ticket and holdings with live P&L.

> 🚧 In progress. This README is filled in as each feature lands. Sections marked *Pending* are not done yet.

## Run it

Requires the Flutter **stable** channel. Developed and tested with **Flutter 3.47.9 / Dart 3.13.7**.

```bash
flutter pub get
flutter run
```

No API keys, accounts or extra setup. Targets: Android, iOS, macOS, Windows and Linux. Web is not supported
(see *Known limitations*).

## Features

| Feature | Status |
|---|---|
| 1. Watchlists (multiple, reorder, persist) | Pending |
| 2. Live prices (mock feed, flash on tick, configurable rate) | Pending |
| 3. Buy/Sell ticket (live LTP, validation, atomic execution) | Pending |
| 4. Holdings (live P&L, sorting, aggregates) | Pending |

## Requirement → evidence matrix

*Pending.* Each requirement and scenario will link to the test that proves it, the code that implements it,
and its timestamp in the walkthrough video.

## Architecture

*Pending.* See `docs/architecture.md` and `docs/adr/` once added.

## Performance

*Pending.* Measured results (device, build mode, tick rate, frame timings) will go in `docs/performance.md`.
No numbers are claimed until they have been measured.

## Testing

```bash
flutter analyze
flutter test
```

## Known limitations

*Pending.*

## Walkthrough video

*Pending.*

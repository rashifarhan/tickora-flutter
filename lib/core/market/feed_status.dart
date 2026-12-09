/// Whether the simulated feed is producing ticks.
enum FeedStatus {
  /// Prices are moving; quotes are current.
  live,

  /// No ticks (app backgrounded or paused from diagnostics). Quotes show the
  /// last valid price, and order execution is blocked until the feed resumes.
  paused,
}

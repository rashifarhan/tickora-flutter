/// Motion timings. Kept short: flashes must read as a cue, not an animation.
abstract final class AppDurations {
  static const Duration priceFlash = Duration(milliseconds: 450);
  static const Duration quick = Duration(milliseconds: 150);

  /// The order result mark draws in once; reduce-motion skips it.
  static const Duration resultMark = Duration(milliseconds: 420);
}

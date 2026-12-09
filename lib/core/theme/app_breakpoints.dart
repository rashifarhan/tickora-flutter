/// Material window size classes, decided by the width available to the app.
enum WindowClass { compact, medium, expanded }

/// Layout breakpoints. Screens adapt at these widths; never by device type.
abstract final class AppBreakpoints {
  /// From here up, navigation becomes a rail.
  static const double medium = 600;
  static const double expanded = 840;

  /// Lists, forms and the ticket never grow wider than this.
  static const double contentMaxWidth = 720;

  static WindowClass classOf(double width) {
    if (width >= expanded) return WindowClass.expanded;
    if (width >= medium) return WindowClass.medium;
    return WindowClass.compact;
  }
}

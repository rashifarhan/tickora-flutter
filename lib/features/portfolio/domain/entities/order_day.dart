/// Which heading an order's day gets in the history, relative to the
/// device's current local date.
enum OrderDay {
  today,
  yesterday,

  /// Any other date, shown as the date itself.
  earlier,
}

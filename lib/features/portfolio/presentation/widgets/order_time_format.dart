import 'package:intl/intl.dart';

/// Formats an order's UTC execution time in the device's local time zone,
/// e.g. `Dec 9, 2026 10:00 AM`.
String formatOrderTime(DateTime executedAtUtc) =>
    DateFormat.yMMMd().add_jm().format(executedAtUtc.toLocal());

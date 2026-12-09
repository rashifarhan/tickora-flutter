import 'package:intl/intl.dart';

/// Formats an order's UTC execution time in the device's local time zone,
/// e.g. `Dec 9, 2026 10:00 AM`.
String formatOrderTime(DateTime executedAtUtc) =>
    DateFormat.yMMMd().add_jm().format(executedAtUtc.toLocal());

/// Only the local time of day, e.g. `10:24 AM`, for rows that already sit
/// under a day heading.
String formatOrderClockTime(DateTime executedAtUtc) =>
    DateFormat.jm().format(executedAtUtc.toLocal());

/// A day heading for dates other than today and yesterday, e.g.
/// `07 Dec 2026`.
String formatOrderDay(DateTime localDate) =>
    DateFormat('dd MMM yyyy').format(localDate);

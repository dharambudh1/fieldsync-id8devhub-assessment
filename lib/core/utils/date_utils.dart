import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../l10n/tr_keys.dart';

/// Shared date formatting and calendar-day comparison utilities.
class AppDateUtils {
  AppDateUtils._();

  static final DateFormat _dayLabel = DateFormat('EEE, d MMM yyyy');
  static final DateFormat _shortDate = DateFormat('d MMM yyyy');
  static final DateFormat _dateTime = DateFormat('d MMM, HH:mm:ss');
  static final DateFormat _timeOnly = DateFormat('HH:mm');
  static final DateFormat _dateKeyFormat = DateFormat('yyyy-MM-dd');

  /// Returns `true` if [a] and [b] fall on the same local calendar day.
  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Strips the time-of-day portion from [date].
  static DateTime dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  /// Formats [date] as a sortable `yyyy-MM-dd` key.
  static String toDateKey(DateTime date) => _dateKeyFormat.format(date);

  /// Formats a localized header label (`Today · ...`, `Yesterday · ...`).
  static String formatDayHeader(DateTime date) {
    final now = DateTime.now();
    if (isSameDay(date, now)) {
      return '${TrKeys.today.tr} · ${_shortDate.format(date)}';
    }
    if (isSameDay(date, now.subtract(const Duration(days: 1)))) {
      return '${TrKeys.yesterday.tr} · ${_shortDate.format(date)}';
    }
    if (isSameDay(date, now.add(const Duration(days: 1)))) {
      return '${TrKeys.tomorrow.tr} · ${_shortDate.format(date)}';
    }
    return _dayLabel.format(date);
  }

  /// Formats a full timestamp for audit metadata (`Created` / `Updated`).
  static String formatDateTime(DateTime dateTime) =>
      _dateTime.format(dateTime.toLocal());

  /// Formats a compact 24-hour clock string (`HH:mm`).
  static String formatTime(DateTime dateTime) =>
      _timeOnly.format(dateTime.toLocal());
}

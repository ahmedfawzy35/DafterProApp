/// Pure static date formatting utility.
/// All date-to-string conversions happen here, not in controllers.
class DateFormatter {
  DateFormatter._();

  /// Formats a [DateTime] to `YYYY-MM-DD`.
  /// Returns an empty string if [dt] is null.
  static String format(DateTime? dt) {
    if (dt == null) return '';
    return '${dt.year}-'
        '${dt.month.toString().padLeft(2, '0')}-'
        '${dt.day.toString().padLeft(2, '0')}';
  }

  /// Returns a friendly "N days remaining" label.
  static String daysLabel(int days) => '$days days remaining';
}

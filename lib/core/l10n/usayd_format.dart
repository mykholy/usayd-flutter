import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;

/// Locale-aware formatting for numbers, times and zones.
///
/// - Arabic UI shows Arabic-Indic digits for counts, dates and scores.
/// - IDs, codes, offsets and media timers stay Western inside LTR isolates.
/// - Instants arrive in UTC and are shown in the user's IANA zone; changing
///   the language never shifts a lesson.
class UsaydFormat {
  const UsaydFormat(this.languageCode);

  final String languageCode;

  bool get _ar => languageCode == 'ar';

  static const _arabicDigits = [
    '٠',
    '١',
    '٢',
    '٣',
    '٤',
    '٥',
    '٦',
    '٧',
    '٨',
    '٩',
  ];

  /// Left-to-right isolate (U+2066 … U+2069).
  static String ltr(String value) =>
      '${String.fromCharCode(0x2066)}$value${String.fromCharCode(0x2069)}';

  /// Replaces Western digits with Arabic-Indic digits in Arabic.
  String digits(String value) {
    if (!_ar) return value;
    return value.replaceAllMapped(
      RegExp('[0-9]'),
      (m) => _arabicDigits[int.parse(m[0]!)],
    );
  }

  /// Integer count in the UI digit system.
  String count(int value) => digits(value.toString());

  /// Converts [utc] into [zoneId]; falls back to UTC for an unknown zone.
  tz.TZDateTime inZone(DateTime utc, String zoneId) {
    final location = _location(zoneId);
    return tz.TZDateTime.from(utc.toUtc(), location);
  }

  static tz.Location _location(String zoneId) {
    try {
      return tz.getLocation(zoneId);
    } on Object {
      return tz.UTC;
    }
  }

  /// “UTC+03:00” for [zoneId] at [utc] (DST-aware).
  String offsetLabel(DateTime utc, String zoneId) {
    final offset = inZone(utc, zoneId).timeZoneOffset;
    final sign = offset.isNegative ? '-' : '+';
    final minutes = offset.inMinutes.abs();
    final h = (minutes ~/ 60).toString().padLeft(2, '0');
    final m = (minutes % 60).toString().padLeft(2, '0');
    return 'UTC$sign$h:$m';
  }

  /// “7:00 PM” / “٧:٠٠ م”.
  String time(DateTime utc, String zoneId) =>
      digits(DateFormat.jm(languageCode).format(_wall(utc, zoneId)));

  /// “Tue 2 Dec” / “الثلاثاء ٢ ديسمبر”.
  String shortDate(DateTime utc, String zoneId) {
    final local = _wall(utc, zoneId);
    final pattern = _ar ? 'EEEE d MMMM' : 'EEE d MMM';
    return digits(DateFormat(pattern, languageCode).format(local));
  }

  /// Calendar-leaf parts: (“Tue”, “2”, “Dec”) / (“الثلاثاء”, “٢”, “ديسمبر”).
  ({String weekday, String day, String month}) dateParts(
    DateTime utc,
    String zoneId,
  ) {
    final local = _wall(utc, zoneId);
    String f(String pattern) =>
        digits(DateFormat(pattern, languageCode).format(local));
    return (
      weekday: f(_ar ? 'EEEE' : 'EEE'),
      day: f('d'),
      month: f(_ar ? 'MMMM' : 'MMM'),
    );
  }

  /// “Tuesday 2 December” / “الثلاثاء ٢ ديسمبر”.
  String longDate(DateTime utc, String zoneId) {
    final local = _wall(utc, zoneId);
    return digits(DateFormat('EEEE d MMMM', languageCode).format(local));
  }

  /// Wall-clock [DateTime] in the zone (fields only; used for formatting).
  DateTime _wall(DateTime utc, String zoneId) {
    final z = inZone(utc, zoneId);
    return DateTime(z.year, z.month, z.day, z.hour, z.minute);
  }

  /// True when [utc] falls on the same local day as [nowUtc] in [zoneId].
  bool isSameLocalDay(DateTime utc, DateTime nowUtc, String zoneId) {
    final a = inZone(utc, zoneId);
    final b = inZone(nowUtc, zoneId);
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}

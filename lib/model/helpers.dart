// ---------- from util/date_format.dart ----------
const List<String> _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// 2026-11-26 -> "26 Nov 2026"
String formatDate(DateTime date) =>
    '${date.day} ${_months[date.month - 1]} ${date.year}';

/// "26–29 Nov 2026" (same month) or "28 Nov 2026 – 2 Dec 2026".
String formatPeriod(DateTime start, DateTime end) {
  if (start.year == end.year && start.month == end.month) {
    return '${start.day}–${end.day} ${_months[end.month - 1]} ${end.year}';
  }
  return '${formatDate(start)} – ${formatDate(end)}';
}

// ---------- from util/date_utils.dart ----------
/// Dates in MotoRent are whole days (no hours). Every date is stored as
/// year-month-day in UTC, so daylight saving or time zones can never change
/// the number of days of a rental.
DateTime dateOnly(DateTime date) => DateTime.utc(date.year, date.month, date.day);

/// Number of whole days from [from] to [to] (negative if [to] is earlier).
int daysBetween(DateTime from, DateTime to) =>
    dateOnly(to).difference(dateOnly(from)).inDays;

// ---------- from util/error_text.dart ----------
/// Turns an error thrown by a service into the text shown to the owner.
/// ArgumentError = the input is wrong. StateError = wrong situation.
String errorMessage(Object error) {
  if (error is ArgumentError) return error.message.toString();
  if (error is StateError) return error.message;
  return 'Something went wrong. Please try again.';
}

// ---------- from util/ids.dart ----------
/// "R" + (highest number found in the ids + 1).  R1, R2, R3 ...
/// Works after loading saved data too, because it reads the existing ids.
String nextId(String prefix, Iterable<String> existingIds) {
  var highest = 0;
  for (final id in existingIds) {
    if (!id.startsWith(prefix)) continue;
    final number = int.tryParse(id.substring(prefix.length));
    if (number != null && number > highest) highest = number;
  }
  return '$prefix${highest + 1}';
}

// ---------- from util/money.dart ----------
/// Money is stored as whole cents (int), never as double.
/// Example: $14.00 is 1400. This avoids rounding mistakes like 0.1 + 0.2.

/// 1400 -> "$14.00"
String formatCents(int cents) {
  final negative = cents < 0;
  final abs = cents.abs();
  final dollars = abs ~/ 100;
  final rest = (abs % 100).toString().padLeft(2, '0');
  return '${negative ? '-' : ''}\$$dollars.$rest';
}

/// "14.00" or "14" or "$14.5" -> cents (1400, 1400, 1450).
/// Throws [ArgumentError] when the text is not a valid amount.
int parseMoney(String input) {
  final text = input.trim().replaceAll(r'$', '');
  final match = RegExp(r'^(\d{1,7})(?:\.(\d{1,2}))?$').firstMatch(text);
  if (match == null) {
    throw ArgumentError('Enter a valid amount like 9.00');
  }
  final whole = int.parse(match.group(1)!);
  final fraction = (match.group(2) ?? '').padRight(2, '0');
  return whole * 100 + int.parse(fraction);
}

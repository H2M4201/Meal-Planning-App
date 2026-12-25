/// Helpers for calendar dates, represented as a [DateTime] at local midnight.
library;

DateTime dateOnly(DateTime value) => DateTime(value.year, value.month, value.day);

/// Calendar arithmetic, so daylight-saving changes never shift the time.
DateTime addDays(DateTime date, int days) => DateTime(date.year, date.month, date.day + days);

/// The Saturday on or before [date]; meal-planning weeks run Saturday to Friday.
DateTime startOfWeek(DateTime date) => addDays(date, -((date.weekday - DateTime.saturday) % 7));

/// Formats as `yyyy-MM-dd`, the form dates are stored in.
String toIsoDate(DateTime date) => date.toIso8601String().substring(0, 10);

DateTime fromIsoDate(String value) => dateOnly(DateTime.parse(value));

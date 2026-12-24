import 'package:flutter_test/flutter_test.dart';
import 'package:mealplanning/data/local_date.dart';

void main() {
  test('dates are stored in the same ISO format Room used', () {
    expect(toIsoDate(DateTime(2026, 3, 7)), '2026-03-07');
    expect(fromIsoDate('2026-03-07'), DateTime(2026, 3, 7));
  });

  test('a week starts on the previous Saturday', () {
    expect(startOfWeek(DateTime(2026, 3, 6, 23, 59)), DateTime(2026, 2, 28));
    expect(startOfWeek(DateTime(2026, 3, 8)), DateTime(2026, 3, 7));
  });

  test('a Saturday is the start of its own week', () {
    expect(startOfWeek(DateTime(2026, 3, 7, 15)), DateTime(2026, 3, 7));
  });

  test('adding days crosses month ends and stays at midnight', () {
    expect(addDays(DateTime(2026, 3, 28), 7), DateTime(2026, 4, 4));
    expect(addDays(DateTime(2026, 3, 7), -7), DateTime(2026, 2, 28));
  });
}

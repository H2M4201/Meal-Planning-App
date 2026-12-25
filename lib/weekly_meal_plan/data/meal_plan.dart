import '../../data/local_date.dart';

class MealPlan {
  const MealPlan({
    this.id = 0,
    required this.date,
    required this.mealType,
    required this.status,
    required this.mealName,
  });

  const MealPlan.eatOutAt(DateTime date, int mealType)
    : this(date: date, mealType: mealType, status: eatOut, mealName: 'Eat Out');

  MealPlan.fromRow(Map<String, Object?> row)
    : id = row['ID']! as int,
      date = fromIsoDate(row['Date']! as String),
      mealType = row['MealType']! as int,
      status = row['Status']! as int,
      mealName = row['MealName']! as String;

  static const eatOut = 0;
  static const cook = 1;

  static const mealTypeNames = ['Breakfast', 'Lunch', 'Dinner'];

  /// 0 until the database assigns one.
  final int id;
  final DateTime date;

  /// Index into [mealTypeNames].
  final int mealType;

  /// Either [eatOut] or [cook].
  final int status;
  final String mealName;

  bool get isEatOut => status == eatOut;

  Map<String, Object?> toRow() => {
    'ID': id == 0 ? null : id,
    'Date': toIsoDate(date),
    'MealType': mealType,
    'Status': status,
    'MealName': mealName,
  };
}

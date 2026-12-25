import 'package:intl/intl.dart';

import 'meal_plan.dart';
import 'meal_plan_detail.dart';

/// A cell of the weekly grid: its position, and the meal planned there if any.
class UiMeal {
  const UiMeal({
    this.mealPlan,
    this.details = const [],
    required this.date,
    required this.mealType,
  });

  final MealPlan? mealPlan;
  final List<MealPlanDetail> details;
  final DateTime date;

  /// Index into [MealPlan.mealTypeNames].
  final int mealType;

  String get title => '${MealPlan.mealTypeNames[mealType]} - ${DateFormat('MMM d').format(date)}';
}

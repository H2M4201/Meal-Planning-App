import 'meal_plan.dart';

/// One ingredient needed for a planned meal.
class MealPlanDetail {
  const MealPlanDetail({
    required this.mealPlanId,
    required this.ingredientId,
    required this.amount,
    this.isConsumed = false,
  });

  MealPlanDetail.fromRow(Map<String, Object?> row)
    : mealPlanId = row['MealPlanID']! as int,
      ingredientId = row['IngredientID']! as int,
      amount = row['Amount']! as int,
      isConsumed = row['IsConsumed'] == 1;

  final int mealPlanId;
  final int ingredientId;
  final int amount;
  final bool isConsumed;

  Map<String, Object?> toRow() => {
    'MealPlanID': mealPlanId,
    'IngredientID': ingredientId,
    'Amount': amount,
    'IsConsumed': isConsumed ? 1 : 0,
  };

  MealPlanDetail copyWith({int? mealPlanId, int? amount}) => MealPlanDetail(
    mealPlanId: mealPlanId ?? this.mealPlanId,
    ingredientId: ingredientId,
    amount: amount ?? this.amount,
    isConsumed: isConsumed,
  );
}

class MealPlanWithDetails {
  const MealPlanWithDetails(this.mealPlan, this.details);

  final MealPlan mealPlan;
  final List<MealPlanDetail> details;
}

/// The amount of one ingredient needed over a whole week.
class IngredientSummary {
  const IngredientSummary({required this.ingredientId, required this.totalAmount});

  final int ingredientId;
  final int totalAmount;
}

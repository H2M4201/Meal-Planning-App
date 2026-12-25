import '../../data/live_query.dart';
import '../../data/local_date.dart';
import '../data/meal_plan.dart';
import '../data/meal_plan_dao.dart';
import '../data/meal_plan_detail.dart';

class MealPlanViewModel {
  MealPlanViewModel(this._mealPlanDao);

  final MealPlanDao _mealPlanDao;

  /// The live meals of the week starting at [startOfWeek]; the caller disposes it.
  LiveQuery<List<MealPlanWithDetails>> watchWeek(DateTime startOfWeek) =>
      _mealPlanDao.watchMealPlansWithDetails(startOfWeek, addDays(startOfWeek, 6));

  /// Saves [mealPlan] with exactly the given [details].
  Future<void> saveMealPlan(
    MealPlan mealPlan,
    List<MealPlanDetail> details, {
    required bool isNew,
  }) async {
    final int mealPlanId;
    if (isNew) {
      mealPlanId = await _mealPlanDao.insertMealPlan(mealPlan);
    } else {
      mealPlanId = mealPlan.id;
      await _mealPlanDao.updateMealPlan(mealPlan);
      await _mealPlanDao.deleteDetailsForMealPlan(mealPlanId);
    }
    for (final detail in details) {
      await _mealPlanDao.insertMealPlanDetail(detail.copyWith(mealPlanId: mealPlanId));
    }
  }

  /// Plans eating out, [replacing] whatever was planned for that meal.
  Future<void> setEatOut(DateTime date, int mealType, {MealPlan? replacing}) async {
    if (replacing != null) await _mealPlanDao.deleteMealPlan(replacing);
    await _mealPlanDao.insertMealPlan(MealPlan.eatOutAt(date, mealType));
  }

  Future<void> removeMealPlan(MealPlan mealPlan) => _mealPlanDao.deleteMealPlan(mealPlan);

  Future<List<IngredientSummary>> getTotalIngredientsByWeek(DateTime startOfWeek) =>
      _mealPlanDao.getIngredientTotals(startOfWeek, addDays(startOfWeek, 6));

  /// The meals that are cooked at home, by date and in the order they are eaten.
  Map<DateTime, List<MealPlan>> dishesToCook(List<MealPlanWithDetails> meals) {
    final plans = [
      for (final meal in meals)
        if (!meal.mealPlan.isEatOut) meal.mealPlan,
    ];
    plans.sort((a, b) {
      final byDate = a.date.compareTo(b.date);
      return byDate != 0 ? byDate : a.mealType.compareTo(b.mealType);
    });
    final byDate = <DateTime, List<MealPlan>>{};
    for (final plan in plans) {
      byDate.putIfAbsent(plan.date, () => []).add(plan);
    }
    return byDate;
  }
}

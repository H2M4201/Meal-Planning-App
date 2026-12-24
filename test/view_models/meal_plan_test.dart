import 'package:flutter_test/flutter_test.dart';
import 'package:mealplanning/data/app_database.dart';
import 'package:mealplanning/data/live_query.dart';
import 'package:mealplanning/ingredient_list/data/ingredient.dart';
import 'package:mealplanning/ingredient_list/data/ingredient_dao.dart';
import 'package:mealplanning/weekly_meal_plan/data/meal_plan.dart';
import 'package:mealplanning/weekly_meal_plan/data/meal_plan_dao.dart';
import 'package:mealplanning/weekly_meal_plan/data/meal_plan_detail.dart';
import 'package:mealplanning/weekly_meal_plan/view_model/meal_plan_view_model.dart';

import '../support/test_database.dart';

void main() {
  final saturday = DateTime(2026, 3, 7);
  final friday = DateTime(2026, 3, 13);
  late AppDatabase db;
  late MealPlanViewModel vm;
  late LiveQuery<List<MealPlanWithDetails>> week;

  setUp(() async {
    db = await openTestDatabase();
    final ingredientDao = IngredientDao(db);
    for (final name in ['Beef', 'Rice']) {
      await ingredientDao.insert(Ingredient(name: name, unit: 'g'));
    }
    vm = MealPlanViewModel(MealPlanDao(db));
    week = vm.watchWeek(saturday);
  });
  tearDown(() async {
    week.dispose();
    await db.close();
  });

  MealPlan cooked(DateTime date, int type, String name) =>
      MealPlan(date: date, mealType: type, status: MealPlan.cook, mealName: name);
  MealPlanDetail need(int ingredientId, int amount) =>
      MealPlanDetail(mealPlanId: 0, ingredientId: ingredientId, amount: amount);

  test('new meals appear in their week with their details', () async {
    await vm.saveMealPlan(cooked(friday, 2, 'Pho'), [need(1, 200), need(2, 50)], isNew: true);
    await vm.saveMealPlan(cooked(addDaysTo(friday), 0, 'Next week'), [], isNew: true);
    await pumpEventQueue();

    final meal = week.value.single;
    expect((meal.mealPlan.mealName, meal.mealPlan.date), ('Pho', friday));
    expect({for (final d in meal.details) d.ingredientId: d.amount}, {1: 200, 2: 50});
    expect(meal.details.every((d) => d.mealPlanId == meal.mealPlan.id), isTrue);
  });

  test('a meal without ingredients has no details', () async {
    await vm.saveMealPlan(cooked(saturday, 0, 'Toast'), [], isNew: true);
    await pumpEventQueue();

    expect(week.value.single.details, isEmpty);
  });

  test('updating a meal replaces its details', () async {
    await vm.saveMealPlan(cooked(saturday, 0, 'Pho'), [need(1, 200)], isNew: true);
    await pumpEventQueue();
    final plan = week.value.single.mealPlan;

    await vm.saveMealPlan(
      MealPlan(
        id: plan.id,
        date: plan.date,
        mealType: plan.mealType,
        status: MealPlan.cook,
        mealName: 'Rice',
      ),
      [need(2, 80)],
      isNew: false,
    );
    await pumpEventQueue();

    final meal = week.value.single;
    expect((meal.mealPlan.id, meal.mealPlan.mealName), (plan.id, 'Rice'));
    expect(meal.details.single.ingredientId, 2);
  });

  test('removing a meal also removes its ingredient needs', () async {
    await vm.saveMealPlan(cooked(saturday, 0, 'Pho'), [need(1, 200)], isNew: true);
    await pumpEventQueue();
    await vm.removeMealPlan(week.value.single.mealPlan);
    await pumpEventQueue();

    expect(week.value, isEmpty);
    expect(await vm.getTotalIngredientsByWeek(saturday), isEmpty);
  });

  test('eating out replaces whatever was planned for that meal', () async {
    await vm.saveMealPlan(cooked(saturday, 0, 'Pho'), [need(1, 200)], isNew: true);
    await pumpEventQueue();
    await vm.setEatOut(saturday, 0, replacing: week.value.single.mealPlan);
    await pumpEventQueue();
    await vm.setEatOut(saturday, 0, replacing: week.value.single.mealPlan);
    await pumpEventQueue();

    expect(week.value.single.mealPlan.isEatOut, isTrue);
    expect(week.value.single.details, isEmpty);
  });

  test('ingredient totals are summed over the week', () async {
    await vm.saveMealPlan(cooked(saturday, 0, 'Pho'), [need(1, 200)], isNew: true);
    await vm.saveMealPlan(cooked(friday, 2, 'Stew'), [need(1, 100), need(2, 50)], isNew: true);

    final totals = await vm.getTotalIngredientsByWeek(saturday);
    expect({for (final t in totals) t.ingredientId: t.totalAmount}, {1: 300, 2: 50});
  });

  test('dishes to cook skip eating out and are ordered by date and meal', () {
    MealPlanWithDetails meal(MealPlan plan) => MealPlanWithDetails(plan, const []);
    final dishes = vm.dishesToCook([
      meal(cooked(friday, 0, 'Stew')),
      meal(cooked(saturday, 2, 'Pho')),
      meal(MealPlan.eatOutAt(saturday, 1)),
      meal(cooked(saturday, 0, 'Toast')),
    ]);

    expect(dishes.keys, [saturday, friday]);
    expect(dishes[saturday]!.map((m) => m.mealName), ['Toast', 'Pho']);
  });
}

DateTime addDaysTo(DateTime date) => DateTime(date.year, date.month, date.day + 1);

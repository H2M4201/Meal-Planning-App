import 'package:sqflite/sqflite.dart';

import '../../data/app_database.dart';
import '../../data/live_query.dart';
import '../../data/local_date.dart';
import 'meal_plan.dart';
import 'meal_plan_detail.dart';

class MealPlanDao {
  MealPlanDao(this._database);

  final AppDatabase _database;

  /// Inserts [mealPlan] and returns its id.
  Future<int> insertMealPlan(MealPlan mealPlan) async {
    final id = await _database.db.insert(
      Tables.mealPlan,
      mealPlan.toRow(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    _changed();
    return id;
  }

  Future<void> updateMealPlan(MealPlan mealPlan) async {
    await _database.db.update(
      Tables.mealPlan,
      mealPlan.toRow(),
      where: 'ID = ?',
      whereArgs: [mealPlan.id],
    );
    _changed();
  }

  /// Deletes the plan; its details go with it through the foreign key.
  Future<void> deleteMealPlan(MealPlan mealPlan) async {
    await _database.db.delete(Tables.mealPlan, where: 'ID = ?', whereArgs: [mealPlan.id]);
    _changed();
  }

  Future<void> insertMealPlanDetail(MealPlanDetail detail) async {
    await _database.db.insert(
      Tables.mealPlanDetail,
      detail.toRow(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    _changed();
  }

  Future<void> deleteDetailsForMealPlan(int mealPlanId) async {
    await _database.db.delete(
      Tables.mealPlanDetail,
      where: 'MealPlanID = ?',
      whereArgs: [mealPlanId],
    );
    _changed();
  }

  Future<List<MealPlanWithDetails>> getMealPlansWithDetails(DateTime from, DateTime to) async {
    final rows = await _database.db.rawQuery(
      '''
      SELECT * FROM MealPlan
      LEFT JOIN MealPlanDetail ON MealPlan.ID = MealPlanDetail.MealPlanID
      WHERE Date BETWEEN ? AND ?''',
      [toIsoDate(from), toIsoDate(to)],
    );
    final meals = <int, MealPlanWithDetails>{};
    for (final row in rows) {
      final meal = meals.putIfAbsent(
        row['ID']! as int,
        () => MealPlanWithDetails(MealPlan.fromRow(row), []),
      );
      if (row['MealPlanID'] != null) meal.details.add(MealPlanDetail.fromRow(row));
    }
    return meals.values.toList();
  }

  LiveQuery<List<MealPlanWithDetails>> watchMealPlansWithDetails(DateTime from, DateTime to) =>
      LiveQuery(
        _database,
        tables: {Tables.mealPlan, Tables.mealPlanDetail},
        initialValue: const [],
        query: () => getMealPlansWithDetails(from, to),
      );

  Future<List<IngredientSummary>> getIngredientTotals(DateTime from, DateTime to) async {
    final rows = await _database.db.rawQuery(
      '''
      SELECT md.IngredientID, SUM(md.Amount) AS TotalAmount
      FROM MealPlanDetail md
      INNER JOIN MealPlan mp ON md.MealPlanID = mp.ID
      WHERE mp.Date BETWEEN ? AND ?
      GROUP BY md.IngredientID''',
      [toIsoDate(from), toIsoDate(to)],
    );
    return [
      for (final row in rows)
        IngredientSummary(
          ingredientId: row['IngredientID']! as int,
          totalAmount: row['TotalAmount']! as int,
        ),
    ];
  }

  void _changed() => _database.notifyChanged({Tables.mealPlan, Tables.mealPlanDetail});
}

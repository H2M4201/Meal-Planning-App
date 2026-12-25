import 'package:sqflite/sqflite.dart';

import '../../data/app_database.dart';
import '../../data/live_query.dart';
import 'ingredient.dart';

class IngredientDao {
  IngredientDao(this._database);

  final AppDatabase _database;

  Future<void> insert(Ingredient ingredient) async {
    await _database.db.insert(
      Tables.ingredients,
      ingredient.toRow(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    _changed();
  }

  Future<void> update(Ingredient ingredient) async {
    await _database.db.update(
      Tables.ingredients,
      ingredient.toRow(),
      where: 'ID = ?',
      whereArgs: [ingredient.id],
    );
    _changed();
  }

  /// Hides the ingredient while keeping it for rows that refer to it.
  Future<void> markAsInactive(int ingredientId) async {
    await _database.db.update(
      Tables.ingredients,
      {'isActive': 0},
      where: 'ID = ?',
      whereArgs: [ingredientId],
    );
    _changed();
  }

  Future<Ingredient?> getIngredientByName(String name) async {
    final rows = await _database.db.query(
      Tables.ingredients,
      where: 'Name = ?',
      whereArgs: [name],
      limit: 1,
    );
    return rows.isEmpty ? null : Ingredient.fromRow(rows.first);
  }

  Future<List<Ingredient>> getActiveIngredients() async {
    final rows = await _database.db.query(
      Tables.ingredients,
      where: 'isActive = 1',
      orderBy: 'Name ASC',
    );
    return rows.map(Ingredient.fromRow).toList();
  }

  LiveQuery<List<Ingredient>> watchActiveIngredients() => LiveQuery(
    _database,
    tables: {Tables.ingredients},
    initialValue: const [],
    query: getActiveIngredients,
  );

  void _changed() => _database.notifyChanged({Tables.ingredients});
}

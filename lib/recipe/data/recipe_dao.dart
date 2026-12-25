import 'package:sqflite/sqflite.dart';

import '../../data/app_database.dart';
import '../../data/live_query.dart';
import 'recipe.dart';
import 'recipe_detail.dart';

class RecipeDao {
  RecipeDao(this._database);

  final AppDatabase _database;

  /// Inserts or replaces [recipe] and returns its id.
  Future<int> insertRecipe(Recipe recipe) async {
    final id = await _database.db.insert(
      Tables.recipe,
      recipe.toRow(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    _database.notifyChanged({Tables.recipe, Tables.recipeDetail});
    return id;
  }

  Future<void> insertRecipeDetail(RecipeDetail detail) async {
    await _database.db.insert(
      Tables.recipeDetail,
      detail.toRow(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    _database.notifyChanged({Tables.recipeDetail});
  }

  Future<void> markAsInactive(int recipeId) async {
    await _database.db.update(
      Tables.recipe,
      {'isActive': 0},
      where: 'ID = ?',
      whereArgs: [recipeId],
    );
    _database.notifyChanged({Tables.recipe});
  }

  Future<void> deleteDetailsForRecipe(int recipeId) async {
    await _database.db.delete(Tables.recipeDetail, where: 'RecipeID = ?', whereArgs: [recipeId]);
    _database.notifyChanged({Tables.recipeDetail});
  }

  Future<List<Recipe>> getAllRecipes() async {
    final rows = await _database.db.query(
      Tables.recipe,
      where: 'isActive = 1',
      orderBy: 'Name ASC',
    );
    return rows.map(Recipe.fromRow).toList();
  }

  LiveQuery<List<Recipe>> watchAllRecipes() =>
      LiveQuery(_database, tables: {Tables.recipe}, initialValue: const [], query: getAllRecipes);

  Future<List<RecipeDetail>> getRecipeDetails(int recipeId) async {
    final rows = await _database.db.query(
      Tables.recipeDetail,
      where: 'RecipeID = ?',
      whereArgs: [recipeId],
    );
    return rows.map(RecipeDetail.fromRow).toList();
  }
}

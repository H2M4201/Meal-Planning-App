import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mealplanning/data/app_database.dart';
import 'package:mealplanning/ingredient_list/data/ingredient_dao.dart';
import 'package:mealplanning/recipe/data/recipe_dao.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Directory dir;
  late String path;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('mealplanning_db');
    path = p.join(dir.path, 'meal_planning_database.db');
  });
  tearDown(() => dir.deleteSync(recursive: true));

  Future<void> createLegacyDatabase(int version, List<String> statements) async {
    final db = await databaseFactoryFfiNoIsolate.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: version,
        onCreate: (db, _) async {
          for (final sql in statements) {
            await db.execute(sql);
          }
        },
      ),
    );
    await db.close();
  }

  const ingredients =
      'CREATE TABLE ingredients (ID INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL, '
      'Name TEXT NOT NULL, Unit TEXT NOT NULL, isActive INTEGER NOT NULL)';

  test('opens a version 6 database written by the Kotlin app with its data', () async {
    await createLegacyDatabase(6, [
      ingredients,
      "INSERT INTO ingredients VALUES (4, 'Rice', 'g', 1)",
    ]);

    final db = await AppDatabase.open(factory: databaseFactoryFfiNoIsolate, path: path);
    addTearDown(db.close);

    final rice = await IngredientDao(db).getIngredientByName('Rice');
    expect(rice!.id, 4);
    expect(rice.unit, 'g');
  });

  test('migrates version 5 keeping recipes and adding their details table', () async {
    await createLegacyDatabase(5, [
      ingredients,
      'CREATE TABLE Recipe (ID INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL, Name TEXT NOT NULL)',
      "INSERT INTO Recipe VALUES (2, 'Pho')",
    ]);

    final db = await AppDatabase.open(factory: databaseFactoryFfiNoIsolate, path: path);
    addTearDown(db.close);
    final dao = RecipeDao(db);

    final recipes = await dao.getAllRecipes();
    expect(recipes.single.name, 'Pho');
    expect(recipes.single.isActive, isTrue);
    expect(await dao.getRecipeDetails(2), isEmpty);
  });

  test('recreates the schema when no migration path exists', () async {
    await createLegacyDatabase(3, [
      'CREATE TABLE ingredients (ID INTEGER PRIMARY KEY)',
      'INSERT INTO ingredients VALUES (1)',
    ]);

    final db = await AppDatabase.open(factory: databaseFactoryFfiNoIsolate, path: path);
    addTearDown(db.close);

    expect(await IngredientDao(db).getActiveIngredients(), isEmpty);
  });
}

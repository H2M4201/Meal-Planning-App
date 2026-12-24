import 'dart:async';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Names of the tables, also used to announce which data changed.
abstract final class Tables {
  static const ingredients = 'ingredients';
  static const stock = 'Stock';
  static const shoppingCart = 'ShoppingCart';
  static const mealPlan = 'MealPlan';
  static const mealPlanDetail = 'MealPlanDetail';
  static const recipe = 'Recipe';
  static const recipeDetail = 'RecipeDetail';

  /// Children first, so they can be dropped in order.
  static const all = [
    recipeDetail,
    mealPlanDetail,
    shoppingCart,
    stock,
    recipe,
    mealPlan,
    ingredients,
  ];
}

/// The app's SQLite database.
///
/// File name, version and schema match the Room database of the original
/// Kotlin app, so installs that upgrade in place keep their data.
class AppDatabase {
  AppDatabase._(this.db);

  static const fileName = 'meal_planning_database.db';
  static const version = 6;

  final Database db;
  final _changes = StreamController<Set<String>>.broadcast();

  /// Emits the names of the tables touched by each write.
  Stream<Set<String>> get changes => _changes.stream;

  static Future<AppDatabase> open({DatabaseFactory? factory, String? path}) async {
    final dbFactory = factory ?? databaseFactory;
    final db = await dbFactory.openDatabase(
      path ?? p.join(await dbFactory.getDatabasesPath(), fileName),
      options: OpenDatabaseOptions(
        version: version,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, _) => _createSchema(db),
        onUpgrade: (db, from, _) => from == 5 ? _migrate5To6(db) : _recreateSchema(db),
        onDowngrade: (db, _, _) => _recreateSchema(db),
      ),
    );
    return AppDatabase._(db);
  }

  void notifyChanged(Set<String> tables) => _changes.add(tables);

  Future<void> close() async {
    await _changes.close();
    await db.close();
  }

  static Future<void> _createSchema(Database db) async {
    await db.execute('''
      CREATE TABLE ingredients (
        ID INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
        Name TEXT NOT NULL,
        Unit TEXT NOT NULL,
        isActive INTEGER NOT NULL
      )''');
    await db.execute('''
      CREATE TABLE Stock (
        IngredientID INTEGER NOT NULL,
        Amount INTEGER NOT NULL,
        PRIMARY KEY(IngredientID),
        FOREIGN KEY(IngredientID) REFERENCES ingredients(ID) ON UPDATE NO ACTION ON DELETE CASCADE
      )''');
    await db.execute('''
      CREATE TABLE ShoppingCart (
        ID INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
        IngredientID INTEGER NOT NULL,
        Amount INTEGER NOT NULL,
        week TEXT NOT NULL,
        isUpdatedToStock INTEGER NOT NULL,
        FOREIGN KEY(IngredientID) REFERENCES ingredients(ID) ON UPDATE NO ACTION ON DELETE CASCADE
      )''');
    await db.execute('''
      CREATE TABLE MealPlan (
        ID INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
        Date TEXT NOT NULL,
        MealType INTEGER NOT NULL,
        Status INTEGER NOT NULL,
        MealName TEXT NOT NULL
      )''');
    await db.execute('''
      CREATE TABLE MealPlanDetail (
        MealPlanID INTEGER NOT NULL,
        IngredientID INTEGER NOT NULL,
        Amount INTEGER NOT NULL,
        IsConsumed INTEGER NOT NULL,
        PRIMARY KEY(MealPlanID, IngredientID),
        FOREIGN KEY(MealPlanID) REFERENCES MealPlan(ID) ON UPDATE NO ACTION ON DELETE CASCADE,
        FOREIGN KEY(IngredientID) REFERENCES ingredients(ID) ON UPDATE NO ACTION ON DELETE CASCADE
      )''');
    await db.execute('''
      CREATE TABLE Recipe (
        ID INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
        Name TEXT NOT NULL,
        isActive INTEGER NOT NULL
      )''');
    await _createRecipeDetail(db);
  }

  static Future<void> _createRecipeDetail(Database db) => db.execute('''
      CREATE TABLE IF NOT EXISTS RecipeDetail (
        RecipeID INTEGER NOT NULL,
        IngredientID INTEGER NOT NULL,
        Amount INTEGER NOT NULL,
        PRIMARY KEY(RecipeID, IngredientID),
        FOREIGN KEY(RecipeID) REFERENCES Recipe(ID) ON UPDATE NO ACTION ON DELETE CASCADE,
        FOREIGN KEY(IngredientID) REFERENCES ingredients(ID) ON UPDATE NO ACTION ON DELETE CASCADE
      )''');

  static Future<void> _migrate5To6(Database db) async {
    await db.execute('ALTER TABLE Recipe ADD COLUMN isActive INTEGER NOT NULL DEFAULT 1');
    await _createRecipeDetail(db);
  }

  /// Versions without a migration path lose their data, as they did with Room's
  /// `fallbackToDestructiveMigration`.
  static Future<void> _recreateSchema(Database db) async {
    for (final table in Tables.all) {
      await db.execute('DROP TABLE IF EXISTS $table');
    }
    await _createSchema(db);
  }
}

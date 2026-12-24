import 'package:flutter_test/flutter_test.dart';
import 'package:mealplanning/data/app_database.dart';
import 'package:mealplanning/ingredient_list/data/ingredient_dao.dart';
import 'package:mealplanning/ingredient_list/view_model/ingredient_list_view_model.dart';
import 'package:mealplanning/recipe/data/recipe.dart';
import 'package:mealplanning/recipe/data/recipe_dao.dart';
import 'package:mealplanning/recipe/data/recipe_detail.dart';
import 'package:mealplanning/recipe/view_model/recipe_view_model.dart';

import '../support/test_database.dart';

void main() {
  late AppDatabase db;
  late IngredientListViewModel ingredients;
  late RecipeViewModel recipes;

  setUp(() async {
    db = await openTestDatabase();
    ingredients = IngredientListViewModel(IngredientDao(db));
    recipes = RecipeViewModel(RecipeDao(db));
  });
  tearDown(() async {
    ingredients.dispose();
    recipes.dispose();
    await db.close();
  });

  Future<int> addIngredient(String name) async {
    await ingredients.addIngredient(name, 'g');
    return (await ingredients.getIngredientByName(name))!.id;
  }

  test('added ingredients are published in name order', () async {
    await addIngredient('Rice');
    await addIngredient('Beef');
    await pumpEventQueue();

    expect(ingredients.masterIngredients.value.map((i) => i.name), ['Beef', 'Rice']);
  });

  test('a deleted ingredient leaves the list but keeps its row', () async {
    await addIngredient('Rice');
    final rice = (await ingredients.getIngredientByName('Rice'))!;
    await ingredients.deleteIngredient(rice);
    await pumpEventQueue();

    expect(ingredients.masterIngredients.value, isEmpty);
    expect((await ingredients.getIngredientByName('Rice'))!.isActive, isFalse);
  });

  test('an updated ingredient is republished', () async {
    await addIngredient('Rice');
    final rice = (await ingredients.getIngredientByName('Rice'))!;
    await ingredients.updateIngredient(rice.copyWith(name: 'Brown rice', unit: 'kg'));
    await pumpEventQueue();

    final updated = ingredients.masterIngredients.value.single;
    expect((updated.id, updated.name, updated.unit), (rice.id, 'Brown rice', 'kg'));
  });

  test('a new recipe is saved with its details linked to the generated id', () async {
    final beef = await addIngredient('Beef');
    await recipes.saveRecipe(const Recipe(name: 'Pho'), [
      RecipeDetail(recipeId: 0, ingredientId: beef, amount: 200),
    ]);
    await pumpEventQueue();

    final pho = recipes.allRecipes.value.single;
    final detail = (await recipes.getRecipeDetails(pho.id)).single;
    expect((pho.name, detail.ingredientId, detail.amount), ('Pho', beef, 200));
  });

  test('saving an existing recipe replaces its details', () async {
    final beef = await addIngredient('Beef');
    final rice = await addIngredient('Rice');
    await recipes.saveRecipe(const Recipe(name: 'Pho'), [
      RecipeDetail(recipeId: 0, ingredientId: beef, amount: 200),
    ]);
    await pumpEventQueue();
    final pho = recipes.allRecipes.value.single;

    await recipes.saveRecipe(pho.copyWith(name: 'Rice bowl'), [
      RecipeDetail(recipeId: pho.id, ingredientId: rice, amount: 80),
    ]);
    await pumpEventQueue();

    final saved = recipes.allRecipes.value.single;
    expect((saved.id, saved.name), (pho.id, 'Rice bowl'));
    expect((await recipes.getRecipeDetails(pho.id)).single.ingredientId, rice);
  });

  test('a deleted recipe leaves the list', () async {
    await recipes.saveRecipe(const Recipe(name: 'Pho'), []);
    await pumpEventQueue();
    await recipes.deleteRecipe(recipes.allRecipes.value.single);
    await pumpEventQueue();

    expect(recipes.allRecipes.value, isEmpty);
  });
}

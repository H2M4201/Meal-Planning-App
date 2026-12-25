import '../../data/live_query.dart';
import '../data/recipe.dart';
import '../data/recipe_dao.dart';
import '../data/recipe_detail.dart';

class RecipeViewModel {
  RecipeViewModel(this._recipeDao) : allRecipes = _recipeDao.watchAllRecipes();

  final RecipeDao _recipeDao;

  final LiveQuery<List<Recipe>> allRecipes;

  Future<List<RecipeDetail>> getRecipeDetails(int recipeId) =>
      _recipeDao.getRecipeDetails(recipeId);

  /// Saves [recipe] with exactly the given [details].
  Future<void> saveRecipe(Recipe recipe, List<RecipeDetail> details) async {
    final recipeId = await _recipeDao.insertRecipe(recipe);
    await _recipeDao.deleteDetailsForRecipe(recipeId);
    for (final detail in details) {
      await _recipeDao.insertRecipeDetail(detail.copyWith(recipeId: recipeId));
    }
  }

  Future<void> deleteRecipe(Recipe recipe) => _recipeDao.markAsInactive(recipe.id);

  void dispose() => allRecipes.dispose();
}

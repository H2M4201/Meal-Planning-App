import '../../data/live_query.dart';
import '../data/ingredient.dart';
import '../data/ingredient_dao.dart';

class IngredientListViewModel {
  IngredientListViewModel(this._ingredientDao)
    : masterIngredients = _ingredientDao.watchActiveIngredients();

  final IngredientDao _ingredientDao;

  final LiveQuery<List<Ingredient>> masterIngredients;

  Future<void> addIngredient(String name, String unit) =>
      _ingredientDao.insert(Ingredient(name: name, unit: unit));

  Future<void> deleteIngredient(Ingredient ingredient) =>
      _ingredientDao.markAsInactive(ingredient.id);

  Future<void> updateIngredient(Ingredient ingredient) => _ingredientDao.update(ingredient);

  Future<Ingredient?> getIngredientByName(String name) => _ingredientDao.getIngredientByName(name);

  /// The active ingredient called [name], ignoring case.
  Ingredient? findByName(String name) => masterIngredients.value
      .where((ingredient) => ingredient.name.toLowerCase() == name.toLowerCase())
      .firstOrNull;

  void dispose() => masterIngredients.dispose();
}

import '../../data/live_query.dart';
import '../../weekly_meal_plan/data/meal_plan_detail.dart';
import '../data/shopping_cart.dart';
import '../data/shopping_cart_dao.dart';

class ShoppingListViewModel {
  ShoppingListViewModel(this._shoppingCartDao);

  final ShoppingCartDao _shoppingCartDao;

  /// The live cart of one week; the caller disposes it.
  LiveQuery<List<ShoppingCart>> watchCartForWeek(DateTime week) =>
      _shoppingCartDao.watchCartForWeek(week);

  Future<void> removeShoppingCartItem(ShoppingCart item) => _shoppingCartDao.delete(item);

  Future<void> updateShoppingCartItem(ShoppingCart item) => _shoppingCartDao.insert(item);

  /// Makes the cart of the week match what its meal plan needs.
  Future<void> updateShoppingListFromMealPlan(
    List<IngredientSummary> ingredientSummaries,
    DateTime weekStartDate,
  ) async {
    final requiredTotals = {
      for (final summary in ingredientSummaries) summary.ingredientId: summary.totalAmount,
    };
    final currentItems = {
      for (final item in await _shoppingCartDao.getCartForWeek(weekStartDate))
        item.ingredientId: item,
    };

    for (final MapEntry(key: ingredientId, value: required) in requiredTotals.entries) {
      final existing = currentItems[ingredientId];
      if (existing != null) {
        // Items already added to stock were bought, so their amount is final.
        if (existing.amount != required && !existing.isUpdatedToStock) {
          await _shoppingCartDao.insert(existing.copyWith(amount: required));
        }
      } else if (required > 0) {
        await _shoppingCartDao.insert(
          ShoppingCart(ingredientId: ingredientId, amount: required, week: weekStartDate),
        );
      }
    }

    for (final item in currentItems.values) {
      if (!requiredTotals.containsKey(item.ingredientId)) {
        await _shoppingCartDao.delete(item);
      }
    }
  }
}

import 'dart:math';

import '../../data/live_query.dart';
import '../../shopping_list/data/shopping_cart.dart';
import '../../weekly_meal_plan/data/meal_plan_detail.dart';
import '../data/stock.dart';
import '../data/stock_dao.dart';

class StockViewModel {
  StockViewModel(this._stockDao) : availableStockItems = _stockDao.watchAvailableStock();

  final StockDao _stockDao;

  final LiveQuery<List<Stock>> availableStockItems;

  Future<void> addNewStock(int ingredientId) =>
      _stockDao.insert(Stock(ingredientId: ingredientId, amount: 0));

  Future<void> removeStockItem(Stock stock) => _stockDao.delete(stock);

  Future<void> updateStockItem(Stock stock) => _stockDao.insert(stock);

  Future<void> clearStock() => _stockDao.clearAllStock();

  /// Adds the bought [cartItems] on top of what is already in stock.
  Future<void> updateStockFromShoppingList(List<ShoppingCart> cartItems) async {
    for (final item in cartItems) {
      final existing = await _stockDao.getStockById(item.ingredientId);
      await _stockDao.insert(
        Stock(ingredientId: item.ingredientId, amount: (existing?.amount ?? 0) + item.amount),
      );
    }
  }

  /// Takes the used [ingredients] out of stock, never going below zero.
  Future<void> consumeIngredients(List<MealPlanDetail> ingredients) async {
    for (final detail in ingredients) {
      final existing = await _stockDao.getStockById(detail.ingredientId);
      if (existing != null) {
        await _stockDao.insert(existing.copyWith(amount: max(0, existing.amount - detail.amount)));
      }
    }
  }

  void dispose() => availableStockItems.dispose();
}

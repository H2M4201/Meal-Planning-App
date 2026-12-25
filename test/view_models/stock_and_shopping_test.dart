import 'package:flutter_test/flutter_test.dart';
import 'package:mealplanning/data/app_database.dart';
import 'package:mealplanning/ingredient_list/data/ingredient.dart';
import 'package:mealplanning/ingredient_list/data/ingredient_dao.dart';
import 'package:mealplanning/shopping_list/data/shopping_cart.dart';
import 'package:mealplanning/shopping_list/data/shopping_cart_dao.dart';
import 'package:mealplanning/shopping_list/view_model/shopping_list_view_model.dart';
import 'package:mealplanning/stock/data/stock.dart';
import 'package:mealplanning/stock/data/stock_dao.dart';
import 'package:mealplanning/stock/view_model/stock_view_model.dart';
import 'package:mealplanning/weekly_meal_plan/data/meal_plan_detail.dart';

import '../support/test_database.dart';

void main() {
  final week = DateTime(2026, 3, 7);
  late AppDatabase db;
  late StockDao stockDao;
  late StockViewModel stock;
  late ShoppingCartDao cartDao;
  late ShoppingListViewModel shopping;

  setUp(() async {
    db = await openTestDatabase();
    final ingredientDao = IngredientDao(db);
    for (final name in ['Beef', 'Rice', 'Onion']) {
      await ingredientDao.insert(Ingredient(name: name, unit: 'g'));
    }
    stockDao = StockDao(db);
    stock = StockViewModel(stockDao);
    cartDao = ShoppingCartDao(db);
    shopping = ShoppingListViewModel(cartDao);
  });
  tearDown(() async {
    stock.dispose();
    await db.close();
  });

  Future<Map<int, int>> cart([DateTime? of]) async => {
    for (final item in await cartDao.getCartForWeek(of ?? week)) item.ingredientId: item.amount,
  };

  group('stock', () {
    test('only stock above zero is available', () async {
      await stock.addNewStock(1);
      await stock.updateStockItem(const Stock(ingredientId: 2, amount: 5));
      await pumpEventQueue();

      expect(stock.availableStockItems.value.map((s) => s.ingredientId), [2]);
    });

    test('bought items add to existing stock and create missing stock', () async {
      await stock.updateStockItem(const Stock(ingredientId: 1, amount: 100));
      await stock.updateStockFromShoppingList([
        ShoppingCart(ingredientId: 1, amount: 50, week: week),
        ShoppingCart(ingredientId: 2, amount: 30, week: week),
      ]);

      expect((await stockDao.getStockById(1))!.amount, 150);
      expect((await stockDao.getStockById(2))!.amount, 30);
    });

    test('consuming never goes below zero and ignores unstocked ingredients', () async {
      await stock.updateStockItem(const Stock(ingredientId: 1, amount: 100));
      await stock.updateStockItem(const Stock(ingredientId: 2, amount: 10));
      await stock.consumeIngredients(const [
        MealPlanDetail(mealPlanId: 1, ingredientId: 1, amount: 40),
        MealPlanDetail(mealPlanId: 1, ingredientId: 2, amount: 40),
        MealPlanDetail(mealPlanId: 1, ingredientId: 3, amount: 40),
      ]);

      expect((await stockDao.getStockById(1))!.amount, 60);
      expect((await stockDao.getStockById(2))!.amount, 0);
      expect(await stockDao.getStockById(3), isNull);
    });

    test('clearing zeroes every row', () async {
      await stock.updateStockItem(const Stock(ingredientId: 1, amount: 100));
      await stock.clearStock();
      await pumpEventQueue();

      expect((await stockDao.getStockById(1))!.amount, 0);
      expect(stock.availableStockItems.value, isEmpty);
    });

    test('removing deletes the row', () async {
      const item = Stock(ingredientId: 1, amount: 100);
      await stock.updateStockItem(item);
      await stock.removeStockItem(item);

      expect(await stockDao.getStockById(1), isNull);
    });
  });

  group('shopping list from meal plan', () {
    test('inserts required items for that week only', () async {
      await shopping.updateShoppingListFromMealPlan(const [
        IngredientSummary(ingredientId: 1, totalAmount: 200),
        IngredientSummary(ingredientId: 2, totalAmount: 0),
      ], week);

      expect(await cart(), {1: 200});
      expect(await cart(DateTime(2026, 3, 14)), isEmpty);
    });

    test('updates changed amounts and removes items no longer planned', () async {
      await cartDao.insert(ShoppingCart(ingredientId: 1, amount: 100, week: week));
      await cartDao.insert(ShoppingCart(ingredientId: 3, amount: 9, week: week));
      await shopping.updateShoppingListFromMealPlan(const [
        IngredientSummary(ingredientId: 1, totalAmount: 250),
      ], week);

      expect(await cart(), {1: 250});
    });

    test('leaves the amount of items already pushed to stock', () async {
      await cartDao.insert(
        ShoppingCart(ingredientId: 1, amount: 100, week: week, isUpdatedToStock: true),
      );
      await shopping.updateShoppingListFromMealPlan(const [
        IngredientSummary(ingredientId: 1, totalAmount: 250),
      ], week);

      final item = (await cartDao.getCartForWeek(week)).single;
      expect((item.amount, item.isUpdatedToStock), (100, true));
    });
  });

  test('a watched week follows edits and removals', () async {
    final watched = shopping.watchCartForWeek(week);
    addTearDown(watched.dispose);
    await cartDao.insert(ShoppingCart(ingredientId: 1, amount: 100, week: week));
    await pumpEventQueue();
    final item = watched.value.single;

    await shopping.updateShoppingCartItem(item.copyWith(amount: 7));
    await pumpEventQueue();
    expect((watched.value.single.id, watched.value.single.amount), (item.id, 7));

    await shopping.removeShoppingCartItem(item);
    await pumpEventQueue();
    expect(watched.value, isEmpty);
  });
}

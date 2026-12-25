import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplanning/app.dart';
import 'package:mealplanning/data/app_database.dart';
import 'package:mealplanning/data/local_date.dart';
import 'package:mealplanning/ingredient_list/data/ingredient.dart';
import 'package:mealplanning/ingredient_list/data/ingredient_dao.dart';
import 'package:mealplanning/recipe/data/recipe.dart';
import 'package:mealplanning/recipe/data/recipe_dao.dart';
import 'package:mealplanning/recipe/data/recipe_detail.dart';
import 'package:mealplanning/shopping_list/data/shopping_cart.dart';
import 'package:mealplanning/shopping_list/data/shopping_cart_dao.dart';
import 'package:mealplanning/stock/data/stock.dart';
import 'package:mealplanning/stock/data/stock_dao.dart';
import 'package:mealplanning/weekly_meal_plan/data/meal_plan.dart';
import 'package:mealplanning/weekly_meal_plan/data/meal_plan_dao.dart';
import 'package:mealplanning/weekly_meal_plan/data/meal_plan_detail.dart';

import '../support/test_database.dart';

void main() {
  final week = startOfWeek(DateTime.now());
  late AppDatabase db;

  /// Starts the app on a small phone, with Beef (1) and Rice (2) known.
  Future<void> startApp(WidgetTester tester, {Future<void> Function()? seed}) async {
    tester.view
      ..physicalSize = const Size(360, 740)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    db = await openTestDatabase();
    addTearDown(db.close);
    await IngredientDao(db).insert(const Ingredient(name: 'Beef', unit: 'g'));
    await IngredientDao(db).insert(const Ingredient(name: 'Rice', unit: 'kg'));
    await seed?.call();
    await tester.pumpWidget(MealPlanningApp(database: db));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> enter(WidgetTester tester, String label, String text) async {
    await tester.enterText(find.widgetWithText(TextField, label), text);
    await tester.pumpAndSettle();
  }

  Future<List<MealPlanWithDetails>> meals() =>
      MealPlanDao(db).getMealPlansWithDetails(week, addDays(week, 6));

  Future<int> seedMeal({String name = 'Pho', int amount = 200}) async {
    final dao = MealPlanDao(db);
    final id = await dao.insertMealPlan(
      MealPlan(date: week, mealType: 0, status: MealPlan.cook, mealName: name),
    );
    await dao.insertMealPlanDetail(MealPlanDetail(mealPlanId: id, ingredientId: 1, amount: amount));
    return id;
  }

  /// The grid cell of the first day of the week.
  Finder cell(int mealType) => find.byKey(ValueKey((week, mealType)));

  testWidgets('the landing page leads to every screen and back', (tester) async {
    await startApp(tester);
    for (final (button, title) in [
      ('Weekly Meal Plan', 'Weekly Meal Plan'),
      ('Stock', 'Stock'),
      ('Shopping List', 'Shopping List'),
      ('Ingredient List', 'Ingredient List'),
      ('Recipe', 'Recipes'),
    ]) {
      await tap(tester, find.text(button));
      expect(find.widgetWithText(AppBar, title), findsOneWidget);
      await tap(tester, find.byTooltip('Back'));
      expect(find.byType(AppBar), findsNothing);
    }
  });

  group('ingredients', () {
    testWidgets('adding one lists it and starts its stock at zero', (tester) async {
      await startApp(tester);
      await tap(tester, find.text('Ingredient List'));
      await tap(tester, find.byTooltip('Add Ingredient'));
      expect(find.text('Enter amount'), findsNothing);
      await enter(tester, 'Enter Item name', 'Onion');
      await enter(tester, 'Enter unit', 'pcs');
      await tap(tester, find.text('Save'));

      expect(find.text('Onion'), findsOneWidget);
      expect(find.text('pcs'), findsOneWidget);
      expect((await StockDao(db).getStockById(3))!.amount, 0);
    });

    testWidgets('a blank name is not saved', (tester) async {
      await startApp(tester);
      await tap(tester, find.text('Ingredient List'));
      await tap(tester, find.byTooltip('Add Ingredient'));
      await tap(tester, find.text('Save'));

      expect(find.text('Enter Item name'), findsOneWidget);
    });

    testWidgets('can be edited and deleted', (tester) async {
      await startApp(tester);
      await tap(tester, find.text('Ingredient List'));
      await tap(tester, find.byTooltip('Edit').first);
      await enter(tester, 'Enter Item name', 'Veal');
      await tap(tester, find.text('Save'));
      expect(find.text('Veal'), findsOneWidget);
      expect(find.text('Beef'), findsNothing);

      await tap(tester, find.byTooltip('Delete').last);
      expect(find.text('Veal'), findsNothing);
    });
  });

  group('recipes', () {
    testWidgets('a new recipe is built from saved ingredients', (tester) async {
      await startApp(tester);
      await tap(tester, find.text('Recipe'));
      await tap(tester, find.byTooltip('Add Recipe'));
      await enter(tester, 'Enter Recipe Name', 'Pho');
      await tap(tester, find.text('Add more ingredient'));
      await tap(tester, find.widgetWithText(TextField, 'Search saved ingredient'));
      await tap(tester, find.text('Beef'));
      expect(find.text('Selected: Beef'), findsOneWidget);
      await enter(tester, 'Enter amount', '200');
      await tap(tester, find.text('Save').last);
      expect(find.text('200g'), findsOneWidget);
      await tap(tester, find.text('Save'));

      expect(find.text('Pho'), findsOneWidget);
      expect((await RecipeDao(db).getRecipeDetails(1)).single.amount, 200);
    });

    testWidgets('a name is required', (tester) async {
      await startApp(tester);
      await tap(tester, find.text('Recipe'));
      await tap(tester, find.byTooltip('Add Recipe'));
      await tap(tester, find.text('Save'));

      expect(find.text('Recipe Name cannot be empty'), findsOneWidget);
    });

    testWidgets('editing loads the saved ingredients and keeps changes', (tester) async {
      await startApp(
        tester,
        seed: () async {
          final dao = RecipeDao(db);
          final id = await dao.insertRecipe(const Recipe(name: 'Pho'));
          await dao.insertRecipeDetail(RecipeDetail(recipeId: id, ingredientId: 1, amount: 200));
          await dao.insertRecipeDetail(RecipeDetail(recipeId: id, ingredientId: 2, amount: 3));
        },
      );
      await tap(tester, find.text('Recipe'));
      await tap(tester, find.byTooltip('Edit'));
      await tap(tester, find.byTooltip('Edit Item').first);
      await enter(tester, 'Enter amount', '150');
      await tap(tester, find.text('Save').last);
      expect(find.text('150g'), findsOneWidget);
      await tap(tester, find.byTooltip('Delete Item').last);
      await tap(tester, find.text('Save'));

      final detail = (await RecipeDao(db).getRecipeDetails(1)).single;
      expect((detail.ingredientId, detail.amount), (1, 150));
    });
  });

  group('stock', () {
    Future<void> seedStock() => StockDao(db).insert(const Stock(ingredientId: 1, amount: 100));

    testWidgets('amounts can be edited', (tester) async {
      await startApp(tester, seed: seedStock);
      await tap(tester, find.text('Stock'));
      expect(find.text('100 g'), findsOneWidget);
      await tap(tester, find.byTooltip('Edit Item'));
      await enter(tester, 'Enter amount', '75');
      await enter(tester, 'Enter amount', '75x');
      await tap(tester, find.text('Save'));

      expect(find.text('75 g'), findsOneWidget);
    });

    testWidgets('can be cleared', (tester) async {
      await startApp(tester, seed: seedStock);
      await tap(tester, find.text('Stock'));
      await tap(tester, find.text('Clear All Stock'));

      expect(find.text('Beef'), findsNothing);
      expect((await StockDao(db).getStockById(1))!.amount, 0);
    });
  });

  group('shopping list', () {
    Future<void> seedCart() =>
        ShoppingCartDao(db).insert(ShoppingCart(ingredientId: 1, amount: 30, week: week));

    testWidgets('shows one week at a time', (tester) async {
      await startApp(tester, seed: seedCart);
      await tap(tester, find.text('Shopping List'));
      expect(find.text('Beef'), findsOneWidget);
      await tap(tester, find.byTooltip('Next Week'));
      expect(find.text('Beef'), findsNothing);
      expect(find.text('No items for this week.'), findsOneWidget);
      await tap(tester, find.byTooltip('Last Week'));
      expect(find.text('Beef'), findsOneWidget);
    });

    testWidgets('items are added to stock only once', (tester) async {
      await startApp(tester, seed: seedCart);
      await tap(tester, find.text('Shopping List'));
      await tap(tester, find.text('Add Items to Stock'));

      expect((await StockDao(db).getStockById(1))!.amount, 30);
      final button = find.widgetWithText(FilledButton, 'All Items in Stock');
      expect(tester.widget<FilledButton>(button).enabled, isFalse);
    });

    testWidgets('items can be edited and removed', (tester) async {
      await startApp(tester, seed: seedCart);
      await tap(tester, find.text('Shopping List'));
      await tap(tester, find.byTooltip('Edit Item'));
      await enter(tester, 'Enter amount', '45');
      await tap(tester, find.text('Save'));
      expect(find.text('45'), findsOneWidget);
      await tap(tester, find.byTooltip('Delete Item'));
      expect(find.text('No items for this week.'), findsOneWidget);
    });
  });

  group('weekly meal plan', () {
    testWidgets('a cooked meal is planned from a saved recipe', (tester) async {
      await startApp(
        tester,
        seed: () async {
          final id = await RecipeDao(db).insertRecipe(const Recipe(name: 'Pho'));
          await RecipeDao(db)
              .insertRecipeDetail(RecipeDetail(recipeId: id, ingredientId: 1, amount: 200));
        },
      );
      await tap(tester, find.text('Weekly Meal Plan'));
      await tap(tester, cell(1));
      await tap(tester, find.text('Cook'));
      for (var i = 0; i < 2; i++) {
        await tap(tester, find.widgetWithText(TextField, 'Search saved recipe'));
        await tap(tester, find.text('Pho').last);
      }
      // Choosing the recipe twice merges its ingredients.
      expect(find.text('400g'), findsOneWidget);
      await tap(tester, find.text('Save').last);

      expect(find.descendant(of: cell(1), matching: find.byIcon(Icons.check)), findsOneWidget);
      final meal = (await meals()).single;
      expect((meal.mealPlan.mealName, meal.details.single.amount), ('Pho', 400));
    });

    testWidgets('a dish name is required', (tester) async {
      await startApp(tester);
      await tap(tester, find.text('Weekly Meal Plan'));
      await tap(tester, cell(0));
      await tap(tester, find.text('Cook'));
      await tap(tester, find.text('Save').last);

      expect(find.text('Dish Name cannot be empty'), findsOneWidget);
    });

    testWidgets('eating out marks the cell', (tester) async {
      await startApp(tester);
      await tap(tester, find.text('Weekly Meal Plan'));
      await tap(tester, cell(0));
      await tap(tester, find.text('Eat Out'));

      expect(find.descendant(of: cell(0), matching: find.text('X')), findsOneWidget);
    });

    testWidgets('a cooked meal can switch to eating out', (tester) async {
      await startApp(tester, seed: seedMeal);
      await tap(tester, find.text('Weekly Meal Plan'));
      await tap(tester, cell(0));
      await tap(tester, find.text('Eat Out'));

      final meal = (await meals()).single;
      expect((meal.mealPlan.isEatOut, meal.details.length), (true, 0));
    });

    testWidgets('a cooked meal can be removed', (tester) async {
      await startApp(tester, seed: seedMeal);
      await tap(tester, find.text('Weekly Meal Plan'));
      await tap(tester, cell(0));
      await tap(tester, find.text('Remove'));

      expect(await meals(), isEmpty);
      expect(find.byIcon(Icons.check), findsNothing);
    });

    testWidgets('a meal can be consumed entirely', (tester) async {
      await startApp(
        tester,
        seed: () async {
          await seedMeal();
          await StockDao(db).insert(const Stock(ingredientId: 1, amount: 500));
        },
      );
      await tap(tester, find.text('Weekly Meal Plan'));
      await tap(tester, cell(0));
      await tap(tester, find.text('Consume'));
      await tap(tester, find.text('Consume All'));

      expect((await StockDao(db).getStockById(1))!.amount, 300);
    });

    testWidgets('a meal can be consumed partly without changing the plan', (tester) async {
      await startApp(
        tester,
        seed: () async {
          await seedMeal();
          await StockDao(db).insert(const Stock(ingredientId: 1, amount: 500));
        },
      );
      await tap(tester, find.text('Weekly Meal Plan'));
      await tap(tester, cell(0));
      await tap(tester, find.text('Consume'));
      await tap(tester, find.text('Partly Consume'));
      await tap(tester, find.byTooltip('Edit Amount'));
      await enter(tester, 'Enter amount', '50');
      await tap(tester, find.text('Save').last);
      await tap(tester, find.text('Confirm'));

      expect((await StockDao(db).getStockById(1))!.amount, 450);
      expect(find.text('200g'), findsOneWidget);
    });

    testWidgets('the shopping list is filled from the plan', (tester) async {
      await startApp(tester, seed: seedMeal);
      await tap(tester, find.text('Weekly Meal Plan'));
      await tap(tester, find.text('Update Shopping List'));

      expect((await ShoppingCartDao(db).getCartForWeek(week)).single.amount, 200);
    });

    testWidgets('dishes to cook are summarised', (tester) async {
      await startApp(tester, seed: seedMeal);
      await tap(tester, find.text('Weekly Meal Plan'));
      await tap(tester, find.text('Show Dishes to Cook'));

      expect(find.text('- Breakfast: '), findsOneWidget);
      expect(find.text('Pho'), findsOneWidget);
    });

    testWidgets('other weeks are planned separately', (tester) async {
      await startApp(tester, seed: seedMeal);
      await tap(tester, find.text('Weekly Meal Plan'));
      expect(find.byIcon(Icons.check), findsOneWidget);
      await tap(tester, find.byTooltip('Next Week'));
      expect(find.byIcon(Icons.check), findsNothing);
    });
  });

  testWidgets('system back closes a dialog before leaving the screen', (tester) async {
    await startApp(tester);
    await tap(tester, find.text('Ingredient List'));
    await tap(tester, find.byTooltip('Add Ingredient'));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Enter Item name'), findsNothing);
    expect(find.widgetWithText(AppBar, 'Ingredient List'), findsOneWidget);
  });

  test('the logo is bundled', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    expect((await rootBundle.load('assets/images/app_logo.jpg')).lengthInBytes, isPositive);
  });
}

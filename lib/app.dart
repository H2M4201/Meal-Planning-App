import 'package:dynamic_color/dynamic_color.dart';
import 'package:material_ui/material_ui.dart';

import 'data/app_database.dart';
import 'ingredient_list/data/ingredient_dao.dart';
import 'ingredient_list/ingredient_list_screen.dart';
import 'ingredient_list/view_model/ingredient_list_view_model.dart';
import 'landing_page/landing_page.dart';
import 'recipe/data/recipe_dao.dart';
import 'recipe/recipe_screen.dart';
import 'recipe/view_model/recipe_view_model.dart';
import 'shared/theme/app_theme.dart';
import 'shopping_list/data/shopping_cart_dao.dart';
import 'shopping_list/shopping_list_screen.dart';
import 'shopping_list/view_model/shopping_list_view_model.dart';
import 'stock/data/stock_dao.dart';
import 'stock/stock_screen.dart';
import 'stock/view_model/stock_view_model.dart';
import 'weekly_meal_plan/data/meal_plan_dao.dart';
import 'weekly_meal_plan/view_model/meal_plan_view_model.dart';
import 'weekly_meal_plan/weekly_meal_plan_screen.dart';

abstract final class Routes {
  static const landing = '/';
  static const weeklyPlan = '/weeklyPlan';
  static const stock = '/stock';
  static const shoppingList = '/shoppingList';
  static const ingredientList = '/ingredientList';
  static const recipe = '/recipe';
}

class MealPlanningApp extends StatefulWidget {
  const MealPlanningApp({super.key, required this.database});

  final AppDatabase database;

  @override
  State<MealPlanningApp> createState() => _MealPlanningAppState();
}

class _MealPlanningAppState extends State<MealPlanningApp> {
  late final _ingredientListVm = IngredientListViewModel(IngredientDao(widget.database));
  late final _stockVm = StockViewModel(StockDao(widget.database));
  late final _shoppingListVm = ShoppingListViewModel(ShoppingCartDao(widget.database));
  late final _mealPlanVm = MealPlanViewModel(MealPlanDao(widget.database));
  late final _recipeVm = RecipeViewModel(RecipeDao(widget.database));

  @override
  void dispose() {
    _ingredientListVm.dispose();
    _stockVm.dispose();
    _recipeVm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DynamicColorBuilder(
      builder: (lightDynamic, darkDynamic) => MaterialApp(
        title: 'MealPlanning',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(Brightness.light, lightDynamic),
        darkTheme: buildAppTheme(Brightness.dark, darkDynamic),
        routes: {
          Routes.landing: (_) => const LandingPage(),
          Routes.weeklyPlan: (_) => WeeklyMealPlanScreen(
            vm: _mealPlanVm,
            shoppingListVm: _shoppingListVm,
            ingredientListVm: _ingredientListVm,
            recipeVm: _recipeVm,
            stockVm: _stockVm,
          ),
          Routes.stock: (_) => StockScreen(vm: _stockVm, ingredientListVm: _ingredientListVm),
          Routes.shoppingList: (_) => ShoppingListScreen(
            shoppingListVm: _shoppingListVm,
            stockVm: _stockVm,
            ingredientListVm: _ingredientListVm,
          ),
          Routes.ingredientList: (_) =>
              IngredientListScreen(ingredientVm: _ingredientListVm, stockVm: _stockVm),
          Routes.recipe: (_) =>
              RecipeScreen(recipeVm: _recipeVm, ingredientListVm: _ingredientListVm),
        },
      ),
    );
  }
}

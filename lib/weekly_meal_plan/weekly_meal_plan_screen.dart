import 'package:material_ui/material_ui.dart';

import '../data/local_date.dart';
import '../ingredient_list/view_model/ingredient_list_view_model.dart';
import '../recipe/view_model/recipe_view_model.dart';
import '../shared/components/app_top_bar.dart';
import '../shared/components/live_query_builder.dart';
import '../shared/theme/app_theme.dart';
import '../shopping_list/view_model/shopping_list_view_model.dart';
import '../stock/view_model/stock_view_model.dart';
import 'components/cook_dialog.dart';
import 'components/dish_summary_dialog.dart';
import 'components/meal_choice_dialog.dart';
import 'components/meal_plan_grid.dart';
import 'data/meal_plan_detail.dart';
import 'data/ui_meal.dart';
import 'view_model/meal_plan_view_model.dart';

class WeeklyMealPlanScreen extends StatefulWidget {
  const WeeklyMealPlanScreen({
    super.key,
    required this.vm,
    required this.shoppingListVm,
    required this.ingredientListVm,
    required this.recipeVm,
    required this.stockVm,
  });

  final MealPlanViewModel vm;
  final ShoppingListViewModel shoppingListVm;
  final IngredientListViewModel ingredientListVm;
  final RecipeViewModel recipeVm;
  final StockViewModel stockVm;

  @override
  State<WeeklyMealPlanScreen> createState() => _WeeklyMealPlanScreenState();
}

class _WeeklyMealPlanScreenState extends State<WeeklyMealPlanScreen> {
  DateTime _week = startOfWeek(DateTime.now());

  void _moveWeek(int weeks) => setState(() => _week = addDays(_week, 7 * weeks));

  Future<void> _updateShoppingList() async {
    final week = _week;
    final totals = await widget.vm.getTotalIngredientsByWeek(week);
    if (totals.isEmpty) return;
    await widget.shoppingListVm.updateShoppingListFromMealPlan(totals, week);
  }

  /// Cooked meals open directly; for others, first asks whether to cook.
  Future<void> _openMeal(UiMeal meal) async {
    if (meal.mealPlan == null || meal.mealPlan!.isEatOut) {
      final choice = await showDialog<MealChoice>(
        context: context,
        builder: (_) => MealChoiceDialog(meal: meal),
      );
      switch (choice) {
        case null:
          return;
        case MealChoice.eatOut:
          return _setEatOut(meal);
        case MealChoice.cook:
      }
    }
    if (!mounted) return;
    final result = await showDialog<CookResult>(
      context: context,
      builder: (_) => CookDialog(
        meal: meal,
        ingredientListVm: widget.ingredientListVm,
        recipeVm: widget.recipeVm,
        stockVm: widget.stockVm,
      ),
    );
    switch (result) {
      case null:
        return;
      case SaveMeal(:final mealPlan, :final details):
        await widget.vm.saveMealPlan(mealPlan, details, isNew: meal.mealPlan == null);
      case RemoveMeal():
        if (meal.mealPlan != null) await widget.vm.removeMealPlan(meal.mealPlan!);
      case SwitchToEatOut():
        await _setEatOut(meal);
    }
  }

  Future<void> _setEatOut(UiMeal meal) =>
      widget.vm.setEatOut(meal.date, meal.mealType, replacing: meal.mealPlan);

  void _showDishes(List<MealPlanWithDetails> meals) => showDialog<void>(
    context: context,
    builder: (_) => DishSummaryDialog(dishes: widget.vm.dishesToCook(meals)),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppTopBar(title: 'Weekly Meal Plan'),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              _TopControls(
                onLastWeek: () => _moveWeek(-1),
                onNextWeek: () => _moveWeek(1),
                onUpdateShoppingList: _updateShoppingList,
              ),
              Expanded(
                child: LiveQueryBuilder(
                  key: ValueKey(_week),
                  create: () => widget.vm.watchWeek(_week),
                  builder: (context, meals) => _buildWeek(meals),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWeek(List<MealPlanWithDetails> meals) {
    // Changes are saved right away, so both buttons only leave the screen.
    void leave() => Navigator.pop(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          child: SingleChildScrollView(
            child: MealPlanGrid(startOfWeek: _week, meals: meals, onCellTap: _openMeal),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: FilledButton(
            onPressed: () => _showDishes(meals),
            child: const Text('Show Dishes to Cook'),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              FilledButton(onPressed: leave, child: const Text('Save')),
              FilledButton(onPressed: leave, child: const Text('Cancel')),
            ],
          ),
        ),
      ],
    );
  }
}

class _TopControls extends StatelessWidget {
  const _TopControls({
    required this.onLastWeek,
    required this.onNextWeek,
    required this.onUpdateShoppingList,
  });

  final VoidCallback onLastWeek;
  final VoidCallback onNextWeek;
  final VoidCallback onUpdateShoppingList;

  @override
  Widget build(BuildContext context) {
    const labelStyle = TextStyle(color: Colors.white, fontSize: 14);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Row(
              children: [
                _arrow(Icons.arrow_back, 'Last Week', onLastWeek),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text('Last\nWeek', textAlign: TextAlign.center, style: labelStyle),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text('Next\nWeek', textAlign: TextAlign.center, style: labelStyle),
                ),
                _arrow(Icons.arrow_forward, 'Next Week', onNextWeek),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: FilledButton(
              onPressed: onUpdateShoppingList,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.updateShoppingList,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                textStyle: Theme.of(context).textTheme.labelMedium,
              ),
              child: const Text('Update Shopping List', textAlign: TextAlign.center),
            ),
          ),
        ],
      ),
    );
  }

  Widget _arrow(IconData icon, String tooltip, VoidCallback onPressed) => IconButton(
    onPressed: onPressed,
    tooltip: tooltip,
    color: Colors.white,
    padding: EdgeInsets.zero,
    constraints: BoxConstraints.tight(const Size.square(32)),
    style: IconButton.styleFrom(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
    icon: Icon(icon),
  );
}

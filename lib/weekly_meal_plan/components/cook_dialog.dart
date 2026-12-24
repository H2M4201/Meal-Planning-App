import 'package:material_ui/material_ui.dart';

import '../../ingredient_list/data/ingredient.dart';
import '../../ingredient_list/view_model/ingredient_list_view_model.dart';
import '../../recipe/data/recipe.dart';
import '../../recipe/view_model/recipe_view_model.dart';
import '../../shared/components/app_dialog.dart';
import '../../shared/components/ingredient_dialog.dart';
import '../../shared/components/row_elements.dart';
import '../../shared/theme/app_theme.dart';
import '../../stock/view_model/stock_view_model.dart';
import '../data/meal_plan.dart';
import '../data/meal_plan_detail.dart';
import '../data/ui_meal.dart';
import 'choose_consume_amount_dialog.dart';
import 'consume_food_dialog.dart';
import 'recipe_search_dialog.dart';

/// What the user decided in the [CookDialog].
sealed class CookResult {
  const CookResult();
}

class SaveMeal extends CookResult {
  const SaveMeal(this.mealPlan, this.details);

  final MealPlan mealPlan;
  final List<MealPlanDetail> details;
}

class RemoveMeal extends CookResult {
  const RemoveMeal();
}

class SwitchToEatOut extends CookResult {
  const SwitchToEatOut();
}

/// Edits a cooked meal. Pops with a [CookResult], or with null when cancelled.
class CookDialog extends StatefulWidget {
  const CookDialog({
    super.key,
    required this.meal,
    required this.ingredientListVm,
    required this.recipeVm,
    required this.stockVm,
  });

  final UiMeal meal;
  final IngredientListViewModel ingredientListVm;
  final RecipeViewModel recipeVm;
  final StockViewModel stockVm;

  @override
  State<CookDialog> createState() => _CookDialogState();
}

class _CookDialogState extends State<CookDialog> {
  late final _dishName = TextEditingController(text: widget.meal.mealPlan?.mealName);
  late final _details = [...widget.meal.details];
  bool _dishNameError = false;

  int get _mealPlanId => widget.meal.mealPlan?.id ?? 0;

  @override
  void dispose() {
    _dishName.dispose();
    super.dispose();
  }

  Future<void> _fillFromRecipe() async {
    final recipe = await showDialog<Recipe>(
      context: context,
      builder: (_) => RecipeSearchDialog(recipeVm: widget.recipeVm),
    );
    if (recipe == null) return;
    final recipeDetails = await widget.recipeVm.getRecipeDetails(recipe.id);
    if (!mounted) return;
    setState(() {
      _dishName.text = recipe.name;
      _dishNameError = false;
      for (final detail in recipeDetails) {
        final index = _details.indexWhere((d) => d.ingredientId == detail.ingredientId);
        if (index == -1) {
          _addDetail(detail.ingredientId, detail.amount);
        } else {
          _details[index] = _details[index].copyWith(
            amount: _details[index].amount + detail.amount,
          );
        }
      }
    });
  }

  void _addDetail(int ingredientId, int amount) => _details.add(
    MealPlanDetail(mealPlanId: _mealPlanId, ingredientId: ingredientId, amount: amount),
  );

  Future<void> _addIngredient() async {
    final input = await showDialog<IngredientInput>(
      context: context,
      builder: (_) =>
          IngredientDialog(ingredientListVm: widget.ingredientListVm, pickSavedIngredient: true),
    );
    if (input == null || !mounted) return;
    final ingredient = widget.ingredientListVm.findByName(input.name);
    final amount = int.tryParse(input.amount);
    if (ingredient == null || amount == null) return;
    setState(() => _addDetail(ingredient.id, amount));
  }

  Future<void> _editAmount(int index, Ingredient ingredient) async {
    final input = await showDialog<IngredientInput>(
      context: context,
      builder: (_) =>
          IngredientDialog(ingredient: ingredient, ingredientListVm: widget.ingredientListVm),
    );
    final amount = int.tryParse(input?.amount ?? '');
    if (amount == null || !mounted) return;
    setState(() => _details[index] = _details[index].copyWith(amount: amount));
  }

  Future<void> _consume() async {
    final choice = await showDialog<ConsumeChoice>(
      context: context,
      builder: (_) => ConsumeFoodDialog(meal: widget.meal),
    );
    if (choice == null || !mounted) return;
    final consumed = switch (choice) {
      ConsumeChoice.all => [..._details],
      ConsumeChoice.partly => await showDialog<List<MealPlanDetail>>(
        context: context,
        builder: (_) =>
            ChooseConsumeAmountDialog(details: _details, ingredientListVm: widget.ingredientListVm),
      ),
    };
    if (consumed != null) await widget.stockVm.consumeIngredients(consumed);
  }

  void _save() {
    if (_dishName.text.trim().isEmpty) {
      setState(() => _dishNameError = true);
      return;
    }
    final mealPlan = MealPlan(
      id: _mealPlanId,
      date: widget.meal.date,
      mealType: widget.meal.mealType,
      status: MealPlan.cook,
      mealName: _dishName.text,
    );
    _close(SaveMeal(mealPlan, _details));
  }

  void _close([CookResult? result]) => Navigator.pop(context, result);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return AppDialog(
      borderColor: AppColors.gray,
      borderRadius: 12,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 16),
          Text(
            widget.meal.title,
            style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          SearchField(label: 'Search saved recipe', onTap: _fillFromRecipe),
          const SizedBox(height: 16),
          TextField(
            controller: _dishName,
            onChanged: (value) {
              if (_dishNameError && value.trim().isNotEmpty) {
                setState(() => _dishNameError = false);
              }
            },
            decoration: InputDecoration(
              labelText: 'Enter Dish Name',
              errorText: _dishNameError ? 'Dish Name cannot be empty' : null,
            ),
          ),
          const SizedBox(height: 16),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 200),
            child: ValueListenableBuilder(
              valueListenable: widget.ingredientListVm.masterIngredients,
              builder: (context, ingredients, _) => ListView(
                shrinkWrap: true,
                children: [
                  for (final (index, detail) in _details.indexed)
                    if (ingredients.withId(detail.ingredientId) case final ingredient?)
                      IngredientAmountRow(
                        ingredient: ingredient,
                        amount: detail.amount,
                        onEdit: () => _editAmount(index, ingredient),
                        onDelete: () => setState(() => _details.removeAt(index)),
                      ),
                ],
              ),
            ),
          ),
          TextButton(onPressed: _addIngredient, child: const Text('Add more ingredient')),
          const SizedBox(height: 16),
          Row(
            spacing: 4,
            children: [
              FilledButton(onPressed: _save, child: const Text('Save')),
              FilledButton(
                onPressed: () => _close(const SwitchToEatOut()),
                child: const Text('Eat Out'),
              ),
              Expanded(
                child: FilledButton(
                  onPressed: _consume,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.orange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: const Text('Consume'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              FilledButton(
                onPressed: () => _close(const RemoveMeal()),
                style: FilledButton.styleFrom(
                  backgroundColor: colorScheme.error,
                  foregroundColor: colorScheme.onError,
                ),
                child: const Text('Remove'),
              ),
              FilledButton(
                onPressed: _close,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.gray,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

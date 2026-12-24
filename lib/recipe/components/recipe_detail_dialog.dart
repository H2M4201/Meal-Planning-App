import 'package:material_ui/material_ui.dart';

import '../../ingredient_list/data/ingredient.dart';
import '../../ingredient_list/view_model/ingredient_list_view_model.dart';
import '../../shared/components/app_dialog.dart';
import '../../shared/components/ingredient_dialog.dart';
import '../../shared/components/row_elements.dart';
import '../../shared/theme/app_theme.dart';
import '../data/recipe.dart';
import '../data/recipe_detail.dart';
import '../view_model/recipe_view_model.dart';

/// Edits [recipe], or creates a new one when it is null.
class RecipeDetailDialog extends StatefulWidget {
  const RecipeDetailDialog({
    super.key,
    this.recipe,
    required this.recipeVm,
    required this.ingredientListVm,
  });

  final Recipe? recipe;
  final RecipeViewModel recipeVm;
  final IngredientListViewModel ingredientListVm;

  @override
  State<RecipeDetailDialog> createState() => _RecipeDetailDialogState();
}

class _RecipeDetailDialogState extends State<RecipeDetailDialog> {
  late final Recipe _recipe = widget.recipe ?? const Recipe(name: '');
  late final _name = TextEditingController(text: _recipe.name);
  bool _nameError = false;
  List<RecipeDetail> _details = [];

  @override
  void initState() {
    super.initState();
    if (widget.recipe != null) _loadDetails();
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _loadDetails() async {
    final details = await widget.recipeVm.getRecipeDetails(_recipe.id);
    if (mounted) setState(() => _details = details);
  }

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
    setState(
      () => _details.add(
        RecipeDetail(recipeId: _recipe.id, ingredientId: ingredient.id, amount: amount),
      ),
    );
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

  void _save() {
    if (_name.text.trim().isEmpty) {
      setState(() => _nameError = true);
      return;
    }
    widget.recipeVm.saveRecipe(_recipe.copyWith(name: _name.text), _details);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AppDialog(
      borderColor: AppColors.gray,
      borderRadius: 12,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 16),
          Text(
            widget.recipe == null ? 'Add Recipe' : 'Edit Recipe',
            style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          // Searching formulas is not implemented yet, as in the original app.
          const SearchField(label: 'Search saved formula'),
          const SizedBox(height: 16),
          TextField(
            controller: _name,
            onChanged: (value) {
              if (_nameError && value.trim().isNotEmpty) setState(() => _nameError = false);
            },
            decoration: InputDecoration(
              labelText: 'Enter Recipe Name',
              errorText: _nameError ? 'Recipe Name cannot be empty' : null,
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
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              FilledButton(onPressed: _save, child: const Text('Save')),
              FilledButton(
                onPressed: () => Navigator.pop(context),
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

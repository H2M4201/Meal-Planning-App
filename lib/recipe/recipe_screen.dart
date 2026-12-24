import 'package:material_ui/material_ui.dart';

import '../ingredient_list/view_model/ingredient_list_view_model.dart';
import '../shared/components/app_top_bar.dart';
import '../shared/components/row_elements.dart';
import '../shared/theme/app_theme.dart';
import 'components/recipe_detail_dialog.dart';
import 'data/recipe.dart';
import 'view_model/recipe_view_model.dart';

class RecipeScreen extends StatelessWidget {
  const RecipeScreen({super.key, required this.recipeVm, required this.ingredientListVm});

  final RecipeViewModel recipeVm;
  final IngredientListViewModel ingredientListVm;

  /// Opens the editor on [recipe], or on a new one when it is null.
  void _openEditor(BuildContext context, [Recipe? recipe]) => showDialog<void>(
    context: context,
    builder: (_) =>
        RecipeDetailDialog(recipe: recipe, recipeVm: recipeVm, ingredientListVm: ingredientListVm),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppTopBar(title: 'Recipes'),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openEditor(context),
        tooltip: 'Add Recipe',
        backgroundColor: AppColors.green,
        foregroundColor: Colors.black,
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: ValueListenableBuilder(
          valueListenable: recipeVm.allRecipes,
          builder: (context, recipes, _) => ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
            itemCount: recipes.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) => _RecipeRow(
              key: ValueKey(recipes[index].id),
              recipe: recipes[index],
              onEdit: () => _openEditor(context, recipes[index]),
              onDelete: () => recipeVm.deleteRecipe(recipes[index]),
            ),
          ),
        ),
      ),
    );
  }
}

class _RecipeRow extends StatelessWidget {
  const _RecipeRow({super.key, required this.recipe, required this.onEdit, required this.onDelete});

  final Recipe recipe;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 8,
      children: [
        Expanded(child: OrangeTile(recipe.name, bold: true, borderRadius: 12)),
        RowIconButton.edit(tooltip: 'Edit', borderRadius: 4, onPressed: onEdit),
        RowIconButton.delete(tooltip: 'Delete', borderRadius: 4, onPressed: onDelete),
      ],
    );
  }
}

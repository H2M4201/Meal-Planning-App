import 'package:material_ui/material_ui.dart';

import '../../recipe/view_model/recipe_view_model.dart';
import '../../shared/components/app_dialog.dart';
import '../../shared/theme/app_theme.dart';

/// Lists the saved recipes and pops with the one that is tapped.
class RecipeSearchDialog extends StatelessWidget {
  const RecipeSearchDialog({super.key, required this.recipeVm});

  final RecipeViewModel recipeVm;

  @override
  Widget build(BuildContext context) {
    return AppDialog(
      child: ValueListenableBuilder(
        valueListenable: recipeVm.allRecipes,
        builder: (context, recipes, _) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            const Text(
              'Select a Recipe',
              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            for (final recipe in recipes)
              Material(
                color: AppColors.orange,
                borderRadius: BorderRadius.circular(8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => Navigator.pop(context, recipe),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      recipe.name,
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../shared/components/app_top_bar.dart';
import '../shared/components/ingredient_dialog.dart';
import '../shared/components/row_elements.dart';
import '../shared/theme/app_theme.dart';
import '../stock/view_model/stock_view_model.dart';
import 'data/ingredient.dart';
import 'view_model/ingredient_list_view_model.dart';

class IngredientListScreen extends StatelessWidget {
  const IngredientListScreen({super.key, required this.ingredientVm, required this.stockVm});

  final IngredientListViewModel ingredientVm;
  final StockViewModel stockVm;

  Future<IngredientInput?> _askIngredient(BuildContext context, [Ingredient? ingredient]) =>
      showDialog<IngredientInput>(
        context: context,
        builder: (_) => IngredientDialog(
          ingredient: ingredient,
          ingredientListVm: ingredientVm,
          showAmount: false,
        ),
      );

  Future<void> _add(BuildContext context) async {
    final input = await _askIngredient(context);
    if (input == null) return;
    await ingredientVm.addIngredient(input.name, input.unit);
    // Every ingredient starts with an empty stock row.
    final added = await ingredientVm.getIngredientByName(input.name);
    if (added != null) await stockVm.addNewStock(added.id);
  }

  Future<void> _edit(BuildContext context, Ingredient ingredient) async {
    final input = await _askIngredient(context, ingredient);
    if (input == null) return;
    await ingredientVm.updateIngredient(ingredient.copyWith(name: input.name, unit: input.unit));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppTopBar(title: 'Ingredient List'),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _add(context),
        tooltip: 'Add Ingredient',
        backgroundColor: AppColors.green,
        foregroundColor: Colors.black,
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: ValueListenableBuilder(
          valueListenable: ingredientVm.masterIngredients,
          builder: (context, ingredients, _) => ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: ingredients.length + 1,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              if (index == 0) return const ColumnTitles('Ingredient Name', 'Unit');
              final ingredient = ingredients[index - 1];
              return _MasterIngredientRow(
                key: ValueKey(ingredient.id),
                ingredient: ingredient,
                onEdit: () => _edit(context, ingredient),
                onDelete: () => ingredientVm.deleteIngredient(ingredient),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _MasterIngredientRow extends StatelessWidget {
  const _MasterIngredientRow({
    super.key,
    required this.ingredient,
    required this.onEdit,
    required this.onDelete,
  });

  final Ingredient ingredient;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 8,
      children: [
        Expanded(
          flex: 3,
          child: OrangeTile(ingredient.name, bold: true, padding: 12, borderRadius: 12),
        ),
        Expanded(child: OrangeTile(ingredient.unit, padding: 12, borderRadius: 12)),
        RowIconButton.edit(tooltip: 'Edit', borderRadius: 4, onPressed: onEdit),
        RowIconButton.delete(tooltip: 'Delete', borderRadius: 4, onPressed: onDelete),
      ],
    );
  }
}

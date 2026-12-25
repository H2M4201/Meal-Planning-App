import 'package:material_ui/material_ui.dart';

import '../ingredient_list/data/ingredient.dart';
import '../ingredient_list/view_model/ingredient_list_view_model.dart';
import '../shared/components/app_top_bar.dart';
import '../shared/components/ingredient_dialog.dart';
import '../shared/components/row_elements.dart';
import 'data/stock.dart';
import 'view_model/stock_view_model.dart';

class StockScreen extends StatelessWidget {
  const StockScreen({super.key, required this.vm, required this.ingredientListVm});

  final StockViewModel vm;
  final IngredientListViewModel ingredientListVm;

  Future<void> _edit(BuildContext context, Stock stock, Ingredient ingredient) async {
    final input = await showDialog<IngredientInput>(
      context: context,
      builder: (_) => IngredientDialog(ingredient: ingredient, ingredientListVm: ingredientListVm),
    );
    if (input == null) return;
    await vm.updateStockItem(stock.copyWith(amount: int.tryParse(input.amount) ?? 0));
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: const AppTopBar(title: 'Stock'),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ListenableBuilder(
                  listenable: Listenable.merge([
                    vm.availableStockItems,
                    ingredientListVm.masterIngredients,
                  ]),
                  builder: (context, _) => ListView(
                    children: [
                      const ColumnTitles('Ingredient Name', 'Amount'),
                      for (final stock in vm.availableStockItems.value)
                        if (ingredientListVm.masterIngredients.value.withId(stock.ingredientId)
                            case final ingredient?)
                          _StockItemRow(
                            key: ValueKey(stock.ingredientId),
                            ingredient: ingredient,
                            stock: stock,
                            onEdit: () => _edit(context, stock, ingredient),
                            onDelete: () => vm.removeStockItem(stock),
                          ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: FilledButton(
                  onPressed: vm.clearStock,
                  style: FilledButton.styleFrom(
                    backgroundColor: colorScheme.error,
                    foregroundColor: colorScheme.onError,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text(
                    'Clear All Stock',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StockItemRow extends StatelessWidget {
  const _StockItemRow({
    super.key,
    required this.ingredient,
    required this.stock,
    required this.onEdit,
    required this.onDelete,
  });

  final Ingredient ingredient;
  final Stock stock;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        spacing: 8,
        children: [
          Expanded(flex: 15, child: OrangeTile(ingredient.name, bold: true)),
          Expanded(flex: 8, child: OrangeTile('${stock.amount} ${ingredient.unit}')),
          RowIconButton.edit(onPressed: onEdit),
          RowIconButton.delete(onPressed: onDelete),
        ],
      ),
    );
  }
}

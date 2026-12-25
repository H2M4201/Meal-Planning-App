import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/local_date.dart';
import '../ingredient_list/data/ingredient.dart';
import '../ingredient_list/view_model/ingredient_list_view_model.dart';
import '../shared/components/app_top_bar.dart';
import '../shared/components/ingredient_dialog.dart';
import '../shared/components/live_query_builder.dart';
import '../stock/view_model/stock_view_model.dart';
import 'components/shopping_item_row.dart';
import 'data/shopping_cart.dart';
import 'view_model/shopping_list_view_model.dart';

class ShoppingListScreen extends StatefulWidget {
  const ShoppingListScreen({
    super.key,
    required this.shoppingListVm,
    required this.stockVm,
    required this.ingredientListVm,
  });

  final ShoppingListViewModel shoppingListVm;
  final StockViewModel stockVm;
  final IngredientListViewModel ingredientListVm;

  @override
  State<ShoppingListScreen> createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends State<ShoppingListScreen> {
  DateTime _week = startOfWeek(DateTime.now());

  void _moveWeek(int weeks) => setState(() => _week = addDays(_week, 7 * weeks));

  Future<void> _edit(ShoppingCart item, Ingredient ingredient) async {
    final input = await showDialog<IngredientInput>(
      context: context,
      builder: (_) =>
          IngredientDialog(ingredient: ingredient, ingredientListVm: widget.ingredientListVm),
    );
    if (input == null) return;
    await widget.shoppingListVm.updateShoppingCartItem(
      item.copyWith(amount: int.tryParse(input.amount) ?? 0),
    );
  }

  Future<void> _addToStock(List<ShoppingCart> items) async {
    await widget.stockVm.updateStockFromShoppingList(items);
    for (final item in items) {
      await widget.shoppingListVm.updateShoppingCartItem(item.copyWith(isUpdatedToStock: true));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppTopBar(title: 'Shopping List'),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              _WeekControls(
                week: _week,
                onLastWeek: () => _moveWeek(-1),
                onNextWeek: () => _moveWeek(1),
              ),
              Expanded(
                child: LiveQueryBuilder(
                  key: ValueKey(_week),
                  create: () => widget.shoppingListVm.watchCartForWeek(_week),
                  builder: (context, items) => _buildCart(items),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCart(List<ShoppingCart> items) {
    final notInStock = items.where((item) => !item.isUpdatedToStock).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: items.isEmpty
              ? const Center(
                  child: Text('No items for this week.', style: TextStyle(color: Colors.white)),
                )
              : ValueListenableBuilder(
                  valueListenable: widget.ingredientListVm.masterIngredients,
                  builder: (context, ingredients, _) => ListView(
                    children: [
                      for (final item in items)
                        if (ingredients.withId(item.ingredientId) case final ingredient?)
                          ShoppingItemRow(
                            key: ValueKey(item.id),
                            ingredient: ingredient,
                            item: item,
                            onEdit: () => _edit(item, ingredient),
                            onDelete: () => widget.shoppingListVm.removeShoppingCartItem(item),
                          ),
                    ],
                  ),
                ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: FilledButton(
            onPressed: notInStock.isEmpty ? null : () => _addToStock(notInStock),
            child: Text(
              items.isNotEmpty && notInStock.isEmpty ? 'All Items in Stock' : 'Add Items to Stock',
            ),
          ),
        ),
      ],
    );
  }
}

class _WeekControls extends StatelessWidget {
  const _WeekControls({required this.week, required this.onLastWeek, required this.onNextWeek});

  final DateTime week;
  final VoidCallback onLastWeek;
  final VoidCallback onNextWeek;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 16,
        children: [
          IconButton(
            onPressed: onLastWeek,
            tooltip: 'Last Week',
            color: Colors.white,
            icon: const Icon(Icons.arrow_back),
          ),
          Text(
            'Week of ${DateFormat.yMMMd().format(week)}',
            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
          ),
          IconButton(
            onPressed: onNextWeek,
            tooltip: 'Next Week',
            color: Colors.white,
            icon: const Icon(Icons.arrow_forward),
          ),
        ],
      ),
    );
  }
}

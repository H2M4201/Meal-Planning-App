import 'package:material_ui/material_ui.dart';

import '../../ingredient_list/data/ingredient.dart';
import '../../shared/components/row_elements.dart';
import '../data/shopping_cart.dart';

class ShoppingItemRow extends StatelessWidget {
  const ShoppingItemRow({
    super.key,
    required this.ingredient,
    required this.item,
    required this.onEdit,
    required this.onDelete,
  });

  final Ingredient ingredient;
  final ShoppingCart item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        spacing: 8,
        children: [
          Expanded(flex: 3, child: OrangeTile(ingredient.name, bold: true, borderRadius: 12)),
          Expanded(child: OrangeTile('${item.amount}', borderRadius: 12)),
          RowIconButton.edit(onPressed: onEdit),
          RowIconButton.delete(onPressed: onDelete),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../ingredient_list/data/ingredient.dart';
import '../theme/app_theme.dart';

/// Text on a rounded orange tile, the building block of all item rows.
class OrangeTile extends StatelessWidget {
  const OrangeTile(
    this.text, {
    super.key,
    this.bold = false,
    this.fontSize = 16,
    this.padding = 16,
    this.borderRadius = 8,
    this.color = AppColors.orangeTranslucent,
  });

  final String text;
  final bool bold;
  final double fontSize;
  final double padding;
  final double borderRadius;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(borderRadius),
      child: Padding(
        padding: EdgeInsets.all(padding),
        child: Text(
          text,
          style: TextStyle(
            color: Colors.black,
            fontSize: fontSize,
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

/// A square icon button with a filled background.
class RowIconButton extends StatelessWidget {
  const RowIconButton.edit({
    super.key,
    this.tooltip = 'Edit Item',
    this.size = 48,
    this.borderRadius = 8,
    required this.onPressed,
  }) : icon = Icons.edit,
       color = Colors.black,
       backgroundColor = Colors.white;

  const RowIconButton.delete({
    super.key,
    this.tooltip = 'Delete Item',
    this.size = 48,
    this.borderRadius = 8,
    required this.onPressed,
  }) : icon = Icons.close,
       color = Colors.white,
       backgroundColor = AppColors.delete;

  final IconData icon;
  final Color color;
  final Color backgroundColor;
  final String tooltip;
  final double size;
  final double borderRadius;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(icon),
      style: IconButton.styleFrom(
        foregroundColor: color,
        backgroundColor: backgroundColor,
        fixedSize: Size.square(size),
        minimumSize: Size.zero,
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(borderRadius)),
      ),
    );
  }
}

/// The bold column titles above a list of item rows.
class ColumnTitles extends StatelessWidget {
  const ColumnTitles(this.name, this.value, {super.key});

  final String name;
  final String value;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelLarge!
        .copyWith(color: Colors.white, fontWeight: FontWeight.bold);
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 4),
      child: Row(
        spacing: 8,
        children: [
          Expanded(flex: 3, child: Text(name, style: style)),
          Expanded(child: Text(value, style: style)),
          const SizedBox(width: 96),
        ],
      ),
    );
  }
}

/// An ingredient with its amount, as listed inside the recipe and meal dialogs.
class IngredientAmountRow extends StatelessWidget {
  const IngredientAmountRow({
    super.key,
    required this.ingredient,
    required this.amount,
    this.editTooltip = 'Edit Item',
    required this.onEdit,
    this.onDelete,
  });

  final Ingredient ingredient;
  final int amount;
  final String editTooltip;
  final VoidCallback onEdit;

  /// The delete button is left out when this is null.
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        spacing: 4,
        children: [
          Expanded(
            flex: 2,
            child: OrangeTile(
              ingredient.name,
              bold: true,
              fontSize: 14,
              padding: 8,
              color: AppColors.orange,
            ),
          ),
          Expanded(
            child: OrangeTile(
              '$amount${ingredient.unit}',
              fontSize: 14,
              padding: 8,
              color: AppColors.orange,
            ),
          ),
          RowIconButton.edit(tooltip: editTooltip, size: 40, onPressed: onEdit),
          if (onDelete != null) RowIconButton.delete(size: 40, onPressed: onDelete!),
        ],
      ),
    );
  }
}

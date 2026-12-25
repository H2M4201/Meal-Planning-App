import 'package:material_ui/material_ui.dart';

import '../../ingredient_list/data/ingredient.dart';
import '../../ingredient_list/view_model/ingredient_list_view_model.dart';
import '../../shared/components/app_dialog.dart';
import '../../shared/components/ingredient_dialog.dart';
import '../../shared/components/row_elements.dart';
import '../../shared/theme/app_theme.dart';
import '../data/meal_plan_detail.dart';

/// Lets the user adjust how much of each ingredient was used.
///
/// Pops with the adjusted details, or with null when cancelled.
class ChooseConsumeAmountDialog extends StatefulWidget {
  const ChooseConsumeAmountDialog({
    super.key,
    required this.details,
    required this.ingredientListVm,
  });

  final List<MealPlanDetail> details;
  final IngredientListViewModel ingredientListVm;

  @override
  State<ChooseConsumeAmountDialog> createState() => _ChooseConsumeAmountDialogState();
}

class _ChooseConsumeAmountDialogState extends State<ChooseConsumeAmountDialog> {
  late final _details = [...widget.details];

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

  @override
  Widget build(BuildContext context) {
    return AppDialog(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Choose Amount to Consume',
            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 350),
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
                        editTooltip: 'Edit Amount',
                        onEdit: () => _editAmount(index, ingredient),
                      ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              FilledButton(
                onPressed: () => Navigator.pop(context, _details),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.orange,
                  foregroundColor: Colors.black,
                ),
                child: const Text('Confirm'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

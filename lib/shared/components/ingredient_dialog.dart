import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../ingredient_list/data/ingredient.dart';
import '../../ingredient_list/view_model/ingredient_list_view_model.dart';
import '../theme/app_theme.dart';
import 'app_dialog.dart';

typedef IngredientInput = ({String name, String amount, String unit});

/// Asks for an ingredient's name, amount and unit.
///
/// Pops with an [IngredientInput] when saved, or with null when cancelled.
class IngredientDialog extends StatefulWidget {
  const IngredientDialog({
    super.key,
    this.ingredient,
    required this.ingredientListVm,
    this.pickSavedIngredient = false,
    this.showAmount = true,
  });

  final Ingredient? ingredient;
  final IngredientListViewModel ingredientListVm;

  /// Whether the ingredient is picked from the saved ones instead of typed in.
  final bool pickSavedIngredient;
  final bool showAmount;

  @override
  State<IngredientDialog> createState() => _IngredientDialogState();
}

class _IngredientDialogState extends State<IngredientDialog> {
  late final _name = TextEditingController(text: widget.ingredient?.name);
  final _amount = TextEditingController();
  late final _unit = TextEditingController(text: widget.ingredient?.unit);

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    _unit.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final selected = await showDialog<Ingredient>(
      context: context,
      builder: (_) => IngredientSearchDialog(ingredientListVm: widget.ingredientListVm),
    );
    if (selected == null || !mounted) return;
    setState(() {
      _name.text = selected.name;
      _unit.text = selected.unit;
    });
  }

  void _save() {
    if (_name.text.trim().isEmpty) return;
    Navigator.pop<IngredientInput>(context, (
      name: _name.text,
      amount: _amount.text,
      unit: _unit.text,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return AppDialog(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          if (widget.pickSavedIngredient) ...[
            SearchField(label: 'Search saved ingredient', onTap: _search),
            if (_name.text.trim().isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Text(
                  'Selected: ${_name.text}',
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
          ] else
            _RoundedField(controller: _name, label: 'Enter Item name'),
          if (widget.showAmount)
            _RoundedField(controller: _amount, label: 'Enter amount', isNumber: true),
          _RoundedField(controller: _unit, label: 'Enter unit'),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              FilledButton(
                onPressed: _save,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.green,
                  foregroundColor: Colors.black,
                ),
                child: const Text('Save'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.red,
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

class _RoundedField extends StatelessWidget {
  const _RoundedField({required this.controller, required this.label, this.isNumber = false});

  static final _number = RegExp(r'^\d*\.?\d*$');

  final TextEditingController controller;
  final String label;
  final bool isNumber;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? const TextInputType.numberWithOptions(decimal: true) : null,
      inputFormatters: [
        if (isNumber)
          TextInputFormatter.withFunction(
            (before, after) => _number.hasMatch(after.text) ? after : before,
          ),
      ],
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(50))),
      ),
    );
  }
}

/// Lists the saved ingredients and pops with the one that is tapped.
class IngredientSearchDialog extends StatelessWidget {
  const IngredientSearchDialog({super.key, required this.ingredientListVm});

  final IngredientListViewModel ingredientListVm;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 500),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 8),
              // As in the original app, typing does not filter the list yet.
              child: TextField(decoration: InputDecoration(labelText: 'Type to search...')),
            ),
            Flexible(
              child: ValueListenableBuilder(
                valueListenable: ingredientListVm.masterIngredients,
                builder: (context, ingredients, _) => ListView.builder(
                  shrinkWrap: true,
                  padding: const EdgeInsets.all(16),
                  itemCount: ingredients.length,
                  itemBuilder: (context, index) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Material(
                      color: AppColors.lightGray,
                      borderRadius: BorderRadius.circular(8),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => Navigator.pop(context, ingredients[index]),
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text(
                            ingredients[index].name,
                            maxLines: 1,
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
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

import 'package:material_ui/material_ui.dart';

import '../../shared/components/app_dialog.dart';
import '../../shared/theme/app_theme.dart';
import '../data/ui_meal.dart';

enum MealChoice { cook, eatOut }

/// Pops with the [MealChoice] made, or with null when dismissed.
class MealChoiceDialog extends StatelessWidget {
  const MealChoiceDialog({super.key, required this.meal});

  final UiMeal meal;

  @override
  Widget build(BuildContext context) {
    final isEatOut = meal.mealPlan?.isEatOut ?? false;
    return AppDialog(
      borderColor: Colors.white,
      borderRadius: 12,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            meal.title,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => Navigator.pop(context, MealChoice.cook),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.lightGray,
              foregroundColor: Colors.black,
            ),
            child: const Text('Cook'),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () => Navigator.pop(context, MealChoice.eatOut),
            style: FilledButton.styleFrom(
              backgroundColor: isEatOut ? AppColors.red : AppColors.lightGray,
              foregroundColor: isEatOut ? Colors.white : Colors.black,
            ),
            child: const Text('Eat Out'),
          ),
        ],
      ),
    );
  }
}

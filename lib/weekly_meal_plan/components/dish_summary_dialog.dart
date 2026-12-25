import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../shared/components/app_dialog.dart';
import '../../shared/theme/app_theme.dart';
import '../data/meal_plan.dart';

class DishSummaryDialog extends StatelessWidget {
  const DishSummaryDialog({super.key, required this.dishes});

  final Map<DateTime, List<MealPlan>> dishes;

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('EEE, MMM d');
    return AppDialog(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Dishes to Cook this Week',
            style: TextStyle(color: Colors.white, fontSize: 22),
          ),
          const SizedBox(height: 16),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 370),
            child: ListView(
              shrinkWrap: true,
              children: [
                if (dishes.isEmpty)
                  const Text('No dishes to cook.', style: TextStyle(color: AppColors.gray)),
                for (final MapEntry(key: date, value: meals) in dishes.entries)
                  _DayDishes(title: '${dateFormat.format(date)}:', meals: meals),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ),
        ],
      ),
    );
  }
}

class _DayDishes extends StatelessWidget {
  const _DayDishes({required this.title, required this.meals});

  final String title;
  final List<MealPlan> meals;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.orange,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          for (final meal in meals)
            Padding(
              padding: const EdgeInsets.only(left: 12, bottom: 2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '- ${MealPlan.mealTypeNames[meal.mealType]}: ',
                    style: const TextStyle(
                      color: AppColors.lightGray,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      meal.mealName,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/local_date.dart';
import '../../shared/theme/app_theme.dart';
import '../data/meal_plan.dart';
import '../data/meal_plan_detail.dart';
import '../data/ui_meal.dart';

/// Seven days by three meals, starting at [startOfWeek].
class MealPlanGrid extends StatelessWidget {
  const MealPlanGrid({
    super.key,
    required this.startOfWeek,
    required this.meals,
    required this.onCellTap,
  });

  final DateTime startOfWeek;
  final List<MealPlanWithDetails> meals;
  final ValueChanged<UiMeal> onCellTap;

  UiMeal _mealAt(DateTime date, int mealType) {
    final meal = meals
        .where((meal) => meal.mealPlan.date == date && meal.mealPlan.mealType == mealType)
        .firstOrNull;
    return UiMeal(
      mealPlan: meal?.mealPlan,
      details: meal?.details ?? const [],
      date: date,
      mealType: mealType,
    );
  }

  @override
  Widget build(BuildContext context) {
    final dayFormat = DateFormat('EEE MMM d');
    return Column(
      children: [
        Row(
          children: [
            const _TextCell('', flex: 6, isHeader: true),
            for (final name in MealPlan.mealTypeNames) _TextCell(name, flex: 5, isHeader: true),
          ],
        ),
        for (var day = 0; day < 7; day++) _buildDay(addDays(startOfWeek, day), dayFormat),
      ],
    );
  }

  Widget _buildDay(DateTime date, DateFormat dayFormat) {
    return Row(
      children: [
        _TextCell(dayFormat.format(date), flex: 6),
        for (var mealType = 0; mealType < MealPlan.mealTypeNames.length; mealType++)
          _MealCell(
            key: ValueKey((date, mealType)),
            meal: _mealAt(date, mealType),
            onTap: onCellTap,
          ),
      ],
    );
  }
}

final _cellBorder = BoxDecoration(border: Border.all(color: Colors.white, width: 0.5));

class _MealCell extends StatelessWidget {
  const _MealCell({super.key, required this.meal, required this.onTap});

  final UiMeal meal;
  final ValueChanged<UiMeal> onTap;

  @override
  Widget build(BuildContext context) {
    final mealPlan = meal.mealPlan;
    return Expanded(
      flex: 5,
      child: InkWell(
        onTap: () => onTap(meal),
        child: Container(
          height: 60,
          decoration: _cellBorder,
          alignment: Alignment.center,
          child: mealPlan == null
              ? null
              : mealPlan.isEatOut
              ? const Text(
                  'X',
                  semanticsLabel: 'Eat Out',
                  style: TextStyle(color: AppColors.red, fontSize: 24, fontWeight: FontWeight.bold),
                )
              : const Icon(Icons.check, semanticLabel: 'Cook', color: AppColors.cooked, size: 30),
        ),
      ),
    );
  }
}

class _TextCell extends StatelessWidget {
  const _TextCell(this.text, {required this.flex, this.isHeader = false});

  final String text;
  final int flex;
  final bool isHeader;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Container(
        height: isHeader ? 40 : 60,
        decoration: _cellBorder,
        alignment: Alignment.center,
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../shared/components/app_dialog.dart';
import '../../shared/theme/app_theme.dart';
import '../data/ui_meal.dart';

enum ConsumeChoice { partly, all }

/// Pops with the [ConsumeChoice] made, or with null when cancelled.
class ConsumeFoodDialog extends StatelessWidget {
  const ConsumeFoodDialog({super.key, required this.meal});

  final UiMeal meal;

  @override
  Widget build(BuildContext context) {
    final buttonStyle = FilledButton.styleFrom(
      backgroundColor: AppColors.orange,
      foregroundColor: Colors.black,
    );
    return AppDialog(
      borderColor: Colors.white,
      borderRadius: 12,
      padding: 24,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Consume Food',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
          ),
          Text(
            meal.title,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.gray, fontSize: 14),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => Navigator.pop(context, ConsumeChoice.partly),
            style: buttonStyle,
            child: const Text('Partly Consume'),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => Navigator.pop(context, ConsumeChoice.all),
            style: buttonStyle,
            child: const Text('Consume All'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(foregroundColor: Colors.white),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}

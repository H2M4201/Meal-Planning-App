import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../shared/theme/app_theme.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  static const _destinations = [
    ('Weekly Meal Plan', Routes.weeklyPlan),
    ('Stock', Routes.stock),
    ('Shopping List', Routes.shoppingList),
    ('Ingredient List', Routes.ingredientList),
    ('Recipe', Routes.recipe),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              spacing: 16,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 32),
                  child: Image.asset(
                    'assets/images/app_logo.jpg',
                    height: 102,
                    semanticLabel: 'App Logo',
                  ),
                ),
                for (final (label, route) in _destinations)
                  AppButton(text: label, onPressed: () => Navigator.pushNamed(context, route)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AppButton extends StatelessWidget {
  const AppButton({super.key, required this.text, required this.onPressed});

  final String text;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.orange,
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    );
  }
}

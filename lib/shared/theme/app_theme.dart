import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const background = Color(0xFF2C2C2C);
  static const orange = Color(0xFFF0703C);
  static const orangeTranslucent = Color(0xE6F0703C);
  static const delete = Color(0xFFFF5252);
  static const updateShoppingList = Color(0xFFFF4E4E);
  static const cooked = Color(0xFF4CAF50);
  static const green = Color(0xFF00FF00);
  static const red = Color(0xFFFF0000);
  static const gray = Color(0xFF888888);
  static const lightGray = Color(0xFFCCCCCC);
}

/// The app theme, using the wallpaper colors where Android provides them.
ThemeData buildAppTheme(Brightness brightness, ColorScheme? dynamicScheme) {
  final isDark = brightness == Brightness.dark;
  final colorScheme =
      dynamicScheme ??
      ColorScheme.fromSeed(
        seedColor: const Color(0xFF6650A4),
        brightness: brightness,
        primary: isDark ? const Color(0xFFD0BCFF) : const Color(0xFF6650A4),
        secondary: isDark ? const Color(0xFFCCC2DC) : const Color(0xFF625B71),
        tertiary: isDark ? const Color(0xFFEFB8C8) : const Color(0xFF7D5260),
      );
  return ThemeData(
    colorScheme: colorScheme,
    scaffoldBackgroundColor: AppColors.background,
    inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
  );
}

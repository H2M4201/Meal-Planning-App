import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'app.dart';
import 'data/app_database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _useDeviceDateFormats();
  runApp(MealPlanningApp(database: await AppDatabase.open()));
}

Future<void> _useDeviceDateFormats() async {
  await initializeDateFormatting();
  Intl.defaultLocale = Intl.verifiedLocale(
    PlatformDispatcher.instance.locale.toLanguageTag(),
    DateFormat.localeExists,
    onFailure: (_) => 'en_US',
  );
}

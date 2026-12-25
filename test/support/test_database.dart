import 'package:mealplanning/data/app_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Opens a fresh in-memory database running the real schema.
Future<AppDatabase> openTestDatabase() =>
    AppDatabase.open(factory: databaseFactoryFfiNoIsolate, path: inMemoryDatabasePath);

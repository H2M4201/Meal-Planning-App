# MealPlanning

A Flutter app to plan the week's meals, build the shopping list from the plan and keep track of
ingredient stock and recipes. All data stays on the device in SQLite.

## Running

Needs Flutter 3.50 or newer.

```bash
flutter pub get
flutter run
```

```bash
flutter analyze
flutter test
```

## Structure

Each feature folder in `lib/` holds its screen, `components/`, `view_model/` and `data/`.

- `data/app_database.dart` opens the database. Its file name, version and schema match the Room
  database of the earlier Kotlin app, so updating an install keeps its data.
- `data/live_query.dart` is a query that re-runs when its tables change. Widgets render it with
  `ValueListenableBuilder` or `LiveQueryBuilder`, so the UI always follows the database.
- `app.dart` declares the routes and creates the view models.

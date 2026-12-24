import 'package:sqflite/sqflite.dart';

import '../../data/app_database.dart';
import '../../data/live_query.dart';
import '../../data/local_date.dart';
import 'shopping_cart.dart';

class ShoppingCartDao {
  ShoppingCartDao(this._database);

  final AppDatabase _database;

  /// Inserts [item], or replaces the row that has its id.
  Future<void> insert(ShoppingCart item) async {
    await _database.db.insert(
      Tables.shoppingCart,
      item.toRow(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    _changed();
  }

  Future<void> delete(ShoppingCart item) async {
    await _database.db.delete(Tables.shoppingCart, where: 'ID = ?', whereArgs: [item.id]);
    _changed();
  }

  Future<List<ShoppingCart>> getCartForWeek(DateTime week) async {
    final rows = await _database.db.query(
      Tables.shoppingCart,
      where: 'week = ?',
      whereArgs: [toIsoDate(week)],
    );
    return rows.map(ShoppingCart.fromRow).toList();
  }

  LiveQuery<List<ShoppingCart>> watchCartForWeek(DateTime week) => LiveQuery(
    _database,
    tables: {Tables.shoppingCart},
    initialValue: const [],
    query: () => getCartForWeek(week),
  );

  void _changed() => _database.notifyChanged({Tables.shoppingCart});
}

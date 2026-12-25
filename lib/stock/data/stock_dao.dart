import 'package:sqflite/sqflite.dart';

import '../../data/app_database.dart';
import '../../data/live_query.dart';
import 'stock.dart';

class StockDao {
  StockDao(this._database);

  final AppDatabase _database;

  /// Inserts [stock], replacing any amount already recorded for the ingredient.
  Future<void> insert(Stock stock) async {
    await _database.db.insert(
      Tables.stock,
      stock.toRow(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    _changed();
  }

  Future<void> delete(Stock stock) async {
    await _database.db.delete(
      Tables.stock,
      where: 'IngredientID = ?',
      whereArgs: [stock.ingredientId],
    );
    _changed();
  }

  Future<void> clearAllStock() async {
    await _database.db.update(Tables.stock, {'Amount': 0});
    _changed();
  }

  Future<Stock?> getStockById(int ingredientId) async {
    final rows = await _database.db.query(
      Tables.stock,
      where: 'IngredientID = ?',
      whereArgs: [ingredientId],
    );
    return rows.isEmpty ? null : Stock.fromRow(rows.first);
  }

  LiveQuery<List<Stock>> watchAvailableStock() => LiveQuery(
    _database,
    tables: {Tables.stock},
    initialValue: const [],
    query: () async {
      final rows = await _database.db.query(Tables.stock, where: 'Amount > 0');
      return rows.map(Stock.fromRow).toList();
    },
  );

  void _changed() => _database.notifyChanged({Tables.stock});
}

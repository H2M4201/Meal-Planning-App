import '../../data/local_date.dart';

/// An ingredient to buy for the week starting on [week].
class ShoppingCart {
  const ShoppingCart({
    this.id = 0,
    required this.ingredientId,
    required this.amount,
    required this.week,
    this.isUpdatedToStock = false,
  });

  ShoppingCart.fromRow(Map<String, Object?> row)
    : id = row['ID']! as int,
      ingredientId = row['IngredientID']! as int,
      amount = row['Amount']! as int,
      week = fromIsoDate(row['week']! as String),
      isUpdatedToStock = row['isUpdatedToStock'] == 1;

  /// 0 until the database assigns one.
  final int id;
  final int ingredientId;
  final int amount;
  final DateTime week;

  /// Whether the item was bought and added to the stock.
  final bool isUpdatedToStock;

  Map<String, Object?> toRow() => {
    'ID': id == 0 ? null : id,
    'IngredientID': ingredientId,
    'Amount': amount,
    'week': toIsoDate(week),
    'isUpdatedToStock': isUpdatedToStock ? 1 : 0,
  };

  ShoppingCart copyWith({int? amount, bool? isUpdatedToStock}) => ShoppingCart(
    id: id,
    ingredientId: ingredientId,
    amount: amount ?? this.amount,
    week: week,
    isUpdatedToStock: isUpdatedToStock ?? this.isUpdatedToStock,
  );
}

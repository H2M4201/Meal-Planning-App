/// How much of an ingredient is at home.
class Stock {
  const Stock({required this.ingredientId, required this.amount});

  Stock.fromRow(Map<String, Object?> row)
    : ingredientId = row['IngredientID']! as int,
      amount = row['Amount']! as int;

  final int ingredientId;
  final int amount;

  Map<String, Object?> toRow() => {'IngredientID': ingredientId, 'Amount': amount};

  Stock copyWith({required int amount}) => Stock(ingredientId: ingredientId, amount: amount);
}

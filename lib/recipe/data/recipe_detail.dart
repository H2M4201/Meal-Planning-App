/// One ingredient of a recipe.
class RecipeDetail {
  const RecipeDetail({required this.recipeId, required this.ingredientId, required this.amount});

  RecipeDetail.fromRow(Map<String, Object?> row)
    : recipeId = row['RecipeID']! as int,
      ingredientId = row['IngredientID']! as int,
      amount = row['Amount']! as int;

  final int recipeId;
  final int ingredientId;
  final int amount;

  Map<String, Object?> toRow() => {
    'RecipeID': recipeId,
    'IngredientID': ingredientId,
    'Amount': amount,
  };

  RecipeDetail copyWith({int? recipeId, int? amount}) => RecipeDetail(
    recipeId: recipeId ?? this.recipeId,
    ingredientId: ingredientId,
    amount: amount ?? this.amount,
  );
}

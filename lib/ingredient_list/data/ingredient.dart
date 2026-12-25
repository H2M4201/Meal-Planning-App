class Ingredient {
  const Ingredient({this.id = 0, required this.name, required this.unit, this.isActive = true});

  Ingredient.fromRow(Map<String, Object?> row)
    : id = row['ID']! as int,
      name = row['Name']! as String,
      unit = row['Unit']! as String,
      isActive = row['isActive'] == 1;

  /// 0 until the database assigns one.
  final int id;
  final String name;
  final String unit;
  final bool isActive;

  Map<String, Object?> toRow() => {
    'ID': id == 0 ? null : id,
    'Name': name,
    'Unit': unit,
    'isActive': isActive ? 1 : 0,
  };

  Ingredient copyWith({String? name, String? unit}) =>
      Ingredient(id: id, name: name ?? this.name, unit: unit ?? this.unit, isActive: isActive);
}

extension IngredientLookup on List<Ingredient> {
  Ingredient? withId(int id) => where((ingredient) => ingredient.id == id).firstOrNull;
}

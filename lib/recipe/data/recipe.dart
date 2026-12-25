class Recipe {
  const Recipe({this.id = 0, required this.name, this.isActive = true});

  Recipe.fromRow(Map<String, Object?> row)
    : id = row['ID']! as int,
      name = row['Name']! as String,
      isActive = row['isActive'] == 1;

  /// 0 until the database assigns one.
  final int id;
  final String name;
  final bool isActive;

  Map<String, Object?> toRow() => {
    'ID': id == 0 ? null : id,
    'Name': name,
    'isActive': isActive ? 1 : 0,
  };

  Recipe copyWith({String? name}) => Recipe(id: id, name: name ?? this.name, isActive: isActive);
}

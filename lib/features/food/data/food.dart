class Food {
  final String id;
  final String name;
  final String? category;
  final int caloriesPer100g;
  final double proteinPer100g;
  final double carbsPer100g;
  final double fatPer100g;
  final bool isCustom;

  Food({
    required this.id,
    required this.name,
    this.category,
    required this.caloriesPer100g,
    required this.proteinPer100g,
    required this.carbsPer100g,
    required this.fatPer100g,
    this.isCustom = false,
  });

  factory Food.fromMap(Map<String, dynamic> map) {
    return Food(
      id: map['id'] as String,
      name: map['name'] as String,
      category: map['category'] as String?,
      caloriesPer100g: map['calories_per_100g'] as int,
      proteinPer100g: (map['protein_per_100g'] as num).toDouble(),
      carbsPer100g: (map['carbs_per_100g'] as num).toDouble(),
      fatPer100g: (map['fat_per_100g'] as num).toDouble(),
      isCustom: map['is_custom'] as bool? ?? false,
    );
  }
}
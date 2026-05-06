enum MealType {
  breakfast('breakfast', 'Desayuno'),
  lunch('lunch', 'Almuerzo'),
  dinner('dinner', 'Cena'),
  snack('snack', 'Snack');

  final String key;
  final String label;
  const MealType(this.key, this.label);

  static MealType fromKey(String key) {
    return MealType.values.firstWhere(
      (m) => m.key == key,
      orElse: () => MealType.snack,
    );
  }
}

class FoodEntry {
  final String? id;
  final String userId;
  final String name;
  final MealType mealType;
  final int calories;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final DateTime consumedAt;

  FoodEntry({
    this.id,
    required this.userId,
    required this.name,
    required this.mealType,
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.consumedAt,
  });

  factory FoodEntry.fromMap(Map<String, dynamic> map) {
    return FoodEntry(
      id: map['id'] as String?,
      userId: map['user_id'] as String,
      name: map['name'] as String,
      mealType: MealType.fromKey(map['meal_type'] as String),
      calories: map['calories'] as int,
      proteinG: (map['protein_g'] as num).toDouble(),
      carbsG: (map['carbs_g'] as num).toDouble(),
      fatG: (map['fat_g'] as num).toDouble(),
      consumedAt: DateTime.parse(map['consumed_at'] as String),
    );
  }

  Map<String, dynamic> toInsertMap() {
    return {
      'user_id': userId,
      'name': name,
      'meal_type': mealType.key,
      'calories': calories,
      'protein_g': proteinG,
      'carbs_g': carbsG,
      'fat_g': fatG,
      'consumed_at': consumedAt.toIso8601String(),
    };
  }
}

/// Totales de un día (para el dashboard)
class DailyTotals {
  final int calories;
  final int proteinG;
  final int carbsG;
  final int fatG;

  const DailyTotals({
    this.calories = 0,
    this.proteinG = 0,
    this.carbsG = 0,
    this.fatG = 0,
  });

  factory DailyTotals.fromEntries(List<FoodEntry> entries) {
    double cal = 0, p = 0, c = 0, f = 0;
    for (final e in entries) {
      cal += e.calories;
      p += e.proteinG;
      c += e.carbsG;
      f += e.fatG;
    }
    return DailyTotals(
      calories: cal.round(),
      proteinG: p.round(),
      carbsG: c.round(),
      fatG: f.round(),
    );
  }
}
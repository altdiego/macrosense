class MacroCalculatorResult {
  final int calories;
  final int proteinG;
  final int carbsG;
  final int fatG;

  MacroCalculatorResult({
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
  });
}

class MacroCalculator {
  /// Calcula metas diarias usando Mifflin-St Jeor.
  /// Distribución: 30% proteína, 25% grasa, 45% carbs (balanceada).
  static MacroCalculatorResult calculate({
    required int age,
    required double heightCm,
    required double weightKg,
    required String gender,
    required String activityLevel,
  }) {
    // 1. Tasa metabólica basal (BMR)
    final double bmr = gender == 'male'
        ? 10 * weightKg + 6.25 * heightCm - 5 * age + 5
        : 10 * weightKg + 6.25 * heightCm - 5 * age - 161;

    // 2. Gasto energético total según actividad (TDEE)
    final multiplier = switch (activityLevel) {
      'low' => 1.2,
      'moderate' => 1.55,
      'high' => 1.725,
      _ => 1.2,
    };
    final calories = (bmr * multiplier).round();

    // 3. Macronutrientes
    // Proteína: 1.8 g/kg (recomendado para activos)
    final proteinG = (weightKg * 1.8).round();
    // Grasa: 25% de las calorías totales (9 kcal/g)
    final fatG = ((calories * 0.25) / 9).round();
    // Carbs: el resto (4 kcal/g)
    final remainingCalories = calories - (proteinG * 4) - (fatG * 9);
    final carbsG = (remainingCalories / 4).round().clamp(0, 999);

    return MacroCalculatorResult(
      calories: calories,
      proteinG: proteinG,
      carbsG: carbsG,
      fatG: fatG,
    );
  }
}
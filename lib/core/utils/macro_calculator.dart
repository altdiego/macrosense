class MacroCalculatorResult {
  final int calories;
  final int proteinG;
  final int carbsG;
  final int fiberG;

  MacroCalculatorResult({
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fiberG,
  });
}

class MacroCalculator {
  static MacroCalculatorResult calculate({
    required int age,
    required double heightCm,
    required double weightKg,
    required String gender,
    required String activityLevel,
  }) {
    double bmr;

    if (gender == 'male') {
      bmr = 10 * weightKg + 6.25 * heightCm - 5 * age + 5;
    } else {
      bmr = 10 * weightKg + 6.25 * heightCm - 5 * age - 161;
    }

    final multiplier = switch (activityLevel) {
      'low' => 1.2,
      'moderate' => 1.55,
      'high' => 1.725,
      _ => 1.2,
    };

    final calories = (bmr * multiplier).round();
    final proteinG = (weightKg * 1.8).round();
    final fiberG = gender == 'male' ? 30 : 25;

    final proteinCalories = proteinG * 4;
    final fiberCalories = fiberG * 2;
    final remainingCalories = calories - proteinCalories - fiberCalories;
    final carbsG = (remainingCalories / 4).round().clamp(0, 999);

    return MacroCalculatorResult(
      calories: calories,
      proteinG: proteinG,
      carbsG: carbsG,
      fiberG: fiberG,
    );
  }
}
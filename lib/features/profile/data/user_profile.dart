class UserProfile {
  final String id;
  final String fullName;
  final int age;
  final double heightCm;
  final double weightKg;
  final String gender;
  final String activityLevel;
  final int targetCalories;
  final int targetProteinG;
  final int targetCarbsG;
  final int targetFiberG;

  UserProfile({
    required this.id,
    required this.fullName,
    required this.age,
    required this.heightCm,
    required this.weightKg,
    required this.gender,
    required this.activityLevel,
    required this.targetCalories,
    required this.targetProteinG,
    required this.targetCarbsG,
    required this.targetFiberG,
  });

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      id: map['id'] as String,
      fullName: map['full_name'] as String? ?? '',
      age: map['age'] as int,
      heightCm: (map['height_cm'] as num).toDouble(),
      weightKg: (map['weight_kg'] as num).toDouble(),
      gender: map['gender'] as String,
      activityLevel: map['activity_level'] as String,
      targetCalories: map['target_calories'] as int,
      targetProteinG: map['target_protein_g'] as int,
      targetCarbsG: map['target_carbs_g'] as int,
      targetFiberG: map['target_fiber_g'] as int,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'full_name': fullName,
      'age': age,
      'height_cm': heightCm,
      'weight_kg': weightKg,
      'gender': gender,
      'activity_level': activityLevel,
      'target_calories': targetCalories,
      'target_protein_g': targetProteinG,
      'target_carbs_g': targetCarbsG,
      'target_fiber_g': targetFiberG,
    };
  }
}
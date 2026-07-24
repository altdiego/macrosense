import '../food/data/food_entry.dart';
import '../profile/data/user_profile.dart';

class DemoMode {
  static bool isActive = false;

  static UserProfile get profile => UserProfile(
        id: 'demo-user',
        fullName: ' Diego Demo',
        age: 28,
        heightCm: 175,
        weightKg: 72.5,
        gender: 'male',
        activityLevel: 'moderate',
        targetCalories: 2450,
        targetProteinG: 131,
        targetCarbsG: 274,
        targetFatG: 68,
      );

  static List<FoodEntry> get todayEntries => [
        FoodEntry(
          id: 'demo-1',
          userId: 'demo-user',
          name: 'Huevos revueltos (2 unidades)',
          mealType: MealType.breakfast,
          calories: 180,
          proteinG: 12.6,
          carbsG: 2.0,
          fatG: 14.0,
          consumedAt: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, 8, 0),
        ),
        FoodEntry(
          id: 'demo-2',
          userId: 'demo-user',
          name: 'Pan integral',
          mealType: MealType.breakfast,
          calories: 120,
          proteinG: 4.0,
          carbsG: 22.0,
          fatG: 1.5,
          consumedAt: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, 8, 5),
        ),
        FoodEntry(
          id: 'demo-3',
          userId: 'demo-user',
          name: 'Pollo a la plancha (150g)',
          mealType: MealType.lunch,
          calories: 240,
          proteinG: 37.0,
          carbsG: 0.0,
          fatG: 10.0,
          consumedAt: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, 13, 0),
        ),
        FoodEntry(
          id: 'demo-4',
          userId: 'demo-user',
          name: 'Arroz blanco (1 taza)',
          mealType: MealType.lunch,
          calories: 200,
          proteinG: 4.0,
          carbsG: 44.0,
          fatG: 0.5,
          consumedAt: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, 13, 10),
        ),
        FoodEntry(
          id: 'demo-5',
          userId: 'demo-user',
          name: 'Ensalada mixta',
          mealType: MealType.lunch,
          calories: 90,
          proteinG: 2.0,
          carbsG: 12.0,
          fatG: 4.0,
          consumedAt: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, 13, 15),
        ),
        FoodEntry(
          id: 'demo-6',
          userId: 'demo-user',
          name: 'Yogur griego',
          mealType: MealType.snack,
          calories: 100,
          proteinG: 10.0,
          carbsG: 4.0,
          fatG: 3.0,
          consumedAt: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, 17, 0),
        ),
      ];

  static List<FoodEntry> get last7DaysEntries {
    final entries = <FoodEntry>[];
    final now = DateTime.now();
    for (int i = 6; i >= 0; i--) {
      final day = DateTime(now.year, now.month, now.day - i);
      entries.addAll([
        FoodEntry(
          id: 'demo-h-${i}-1',
          userId: 'demo-user',
          name: 'Desayuno demo',
          mealType: MealType.breakfast,
          calories: 300 + (i % 3) * 50,
          proteinG: 15,
          carbsG: 35,
          fatG: 10,
          consumedAt: day.copyWith(hour: 8),
        ),
        FoodEntry(
          id: 'demo-h-${i}-2',
          userId: 'demo-user',
          name: 'Almuerzo demo',
          mealType: MealType.lunch,
          calories: 500 + (i % 4) * 80,
          proteinG: 35,
          carbsG: 60,
          fatG: 15,
          consumedAt: day.copyWith(hour: 13),
        ),
        FoodEntry(
          id: 'demo-h-${i}-3',
          userId: 'demo-user',
          name: 'Cena demo',
          mealType: MealType.dinner,
          calories: 400 + (i % 2) * 60,
          proteinG: 25,
          carbsG: 40,
          fatG: 12,
          consumedAt: day.copyWith(hour: 20),
        ),
      ]);
    }
    entries.addAll(todayEntries);
    return entries;
  }

  static void reset() {
    isActive = false;
  }
}
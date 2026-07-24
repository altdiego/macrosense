import 'package:shared_preferences/shared_preferences.dart';

class WaterService {
  static const _prefix = 'water_';
  static const _goalKey = 'water_goal';

  static String _key(DateTime date) =>
      '$_prefix${date.year}-${date.month}-${date.day}';

  static Future<int> getGlasses(DateTime date) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_key(date)) ?? 0;
  }

  static Future<void> setGlasses(DateTime date, int glasses) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_key(date), glasses.clamp(0, 20));
  }

  static Future<int> getGoal() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_goalKey) ?? 8;
  }

  static Future<void> setGoal(int goal) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_goalKey, goal);
  }
}
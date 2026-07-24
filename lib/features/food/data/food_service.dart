import 'package:supabase_flutter/supabase_flutter.dart';
import 'food.dart';
import 'food_entry.dart';

class FoodService {
  final SupabaseClient _client = Supabase.instance.client;

  // ----- Catálogo de alimentos -----

  Future<List<Food>> searchFoods(String query) async {
    final trimmed = query.trim();

    final builder = _client.from('foods').select();

    final response = trimmed.isEmpty
        ? await builder.order('name').limit(50)
        : await builder.ilike('name', '%$trimmed%').order('name').limit(50);

    return (response as List)
        .map((e) => Food.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  // ----- Entradas de comida -----

  Future<void> addEntry(FoodEntry entry) async {
    await _client.from('food_entries').insert(entry.toInsertMap());
  }

  Future<void> deleteEntry(String entryId) async {
    await _client.from('food_entries').delete().eq('id', entryId);
  }

  /// Trae todas las entradas de un día específico para el usuario actual.
  Future<List<FoodEntry>> getEntriesForDay(DateTime day) async {
    final user = _client.auth.currentUser;
    if (user == null) return [];

    final start = DateTime(day.year, day.month, day.day);
    final end = start.add(const Duration(days: 1));

    final response = await _client
        .from('food_entries')
        .select()
        .eq('user_id', user.id)
        .gte('consumed_at', start.toIso8601String())
        .lt('consumed_at', end.toIso8601String())
        .order('consumed_at', ascending: false);

    return (response as List)
        .map((e) => FoodEntry.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<FoodEntry>> getEntriesForRange(DateTime start, DateTime end) async {
    final user = _client.auth.currentUser;
    if (user == null) return [];

    final startDate = DateTime(start.year, start.month, start.day);
    final endDate = DateTime(end.year, end.month, end.day).add(const Duration(days: 1));

    final response = await _client
        .from('food_entries')
        .select()
        .eq('user_id', user.id)
        .gte('consumed_at', startDate.toIso8601String())
        .lt('consumed_at', endDate.toIso8601String())
        .order('consumed_at', ascending: true);

    return (response as List)
        .map((e) => FoodEntry.fromMap(e as Map<String, dynamic>))
        .toList();
  }
}
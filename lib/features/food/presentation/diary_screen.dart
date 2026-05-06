import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../data/food_entry.dart';
import '../data/food_service.dart';
import 'add_food_screen.dart';

class DiaryScreen extends StatefulWidget {
  const DiaryScreen({super.key});

  @override
  State<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends State<DiaryScreen> {
  final _foodService = FoodService();
  List<FoodEntry> _entries = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final entries = await _foodService.getEntriesForDay(DateTime.now());
    if (!mounted) return;
    setState(() {
      _entries = entries;
      _loading = false;
    });
  }

  Future<void> _delete(FoodEntry entry) async {
    if (entry.id == null) return;
    await _foodService.deleteEntry(entry.id!);
    _load();
  }

  Future<void> _openAdd(MealType meal) async {
    final added = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddFoodScreen(initialMealType: meal),
      ),
    );
    if (added == true) _load();
  }

  Map<MealType, List<FoodEntry>> _groupByMeal() {
    final map = {for (final m in MealType.values) m: <FoodEntry>[]};
    for (final e in _entries) {
      map[e.mealType]!.add(e);
    }
    return map;
  }

  Widget _mealSection(MealType meal, List<FoodEntry> entries) {
    final totalCal = entries.fold<int>(0, (s, e) => s + e.calories);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  meal.label,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              Text(
                '$totalCal kcal',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () => _openAdd(meal),
                icon: const Icon(
                  Icons.add_circle_rounded,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
        if (entries.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              'Aún no has registrado nada en ${meal.label.toLowerCase()}.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          )
        else
          ...entries.map(
            (e) => Dismissible(
              key: ValueKey(e.id),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                decoration: BoxDecoration(
                  color: AppColors.error,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.delete, color: Colors.white),
              ),
              onDismissed: (_) => _delete(e),
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            e.name,
                            style:
                                Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'P ${e.proteinG.toStringAsFixed(0)}g · '
                            'C ${e.carbsG.toStringAsFixed(0)}g · '
                            'G ${e.fatG.toStringAsFixed(0)}g',
                            style:
                                Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${e.calories} kcal',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final grouped = _groupByMeal();

    return Scaffold(
      appBar: AppBar(title: const Text('Diario de hoy')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAdd(MealType.snack),
        icon: const Icon(Icons.add),
        label: const Text('Agregar'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                children: MealType.values
                    .map((m) => _mealSection(m, grouped[m]!))
                    .toList(),
              ),
            ),
    );
  }
}
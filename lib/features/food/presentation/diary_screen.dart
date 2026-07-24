import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../features/demo/demo_data.dart';
import '../../../shared/widgets/shimmer_loading.dart';
import '../data/food_entry.dart';
import '../data/food_service.dart';
import 'add_food_screen.dart';

class DiaryScreen extends StatefulWidget {
  const DiaryScreen({super.key});

  @override
  State<DiaryScreen> createState() => DiaryScreenState();
}

class DiaryScreenState extends State<DiaryScreen> {
  final _foodService = FoodService();
  List<FoodEntry> _entries = [];
  bool _loading = true;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _load();
  }

  String get _dateLabel {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final selected = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day);
    final diff = today.difference(selected).inDays;
    if (diff == 0) return 'Hoy';
    if (diff == 1) return 'Ayer';
    final months = ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'];
    return '${_selectedDate.day} ${months[_selectedDate.month - 1]}';
  }

  bool get _isToday {
    final now = DateTime.now();
    return _selectedDate.year == now.year &&
        _selectedDate.month == now.month &&
        _selectedDate.day == now.day;
  }

  void _changeDate(int delta) {
    setState(() => _selectedDate = _selectedDate.add(Duration(days: delta)));
    _load();
  }

  void _goToToday() {
    setState(() => _selectedDate = DateTime.now());
    _load();
  }

  Future<void> _load({bool silent = false}) async {
    if (!silent) setState(() => _loading = true);
    if (DemoMode.isActive) {
      await Future.delayed(const Duration(milliseconds: 300));
      if (!mounted) return;
      setState(() {
        _entries = _isToday
            ? DemoMode.todayEntries
            : DemoMode.last7DaysEntries.where((e) {
                final d = DateTime(e.consumedAt.year, e.consumedAt.month, e.consumedAt.day);
                final sel = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day);
                return d.difference(sel).inDays == 0;
              }).toList();
        _loading = false;
      });
      return;
    }
    final entries = await _foodService.getEntriesForDay(_selectedDate);
    if (!mounted) return;
    setState(() {
      _entries = entries;
      _loading = false;
    });
  }

  void reload() => _load(silent: true);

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
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: () => _changeDate(-1),
              icon: const Icon(Icons.chevron_left_rounded, size: 22),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            ),
            GestureDetector(
              onTap: _goToToday,
              child: Text(_dateLabel),
            ),
            IconButton(
              onPressed: _isToday ? null : () => _changeDate(1),
              icon: const Icon(Icons.chevron_right_rounded, size: 22),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => _openAdd(MealType.snack),
            icon: const Icon(Icons.add_circle_rounded),
            color: AppColors.primary,
            tooltip: 'Agregar',
          ),
        ],
      ),
      body: _loading
          ? const DiaryShimmer()
          : _entries.isEmpty
              ? EmptyState(
                  icon: Icons.menu_book_rounded,
                  title: 'Sin registros',
                  subtitle: 'No hay comidas registradas en este día.',
                )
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
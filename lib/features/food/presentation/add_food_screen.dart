import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/data/auth_service.dart';
import '../../scan/data/barcode_service.dart';
import '../../scan/presentation/scan_screen.dart';
import '../data/food.dart';
import '../data/food_entry.dart';
import '../data/food_service.dart';

class AddFoodScreen extends StatefulWidget {
  final MealType? initialMealType;
  const AddFoodScreen({super.key, this.initialMealType});

  @override
  State<AddFoodScreen> createState() => _AddFoodScreenState();
}

class _AddFoodScreenState extends State<AddFoodScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _foodService = FoodService();
  final _authService = AuthService();

  late MealType _mealType;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _mealType = widget.initialMealType ?? _suggestMealType();
  }

  MealType _suggestMealType() {
    final hour = DateTime.now().hour;
    if (hour < 11) return MealType.breakfast;
    if (hour < 16) return MealType.lunch;
    if (hour < 21) return MealType.dinner;
    return MealType.snack;
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _openScanner() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ScanScreen(
          onResult: (result) async {
            await _saveEntry(
              name: result.brand != null
                  ? '${result.name} (${result.brand})'
                  : result.name,
              calories: result.caloriesPer100g,
              protein: result.proteinPer100g,
              carbs: result.carbsPer100g,
              fat: result.fatPer100g,
            );
          },
        ),
      ),
    );
  }

  Future<void> _saveEntry({
    required String name,
    required int calories,
    required double protein,
    required double carbs,
    required double fat,
  }) async {
    final user = _authService.currentUser;
    if (user == null) {
      _showMessage('Sesión expirada');
      return;
    }

    final entry = FoodEntry(
      userId: user.id,
      name: name,
      mealType: _mealType,
      calories: calories,
      proteinG: protein,
      carbsG: carbs,
      fatG: fat,
      consumedAt: DateTime.now(),
    );

    try {
      await _foodService.addEntry(entry);
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (_) {
      _showMessage('No fue posible guardar');
    }
  }

  Widget _mealTypeSelector() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: MealType.values.map((m) {
            final selected = m == _mealType;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _mealType = m),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    m.label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color:
                          selected ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Agregar alimento'),
        actions: [
          IconButton(
            onPressed: _openScanner,
            icon: const Icon(Icons.qr_code_scanner_rounded),
            color: AppColors.primary,
            tooltip: 'Escanear',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primaryDark,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          tabs: const [
            Tab(text: 'Catálogo'),
            Tab(text: 'Manual'),
          ],
        ),
      ),
      body: Column(
        children: [
          _mealTypeSelector(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _CatalogTab(
                  foodService: _foodService,
                  onPick: (food, grams) {
                    final factor = grams / 100;
                    _saveEntry(
                      name: food.name,
                      calories: (food.caloriesPer100g * factor).round(),
                      protein: food.proteinPer100g * factor,
                      carbs: food.carbsPer100g * factor,
                      fat: food.fatPer100g * factor,
                    );
                  },
                ),
                _ManualTab(onSave: _saveEntry),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ===================== Tab: Catálogo =====================

class _CatalogTab extends StatefulWidget {
  final FoodService foodService;
  final void Function(Food food, double grams) onPick;

  const _CatalogTab({required this.foodService, required this.onPick});

  @override
  State<_CatalogTab> createState() => _CatalogTabState();
}

class _CatalogTabState extends State<_CatalogTab> {
  final _searchController = TextEditingController();
  List<Food> _foods = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load('');
  }

  Future<void> _load(String query) async {
    setState(() => _loading = true);
    try {
      final foods = await widget.foodService.searchFoods(query);
      if (!mounted) return;
      setState(() {
        _foods = foods;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  Future<void> _askPortion(Food food) async {
    final controller = TextEditingController(text: '100');
    final grams = await showDialog<double>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(food.name),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Por 100g: ${food.caloriesPer100g} kcal · '
                'P ${food.proteinPer100g.toStringAsFixed(1)}g · '
                'C ${food.carbsPer100g.toStringAsFixed(1)}g · '
                'G ${food.fatPer100g.toStringAsFixed(1)}g',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 14),
              TextField(
                controller: controller,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Cantidad en gramos',
                  suffixText: 'g',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () {
                final value = double.tryParse(controller.text.trim());
                if (value != null && value > 0) {
                  Navigator.pop(ctx, value);
                }
              },
              child: const Text('Agregar'),
            ),
          ],
        );
      },
    );

    if (grams != null) {
      widget.onPick(food, grams);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: TextField(
            controller: _searchController,
            onChanged: _load,
            decoration: const InputDecoration(
              hintText: 'Buscar alimento...',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _foods.isEmpty
                  ? const Center(child: Text('Sin resultados'))
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      itemCount: _foods.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: 8),
                      itemBuilder: (_, i) {
                        final food = _foods[i];
                        return Container(
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: ListTile(
                            title: Text(food.name),
                            subtitle: Text(
                              '${food.caloriesPer100g} kcal / 100g'
                              '${food.category != null ? " · ${food.category}" : ""}',
                            ),
                            trailing: const Icon(
                              Icons.add_circle_outline_rounded,
                              color: AppColors.primary,
                            ),
                            onTap: () => _askPortion(food),
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}

// ===================== Tab: Manual =====================

class _ManualTab extends StatefulWidget {
  final Future<void> Function({
    required String name,
    required int calories,
    required double protein,
    required double carbs,
    required double fat,
  }) onSave;

  const _ManualTab({required this.onSave});

  @override
  State<_ManualTab> createState() => _ManualTabState();
}

class _ManualTabState extends State<_ManualTab> {
  final _name = TextEditingController();
  final _cal = TextEditingController();
  final _prot = TextEditingController();
  final _carbs = TextEditingController();
  final _fat = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _cal.dispose();
    _prot.dispose();
    _carbs.dispose();
    _fat.dispose();
    super.dispose();
  }

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _submit() async {
    final name = _name.text.trim();
    final cal = int.tryParse(_cal.text.trim());
    final prot = double.tryParse(_prot.text.trim()) ?? 0;
    final carbs = double.tryParse(_carbs.text.trim()) ?? 0;
    final fat = double.tryParse(_fat.text.trim()) ?? 0;

    if (name.isEmpty || cal == null || cal < 0) {
      _showMessage('Nombre y calorías son obligatorios');
      return;
    }

    setState(() => _saving = true);
    await widget.onSave(
      name: name,
      calories: cal,
      protein: prot,
      carbs: carbs,
      fat: fat,
    );
    if (mounted) setState(() => _saving = false);
  }

  Widget _field(
      TextEditingController c, String hint, {bool number = false}) {
    return TextField(
      controller: c,
      keyboardType: number
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      decoration: InputDecoration(hintText: hint),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Nombre del alimento'),
          const SizedBox(height: 6),
          _field(_name, 'Ej: Sandwich casero'),
          const SizedBox(height: 14),
          const Text('Calorías (kcal)'),
          const SizedBox(height: 6),
          _field(_cal, 'Ej: 350', number: true),
          const SizedBox(height: 14),
          const Text('Proteína (g)'),
          const SizedBox(height: 6),
          _field(_prot, 'Ej: 20', number: true),
          const SizedBox(height: 14),
          const Text('Carbohidratos (g)'),
          const SizedBox(height: 6),
          _field(_carbs, 'Ej: 40', number: true),
          const SizedBox(height: 14),
          const Text('Grasas (g)'),
          const SizedBox(height: 6),
          _field(_fat, 'Ej: 10', number: true),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _saving ? null : _submit,
            child: _saving
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Text('Guardar alimento'),
          ),
        ],
      ),
    );
  }
}
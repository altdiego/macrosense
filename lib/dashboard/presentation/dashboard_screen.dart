import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../features/demo/demo_data.dart';
import '../../features/food/data/food_entry.dart';
import '../../features/food/data/food_service.dart';
import '../../features/food/presentation/add_food_screen.dart';
import '../../features/profile/data/profile_service.dart';
import '../../features/profile/data/user_profile.dart';
import '../../shared/widgets/calorie_ring.dart';
import '../../shared/widgets/shimmer_loading.dart';
import '../../features/water/presentation/water_tracker.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => DashboardScreenState();
}

class DashboardScreenState extends State<DashboardScreen> {
  final _profileService = ProfileService();
  final _foodService = FoodService();

  UserProfile? _profile;
  DailyTotals _totals = const DailyTotals();
  bool _isLoading = true;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    load();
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

  void _changeDate(int delta) {
    setState(() => _selectedDate = _selectedDate.add(Duration(days: delta)));
    load();
  }

  void _goToToday() {
    setState(() => _selectedDate = DateTime.now());
    load();
  }

  Future<void> load({bool silent = false}) async {
    if (!silent) setState(() => _isLoading = true);
    if (DemoMode.isActive) {
      await Future.delayed(const Duration(milliseconds: 400));
      if (!mounted) return;
      setState(() {
        _profile = DemoMode.profile;
        final entries = _isToday
            ? DemoMode.todayEntries
            : DemoMode.last7DaysEntries.where((e) {
                final d = DateTime(e.consumedAt.year, e.consumedAt.month, e.consumedAt.day);
                final sel = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day);
                return d.difference(sel).inDays == 0;
              }).toList();
        _totals = DailyTotals.fromEntries(entries);
        _isLoading = false;
      });
      return;
    }
    final profile = await _profileService.getMyProfile();
    final entries = await _foodService.getEntriesForDay(_selectedDate);
    if (!mounted) return;
    setState(() {
      _profile = profile;
      _totals = DailyTotals.fromEntries(entries);
      _isLoading = false;
    });
  }

  bool get _isToday {
    final now = DateTime.now();
    return _selectedDate.year == now.year &&
        _selectedDate.month == now.month &&
        _selectedDate.day == now.day;
  }

  Future<void> _openAdd() async {
    final added = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AddFoodScreen()),
    );
    if (added == true) load();
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Buenos días';
    if (hour < 19) return 'Buenas tardes';
    return 'Buenas noches';
  }

  double _progress(int consumed, int target) {
    if (target <= 0) return 0;
    return (consumed / target).clamp(0, 1).toDouble();
  }

  Widget _macroChip({
    required String label,
    required int consumed,
    required int target,
    required Color color,
    required IconData icon,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(height: 8),
            Text(
              '$consumed/$target g',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _macroProgressRow({
    required String title,
    required int consumed,
    required int target,
    required String unit,
    required Color color,
  }) {
    final progress = _progress(consumed, target);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 11,
                height: 11,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Text(
                '$consumed / $target $unit',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: color.withValues(alpha: 0.12),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _calorieHeader() {
    final target = _profile!.targetCalories;
    final consumed = _totals.calories;
    final remaining = (target - consumed).clamp(0, target);
    final progress = _progress(consumed, target);
    final pct = (progress * 100).round();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          CalorieRing(
            progress: progress,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$remaining',
                  style: const TextStyle(
                    fontSize: 38,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    letterSpacing: -1.5,
                  ),
                ),
                Text(
                  'kcal restantes',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$pct% de tu meta',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '· $consumed de $target kcal',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('MacroSense'),
        actions: [
          IconButton(
            onPressed: _openAdd,
            icon: const Icon(Icons.add_circle_rounded),
            tooltip: 'Agregar alimento',
            color: AppColors.primary,
          ),
        ],
      ),
      body: _isLoading
          ? const DashboardShimmer()
          : _profile == null
              ? const Center(child: Text('No se encontró el perfil'))
              : SafeArea(
                  top: false,
                  child: RefreshIndicator(
                    onRefresh: () => load(),
                    child: CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        if (DemoMode.isActive)
                          SliverToBoxAdapter(
                            child: Container(
                              margin: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.info_rounded, color: AppColors.primary, size: 18),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Modo demo — los datos no se guardan',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primaryDark,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(24, 8, 24, 100),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${_greeting()},',
                                  style: textTheme.bodyMedium?.copyWith(
                                    fontSize: 14,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _profile!.fullName,
                                  style: textTheme.headlineMedium,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _totals.calories > 0
                                      ? 'Vas muy bien, sigue así'
                                      : 'Aún no has registrado comidas hoy',
                                  style: textTheme.bodyMedium,
                                ),
                                const SizedBox(height: 16),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.white,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: AppColors.border),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        onPressed: () => _changeDate(-1),
                                        icon: const Icon(Icons.chevron_left_rounded, size: 22),
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                                      ),
                                      GestureDetector(
                                        onTap: _goToToday,
                                        child: Text(
                                          _dateLabel,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        onPressed: _isToday ? null : () => _changeDate(1),
                                        icon: const Icon(Icons.chevron_right_rounded, size: 22),
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 22),
                                _calorieHeader(),
                                const SizedBox(height: 16),
                                WaterTracker(key: ValueKey('water_${_selectedDate.toIso8601String()}'), date: _selectedDate),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    _macroChip(
                                      label: 'Proteína',
                                      consumed: _totals.proteinG,
                                      target: _profile!.targetProteinG,
                                      color: AppColors.protein,
                                      icon: Icons.fitness_center_rounded,
                                    ),
                                    const SizedBox(width: 10),
                                    _macroChip(
                                      label: 'Carbs',
                                      consumed: _totals.carbsG,
                                      target: _profile!.targetCarbsG,
                                      color: AppColors.carbs,
                                      icon: Icons.grain_rounded,
                                    ),
                                    const SizedBox(width: 10),
                                    _macroChip(
                                      label: 'Grasas',
                                      consumed: _totals.fatG,
                                      target: _profile!.targetFatG,
                                      color: AppColors.fat,
                                      icon: Icons.opacity_rounded,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 20),
                                _macroProgressRow(
                                  title: 'Proteína',
                                  consumed: _totals.proteinG,
                                  target: _profile!.targetProteinG,
                                  unit: 'g',
color: AppColors.protein,
                          ),
                                const SizedBox(height: 12),
                                _macroProgressRow(
                                  title: 'Carbohidratos',
                                  consumed: _totals.carbsG,
                                  target: _profile!.targetCarbsG,
                                  unit: 'g',
color: AppColors.carbs,
                          ),
                                const SizedBox(height: 12),
                                _macroProgressRow(
                                  title: 'Grasas',
                                  consumed: _totals.fatG,
                                  target: _profile!.targetFatG,
                                  unit: 'g',
color: AppColors.fat,
                          ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }
}
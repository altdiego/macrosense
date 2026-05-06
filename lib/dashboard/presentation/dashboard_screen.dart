import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../features/auth/data/auth_service.dart';
import '../../features/food/data/food_entry.dart';
import '../../features/food/data/food_service.dart';
import '../../features/food/presentation/add_food_screen.dart';
import '../../features/food/presentation/diary_screen.dart';
import '../../features/profile/data/profile_service.dart';
import '../../features/profile/data/user_profile.dart';
import '../../splash/presentation/auth_gate_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _authService = AuthService();
  final _profileService = ProfileService();
  final _foodService = FoodService();

  UserProfile? _profile;
  DailyTotals _totals = const DailyTotals();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    final profile = await _profileService.getMyProfile();
    final entries = await _foodService.getEntriesForDay(DateTime.now());
    if (!mounted) return;
    setState(() {
      _profile = profile;
      _totals = DailyTotals.fromEntries(entries);
      _isLoading = false;
    });
  }

  Future<void> _openAdd() async {
    final added = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AddFoodScreen()),
    );
    if (added == true) _load();
  }

  Future<void> _openDiary() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const DiaryScreen()),
    );
    _load();
  }

  Future<void> _logout() async {
    await _authService.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AuthGateScreen()),
      (_) => false,
    );
  }

  double _progress(int consumed, int target) {
    if (target <= 0) return 0;
    return (consumed / target).clamp(0, 1).toDouble();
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
          SizedBox(
            width: 180,
            height: 180,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 180,
                  height: 180,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 14,
                    strokeCap: StrokeCap.round,
                    backgroundColor:
                        AppColors.primary.withValues(alpha: 0.12),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.primary,
                    ),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$remaining',
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    Text(
                      'kcal restantes',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Has consumido $consumed de $target kcal',
            style: Theme.of(context).textTheme.bodyMedium,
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
            onPressed: _openDiary,
            icon: const Icon(Icons.menu_book_rounded),
            tooltip: 'Diario',
          ),
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAdd,
        icon: const Icon(Icons.add),
        label: const Text('Agregar'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _profile == null
              ? const Center(child: Text('No se encontró el perfil'))
              : SafeArea(
                  child: RefreshIndicator(
                    onRefresh: _load,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding:
                          const EdgeInsets.fromLTRB(24, 8, 24, 100),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Hola', style: textTheme.bodyMedium),
                          const SizedBox(height: 4),
                          Text(
                            _profile!.fullName,
                            style: textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Así va tu progreso diario de macros.',
                            style: textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 22),
                          _calorieHeader(),
                          const SizedBox(height: 20),
                          _macroProgressRow(
                            title: 'Proteína',
                            consumed: _totals.proteinG,
                            target: _profile!.targetProteinG,
                            unit: 'g',
                            color: const Color(0xFFF0A202),
                          ),
                          const SizedBox(height: 12),
                          _macroProgressRow(
                            title: 'Carbohidratos',
                            consumed: _totals.carbsG,
                            target: _profile!.targetCarbsG,
                            unit: 'g',
                            color: const Color(0xFFBF790F),
                          ),
                          const SizedBox(height: 12),
                          _macroProgressRow(
                            title: 'Grasas',
                            consumed: _totals.fatG,
                            target: _profile!.targetFatG,
                            unit: 'g',
                            color: const Color(0xFF8D5A12),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
    );
  }
}
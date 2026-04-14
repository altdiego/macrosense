import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../features/auth/data/auth_service.dart';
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

  UserProfile? _profile;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final profile = await _profileService.getMyProfile();

    if (!mounted) return;

    setState(() {
      _profile = profile;
      _isLoading = false;
    });
  }

  double _progress(int consumed, int target) {
    if (target <= 0) return 0;
    final value = consumed / target;
    return value.clamp(0, 1).toDouble();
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

  Widget _buildRing({
    required double progress,
    required Color color,
    required double size,
    required double strokeWidth,
  }) {
    return SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        value: progress,
        strokeWidth: strokeWidth,
        strokeCap: StrokeCap.round,
        backgroundColor: color.withValues(alpha: 0.12),
        valueColor: AlwaysStoppedAnimation<Color>(color),
      ),
    );
  }

  Widget _macroDonutSummary({
    required int consumedCalories,
    required int consumedProtein,
    required int consumedCarbs,
    required int consumedFiber,
  }) {
    final calorieProgress =
        _progress(consumedCalories, _profile!.targetCalories);
    final proteinProgress =
        _progress(consumedProtein, _profile!.targetProteinG);
    final carbsProgress =
        _progress(consumedCarbs, _profile!.targetCarbsG);
    final fiberProgress =
        _progress(consumedFiber, _profile!.targetFiberG);

    final totalConsumed =
        consumedCalories + consumedProtein + consumedCarbs + consumedFiber;
    final totalTarget = _profile!.targetCalories +
        _profile!.targetProteinG +
        _profile!.targetCarbsG +
        _profile!.targetFiberG;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          SizedBox(
            width: 230,
            height: 230,
            child: Stack(
              alignment: Alignment.center,
              children: [
                _buildRing(
                  progress: calorieProgress,
                  color: const Color(0xFFDB9C14),
                  size: 230,
                  strokeWidth: 16,
                ),
                _buildRing(
                  progress: proteinProgress,
                  color: const Color(0xFFF0A202),
                  size: 190,
                  strokeWidth: 16,
                ),
                _buildRing(
                  progress: carbsProgress,
                  color: const Color(0xFFBF790F),
                  size: 150,
                  strokeWidth: 16,
                ),
                _buildRing(
                  progress: fiberProgress,
                  color: const Color(0xFF8D5A12),
                  size: 110,
                  strokeWidth: 16,
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$totalConsumed',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontSize: 30),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'consumido',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Meta total: $totalTarget',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _legendItem('Calorías', const Color(0xFFDB9C14)),
              _legendItem('Proteína', const Color(0xFFF0A202)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _legendItem('Carbohidratos', const Color(0xFFBF790F)),
              _legendItem('Fibra', const Color(0xFF8D5A12)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _legendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(99),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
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
            onPressed: () async {
              await _authService.signOut();

              if (!mounted) return;

              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (_) => const AuthGateScreen(),
                ),
                (route) => false,
              );
            },
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _profile == null
              ? const Center(child: Text('No se encontró el perfil'))
              : SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hola',
                          style: textTheme.bodyMedium,
                        ),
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
                        const SizedBox(height: 24),

                        // Valores temporales: luego vendrán de food_entries
                        _macroDonutSummary(
                          consumedCalories: 1000,
                          consumedProtein: 40,
                          consumedCarbs: 400,
                          consumedFiber: 5,
                        ),

                        const SizedBox(height: 22),

                        _macroProgressRow(
                          title: 'Calorías',
                          consumed: 1000,
                          target: _profile!.targetCalories,
                          unit: 'kcal',
                          color: const Color(0xFFDB9C14),
                        ),
                        const SizedBox(height: 14),
                        _macroProgressRow(
                          title: 'Proteína',
                          consumed: 40,
                          target: _profile!.targetProteinG,
                          unit: 'g',
                          color: const Color(0xFFF0A202),
                        ),
                        const SizedBox(height: 14),
                        _macroProgressRow(
                          title: 'Carbohidratos',
                          consumed: 400,
                          target: _profile!.targetCarbsG,
                          unit: 'g',
                          color: const Color(0xFFBF790F),
                        ),
                        const SizedBox(height: 14),
                        _macroProgressRow(
                          title: 'Fibra',
                          consumed: 5,
                          target: _profile!.targetFiberG,
                          unit: 'g',
                          color: const Color(0xFF8D5A12),
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }
}
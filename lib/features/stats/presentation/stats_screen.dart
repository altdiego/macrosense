import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../features/demo/demo_data.dart';
import '../../../features/food/data/food_entry.dart';
import '../../../features/food/data/food_service.dart';
import '../../../features/profile/data/profile_service.dart';
import '../../../features/profile/data/user_profile.dart';
import '../../../shared/widgets/shimmer_loading.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => StatsScreenState();
}

class StatsScreenState extends State<StatsScreen> {
  final _foodService = FoodService();
  final _profileService = ProfileService();

  UserProfile? _profile;
  List<FoodEntry> _weekEntries = [];
  Map<String, double> _avgMacros = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() => _isLoading = true);

    UserProfile? profile;
    List<FoodEntry> entries;

    if (DemoMode.isActive) {
      await Future.delayed(const Duration(milliseconds: 400));
      profile = DemoMode.profile;
      entries = DemoMode.last7DaysEntries;
    } else {
      profile = await _profileService.getMyProfile();
      final now = DateTime.now();
      final weekAgo = now.subtract(const Duration(days: 6));
      entries = await _foodService.getEntriesForRange(weekAgo, now);
    }

    if (!mounted) return;

    final Map<String, double> macroSum = {'p': 0, 'c': 0, 'f': 0};
    int totalEntries = 0;

    for (final e in entries) {
      macroSum['p'] = macroSum['p']! + e.proteinG;
      macroSum['c'] = macroSum['c']! + e.carbsG;
      macroSum['f'] = macroSum['f']! + e.fatG;
      totalEntries++;
    }

    final avgCount = totalEntries > 0 ? totalEntries : 1;

    setState(() {
      _profile = profile;
      _weekEntries = entries;
      _avgMacros = {
        'p': macroSum['p']! / avgCount,
        'c': macroSum['c']! / avgCount,
        'f': macroSum['f']! / avgCount,
      };
      _isLoading = false;
    });
  }

  Map<int, int> _caloriesByDay() {
    final now = DateTime.now();
    final result = <int, int>{};
    for (int i = 6; i >= 0; i--) {
      final day = DateTime(now.year, now.month, now.day - i);
      final dayEntries = _weekEntries.where((e) {
        final ed = DateTime(e.consumedAt.year, e.consumedAt.month, e.consumedAt.day);
        return ed.year == day.year && ed.month == day.month && ed.day == day.day;
      });
      final total = dayEntries.fold<int>(0, (s, e) => s + e.calories);
      result[6 - i] = total;
    }
    return result;
  }

  int _streak() {
    final entries = _weekEntries;
    final now = DateTime.now();
    int streak = 0;
    for (int i = 0; i < 7; i++) {
      final day = DateTime(now.year, now.month, now.day - i);
      final hasEntries = entries.any((e) {
        final ed = DateTime(e.consumedAt.year, e.consumedAt.month, e.consumedAt.day);
        return ed.year == day.year && ed.month == day.month && ed.day == day.day;
      });
      if (hasEntries) {
        streak++;
      } else if (i == 0) {
        continue;
      } else {
        break;
      }
    }
    return streak;
  }

  double _compliancePct() {
    if (_profile == null) return 0;
    final calMap = _caloriesByDay();
    int hitDays = 0;
    for (final cal in calMap.values) {
      final target = _profile!.targetCalories;
      if (cal >= target * 0.85 && cal <= target * 1.15) hitDays++;
    }
    return (hitDays / 7 * 100).roundToDouble();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Estadísticas')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              top: false,
              child: RefreshIndicator(
                onRefresh: load,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Últimos 7 días', style: textTheme.headlineMedium),
                      const SizedBox(height: 6),
                      Text(
                        'Resumen de tu progreso nutricional',
                        style: textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 24),

                      _statCards(textTheme),
                      const SizedBox(height: 24),

                      _sectionTitle('Calorías diarias', textTheme),
                      const SizedBox(height: 14),
                      _calorieChart(textTheme),
                      const SizedBox(height: 28),

                      _sectionTitle('Promedio de macros', textTheme),
                      const SizedBox(height: 14),
                      _macroDonut(textTheme),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _sectionTitle(String title, TextTheme textTheme) {
    return Text(title, style: textTheme.titleLarge);
  }

  Widget _statCards(TextTheme textTheme) {
    final streak = _streak();
    final compliance = _compliancePct();
    final totalCal = _weekEntries.fold<int>(0, (s, e) => s + e.calories);
    final avgCal = _weekEntries.isNotEmpty ? (totalCal / 7).round() : 0;

    return Row(
      children: [
      _statCard(
        Icons.local_fire_department_rounded,
        '$avgCal',
        'kcal/día prom.',
        const Color(0xFFF0A202),
      ),
      const SizedBox(width: 10),
      _statCard(
        Icons.check_circle_rounded,
        '${compliance.round()}%',
        'cumplimiento',
        AppColors.success,
      ),
      const SizedBox(width: 10),
      _statCard(
        Icons.bolt_rounded,
        '$streak',
        'días seguidos',
        AppColors.primary,
      ),
      ],
    );
  }

  Widget _statCard(IconData icon, String value, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 10),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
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

  Widget _calorieChart(TextTheme textTheme) {
    final calMap = _caloriesByDay();
    final target = _profile?.targetCalories ?? 2000;
    final maxCal = calMap.values.fold<int>(0, (a, b) => a > b ? a : b).clamp(target, target * 2);
    final days = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];
    final now = DateTime.now();
    final weekdayIndex = (now.weekday - 1) % 7;

    final barGroups = List.generate(7, (i) {
      final cal = calMap[i] ?? 0;
      return BarChartGroupData(
        x: i,
        barRods: [
          BarChartRodData(
            toY: cal.toDouble(),
            color: i == weekdayIndex
                ? AppColors.primary
                : AppColors.primary.withValues(alpha: 0.45),
            width: 18,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(6),
              topRight: Radius.circular(6),
            ),
          ),
          BarChartRodData(
            toY: target.toDouble(),
            color: AppColors.border,
            width: 18,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(6),
              topRight: Radius.circular(6),
            ),
            backDrawRodData: BackgroundBarChartRodData(
              show: true,
              toY: target.toDouble(),
              color: AppColors.border,
            ),
          ),
        ],
      );
    });

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 200,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: maxCal.toDouble() * 1.2,
                barGroups: barGroups,
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        return SideTitleWidget(
                          axisSide: meta.axisSide,
                          child: Text(
                            days[value.toInt() % 7],
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: value.toInt() == weekdayIndex
                                  ? AppColors.primary
                                  : AppColors.textSecondary,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                gridData: const FlGridData(show: false),
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipItem: (group, gIdx, rod, rIdx) {
                      if (rIdx == 1) return null;
                      return BarTooltipItem(
                        '${rod.toY.round()} kcal',
                        TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(width: 6),
              Text('Consumido', style: textTheme.bodySmall),
              const SizedBox(width: 16),
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(width: 6),
              Text('Meta ($target kcal)', style: textTheme.bodySmall),
            ],
          ),
        ],
      ),
    );
  }

  Widget _macroDonut(TextTheme textTheme) {
    final avgP = _avgMacros['p'] ?? 0;
    final avgC = _avgMacros['c'] ?? 0;
    final avgF = _avgMacros['f'] ?? 0;
    final total = avgP + avgC + avgF;
    if (total == 0) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: const Center(
          child: Text('Sin datos suficientes'),
        ),
      );
    }

    final pPct = (avgP / total * 100);
    final cPct = (avgC / total * 100);
    final fPct = (avgF / total * 100);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 180,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 48,
                sections: [
                  PieChartSectionData(
                    value: avgP,
                    color: const Color(0xFFF0A202),
                    title: '${pPct.round()}%',
                    titleStyle: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                    radius: 42,
                  ),
                  PieChartSectionData(
                    value: avgC,
                    color: const Color(0xFFBF790F),
                    title: '${cPct.round()}%',
                    titleStyle: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                    radius: 42,
                  ),
                  PieChartSectionData(
                    value: avgF,
                    color: const Color(0xFF8D5A12),
                    title: '${fPct.round()}%',
                    titleStyle: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                    radius: 42,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _macroLegend('Proteína', avgP, 'g', const Color(0xFFF0A202)),
          const SizedBox(height: 6),
          _macroLegend('Carbohidratos', avgC, 'g', const Color(0xFFBF790F)),
          const SizedBox(height: 6),
          _macroLegend('Grasas', avgF, 'g', const Color(0xFF8D5A12)),
        ],
      ),
    );
  }

  Widget _macroLegend(String label, double value, String unit, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(label, style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          )),
        ),
        Text(
          '${value.toStringAsFixed(0)} $unit',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
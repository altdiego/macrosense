import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../data/water_service.dart';

class WaterTracker extends StatefulWidget {
  final DateTime date;
  const WaterTracker({super.key, required this.date});

  @override
  State<WaterTracker> createState() => _WaterTrackerState();
}

class _WaterTrackerState extends State<WaterTracker> {
  int _glasses = 0;
  int _goal = 8;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(WaterTracker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.date != widget.date) _load();
  }

  Future<void> _load() async {
    final glasses = await WaterService.getGlasses(widget.date);
    final goal = await WaterService.getGoal();
    if (!mounted) return;
    setState(() {
      _glasses = glasses;
      _goal = goal;
      _loading = false;
    });
  }

  Future<void> _addGlass() async {
    setState(() => _glasses++);
    await WaterService.setGlasses(widget.date, _glasses);
  }

  Future<void> _removeGlass() async {
    if (_glasses <= 0) return;
    setState(() => _glasses--);
    await WaterService.setGlasses(widget.date, _glasses);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const SizedBox(height: 80, child: Center(child: CircularProgressIndicator(strokeWidth: 2)));
    }

    final progress = _goal > 0 ? (_glasses / _goal).clamp(0.0, 1.0) : 0.0;
    final liters = (_glasses * 0.25).toStringAsFixed(1);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFF2196F3).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.water_drop_rounded, color: Color(0xFF2196F3), size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text('Hidratación', style: Theme.of(context).textTheme.titleMedium),
              ),
              Text(
                '$liters L',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF2196F3),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: const Color(0xFF2196F3).withValues(alpha: 0.12),
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF2196F3)),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                '$_glasses / $_goal vasos',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onLongPress: _removeGlass,
                child: IconButton(
                  onPressed: _removeGlass,
                  icon: const Icon(Icons.remove_circle_outline_rounded),
                  color: _glasses > 0 ? const Color(0xFF2196F3) : AppColors.border,
                  iconSize: 28,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                ),
              ),
              GestureDetector(
                onTap: _addGlass,
                child: const Icon(
                  Icons.add_circle_rounded,
                  color: Color(0xFF2196F3),
                  size: 28,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
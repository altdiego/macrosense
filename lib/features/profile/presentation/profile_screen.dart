import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/macro_calculator.dart';
import '../../auth/data/auth_service.dart';
import '../../../features/demo/demo_data.dart';
import '../../../splash/presentation/auth_gate_screen.dart';
import '../data/profile_service.dart';
import '../data/user_profile.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => ProfileScreenState();
}

class ProfileScreenState extends State<ProfileScreen> {
  final _authService = AuthService();
  final _profileService = ProfileService();

  UserProfile? _profile;
  bool _isLoading = true;
  bool _isEditing = false;
  bool _isSaving = false;

  late final TextEditingController _weightController;
  late final TextEditingController _heightController;
  late int _selectedAge;
  late String _selectedGender;
  late String _selectedActivity;

  @override
  void initState() {
    super.initState();
    _weightController = TextEditingController();
    _heightController = TextEditingController();
    _selectedAge = 25;
    _selectedGender = 'male';
    _selectedActivity = 'moderate';
    load();
  }

  @override
  void dispose() {
    _weightController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  Future<void> load({bool silent = false}) async {
    if (!silent) setState(() => _isLoading = true);
    if (DemoMode.isActive) {
      final profile = DemoMode.profile;
      if (!mounted) return;
      setState(() {
        _profile = profile;
        _weightController.text = profile.weightKg.toStringAsFixed(1);
        _heightController.text = profile.heightCm.toStringAsFixed(0);
        _selectedAge = profile.age;
        _selectedGender = profile.gender;
        _selectedActivity = profile.activityLevel;
        _isLoading = false;
      });
      return;
    }
    final profile = await _profileService.getMyProfile();
    if (!mounted) return;
    setState(() {
      _profile = profile;
      _weightController.text = profile?.weightKg.toStringAsFixed(1) ?? '';
      _heightController.text = profile?.heightCm.toStringAsFixed(0) ?? '';
      _selectedAge = profile?.age ?? 25;
      _selectedGender = profile?.gender ?? 'male';
      _selectedActivity = profile?.activityLevel ?? 'moderate';
      _isLoading = false;
    });
  }

  Future<void> _saveProfile() async {
    final height = double.tryParse(_heightController.text.trim());
    final weight = double.tryParse(_weightController.text.trim());

    if (height == null || weight == null) {
      _showMessage('Completa los campos correctamente');
      return;
    }

    if (height < 100 || height > 250) {
      _showMessage('Altura inválida');
      return;
    }

    if (weight < 25 || weight > 300) {
      _showMessage('Peso inválido');
      return;
    }

    setState(() => _isSaving = true);

    try {
      final result = MacroCalculator.calculate(
        age: _selectedAge,
        heightCm: height,
        weightKg: weight,
        gender: _selectedGender,
        activityLevel: _selectedActivity,
      );

      final updated = _profile!.copyWith(
        age: _selectedAge,
        heightCm: height,
        weightKg: weight,
        gender: _selectedGender,
        activityLevel: _selectedActivity,
        targetCalories: result.calories,
        targetProteinG: result.proteinG,
        targetCarbsG: result.carbsG,
        targetFatG: result.fatG,
      );

      await _profileService.saveProfile(updated);
      if (!mounted) return;
      setState(() {
        _profile = updated;
        _isEditing = false;
        _isSaving = false;
      });
      _showMessage('Perfil actualizado');
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      _showMessage('No fue posible guardar');
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('¿Estás seguro que quieres salir?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Salir'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    if (DemoMode.isActive) {
      DemoMode.reset();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const AuthGateScreen()),
        (_) => false,
      );
      return;
    }

    await _authService.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AuthGateScreen()),
      (_) => false,
    );
  }

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  String _activityLabel(String key) => switch (key) {
        'low' => 'Baja',
        'moderate' => 'Moderada',
        'high' => 'Alta',
        _ => key,
      };

  Widget _avatar(String name) {
    final initials = name
        .trim()
        .split(' ')
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0].toUpperCase())
        .join();

    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primaryDark],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Text(
          initials.isEmpty ? '?' : initials,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 26,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }

  Widget _infoCard(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary, size: 22),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _goalRow(String label, int value, String unit, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodyLarge),
          ),
          Text(
            '$value $unit',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge,
      ),
    );
  }

  Widget _activitySelector() {
    const items = [('low', 'Baja'), ('moderate', 'Moderada'), ('high', 'Alta')];
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: items.map((item) {
          final isSelected = _selectedActivity == item.$1;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedActivity = item.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  item.$2,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : AppColors.textPrimary,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Perfil'),
        actions: [
          if (_profile != null && !_isEditing)
            TextButton(
              onPressed: () => setState(() => _isEditing = true),
              child: const Text('Editar'),
            ),
          if (_isEditing)
            TextButton(
              onPressed: _isSaving ? null : _saveProfile,
              child: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Guardar'),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _profile == null
              ? const Center(child: Text('No se encontró el perfil'))
              : SafeArea(
                  top: false,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(child: _avatar(_profile!.fullName)),
                        const SizedBox(height: 14),
                        Center(
                          child: Text(
                            _profile!.fullName,
                            style: textTheme.headlineMedium,
                          ),
                        ),
                        const SizedBox(height: 28),

                        _sectionTitle('Datos personales'),

                        if (_isEditing) ...[
                          _buildLabel('Edad'),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<int>(
                            initialValue: _selectedAge,
                            decoration: const InputDecoration(),
                            items: List.generate(
                              82,
                              (index) => DropdownMenuItem(
                                value: index + 18,
                                child: Text('${index + 18} años'),
                              ),
                            ),
                            onChanged: (v) => setState(() => _selectedAge = v ?? 25),
                          ),
                          const SizedBox(height: 14),
                          _buildLabel('Altura (cm)'),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _heightController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(hintText: 'Ej: 175'),
                          ),
                          const SizedBox(height: 14),
                          _buildLabel('Peso (kg)'),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _weightController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(hintText: 'Ej: 72.5'),
                          ),
                          const SizedBox(height: 14),
                          _buildLabel('Género'),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<String>(
                            initialValue: _selectedGender,
                            decoration: const InputDecoration(),
                            items: const [
                              DropdownMenuItem(value: 'male', child: Text('Masculino')),
                              DropdownMenuItem(value: 'female', child: Text('Femenino')),
                            ],
                            onChanged: (v) => setState(() => _selectedGender = v ?? 'male'),
                          ),
                          const SizedBox(height: 14),
                          _buildLabel('Nivel de actividad física'),
                          const SizedBox(height: 8),
                          _activitySelector(),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.info_outline_rounded, color: AppColors.primaryDark, size: 20),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Al guardar, tus metas se recalcularán automáticamente.',
                                    style: textTheme.bodySmall,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ] else
                          GridView.count(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisCount: 2,
                            mainAxisSpacing: 10,
                            crossAxisSpacing: 10,
                            childAspectRatio: 1.4,
                            children: [
                              _infoCard(Icons.cake_rounded, 'Edad', '${_profile!.age} años'),
                              _infoCard(Icons.height_rounded, 'Altura', '${_profile!.heightCm.toStringAsFixed(0)} cm'),
                              _infoCard(Icons.monitor_weight_rounded, 'Peso', '${_profile!.weightKg.toStringAsFixed(1)} kg'),
                              _infoCard(Icons.directions_run_rounded, 'Actividad', _activityLabel(_profile!.activityLevel)),
                            ],
                          ),

                        const SizedBox(height: 8),
                        _sectionTitle('Metas diarias'),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            children: [
                              _goalRow('Calorías', _profile!.targetCalories, 'kcal', AppColors.primary),
                              const Divider(height: 20),
                              _goalRow('Proteína', _profile!.targetProteinG, 'g', const Color(0xFFF0A202)),
                              _goalRow('Carbohidratos', _profile!.targetCarbsG, 'g', const Color(0xFFBF790F)),
                              _goalRow('Grasas', _profile!.targetFatG, 'g', const Color(0xFF8D5A12)),
                            ],
                          ),
                        ),

                        const SizedBox(height: 28),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: _logout,
                            icon: const Icon(Icons.logout_rounded, color: AppColors.error),
                            label: const Text('Cerrar sesión', style: TextStyle(color: AppColors.error)),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: AppColors.error),
                              minimumSize: const Size(double.infinity, 52),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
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
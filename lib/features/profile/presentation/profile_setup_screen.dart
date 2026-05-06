import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/macro_calculator.dart';
import '../../auth/data/auth_service.dart';
import '../../../splash/presentation/auth_gate_screen.dart';
import '../data/profile_service.dart';
import '../data/user_profile.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _authService = AuthService();
  final _profileService = ProfileService();

  final _fullNameController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();

  int _selectedAge = 25;
  String _selectedGender = 'male';
  String _selectedActivity = 'moderate';
  bool _isLoading = false;

  @override
  void dispose() {
    _fullNameController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    final user = _authService.currentUser;

    if (user == null) {
      _showMessage('No hay sesión activa');
      return;
    }

    final fullName = _fullNameController.text.trim();
    final height = double.tryParse(_heightController.text.trim());
    final weight = double.tryParse(_weightController.text.trim());

    if (fullName.isEmpty || height == null || weight == null) {
      _showMessage('Completa todos los campos correctamente');
      return;
    }

    if (fullName.length < 3) {
      _showMessage('Ingresa tu nombre completo');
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

    setState(() => _isLoading = true);

    try {
      final result = MacroCalculator.calculate(
        age: _selectedAge,
        heightCm: height,
        weightKg: weight,
        gender: _selectedGender,
        activityLevel: _selectedActivity,
      );

      final profile = UserProfile(
        id: user.id,
        fullName: fullName,
        age: _selectedAge,
        heightCm: height,
        weightKg: weight,
        gender: _selectedGender,
        activityLevel: _selectedActivity,
        targetCalories: result.calories,
        targetProteinG: result.proteinG,
        targetCarbsG: result.carbsG,
        targetFatG: result.fatG, // 👈 cambia targetFiberG por targetFatG
      );

      await _profileService.saveProfile(profile);

      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const AuthGateScreen()),
        (route) => false,
      );
    } catch (_) {
      _showMessage('No fue posible guardar el perfil');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _buildLabel(String text, BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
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
              onTap: () {
                setState(() => _selectedActivity = item.$1);
              },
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

  Future<void> _handleAbort() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('¿Salir?'),
          content: const Text(
            'Si sales ahora, tendrás que completar tu perfil después.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Salir'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    await _authService.signOut();

    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AuthGateScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tu perfil'),
        actions: [
          TextButton(onPressed: _handleAbort, child: const Text('Salir')),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Completa tu perfil', style: textTheme.headlineMedium),
                  const SizedBox(height: 8),
                  Text(
                    'Usaremos estos datos para calcular tus metas nutricionales iniciales.',
                    style: textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 28),

                  _buildLabel('Nombre completo', context),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _fullNameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      hintText: 'Ej: Diego Riveros',
                    ),
                  ),

                  const SizedBox(height: 18),

                  _buildLabel('Edad', context),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<int>(
                    value: _selectedAge,
                    decoration: const InputDecoration(),
                    items: List.generate(
                      82,
                      (index) => DropdownMenuItem(
                        value: index + 18,
                        child: Text('${index + 18} años'),
                      ),
                    ),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _selectedAge = value);
                      }
                    },
                  ),

                  const SizedBox(height: 18),

                  _buildLabel('Altura (cm)', context),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _heightController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(hintText: 'Ej: 175'),
                  ),

                  const SizedBox(height: 18),

                  _buildLabel('Peso (kg)', context),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _weightController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(hintText: 'Ej: 72.5'),
                  ),

                  const SizedBox(height: 18),

                  _buildLabel('Género', context),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _selectedGender,
                    decoration: const InputDecoration(),
                    items: const [
                      DropdownMenuItem(value: 'male', child: Text('Masculino')),
                      DropdownMenuItem(
                        value: 'female',
                        child: Text('Femenino'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _selectedGender = value);
                      }
                    },
                  ),

                  const SizedBox(height: 18),

                  _buildLabel('Nivel de actividad física', context),
                  const SizedBox(height: 8),
                  _activitySelector(),

                  const SizedBox(height: 30),

                  ElevatedButton(
                    onPressed: _isLoading ? null : _saveProfile,
                    child: _isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : const Text('Guardar y continuar'),
                  ),

                  const SizedBox(height: 16),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          color: AppColors.primaryDark,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Tus metas serán una estimación inicial. Luego podremos ajustarlas.',
                            style: textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

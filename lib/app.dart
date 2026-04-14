import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'splash/presentation/auth_gate_screen.dart';

class MacroSenseApp extends StatelessWidget {
  const MacroSenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MacroSense',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const AuthGateScreen(),
    );
  }
}
import 'package:flutter/material.dart';
import '../features/calculator/presentation/screens/calculator_screen.dart';
import '../features/rates/presentation/screens/rates_screen.dart';
import '../features/settings/presentation/screens/settings_screen.dart';
import 'bottom_nav_bar.dart';

/// Pantalla principal con Bottom Navigation
/// Maneja la navegación entre las 3 pantallas principales
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  // Lista de pantallas
  final List<Widget> _screens = const [
    CalculatorScreen(),  // Índice 0 - Primera pantalla
    RatesScreen(),       // Índice 1
    SettingsScreen(),    // Índice 2
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}
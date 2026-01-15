import 'package:flutter/material.dart';

// Screens
import '../features/calculator/presentation/screens/calculator_screen.dart';
import '../features/rates/presentation/screens/rates_screen.dart';
import '../features/settings/presentation/screens/settings_screen.dart';

/// Maneja todas las rutas de navegación de la app
class AppRouter {
  AppRouter._(); // Constructor privado

  // Nombres de rutas
  static const String calculator = '/calculator';
  static const String rates = '/rates';
  static const String settings = '/settings';

  // Mapa de rutas
  static Map<String, WidgetBuilder> get routes {
    return {
      calculator: (context) => const CalculatorScreen(),
      rates: (context) => const RatesScreen(),
      settings: (context) => const SettingsScreen(),
    };
  }

  // Navegación con animación personalizada
  
  /// Navegar a una pantalla con slide desde la derecha
  static void navigateToWithSlide(
    BuildContext context,
    Widget screen,
  ) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => screen,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeInOut;
          
          var tween = Tween(begin: begin, end: end).chain(
            CurveTween(curve: curve),
          );
          
          var offsetAnimation = animation.drive(tween);
          
          return SlideTransition(
            position: offsetAnimation,
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  /// Navegar a una pantalla con fade
  static void navigateToWithFade(
    BuildContext context,
    Widget screen,
  ) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => screen,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 200),
      ),
    );
  }

  /// Reemplazar pantalla actual (sin poder volver atrás)
  static void replaceWith(
    BuildContext context,
    String routeName,
  ) {
    Navigator.pushReplacementNamed(context, routeName);
  }

  /// Volver a la pantalla anterior
  static void pop(BuildContext context) {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  /// Volver a la pantalla raíz (limpiar stack de navegación)
  static void popToRoot(BuildContext context) {
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  /// Navegar y limpiar todo el stack
  static void navigateAndClearStack(
    BuildContext context,
    String routeName,
  ) {
    Navigator.pushNamedAndRemoveUntil(
      context,
      routeName,
      (route) => false,
    );
  }
}
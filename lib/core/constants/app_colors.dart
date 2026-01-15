import 'package:flutter/material.dart';

/// Colores de la aplicación basados en Cashea.app
class AppColors {
  AppColors._(); // Constructor privado para evitar instancias

  // Colores primarios (Tema claro)
  static const Color primaryYellow = Color(0xFFFFE600); // Amarillo Cashea
  static const Color primaryBlack = Color(0xFF1A1A1A);
  static const Color primaryWhite = Color(0xFFFFFFFF);
  
  // Colores secundarios
  static const Color lightGrey = Color(0xFFF5F5F5);
  static const Color mediumGrey = Color(0xFF9E9E9E);
  static const Color darkGrey = Color(0xFF424242);
  
  // Colores de estado
  static const Color successGreen = Color(0xFF00C853);
  static const Color errorRed = Color(0xFFFF3B30);
  static const Color warningOrange = Color(0xFFFF9800);
  static const Color infoBlue = Color(0xFF2196F3);
  
  // Colores de indicadores de cambio
  static const Color rateUp = successGreen;
  static const Color rateDown = errorRed;
  static const Color rateNeutral = mediumGrey;
  
  // Tema oscuro
  static const Color darkBackground = Color(0xFF121212);
  static const Color darkSurface = Color(0xFF1E1E1E);
  static const Color darkCard = Color(0xFF2C2C2C);
  
  // Colores de texto
  static const Color textPrimary = primaryBlack;
  static const Color textSecondary = mediumGrey;
  static const Color textOnYellow = primaryBlack;
  static const Color textOnDark = primaryWhite;
  
  // Colores de texto (tema oscuro)
  static const Color darkTextPrimary = primaryWhite;
  static const Color darkTextSecondary = Color(0xFFB0B0B0);
}
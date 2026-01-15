import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Estilos de texto de la aplicación
class AppTextStyles {
  AppTextStyles._();

  // Familia de fuente base
  static const String _fontFamily = 'Poppins';

  // Títulos grandes
  static const TextStyle h1 = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
    letterSpacing: -0.5,
  );

  static const TextStyle h2 = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
    letterSpacing: -0.3,
  );

  static const TextStyle h3 = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    letterSpacing: -0.2,
  );

  // Cuerpo de texto
  static const TextStyle bodyLarge = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.5,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.4,
  );

  static const TextStyle bodySmall = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.3,
  );

  // Botones
  static const TextStyle button = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    letterSpacing: 0.5,
  );

  // Números/Tasas (grande y prominente)
  static const TextStyle rateDisplay = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
    letterSpacing: -0.5,
  );

  // Moneda/Código ISO
  static const TextStyle currencyCode = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
    letterSpacing: 0.3,
  );

  // Indicador de cambio
  static const TextStyle changeIndicator = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
  );

  // Caption/Subtítulos
  static const TextStyle caption = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  // Tema oscuro
  static TextStyle get h1Dark => h1.copyWith(color: AppColors.darkTextPrimary);
  static TextStyle get h2Dark => h2.copyWith(color: AppColors.darkTextPrimary);
  static TextStyle get h3Dark => h3.copyWith(color: AppColors.darkTextPrimary);
  static TextStyle get bodyLargeDark => bodyLarge.copyWith(color: AppColors.darkTextPrimary);
  static TextStyle get bodyMediumDark => bodyMedium.copyWith(color: AppColors.darkTextPrimary);
  static TextStyle get bodySmallDark => bodySmall.copyWith(color: AppColors.darkTextSecondary);
  static TextStyle get rateDisplayDark => rateDisplay.copyWith(color: AppColors.darkTextPrimary);
}
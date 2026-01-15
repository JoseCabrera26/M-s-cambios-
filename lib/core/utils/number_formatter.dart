import 'dart:math';

import 'package:intl/intl.dart';

/// Utilidades para formateo de números (tasas, montos, etc.)
class NumberFormatter {
  NumberFormatter._(); // Constructor privado

  /// Formatea un número como moneda con símbolo
  /// Ejemplo: 36.50 -> "36.50 Bs"
  static String formatCurrency(
    double value, {
    String symbol = 'Bs',
    int decimalDigits = 2,
    bool showSymbol = true,
  }) {
    final formatter = NumberFormat.currency(
      symbol: showSymbol ? symbol : '',
      decimalDigits: decimalDigits,
      locale: 'es_VE',
    );
    return formatter.format(value).trim();
  }

  /// Formatea un número con separadores de miles
  /// Ejemplo: 3650000 -> "3,650,000"
  static String formatWithThousands(
    double value, {
    int decimalDigits = 2,
  }) {
    final formatter = NumberFormat('#,##0${decimalDigits > 0 ? '.' + '0' * decimalDigits : ''}', 'es_VE');
    return formatter.format(value);
  }

  /// Formatea una tasa de cambio con formato estándar
  /// Ejemplo: 36.5045 -> "36.50"
  static String formatRate(
    double rate, {
    int decimalDigits = 2,
  }) {
    return rate.toStringAsFixed(decimalDigits);
  }

  /// Formatea un porcentaje de cambio
  /// Ejemplo: 0.0125 -> "+1.25%", -0.0325 -> "-3.25%"
  static String formatPercentageChange(double change) {
    final percentage = (change * 100).toStringAsFixed(2);
    final sign = change >= 0 ? '+' : '';
    return '$sign$percentage%';
  }

  /// Formatea un número pequeño con más decimales si es necesario
  /// Útil para monedas con valores muy bajos (ej: Peso Colombiano = 0.0092 Bs)
  static String formatSmallNumber(double value) {
    if (value >= 1) {
      return formatRate(value, decimalDigits: 2);
    } else if (value >= 0.01) {
      return formatRate(value, decimalDigits: 4);
    } else {
      return formatRate(value, decimalDigits: 6);
    }
  }

  /// Formatea un monto según el código de moneda
  /// Aplica formato apropiado basado en la moneda
  static String formatAmount(
    double amount,
    String currencyCode, {
    bool showSymbol = true,
  }) {
    String symbol;
    int decimals;

    switch (currencyCode.toUpperCase()) {
      case 'USD':
        symbol = '\$';
        decimals = 2;
        break;
      case 'EUR':
        symbol = '€';
        decimals = 2;
        break;
      case 'VES':
        symbol = 'Bs';
        decimals = 2;
        break;
      case 'CLP':
        symbol = '\$';
        decimals = 0; // Peso chileno no usa decimales
        break;
      case 'ARS':
        symbol = '\$';
        decimals = 2;
        break;
      case 'COP':
        symbol = '\$';
        decimals = 0; // Peso colombiano no usa decimales
        break;
      default:
        symbol = '';
        decimals = 2;
    }

    return formatCurrency(
      amount,
      symbol: symbol,
      decimalDigits: decimals,
      showSymbol: showSymbol,
    );
  }

  /// Parsea un string a double de forma segura
  /// Retorna 0.0 si no puede parsear
  static double parseDouble(String value) {
    try {
      // Remover símbolos de moneda y espacios
      String cleaned = value.replaceAll(RegExp(r'[^\d.,\-]'), '');
      // Reemplazar coma por punto
      cleaned = cleaned.replaceAll(',', '.');
      return double.parse(cleaned);
    } catch (e) {
      return 0.0;
    }
  }

  /// Compacta números grandes
  /// Ejemplo: 1500000 -> "1.5M", 2500 -> "2.5K"
  static String compactNumber(double value) {
    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)}M';
    } else if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(1)}K';
    } else {
      return formatRate(value);
    }
  }

  /// Valida que un string sea un número válido
  static bool isValidNumber(String value) {
    if (value.isEmpty) return false;
    try {
      parseDouble(value);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Limita decimales de un double
  static double limitDecimals(double value, int decimals) {
    final mod = pow(10, decimals);
    return ((value * mod).round().toDouble() / mod);
  }

  /// Convierte string con formato de moneda a double
  /// Ejemplo: "Bs 3,650.50" -> 3650.50
  static double currencyToDouble(String currencyString) {
    // Remover todo excepto dígitos, punto y coma
    String cleaned = currencyString.replaceAll(RegExp(r'[^\d.,]'), '');
    // Detectar si usa coma como decimal (formato europeo)
    if (cleaned.contains(',') && !cleaned.contains('.')) {
      cleaned = cleaned.replaceAll(',', '.');
    } else {
      // Remover separadores de miles (comas)
      cleaned = cleaned.replaceAll(',', '');
    }
    return parseDouble(cleaned);
  }
}


import 'package:flutter/material.dart';
import 'package:tasas_cambio_ve/features/rates/presentation/providers/rates_provider.dart';

/// Provider para la calculadora con operaciones matemáticas
/// Permite: conversión de monedas + operaciones (+, -, ×, ÷)
class CalculatorProvider with ChangeNotifier {
  final RatesProvider ratesProvider;

  // Monedas seleccionadas
  String _fromCurrency = 'USD';  // USD por defecto
  String _toCurrency = 'VES';    // VES por defecto
  
  // Display y operaciones
  String _displayValue = '1';     // Mostrar 1 por defecto
  String _previousValue = '';
  String _operation = '';
  bool _shouldResetDisplay = false;
  
  // Resultado de conversión
  double _conversionResult = 0.0;

  // Getters
  String get fromCurrency => _fromCurrency;
  String get toCurrency => _toCurrency;
  String get displayValue => _displayValue;
  double get conversionResult => _conversionResult;
  String get operation => _operation;

  /// Constructor
  CalculatorProvider({required this.ratesProvider}) {
    // Calcular conversión inicial (1 USD a VES)
    _updateConversion();
  }

  /// Lista de monedas disponibles
  List<String> get availableCurrencies {
    final currencies = ratesProvider.rates.map((rate) => rate.currencyCode).toList();
    
    if (!currencies.contains('VES')) {
      currencies.insert(0, 'VES');
    }
    
    return currencies.toSet().toList();
  }

  /// Obtener nombre de moneda
  String getCurrencyName(String code) {
    if (code == 'VES') return 'Bolívar';
    final rate = ratesProvider.getRate(code);
    return rate?.currencyName ?? code;
  }

  /// Obtener asset de bandera
  String? getCurrencyFlag(String code) {
    if (code == 'VES') return 'assets/images/flags/ve.png';
    final rate = ratesProvider.getRate(code);
    return rate?.flagAsset;
  }

  /// Presionar número
  void pressNumber(String number) {
    if (_shouldResetDisplay) {
      _displayValue = number;
      _shouldResetDisplay = false;
    } else {
      // Evitar múltiples puntos decimales
      if (number == '.' && _displayValue.contains('.')) return;
      
      // Limitar a 12 dígitos
      if (_displayValue.replaceAll('.', '').length >= 12) return;
      
      // Evitar ceros a la izquierda
      if (_displayValue == '0' && number != '.') {
        _displayValue = number;
      } else {
        _displayValue += number;
      }
    }
    
    _updateConversion();
    notifyListeners();
  }

  /// Presionar operación (+, -, ×, ÷)
  void pressOperation(String op) {
    if (_previousValue.isEmpty) {
      // Primera operación
      _previousValue = _displayValue;
      _operation = op;
      _shouldResetDisplay = true;
    } else {
      // Calcular resultado de operación anterior
      _calculateResult();
      _operation = op;
      _shouldResetDisplay = true;
    }
    notifyListeners();
  }

  /// Presionar igual (=)
  void pressEquals() {
    if (_previousValue.isNotEmpty && _operation.isNotEmpty) {
      _calculateResult();
      _previousValue = '';
      _operation = '';
      _shouldResetDisplay = true;
      notifyListeners();
    }
  }

  /// Calcular resultado de operación
  void _calculateResult() {
    final prev = double.tryParse(_previousValue) ?? 0;
    final current = double.tryParse(_displayValue) ?? 0;
    double result = 0;

    switch (_operation) {
      case '+':
        result = prev + current;
        break;
      case '-':
        result = prev - current;
        break;
      case '×':
        result = prev * current;
        break;
      case '÷':
        if (current != 0) {
          result = prev / current;
        } else {
          _displayValue = 'Error';
          _updateConversion();
          return;
        }
        break;
    }

    // Formatear resultado (máximo 8 decimales)
    if (result == result.toInt()) {
      _displayValue = result.toInt().toString();
    } else {
      _displayValue = result.toStringAsFixed(8)
          .replaceAll(RegExp(r'0+$'), '')
          .replaceAll(RegExp(r'\.$'), '');
    }
    
    _previousValue = _displayValue;
    _updateConversion();
  }

  /// Limpiar display (CE - Clear Entry)
  void clearEntry() {
    _displayValue = '0';
    _shouldResetDisplay = false;
    _updateConversion();
    notifyListeners();
  }

  /// Limpiar todo (C - Clear All)
  void clearAll() {
    _displayValue = '0';
    _previousValue = '';
    _operation = '';
    _shouldResetDisplay = false;
    _updateConversion();
    notifyListeners();
  }

  /// Borrar último dígito (⌫ - Backspace)
  void backspace() {
    if (_displayValue.length > 1) {
      _displayValue = _displayValue.substring(0, _displayValue.length - 1);
    } else {
      _displayValue = '0';
    }
    _updateConversion();
    notifyListeners();
  }

  /// Cambiar moneda origen
  void setFromCurrency(String currency) {
    if (_fromCurrency == currency) return;
    
    // Si selecciona la misma que el destino, intercambiar
    if (currency == _toCurrency) {
      _toCurrency = _fromCurrency;
    }
    
    _fromCurrency = currency;
    _updateConversion();
    notifyListeners();
  }

  /// Cambiar moneda destino
  void setToCurrency(String currency) {
    if (_toCurrency == currency) return;
    
    // Si selecciona la misma que el origen, intercambiar
    if (currency == _fromCurrency) {
      _fromCurrency = _toCurrency;
    }
    
    _toCurrency = currency;
    _updateConversion();
    notifyListeners();
  }

  /// Intercambiar monedas (botón swap)
  void swapCurrencies() {
    final temp = _fromCurrency;
    _fromCurrency = _toCurrency;
    _toCurrency = temp;
    
    _updateConversion();
    notifyListeners();
  }

  /// Actualizar conversión con tasas reales
  void _updateConversion() {
    final value = double.tryParse(_displayValue) ?? 0;
    
    if (value == 0 || _displayValue == 'Error') {
      _conversionResult = 0;
      return;
    }

    // Obtener tasas
    final fromRate = _getRate(_fromCurrency);
    final toRate = _getRate(_toCurrency);

    if (fromRate == null || toRate == null) {
      _conversionResult = 0;
      return;
    }

    // Calcular conversión
    // Primero convertir a VES, luego a la moneda destino
    final amountInVes = value * fromRate;
    _conversionResult = amountInVes / toRate;
  }

  /// Obtener tasa de una moneda
  /// Retorna cuántos Bolívares vale 1 unidad de la moneda
  double? _getRate(String currencyCode) {
    if (currencyCode == 'VES') {
      return 1.0; // 1 Bolívar = 1 Bolívar
    }

    final rate = ratesProvider.getRate(currencyCode);
    if (rate == null) return null;

    // Usar sellRate (Venta ASK) que es la oficial
    return rate.sellRate;
  }

  /// Refrescar tasas (cuando se actualizan en RatesProvider)
  void refreshRates() {
    _updateConversion();
    notifyListeners();
  }
}
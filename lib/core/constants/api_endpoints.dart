import 'package:flutter/foundation.dart';

/// Endpoints de las APIs utilizadas en la aplicación
class ApiEndpoints {
  ApiEndpoints._(); // Constructor privado

  // URLs base de las APIs
  static const String bcvBaseUrl = 'https://www.bcv.org.ve';
  static const String binanceBaseUrl = 'https://api.binance.com';
  static const String exchangeRateApiBaseUrl = 'https://api.exchangerate-api.com/v4';
  static const String fixerApiBaseUrl = 'https://api.fixer.io';
  
  // Endpoints específicos
  
  /// BCV - Banco Central de Venezuela
  /// Nota: El BCV no tiene API pública oficial, se hace web scraping
  static const String bcvDollarRate = '$bcvBaseUrl/';
  
  /// Binance - Para obtener precio de USDT en Bs
  /// Parámetro: symbol=USDTVES
  static const String binanceTickerPrice = '$binanceBaseUrl/api/v3/ticker/price';
  
  /// ExchangeRate-API - Tasas de cambio globales (plan gratuito)
  /// Parámetros: base currency (ej: USD, EUR)
  static String exchangeRateLatest(String baseCurrency) {
    return '$exchangeRateApiBaseUrl/latest/$baseCurrency';
  }
  
  /// Fixer.io - API de respaldo para tasas
  /// Requiere API key (plan gratuito disponible)
  static const String fixerLatest = '$fixerApiBaseUrl/latest';
  
  // Configuración de timeouts
  static const Duration connectionTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 10);
  
  // Configuración de reintentos
  static const int maxRetries = 3;
  static const Duration retryDelay = Duration(seconds: 2);
  
  // Headers comunes
  static Map<String, String> get commonHeaders => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    'User-Agent': 'TasasCambioVE/1.0.0',
  };
  
  // API Keys (deben configurarse como variables de entorno en producción)
  static String? get fixerApiKey {
    // TODO: Configurar con variable de entorno
    // return Platform.environment['FIXER_API_KEY'];
    if (kDebugMode) {
      return null; // Usar en desarrollo sin key
    }
    return null;
  }
  
  // Símbolos de monedas para Binance
  static const String binanceUsdtVes = 'USDTVES'; // USDT/Bs
  static const String binanceUsdtUsd = 'USDTUSD'; // USDT/USD
  
  // Códigos de monedas ISO
  static const String usdCode = 'USD';
  static const String eurCode = 'EUR';
  static const String vesCode = 'VES'; // Bolívar venezolano
  static const String clpCode = 'CLP'; // Peso chileno
  static const String arsCode = 'ARS'; // Peso argentino
  static const String copCode = 'COP'; // Peso colombiano
  
  // Lista de todas las monedas soportadas
  static const List<String> supportedCurrencies = [
    usdCode,
    eurCode,
    vesCode,
    clpCode,
    arsCode,
    copCode,
  ];
}
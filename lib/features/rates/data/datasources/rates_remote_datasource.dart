import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';
import 'package:html/parser.dart' as html_parser;
import 'package:tasas_cambio_ve/features/rates/data/models/exchange_rate_model.dart';

/// Servicio de APIs remotas - BCV + API Conversión + Binance USDT
/// 
/// CORREGIDO: Eliminado compute() que falla en release
/// Monedas: USD, EUR, CNY, COP, ARS, PEN, CLP, USDT
class RatesRemoteDatasource {
  final Dio _dio;

  RatesRemoteDatasource({Dio? dio}) : _dio = dio ?? Dio() {
    _dio.options.connectTimeout = const Duration(seconds: 30);
    _dio.options.receiveTimeout = const Duration(seconds: 30);
    _dio.options.sendTimeout = const Duration(seconds: 30);
    
    // Configurar para aceptar certificados del BCV
    (_dio.httpClientAdapter as IOHttpClientAdapter).createHttpClient = () {
      final client = HttpClient();
      client.connectionTimeout = const Duration(seconds: 30);
      
      // Aceptar certificado del BCV (tiene problemas de SSL a veces)
      client.badCertificateCallback = (X509Certificate cert, String host, int port) {
        // Solo aceptar para dominios conocidos
        final trustedHosts = [
          'bcv.org.ve',
          'www.bcv.org.ve',
          'binance.com',
          'p2p.binance.com',
          'er-api.com',
          'open.er-api.com',
        ];
        return trustedHosts.any((trusted) => host.contains(trusted));
      };
      return client;
    };
    
    // Agregar interceptor para logging en debug
    if (kDebugMode) {
      _dio.interceptors.add(LogInterceptor(
        requestBody: false,
        responseBody: false,
        error: true,
      ));
    }
  }

  /// Obtener todas las tasas (8 monedas)
  Future<List<ExchangeRateModel>> getAllRates() async {
    final List<ExchangeRateModel> rates = [];

    try {
      debugPrint('🏦 Iniciando obtención de tasas...');
      
      // Ejecutar en paralelo con manejo de errores individual
      final results = await Future.wait<dynamic>([
        _getBCVRatesFromHTML().catchError((e) {
          debugPrint('❌ Error BCV: $e');
          return <ExchangeRateModel>[];
        }),
        _getLatamRatesFromAPI().catchError((e) {
          debugPrint('❌ Error LATAM: $e');
          return <ExchangeRateModel>[];
        }),
        _getBinanceRate().catchError((e) {
          debugPrint('❌ Error Binance: $e');
          return null;
        }),
      ]);

      // Agregar tasas del BCV
      if (results[0] != null && results[0] is List<ExchangeRateModel>) {
        rates.addAll(results[0] as List<ExchangeRateModel>);
        debugPrint('✅ BCV: ${(results[0] as List).length} tasas');
      }
      
      // Agregar tasas LATAM
      if (results[1] != null && results[1] is List<ExchangeRateModel>) {
        rates.addAll(results[1] as List<ExchangeRateModel>);
        debugPrint('✅ LATAM: ${(results[1] as List).length} tasas');
      }
      
      // Agregar USDT
      if (results[2] != null && results[2] is ExchangeRateModel) {
        rates.add(results[2] as ExchangeRateModel);
        debugPrint('✅ USDT agregado');
      }

      if (rates.isEmpty) {
        debugPrint('⚠️ No se obtuvieron tasas de APIs, usando respaldo');
        return _getBackupRates();
      }

      debugPrint('✅ TOTAL: ${rates.length} tasas disponibles');
      return rates;
    } catch (e, stack) {
      debugPrint('❌ Error general: $e');
      debugPrint('Stack: $stack');
      return _getBackupRates();
    }
  }

  /// BCV: USD, EUR, CNY
  /// CORREGIDO: Sin usar compute() que falla en release
  Future<List<ExchangeRateModel>> _getBCVRatesFromHTML() async {
    try {
      debugPrint('📊 Obteniendo tasas del BCV...');

      final response = await _dio.get(
        'https://www.bcv.org.ve/',
        options: Options(
          headers: {
            'User-Agent': 'Mozilla/5.0 (Linux; Android 10; SM-G960F) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.120 Mobile Safari/537.36',
            'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,image/webp,*/*;q=0.8',
            'Accept-Language': 'es-VE,es;q=0.9,en;q=0.8',
            'Cache-Control': 'no-cache',
            'Pragma': 'no-cache',
          },
          responseType: ResponseType.plain,
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode != 200) {
        debugPrint('❌ BCV respondió con status: ${response.statusCode}');
        return [];
      }

      // ⚠️ IMPORTANTE: Parsear directamente sin compute()
      // compute() puede fallar silenciosamente en release
      final rates = _parseBCVHtmlSync(response.data as String);
      debugPrint('✅ BCV parseado: ${rates.length} tasas');
      return rates;
      
    } on DioException catch (e) {
      debugPrint('❌ DioException BCV: ${e.type} - ${e.message}');
      return [];
    } catch (e) {
      debugPrint('❌ Error BCV: $e');
      return [];
    }
  }

  /// Parsear HTML del BCV de forma síncrona (sin isolate)
  List<ExchangeRateModel> _parseBCVHtmlSync(String html) {
    final List<ExchangeRateModel> rates = [];
    final now = DateTime.now();
    
    try {
      final document = html_parser.parse(html);
      
      // Monedas a buscar
      final currencies = {
        'USD': {
          'patterns': ['dólar', 'dollar', 'usd', 'dolar'],
          'name': 'Dólar E.U.A.',
          'flag': 'us'
        },
        'EUR': {
          'patterns': ['euro'],
          'name': 'Euro',
          'flag': 'eu'
        },
        'CNY': {
          'patterns': ['yuan', 'renminbi', 'cny'],
          'name': 'Yuan Chino',
          'flag': 'cn'
        },
      };

      // Buscar en elementos <strong> que contengan tasas
      final strongElements = document.querySelectorAll('strong');
      
      for (var strong in strongElements) {
        final text = strong.text.trim();
        
        // Verificar si es un número con formato de tasa (ej: 58,40 o 58.40)
        if (RegExp(r'^\d{1,4}[,\.]\d{2,8}$').hasMatch(text)) {
          // Buscar contexto en el padre
          final parent = strong.parent?.parent?.parent;
          if (parent == null) continue;
          
          final parentText = parent.text.toLowerCase();
          
          // Identificar la moneda
          for (var entry in currencies.entries) {
            final code = entry.key;
            final info = entry.value;
            final patterns = info['patterns'] as List<String>;
            
            // Verificar si algún patrón coincide
            bool matches = patterns.any((p) => parentText.contains(p));
            
            if (matches) {
              // Evitar duplicados
              if (rates.any((r) => r.currencyCode == code)) continue;
              
              // Extraer la tasa
              final rate = _extractRateFromText(text);
              
              if (rate != null && rate > 0) {
                rates.add(ExchangeRateModel(
                  currencyCode: code,
                  currencyName: info['name'] as String,
                  buyRate: rate * 0.998,
                  sellRate: rate,
                  timestamp: now,
                  source: 'BCV',
                  flagAsset: 'assets/images/flags/${info['flag']}.png',
                ));
                
                debugPrint('   ✅ BCV $code: ${rate.toStringAsFixed(4)} Bs');
              }
              break;
            }
          }
        }
      }
      
    } catch (e) {
      debugPrint('❌ Error parseando HTML: $e');
    }
    
    return rates;
  }

  /// Extraer número de tasa desde texto
  double? _extractRateFromText(String text) {
    try {
      final match = RegExp(r'(\d{1,4})[,\.](\d{2,8})').firstMatch(text);
      if (match != null) {
        final rate = double.tryParse('${match.group(1)}.${match.group(2)}');
        if (rate != null && rate > 0.01 && rate < 1000) {
          return rate;
        }
      }
    } catch (_) {}
    return null;
  }

  /// API: COP, ARS, PEN, CLP (usando USD del BCV)
  Future<List<ExchangeRateModel>> _getLatamRatesFromAPI() async {
    try {
      debugPrint('🌎 Obteniendo tasas LATAM...');

      // Obtener USD del BCV primero
      final bcvRates = await _getBCVRatesFromHTML();
      double usdToBs = 58.40; // Valor por defecto
      
      try {
        final usdRate = bcvRates.firstWhere((r) => r.currencyCode == 'USD');
        usdToBs = usdRate.sellRate;
      } catch (_) {
        debugPrint('⚠️ Usando USD por defecto: $usdToBs');
      }

      debugPrint('💵 USD/VES: $usdToBs');

      // API de tasas
      final response = await _dio.get(
        'https://open.er-api.com/v6/latest/USD',
        options: Options(
          responseType: ResponseType.json,
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode != 200 || response.data['rates'] == null) {
        debugPrint('❌ API LATAM falló: ${response.statusCode}');
        return [];
      }

      final apiRates = response.data['rates'] as Map<String, dynamic>;
      final now = DateTime.now();
      final List<ExchangeRateModel> rates = [];

      // Solo estas 4 monedas LATAM
      final currencies = {
        'COP': {'name': 'Peso Colombiano', 'flag': 'co'},
        'ARS': {'name': 'Peso Argentino', 'flag': 'ar'},
        'PEN': {'name': 'Sol Peruano', 'flag': 'pe'},
        'CLP': {'name': 'Peso Chileno', 'flag': 'cl'},
      };

      for (var entry in currencies.entries) {
        final code = entry.key;
        final info = entry.value;
        
        if (apiRates.containsKey(code)) {
          final rateToUsd = (apiRates[code] as num).toDouble();
          final rateToBs = usdToBs / rateToUsd;
          
          rates.add(ExchangeRateModel(
            currencyCode: code,
            currencyName: info['name']!,
            buyRate: rateToBs * 0.998,
            sellRate: rateToBs,
            timestamp: now,
            source: 'BCV + API',
            flagAsset: 'assets/images/flags/${info['flag']}.png',
          ));
          
          debugPrint('   ✅ $code: ${rateToBs.toStringAsFixed(4)} Bs');
        }
      }

      return rates;
    } on DioException catch (e) {
      debugPrint('❌ DioException LATAM: ${e.type} - ${e.message}');
      return [];
    } catch (e) {
      debugPrint('❌ Error API LATAM: $e');
      return [];
    }
  }

  /// Binance: USDT
  Future<ExchangeRateModel?> _getBinanceRate() async {
    try {
      debugPrint('💰 Obteniendo USDT de Binance P2P...');
      
      final response = await _dio.post(
        'https://p2p.binance.com/bapi/c2c/v2/friendly/c2c/adv/search',
        data: {
          'asset': 'USDT',
          'fiat': 'VES',
          'merchantCheck': false,
          'page': 1,
          'payTypes': [],
          'publisherType': null,
          'rows': 10,
          'tradeType': 'SELL',
        },
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          responseType: ResponseType.json,
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['data'] != null) {
        final data = response.data['data'] as List;
        
        if (data.isNotEmpty) {
          double sum = 0;
          int count = 0;
          
          for (var adv in data) {
            if (count >= 5) break;
            final price = double.tryParse(adv['adv']['price'].toString());
            if (price != null && price > 0) {
              sum += price;
              count++;
            }
          }
          
          if (count > 0) {
            final avgPrice = sum / count;
            debugPrint('✅ USDT: ${avgPrice.toStringAsFixed(2)} Bs');
            
            return ExchangeRateModel(
              currencyCode: 'USDT',
              currencyName: 'Tether (USDT)',
              buyRate: avgPrice,
              sellRate: avgPrice,
              timestamp: DateTime.now(),
              source: 'Binance P2P',
              flagAsset: 'assets/images/flags/crypto.png',
            );
          }
        }
      }
    } on DioException catch (e) {
      debugPrint('❌ DioException Binance: ${e.type}');
    } catch (e) {
      debugPrint('❌ Error Binance: $e');
    }
    
    // Respaldo
    debugPrint('⚠️ Usando USDT de respaldo');
    return ExchangeRateModel(
      currencyCode: 'USDT',
      currencyName: 'Tether (USDT)',
      buyRate: 58.00,
      sellRate: 58.00,
      timestamp: DateTime.now(),
      source: 'Respaldo',
      flagAsset: 'assets/images/flags/usdt.png',
    );
  }

  /// Obtener tasa específica
  Future<ExchangeRateModel?> getRate(String currencyCode) async {
    final allRates = await getAllRates();
    try {
      return allRates.firstWhere((rate) => rate.currencyCode == currencyCode);
    } catch (e) {
      return null;
    }
  }

  /// Tasas de respaldo (8 monedas)
  List<ExchangeRateModel> _getBackupRates() {
    debugPrint('📋 Usando tasas de respaldo');
    final now = DateTime.now();
    
    final data = [
      {'code': 'USD', 'name': 'Dólar E.U.A.', 'rate': 58.40, 'flag': 'us'},
      {'code': 'EUR', 'name': 'Euro', 'rate': 60.94, 'flag': 'eu'},
      {'code': 'CNY', 'name': 'Yuan Chino', 'rate': 8.00, 'flag': 'cn'},
      {'code': 'COP', 'name': 'Peso Colombiano', 'rate': 0.013, 'flag': 'co'},
      {'code': 'ARS', 'name': 'Peso Argentino', 'rate': 0.052, 'flag': 'ar'},
      {'code': 'PEN', 'name': 'Sol Peruano', 'rate': 15.40, 'flag': 'pe'},
      {'code': 'CLP', 'name': 'Peso Chileno', 'rate': 0.058, 'flag': 'cl'},
      {'code': 'USDT', 'name': 'Tether (USDT)', 'rate': 58.00, 'flag': 'usdt'},
    ];

    return data.map((d) => ExchangeRateModel(
      currencyCode: d['code'] as String,
      currencyName: d['name'] as String,
      buyRate: (d['rate'] as double) * 0.998,
      sellRate: d['rate'] as double,
      timestamp: now,
      source: 'Respaldo',
      flagAsset: 'assets/images/flags/${d['flag']}.png',
    )).toList();
  }
}
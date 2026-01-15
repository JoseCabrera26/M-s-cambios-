import 'dart:async';
import 'package:flutter/material.dart';
import '../../domain/entities/exchange_rate_entity.dart';
import '../../domain/usecases/get_all_rates_usecase.dart';
import '../../domain/usecases/refresh_rates_usecase.dart';
import '../../domain/usecases/get_cached_rates_usecase.dart';
import '../../data/datasources/rates_local_datasource.dart';
import '../../data/datasources/rates_remote_datasource.dart';
import '../../data/repositories/rates_repository_impl.dart';

/// Provider para manejar las tasas de cambio
/// Obtiene, actualiza y cachea las tasas de todas las monedas
class RatesProvider with ChangeNotifier {
  // UseCases
  late final GetAllRatesUseCase _getAllRatesUseCase;
  late final RefreshRatesUseCase _refreshRatesUseCase;
  late final GetCachedRatesUseCase _getCachedRatesUseCase;

  // Estado privado
  bool _isLoading = false;
  bool _isRefreshing = false;
  String? _errorMessage;
  DateTime? _lastUpdate;
  List<ExchangeRateEntity> _rates = [];
  
  // Timer para actualización automática
  Timer? _autoUpdateTimer;

  // Getters
  bool get isLoading => _isLoading;
  bool get isRefreshing => _isRefreshing;
  String? get errorMessage => _errorMessage;
  DateTime? get lastUpdate => _lastUpdate;
  List<ExchangeRateEntity> get rates => _rates;

  /// Constructor - Inicializa los UseCases
  RatesProvider() {
    _initializeUseCases();
  }

  /// Inicializar UseCases con sus dependencias
  void _initializeUseCases() {
    // Crear datasources
    final localDatasource = RatesLocalDatasource();
    final remoteDatasource = RatesRemoteDatasource();

    // Crear repository
    final repository = RatesRepositoryImpl(
      remoteDatasource: remoteDatasource,
      localDatasource: localDatasource,
    );

    // Crear UseCases
    _getAllRatesUseCase = GetAllRatesUseCase(repository);
    _refreshRatesUseCase = RefreshRatesUseCase(repository);
    _getCachedRatesUseCase = GetCachedRatesUseCase(repository);
  }

  /// Inicializar provider (ACTUALIZA AL INICIAR)
  Future<void> initialize() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // 🚀 SIEMPRE actualizar desde APIs al iniciar
      print('🚀 Iniciando actualización de tasas...');
      _rates = await _refreshRatesUseCase();
      _lastUpdate = DateTime.now();
      _errorMessage = null;
      print('✅ Tasas actualizadas exitosamente - ${_rates.length} monedas');

      // Iniciar actualización automática
      _startAutoUpdate();
    } catch (e) {
      _errorMessage = 'Error al cargar tasas: $e';
      print('❌ Error en initialize: $e');
      
      // Si falla, intentar cargar desde caché
      try {
        print('📦 Intentando cargar desde caché...');
        _rates = await _getCachedRatesUseCase();
        _lastUpdate = await _getAllRatesUseCase.getLastUpdateTime();
        _errorMessage = 'Mostrando datos en caché - Sin conexión';
        print('✅ Tasas cargadas desde caché - ${_rates.length} monedas');
      } catch (cacheError) {
        print('❌ Error cargando caché: $cacheError');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Actualizar todas las tasas desde APIs (pull-to-refresh)
  Future<void> refreshRates() async {
    _isRefreshing = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Forzar actualización desde APIs
      _rates = await _refreshRatesUseCase();
      _lastUpdate = DateTime.now();
      _errorMessage = null;
      print('✅ Tasas refrescadas - ${_rates.length} monedas');
    } catch (e) {
      _errorMessage = 'Error al actualizar: $e';
      print('❌ Error en refreshRates: $e');
      
      // Mantener tasas actuales si hay error
      if (_rates.isEmpty) {
        // Si no hay tasas, intentar cargar caché
        try {
          _rates = await _getCachedRatesUseCase();
          _lastUpdate = await _getAllRatesUseCase.getLastUpdateTime();
        } catch (cacheError) {
          print('❌ Error cargando caché: $cacheError');
        }
      }
    } finally {
      _isRefreshing = false;
      notifyListeners();
    }
  }

  /// Obtener tasa específica por código de moneda
  ExchangeRateEntity? getRate(String currencyCode) {
    try {
      return _rates.firstWhere((rate) => rate.currencyCode == currencyCode);
    } catch (e) {
      return null;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // NUEVO: Métodos para obtener información del USD/BCV
  // ═══════════════════════════════════════════════════════════════

  /// Obtener la tasa del USD (BCV)
  ExchangeRateEntity? get usdRate => getRate('USD');

  /// Obtener el valor del dólar en Bs
  double get usdValue => usdRate?.sellRate ?? 0.0;

  /// Obtener la fecha de la tasa del BCV (del USD)
  DateTime? get bcvRateDate => usdRate?.timestamp;

  /// Formatear la fecha del BCV para mostrar
  /// Ejemplo: "07/01/2026" o "07 Ene 2026"
  String getBcvDateFormatted({bool shortFormat = true}) {
    final date = bcvRateDate;
    if (date == null) return '--/--/----';
    
    if (shortFormat) {
      // Formato corto: DD/MM/YYYY
      return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    } else {
      // Formato largo con nombre de mes
      const months = [
        'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun',
        'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'
      ];
      return '${date.day} ${months[date.month - 1]} ${date.year}';
    }
  }

  /// Formatear la fecha del BCV en chino
  String getBcvDateFormattedChinese() {
    final date = bcvRateDate;
    if (date == null) return '----年--月--日';
    return '${date.year}年${date.month}月${date.day}日';
  }

  /// Obtener string "1 USD = X Bs"
  String getUsdRateString() {
    if (usdValue == 0) return '1 USD = -- Bs';
    return '1 USD = ${usdValue.toStringAsFixed(2)} Bs';
  }

  // ═══════════════════════════════════════════════════════════════

  /// Verificar si las tasas están desactualizadas
  bool get isOutdated {
    if (_lastUpdate == null) return true;
    final difference = DateTime.now().difference(_lastUpdate!);
    return difference.inMinutes > 30; // Desactualizado después de 30 min
  }

  /// Iniciar actualización automática cada 15 minutos
  void _startAutoUpdate() {
    // Cancelar timer anterior si existe
    _autoUpdateTimer?.cancel();

    // Crear nuevo timer
    _autoUpdateTimer = Timer.periodic(
      const Duration(minutes: 15),
      (timer) async {
        print('⏰ Auto-actualización iniciada...');
        await _autoUpdateInBackground();
      },
    );
  }

  /// Actualizar en background sin mostrar loading
  Future<void> _autoUpdateInBackground() async {
    try {
      final newRates = await _refreshRatesUseCase();
      _rates = newRates;
      _lastUpdate = DateTime.now();
      _errorMessage = null;
      notifyListeners();
      print('✅ Auto-actualización completada');
    } catch (e) {
      print('❌ Error en auto-actualización: $e');
      // No mostrar error al usuario, es actualización silenciosa
    }
  }

  /// Detener actualización automática
  void stopAutoUpdate() {
    _autoUpdateTimer?.cancel();
    _autoUpdateTimer = null;
  }

  /// Obtener mensaje de estado de actualización
  String getUpdateStatusMessage() {
    if (_lastUpdate == null) return 'Sin actualización reciente';
    
    final now = DateTime.now();
    final difference = now.difference(_lastUpdate!);

    if (difference.inMinutes < 5) {
      return 'Datos actualizados';
    } else if (difference.inMinutes < 30) {
      return 'Datos recientes';
    } else if (difference.inHours < 6) {
      return 'Datos de hace ${difference.inHours} horas';
    } else {
      return 'Datos desactualizados - Actualiza manualmente';
    }
  }

  /// Obtener tiempo relativo de última actualización
  String getRelativeUpdateTime() {
    if (_lastUpdate == null) return 'Nunca';

    final difference = DateTime.now().difference(_lastUpdate!);

    if (difference.inSeconds < 60) {
      return 'hace ${difference.inSeconds}s';
    } else if (difference.inMinutes < 60) {
      return 'hace ${difference.inMinutes} min';
    } else if (difference.inHours < 24) {
      return 'hace ${difference.inHours} horas';
    } else {
      return 'hace ${difference.inDays} días';
    }
  }

  @override
  void dispose() {
    stopAutoUpdate();
    super.dispose();
  }
}
import '../../domain/entities/exchange_rate_entity.dart';
import '../../domain/repositories/rates_repository.dart';
import '../datasources/rates_local_datasource.dart';
import '../datasources/rates_remote_datasource.dart';
import '../models/exchange_rate_model.dart';

/// Implementación del repositorio de tasas
/// Maneja la lógica de caché y APIs
class RatesRepositoryImpl implements RatesRepository {
  final RatesRemoteDatasource remoteDatasource;
  final RatesLocalDatasource localDatasource;

  RatesRepositoryImpl({
    required this.remoteDatasource,
    required this.localDatasource,
  });

  @override
  Future<List<ExchangeRateEntity>> getAllRates() async {
    try {
      // Estrategia: Intenta obtener de APIs, si falla usa caché
      
      // 1. Verificar si el caché es reciente (menos de 30 minutos)
      final lastUpdate = await getLastUpdateTime();
      final cacheIsRecent = lastUpdate != null &&
          DateTime.now().difference(lastUpdate).inMinutes < 30;

      // 2. Si el caché es reciente, úsalo primero
      if (cacheIsRecent) {
        final cachedRates = await getCachedRates();
        if (cachedRates.isNotEmpty) {
          // Obtener tasas nuevas en background sin bloquear
          _updateRatesInBackground();
          return cachedRates;
        }
      }

      // 3. Intentar obtener desde APIs
      try {
        final remoteRates = await remoteDatasource.getAllRates();
        
        if (remoteRates.isNotEmpty) {
          // Guardar en caché
          await localDatasource.upsertRates(remoteRates);
          
          // Convertir a Entity
          return remoteRates.map((model) => model.toEntity()).toList();
        }
      } catch (e) {
        print('Error obteniendo tasas remotas: $e');
        // Si falla, continuar para intentar con caché
      }

      // 4. Si falló API, usar caché (aunque esté viejo)
      final cachedRates = await getCachedRates();
      if (cachedRates.isNotEmpty) {
        return cachedRates;
      }

      // 5. Si no hay nada, lanzar error
      throw Exception('No se pudieron obtener tasas de cambio');
    } catch (e) {
      print('Error en getAllRates: $e');
      rethrow;
    }
  }

  @override
  Future<List<ExchangeRateEntity>> refreshRates() async {
    try {
      // Forzar actualización desde APIs
      final remoteRates = await remoteDatasource.getAllRates();
      
      if (remoteRates.isEmpty) {
        throw Exception('No se obtuvieron tasas de las APIs');
      }

      // Guardar en caché
      await localDatasource.upsertRates(remoteRates);

      // Convertir a Entity
      return remoteRates.map((model) => model.toEntity()).toList();
    } catch (e) {
      print('Error en refreshRates: $e');
      rethrow;
    }
  }

  @override
  Future<List<ExchangeRateEntity>> getCachedRates() async {
    try {
      final cachedModels = await localDatasource.getAllRates();
      return cachedModels.map((model) => model.toEntity()).toList();
    } catch (e) {
      print('Error en getCachedRates: $e');
      return [];
    }
  }

  @override
  Future<ExchangeRateEntity?> getRate(String currencyCode) async {
    try {
      // Intentar desde caché primero (más rápido)
      final cachedModel = await localDatasource.getRate(currencyCode);
      if (cachedModel != null) {
        return cachedModel.toEntity();
      }

      // Si no está en caché, intentar desde API
      final remoteModel = await remoteDatasource.getRate(currencyCode);
      if (remoteModel != null) {
        // Guardar en caché
        await localDatasource.upsertRate(remoteModel);
        return remoteModel.toEntity();
      }

      return null;
    } catch (e) {
      print('Error en getRate: $e');
      return null;
    }
  }

  @override
  Future<bool> hasCachedRates() async {
    try {
      final count = await localDatasource.countRates();
      return count > 0;
    } catch (e) {
      print('Error en hasCachedRates: $e');
      return false;
    }
  }

  @override
  Future<DateTime?> getLastUpdateTime() async {
    try {
      return await localDatasource.getLastUpdateTime();
    } catch (e) {
      print('Error en getLastUpdateTime: $e');
      return null;
    }
  }

  @override
  Future<void> clearOldCache({int daysOld = 7}) async {
    try {
      await localDatasource.deleteOldRates(daysOld: daysOld);
    } catch (e) {
      print('Error en clearOldCache: $e');
    }
  }

  /// Actualizar tasas en background sin bloquear el UI
  Future<void> _updateRatesInBackground() async {
    try {
      final remoteRates = await remoteDatasource.getAllRates();
      if (remoteRates.isNotEmpty) {
        await localDatasource.upsertRates(remoteRates);
      }
    } catch (e) {
      print('Error actualizando en background: $e');
      // No hacer nada, es una actualización silenciosa
    }
  }
}
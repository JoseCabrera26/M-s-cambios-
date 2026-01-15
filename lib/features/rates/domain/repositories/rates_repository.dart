import '../entities/exchange_rate_entity.dart';

/// Repositorio de tasas de cambio (Interface/Contrato)
/// Define qué operaciones se pueden hacer con las tasas
abstract class RatesRepository {
  /// Obtener todas las tasas de cambio
  /// Intenta primero desde APIs, si falla usa caché
  Future<List<ExchangeRateEntity>> getAllRates();

  /// Refrescar tasas forzando llamada a APIs
  /// Ignora caché y obtiene datos frescos
  Future<List<ExchangeRateEntity>> refreshRates();

  /// Obtener tasas desde caché local
  /// Útil para modo offline
  Future<List<ExchangeRateEntity>> getCachedRates();

  /// Obtener tasa específica por código de moneda
  Future<ExchangeRateEntity?> getRate(String currencyCode);

  /// Verificar si hay tasas en caché
  Future<bool> hasCachedRates();

  /// Obtener última fecha de actualización
  Future<DateTime?> getLastUpdateTime();

  /// Limpiar caché antiguo
  Future<void> clearOldCache({int daysOld = 7});
}
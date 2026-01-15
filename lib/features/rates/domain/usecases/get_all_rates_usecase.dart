import '../entities/exchange_rate_entity.dart';
import '../repositories/rates_repository.dart';

/// Caso de uso: Obtener todas las tasas de cambio
/// Maneja la lógica de negocio para obtener tasas
class GetAllRatesUseCase {
  final RatesRepository repository;

  GetAllRatesUseCase(this.repository);

  /// Ejecutar caso de uso
  /// Retorna lista de tasas ordenadas por prioridad
  Future<List<ExchangeRateEntity>> call() async {
    try {
      final rates = await repository.getAllRates();
      
      // Ordenar por prioridad
      // USD y USDT primero, luego el resto alfabéticamente
      rates.sort((a, b) {
        // Prioridad 1: USD_BCV
        if (a.currencyCode == 'USD_BCV') return -1;
        if (b.currencyCode == 'USD_BCV') return 1;
        
        // Prioridad 2: USDT (Binance)
        if (a.currencyCode == 'USDT') return -1;
        if (b.currencyCode == 'USDT') return 1;
        
        // Prioridad 3: EUR
        if (a.currencyCode == 'EUR') return -1;
        if (b.currencyCode == 'EUR') return 1;
        
        // Resto alfabéticamente
        return a.currencyCode.compareTo(b.currencyCode);
      });

      return rates;
    } catch (e) {
      throw Exception('Error al obtener tasas: $e');
    }
  }

  /// Verificar si hay tasas en caché
  Future<bool> hasCachedRates() async {
    return await repository.hasCachedRates();
  }

  /// Obtener última fecha de actualización
  Future<DateTime?> getLastUpdateTime() async {
    return await repository.getLastUpdateTime();
  }
}
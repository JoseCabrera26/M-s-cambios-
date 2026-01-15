import '../entities/exchange_rate_entity.dart';
import '../repositories/rates_repository.dart';

/// Caso de uso: Obtener tasas desde caché
/// Se usa en modo offline o cuando falla la conexión
class GetCachedRatesUseCase {
  final RatesRepository repository;

  GetCachedRatesUseCase(this.repository);

  /// Ejecutar caso de uso
  /// Retorna tasas desde caché local
  Future<List<ExchangeRateEntity>> call() async {
    try {
      final rates = await repository.getCachedRates();
      
      if (rates.isEmpty) {
        throw Exception('No hay tasas en caché');
      }

      // Ordenar por prioridad
      rates.sort((a, b) {
        if (a.currencyCode == 'USD_BCV') return -1;
        if (b.currencyCode == 'USD_BCV') return 1;
        
        if (a.currencyCode == 'USDT') return -1;
        if (b.currencyCode == 'USDT') return 1;
        
        if (a.currencyCode == 'EUR') return -1;
        if (b.currencyCode == 'EUR') return 1;
        
        return a.currencyCode.compareTo(b.currencyCode);
      });

      return rates;
    } catch (e) {
      throw Exception('Error al obtener tasas del caché: $e');
    }
  }

  /// Verificar si hay tasas en caché
  Future<bool> hasCachedRates() async {
    return await repository.hasCachedRates();
  }
}
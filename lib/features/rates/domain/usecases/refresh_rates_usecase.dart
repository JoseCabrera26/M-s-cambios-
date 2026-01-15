import '../entities/exchange_rate_entity.dart';
import '../repositories/rates_repository.dart';

/// Caso de uso: Refrescar tasas de cambio
/// Se usa cuando el usuario hace pull-to-refresh o presiona actualizar
class RefreshRatesUseCase {
  final RatesRepository repository;

  RefreshRatesUseCase(this.repository);

  /// Ejecutar caso de uso
  /// Fuerza actualización desde APIs
  Future<List<ExchangeRateEntity>> call() async {
    try {
      final rates = await repository.refreshRates();
      
      // Ordenar igual que en GetAllRatesUseCase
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
      throw Exception('Error al refrescar tasas: $e');
    }
  }
}
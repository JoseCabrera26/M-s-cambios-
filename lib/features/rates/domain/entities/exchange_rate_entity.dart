/// Entidad de dominio: Tasa de cambio
/// Representa una tasa de cambio con toda su información
class ExchangeRateEntity {
  final String currencyCode;      // Código ISO: USD, EUR, VES, etc.
  final String currencyName;      // Nombre completo: Dólar estadounidense
  final double buyRate;           // Tasa de compra
  final double sellRate;          // Tasa de venta (puede ser igual a buyRate)
  final DateTime timestamp;       // Fecha y hora de la tasa
  final String source;            // Fuente: BCV, Binance, etc.
  final String? flagAsset;        // Ruta del asset de bandera
  final double? previousRate;     // Tasa anterior para calcular cambio
  
  ExchangeRateEntity({
    required this.currencyCode,
    required this.currencyName,
    required this.buyRate,
    required this.sellRate,
    required this.timestamp,
    required this.source,
    this.flagAsset,
    this.previousRate,
  });

  /// Calcular el cambio desde la tasa anterior
  double get changeAmount {
    if (previousRate == null) return 0.0;
    return sellRate - previousRate!;
  }

  /// Calcular el cambio porcentual
  double get changePercentage {
    if (previousRate == null || previousRate == 0) return 0.0;
    return ((sellRate - previousRate!) / previousRate!) * 100;
  }

  /// Indicador de cambio: 'up', 'down', 'neutral'
  String get changeIndicator {
    final change = changeAmount;
    if (change > 0) return 'up';
    if (change < 0) return 'down';
    return 'neutral';
  }

  /// Copiar con nuevos valores
  ExchangeRateEntity copyWith({
    String? currencyCode,
    String? currencyName,
    double? buyRate,
    double? sellRate,
    DateTime? timestamp,
    String? source,
    String? flagAsset,
    double? previousRate,
  }) {
    return ExchangeRateEntity(
      currencyCode: currencyCode ?? this.currencyCode,
      currencyName: currencyName ?? this.currencyName,
      buyRate: buyRate ?? this.buyRate,
      sellRate: sellRate ?? this.sellRate,
      timestamp: timestamp ?? this.timestamp,
      source: source ?? this.source,
      flagAsset: flagAsset ?? this.flagAsset,
      previousRate: previousRate ?? this.previousRate,
    );
  }

  @override
  String toString() {
    return 'ExchangeRateEntity(code: $currencyCode, rate: $buyRate, source: $source)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ExchangeRateEntity && other.currencyCode == currencyCode;
  }

  @override
  int get hashCode => currencyCode.hashCode;
}
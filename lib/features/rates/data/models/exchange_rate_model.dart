import 'package:tasas_cambio_ve/features/rates/domain/entities/exchange_rate_entity.dart';



/// Modelo de datos: Tasa de cambio
/// Maneja la conversión entre JSON y Entity
class ExchangeRateModel extends ExchangeRateEntity {
  ExchangeRateModel({
    required super.currencyCode,
    required super.currencyName,
    required super.buyRate,
    required super.sellRate,
    required super.timestamp,
    required super.source,
    super.flagAsset,
    super.previousRate,
  });

  /// Crear desde JSON
  factory ExchangeRateModel.fromJson(Map<String, dynamic> json) {
    return ExchangeRateModel(
      currencyCode: json['currencyCode'] as String,
      currencyName: json['currencyName'] as String,
      buyRate: (json['buyRate'] as num).toDouble(),
      sellRate: (json['sellRate'] as num).toDouble(),
      timestamp: DateTime.parse(json['timestamp'] as String),
      source: json['source'] as String,
      flagAsset: json['flagAsset'] as String?,
      previousRate: json['previousRate'] != null 
          ? (json['previousRate'] as num).toDouble() 
          : null,
    );
  }

  /// Convertir a JSON
  Map<String, dynamic> toJson() {
    return {
      'currencyCode': currencyCode,
      'currencyName': currencyName,
      'buyRate': buyRate,
      'sellRate': sellRate,
      'timestamp': timestamp.toIso8601String(),
      'source': source,
      'flagAsset': flagAsset,
      'previousRate': previousRate,
    };
  }

  /// Crear desde Entity
  factory ExchangeRateModel.fromEntity(ExchangeRateEntity entity) {
    return ExchangeRateModel(
      currencyCode: entity.currencyCode,
      currencyName: entity.currencyName,
      buyRate: entity.buyRate,
      sellRate: entity.sellRate,
      timestamp: entity.timestamp,
      source: entity.source,
      flagAsset: entity.flagAsset,
      previousRate: entity.previousRate,
    );
  }

  /// Convertir a Entity
  ExchangeRateEntity toEntity() {
    return ExchangeRateEntity(
      currencyCode: currencyCode,
      currencyName: currencyName,
      buyRate: buyRate,
      sellRate: sellRate,
      timestamp: timestamp,
      source: source,
      flagAsset: flagAsset,
      previousRate: previousRate,
    );
  }

  /// Crear desde base de datos (SQLite)
  factory ExchangeRateModel.fromDatabase(Map<String, dynamic> map) {
    return ExchangeRateModel(
      currencyCode: map['currency_code'] as String,
      currencyName: map['currency_name'] as String,
      buyRate: map['buy_rate'] as double,
      sellRate: map['sell_rate'] as double,
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp'] as int),
      source: map['source'] as String,
      flagAsset: map['flag_asset'] as String?,
      previousRate: map['previous_rate'] as double?,
    );
  }

  /// Convertir a mapa para base de datos
  Map<String, dynamic> toDatabase() {
    return {
      'currency_code': currencyCode,
      'currency_name': currencyName,
      'buy_rate': buyRate,
      'sell_rate': sellRate,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'source': source,
      'flag_asset': flagAsset,
      'previous_rate': previousRate,
    };
  }

  /// Copiar con nuevos valores
  @override
  ExchangeRateModel copyWith({
    String? currencyCode,
    String? currencyName,
    double? buyRate,
    double? sellRate,
    DateTime? timestamp,
    String? source,
    String? flagAsset,
    double? previousRate,
  }) {
    return ExchangeRateModel(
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
}
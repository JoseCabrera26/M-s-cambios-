import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:tasas_cambio_ve/features/rates/data/models/exchange_rate_model.dart';


/// Servicio de base de datos local (SQLite)
/// Maneja el caché de tasas de cambio
class RatesLocalDatasource {
  static Database? _database;
  static const String _tableName = 'exchange_rates';

  /// Obtener instancia de la base de datos
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// Inicializar base de datos
  Future<Database> _initDatabase() async {
    // Obtener ruta de la base de datos
    final String databasesPath = await getDatabasesPath();
    final String path = join(databasesPath, 'tasas_cambio.db');

    // Abrir/crear base de datos
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  /// Crear tablas
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_tableName (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        currency_code TEXT NOT NULL UNIQUE,
        currency_name TEXT NOT NULL,
        buy_rate REAL NOT NULL,
        sell_rate REAL NOT NULL,
        timestamp INTEGER NOT NULL,
        source TEXT NOT NULL,
        flag_asset TEXT,
        previous_rate REAL
      )
    ''');

    // Crear índice para búsquedas rápidas
    await db.execute('''
      CREATE INDEX idx_currency_code ON $_tableName(currency_code)
    ''');
  }

  /// Actualizar esquema de base de datos
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // TODO: Implementar migraciones si es necesario
  }

  /// Insertar o actualizar tasa de cambio
  Future<void> upsertRate(ExchangeRateModel rate) async {
    final db = await database;
    
    // Obtener tasa anterior si existe
    final existingRate = await getRate(rate.currencyCode);
    
    // Preparar modelo con tasa anterior (usar sellRate que es la oficial)
    final rateWithPrevious = existingRate != null
        ? rate.copyWith(previousRate: existingRate.sellRate)
        : rate;

    // Insertar o actualizar
    await db.insert(
      _tableName,
      rateWithPrevious.toDatabase(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Insertar o actualizar múltiples tasas
  Future<void> upsertRates(List<ExchangeRateModel> rates) async {
    final db = await database;
    final batch = db.batch();

    for (final rate in rates) {
      // Obtener tasa anterior
      final existingRate = await getRate(rate.currencyCode);
      
      final rateWithPrevious = existingRate != null
          ? rate.copyWith(previousRate: existingRate.sellRate)
          : rate;

      batch.insert(
        _tableName,
        rateWithPrevious.toDatabase(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }

  /// Obtener tasa por código de moneda
  Future<ExchangeRateModel?> getRate(String currencyCode) async {
    final db = await database;
    
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'currency_code = ?',
      whereArgs: [currencyCode],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return ExchangeRateModel.fromDatabase(maps.first);
  }

  /// Obtener todas las tasas
  Future<List<ExchangeRateModel>> getAllRates() async {
    final db = await database;
    
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      orderBy: 'currency_code ASC',
    );

    return maps.map((map) => ExchangeRateModel.fromDatabase(map)).toList();
  }

  /// Obtener tasas actualizadas después de una fecha
  Future<List<ExchangeRateModel>> getRatesAfter(DateTime date) async {
    final db = await database;
    
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'timestamp > ?',
      whereArgs: [date.millisecondsSinceEpoch],
      orderBy: 'timestamp DESC',
    );

    return maps.map((map) => ExchangeRateModel.fromDatabase(map)).toList();
  }

  /// Eliminar tasa por código
  Future<void> deleteRate(String currencyCode) async {
    final db = await database;
    await db.delete(
      _tableName,
      where: 'currency_code = ?',
      whereArgs: [currencyCode],
    );
  }

  /// Eliminar todas las tasas
  Future<void> deleteAllRates() async {
    final db = await database;
    await db.delete(_tableName);
  }

  /// Eliminar tasas antiguas (más de X días)
  Future<void> deleteOldRates({int daysOld = 7}) async {
    final db = await database;
    final cutoffDate = DateTime.now().subtract(Duration(days: daysOld));
    
    await db.delete(
      _tableName,
      where: 'timestamp < ?',
      whereArgs: [cutoffDate.millisecondsSinceEpoch],
    );
  }

  /// Obtener última fecha de actualización
  Future<DateTime?> getLastUpdateTime() async {
    final db = await database;
    
    final List<Map<String, dynamic>> result = await db.rawQuery(
      'SELECT MAX(timestamp) as max_timestamp FROM $_tableName',
    );

    if (result.isEmpty || result.first['max_timestamp'] == null) {
      return null;
    }

    return DateTime.fromMillisecondsSinceEpoch(
      result.first['max_timestamp'] as int,
    );
  }

  /// Contar tasas almacenadas
  Future<int> countRates() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM $_tableName');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Cerrar base de datos
  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
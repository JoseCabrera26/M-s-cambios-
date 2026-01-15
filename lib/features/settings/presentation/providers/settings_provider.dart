import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Provider para manejar la configuración de la app
/// Controla: tema (claro/oscuro), auto-actualización, modo ahorro de datos, idioma
class SettingsProvider with ChangeNotifier {
  // Claves para SharedPreferences
  static const String _keyDarkMode = 'dark_mode';
  static const String _keyAutoUpdate = 'auto_update';
  static const String _keyDataSaver = 'data_saver';
  static const String _keyLanguage = 'language_code';  // NUEVO

  // Estado privado
  bool _isDarkMode = false;
  bool _autoUpdateEnabled = true;
  bool _dataSaverMode = false;
  Locale _locale = const Locale('es');  // NUEVO: Español por defecto
  bool _isInitialized = false;

  // Getters
  bool get isDarkMode => _isDarkMode;
  bool get autoUpdateEnabled => _autoUpdateEnabled;
  bool get dataSaverMode => _dataSaverMode;
  Locale get locale => _locale;  // NUEVO
  bool get isInitialized => _isInitialized;

  /// Idiomas soportados
  static const List<Locale> supportedLocales = [
    Locale('es'),  // Español
    Locale('zh'),  // Mandarín
  ];

  /// Obtener nombre del idioma actual
  String get currentLanguageName {
    switch (_locale.languageCode) {
      case 'zh':
        return '中文';
      case 'es':
      default:
        return 'Español';
    }
  }

  /// Cargar configuración guardada desde SharedPreferences
  Future<void> loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Cargar valores guardados (o usar defaults si no existen)
      _isDarkMode = prefs.getBool(_keyDarkMode) ?? false;
      _autoUpdateEnabled = prefs.getBool(_keyAutoUpdate) ?? true;
      _dataSaverMode = prefs.getBool(_keyDataSaver) ?? false;
      
      // NUEVO: Cargar idioma
      final languageCode = prefs.getString(_keyLanguage) ?? 'es';
      _locale = Locale(languageCode);
      
      _isInitialized = true;
      notifyListeners();
      
      print('✅ Settings cargados: Dark=$_isDarkMode, Auto=$_autoUpdateEnabled, DataSaver=$_dataSaverMode, Lang=${_locale.languageCode}');
    } catch (e) {
      print('❌ Error cargando settings: $e');
      // Usar valores por defecto si hay error
      _isDarkMode = false;
      _autoUpdateEnabled = true;
      _dataSaverMode = false;
      _locale = const Locale('es');
      _isInitialized = true;
      notifyListeners();
    }
  }

  /// Cambiar tema (claro/oscuro)
  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    await _saveDarkMode();
    notifyListeners();
  }

  /// Activar/desactivar auto-actualización
  Future<void> toggleAutoUpdate() async {
    _autoUpdateEnabled = !_autoUpdateEnabled;
    await _saveAutoUpdate();
    notifyListeners();
  }

  /// Activar/desactivar modo ahorro de datos
  Future<void> toggleDataSaver() async {
    _dataSaverMode = !_dataSaverMode;
    await _saveDataSaver();
    notifyListeners();
  }

  /// NUEVO: Cambiar idioma
  Future<void> setLocale(Locale newLocale) async {
    if (_locale == newLocale) return;
    _locale = newLocale;
    await _saveLanguage();
    notifyListeners();
  }

  /// NUEVO: Cambiar idioma por código
  Future<void> setLanguageCode(String code) async {
    await setLocale(Locale(code));
  }

  /// Establecer tema específico
  Future<void> setDarkMode(bool value) async {
    if (_isDarkMode == value) return;
    _isDarkMode = value;
    await _saveDarkMode();
    notifyListeners();
  }

  /// Establecer auto-update específico
  Future<void> setAutoUpdate(bool value) async {
    if (_autoUpdateEnabled == value) return;
    _autoUpdateEnabled = value;
    await _saveAutoUpdate();
    notifyListeners();
  }

  /// Establecer data saver específico
  Future<void> setDataSaver(bool value) async {
    if (_dataSaverMode == value) return;
    _dataSaverMode = value;
    await _saveDataSaver();
    notifyListeners();
  }

  // ========== Métodos Privados de Guardado ==========

  /// Guardar modo oscuro
  Future<void> _saveDarkMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyDarkMode, _isDarkMode);
      print('💾 Dark mode guardado: $_isDarkMode');
    } catch (e) {
      print('❌ Error guardando dark mode: $e');
    }
  }

  /// Guardar auto-update
  Future<void> _saveAutoUpdate() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyAutoUpdate, _autoUpdateEnabled);
      print('💾 Auto-update guardado: $_autoUpdateEnabled');
    } catch (e) {
      print('❌ Error guardando auto-update: $e');
    }
  }

  /// Guardar data saver
  Future<void> _saveDataSaver() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyDataSaver, _dataSaverMode);
      print('💾 Data saver guardado: $_dataSaverMode');
    } catch (e) {
      print('❌ Error guardando data saver: $e');
    }
  }

  /// NUEVO: Guardar idioma
  Future<void> _saveLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyLanguage, _locale.languageCode);
      print('💾 Idioma guardado: ${_locale.languageCode}');
    } catch (e) {
      print('❌ Error guardando idioma: $e');
    }
  }

  /// Limpiar todas las configuraciones (útil para testing)
  Future<void> clearAllSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      
      // Resetear a valores por defecto
      _isDarkMode = false;
      _autoUpdateEnabled = true;
      _dataSaverMode = false;
      _locale = const Locale('es');
      
      notifyListeners();
      print('🗑️ Settings limpiados');
    } catch (e) {
      print('❌ Error limpiando settings: $e');
    }
  }
}
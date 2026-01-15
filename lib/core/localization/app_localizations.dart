import 'package:flutter/material.dart';

/// Clase para manejar las traducciones de la app
/// Soporta: Español (es) y Mandarín (zh)
class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  /// Obtener instancia desde el contexto
  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  /// Delegate para MaterialApp
  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// Idiomas soportados
  static const List<Locale> supportedLocales = [
    Locale('es'), // Español
    Locale('zh'), // Mandarín
  ];

  /// Mapa de traducciones
  static final Map<String, Map<String, String>> _localizedValues = {
    'es': {
      // App
      'appName': 'Mas Cambios',
      'appSubtitle': 'Venezuela',
      
      // Navegación
      'calculator': 'Calculadora',
      'rates': 'Tasas',
      'settings': 'Configuración',
      'more': 'Más',
      
      // Tiempo
      'updatedAgo': 'Actualizado',
      'ago': 'hace',
      'seconds': 's',
      'minutes': 'min',
      'hours': 'horas',
      'days': 'días',
      'never': 'Nunca',
      
      // Estados
      'refreshRates': 'Actualizar tasas',
      'loading': 'Cargando...',
      'loadingCurrencies': 'Cargando monedas...',
      'errorLoadingRates': 'Error al cargar tasas',
      'unknownError': 'Error desconocido',
      'retry': 'Reintentar',
      
      // Tasas
      'exchangeRates': 'Tasas de Cambio',
      'currencyBs': 'Bs.',
      
      // NUEVO: BCV y USD
      'bcvRate': 'Tasa BCV',
      'bcvDate': 'Fecha BCV',
      'officialRate': 'Tasa Oficial',
      
      // Monedas
      'USD': 'Dólar E.U.A.',
      'EUR': 'Euro',
      'CNY': 'Yuan Chino',
      'COP': 'Peso Colombiano',
      'ARS': 'Peso Argentino',
      'PEN': 'Sol Peruano',
      'CLP': 'Peso Chileno',
      'USDT': 'Tether (USDT)',
      'VES': 'Bolívar',
      
      // Configuración - General
      'general': 'General',
      'autoUpdate': 'Auto-actualización',
      'autoUpdateDesc': 'Mantén las tasas de cambio actualizadas',
      'dataSaver': 'Modo ahorro de datos',
      'dataSaverDesc': 'Reducir el uso de datos al actualizar tasas',
      'darkMode': 'Modo oscuro',
      'darkModeDesc': 'Cambiar tema de la aplicación',
      'language': 'Idioma',
      'languageDesc': 'Cambiar idioma de la aplicación',
      
      // Configuración - Información
      'information': 'Información',
      'appVersion': 'Versión de la app',
      'dataSource': 'Fuente de datos',
      'dataSourceValue': 'Banco Central de Venezuela',
      
      // Configuración - Legal
      'legal': 'Legal',
      'privacyPolicy': 'Política de privacidad',
      
      // Idiomas
      'spanish': 'Español',
      'chinese': '中文 (Mandarín)',
      'selectLanguage': 'Seleccionar idioma',
      'cancel': 'Cancelar',
    },
    'zh': {
      // App
      'appName': '汇率换算',
      'appSubtitle': '委内瑞拉',
      
      // Navegación
      'calculator': '计算器',
      'rates': '汇率',
      'settings': '设置',
      'more': '更多',
      
      // Tiempo
      'updatedAgo': '更新于',
      'ago': '',
      'seconds': '秒前',
      'minutes': '分钟前',
      'hours': '小时前',
      'days': '天前',
      'never': '从未',
      
      // Estados
      'refreshRates': '刷新汇率',
      'loading': '加载中...',
      'loadingCurrencies': '加载货币中...',
      'errorLoadingRates': '加载汇率失败',
      'unknownError': '未知错误',
      'retry': '重试',
      
      // Tasas
      'exchangeRates': '汇率',
      'currencyBs': '玻',
      
      // NUEVO: BCV y USD
      'bcvRate': '央行汇率',
      'bcvDate': '央行日期',
      'officialRate': '官方汇率',
      
      // Monedas
      'USD': '美元',
      'EUR': '欧元',
      'CNY': '人民币',
      'COP': '哥伦比亚比索',
      'ARS': '阿根廷比索',
      'PEN': '秘鲁索尔',
      'CLP': '智利比索',
      'USDT': '泰达币 (USDT)',
      'VES': '玻利瓦尔',
      
      // Configuración - General
      'general': '通用',
      'autoUpdate': '自动更新',
      'autoUpdateDesc': '保持汇率自动更新',
      'dataSaver': '省流量模式',
      'dataSaverDesc': '更新汇率时减少数据使用',
      'darkMode': '深色模式',
      'darkModeDesc': '切换应用主题',
      'language': '语言',
      'languageDesc': '更改应用语言',
      
      // Configuración - Información
      'information': '信息',
      'appVersion': '应用版本',
      'dataSource': '数据来源',
      'dataSourceValue': '委内瑞拉中央银行',
      
      // Configuración - Legal
      'legal': '法律',
      'privacyPolicy': '隐私政策',
      
      // Idiomas
      'spanish': 'Español (西班牙语)',
      'chinese': '中文',
      'selectLanguage': '选择语言',
      'cancel': '取消',
    },
  };

  /// Obtener traducción por clave
  String translate(String key) {
    return _localizedValues[locale.languageCode]?[key] ?? 
           _localizedValues['es']?[key] ?? 
           key;
  }

  /// Getters convenientes para traducciones comunes
  String get appName => translate('appName');
  String get appSubtitle => translate('appSubtitle');
  
  String get calculator => translate('calculator');
  String get rates => translate('rates');
  String get settings => translate('settings');
  String get more => translate('more');
  
  String get updatedAgo => translate('updatedAgo');
  String get ago => translate('ago');
  String get seconds => translate('seconds');
  String get minutes => translate('minutes');
  String get hours => translate('hours');
  String get days => translate('days');
  String get never => translate('never');
  
  String get refreshRates => translate('refreshRates');
  String get loading => translate('loading');
  String get loadingCurrencies => translate('loadingCurrencies');
  String get errorLoadingRates => translate('errorLoadingRates');
  String get unknownError => translate('unknownError');
  String get retry => translate('retry');
  
  String get exchangeRates => translate('exchangeRates');
  String get currencyBs => translate('currencyBs');
  
  // NUEVO: BCV
  String get bcvRate => translate('bcvRate');
  String get bcvDate => translate('bcvDate');
  String get officialRate => translate('officialRate');
  
  String get general => translate('general');
  String get autoUpdate => translate('autoUpdate');
  String get autoUpdateDesc => translate('autoUpdateDesc');
  String get dataSaver => translate('dataSaver');
  String get dataSaverDesc => translate('dataSaverDesc');
  String get darkMode => translate('darkMode');
  String get darkModeDesc => translate('darkModeDesc');
  String get language => translate('language');
  String get languageDesc => translate('languageDesc');
  
  String get information => translate('information');
  String get appVersion => translate('appVersion');
  String get dataSource => translate('dataSource');
  String get dataSourceValue => translate('dataSourceValue');
  
  String get legal => translate('legal');
  String get privacyPolicy => translate('privacyPolicy');
  
  String get spanish => translate('spanish');
  String get chinese => translate('chinese');
  String get selectLanguage => translate('selectLanguage');
  String get cancel => translate('cancel');

  /// Obtener nombre de moneda traducido
  String getCurrencyName(String code) {
    return translate(code);
  }

  /// Formatear tiempo relativo según idioma
  String formatRelativeTime(int value, String unit) {
    if (locale.languageCode == 'zh') {
      // Formato chino: número + unidad
      return '$value${translate(unit)}';
    } else {
      // Formato español: hace + número + unidad
      return '${translate('ago')} $value ${translate(unit)}';
    }
  }

  /// NUEVO: Formatear fecha según idioma
  String formatDate(DateTime? date) {
    if (date == null) return '--/--/----';
    
    if (locale.languageCode == 'zh') {
      // Formato chino: YYYY年MM月DD日
      return '${date.year}年${date.month}月${date.day}日';
    } else {
      // Formato español: DD/MM/YYYY
      return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    }
  }

  /// NUEVO: Formatear fecha con nombre de mes
  String formatDateLong(DateTime? date) {
    if (date == null) return '-- --- ----';
    
    if (locale.languageCode == 'zh') {
      return '${date.year}年${date.month}月${date.day}日';
    } else {
      const months = [
        'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun',
        'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'
      ];
      return '${date.day} ${months[date.month - 1]} ${date.year}';
    }
  }
}

/// Delegate para cargar las localizaciones
class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['es', 'zh'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
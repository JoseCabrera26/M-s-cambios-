import 'package:intl/intl.dart';

/// Utilidades para formateo de fechas y tiempos
class DateFormatter {
  DateFormatter._(); // Constructor privado

  /// Formatea fecha y hora completa
  /// Ejemplo: "30 nov 2024, 10:45 AM"
  static String formatFullDateTime(DateTime dateTime) {
    final formatter = DateFormat('dd MMM yyyy, hh:mm a', 'es');
    return formatter.format(dateTime);
  }

  /// Formatea solo la fecha
  /// Ejemplo: "30 nov 2024"
  static String formatDate(DateTime dateTime) {
    final formatter = DateFormat('dd MMM yyyy', 'es');
    return formatter.format(dateTime);
  }

  /// Formatea solo la hora
  /// Ejemplo: "10:45 AM"
  static String formatTime(DateTime dateTime) {
    final formatter = DateFormat('hh:mm a', 'es');
    return formatter.format(dateTime);
  }

  /// Formatea tiempo relativo (hace X minutos/horas)
  /// Ejemplo: "hace 5 minutos", "hace 2 horas", "hace 3 días"
  static String formatRelativeTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inSeconds < 60) {
      return 'hace ${difference.inSeconds}s';
    } else if (difference.inMinutes < 60) {
      final minutes = difference.inMinutes;
      return 'hace $minutes min${minutes != 1 ? '' : ''}';
    } else if (difference.inHours < 24) {
      final hours = difference.inHours;
      return 'hace $hours hora${hours != 1 ? 's' : ''}';
    } else if (difference.inDays < 7) {
      final days = difference.inDays;
      return 'hace $days día${days != 1 ? 's' : ''}';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return 'hace $weeks semana${weeks != 1 ? 's' : ''}';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return 'hace $months mes${months != 1 ? 'es' : ''}';
    } else {
      final years = (difference.inDays / 365).floor();
      return 'hace $years año${years != 1 ? 's' : ''}';
    }
  }

  /// Formatea tiempo relativo detallado para última actualización
  /// Ejemplo: "Actualizado hace 5 minutos"
  static String formatLastUpdate(DateTime dateTime) {
    return 'Actualizado ${formatRelativeTime(dateTime)}';
  }

  /// Verifica si una fecha es de hoy
  static bool isToday(DateTime dateTime) {
    final now = DateTime.now();
    return dateTime.year == now.year &&
        dateTime.month == now.month &&
        dateTime.day == now.day;
  }

  /// Verifica si una fecha es de ayer
  static bool isYesterday(DateTime dateTime) {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return dateTime.year == yesterday.year &&
        dateTime.month == yesterday.month &&
        dateTime.day == yesterday.day;
  }

  /// Formatea fecha de forma inteligente
  /// Muestra "Hoy", "Ayer", o la fecha completa
  static String formatSmartDate(DateTime dateTime) {
    if (isToday(dateTime)) {
      return 'Hoy, ${formatTime(dateTime)}';
    } else if (isYesterday(dateTime)) {
      return 'Ayer, ${formatTime(dateTime)}';
    } else {
      return formatFullDateTime(dateTime);
    }
  }

  /// Verifica si los datos están desactualizados
  /// Retorna true si han pasado más de X minutos
  static bool isOutdated(DateTime dateTime, {int minutesThreshold = 30}) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    return difference.inMinutes > minutesThreshold;
  }

  /// Obtiene un mensaje de estado de actualización
  /// Útil para mostrar avisos al usuario
  static String getUpdateStatusMessage(DateTime lastUpdate) {
    final now = DateTime.now();
    final difference = now.difference(lastUpdate);

    if (difference.inMinutes < 5) {
      return 'Datos actualizados';
    } else if (difference.inMinutes < 30) {
      return 'Datos recientes';
    } else if (difference.inHours < 6) {
      return 'Datos de hace ${difference.inHours} horas';
    } else {
      return 'Datos desactualizados - Actualiza manualmente';
    }
  }

  /// Formatea duración
  /// Ejemplo: Duration(minutes: 125) -> "2h 5min"
  static String formatDuration(Duration duration) {
    if (duration.inHours > 0) {
      final hours = duration.inHours;
      final minutes = duration.inMinutes.remainder(60);
      return '${hours}h ${minutes}min';
    } else if (duration.inMinutes > 0) {
      return '${duration.inMinutes}min';
    } else {
      return '${duration.inSeconds}s';
    }
  }

  /// Parsea string ISO 8601 a DateTime de forma segura
  static DateTime? parseIsoString(String? isoString) {
    if (isoString == null || isoString.isEmpty) return null;
    try {
      return DateTime.parse(isoString);
    } catch (e) {
      return null;
    }
  }

  /// Convierte DateTime a string ISO 8601
  static String toIsoString(DateTime dateTime) {
    return dateTime.toIso8601String();
  }

  /// Obtiene timestamp actual en milisegundos
  static int getCurrentTimestamp() {
    return DateTime.now().millisecondsSinceEpoch;
  }

  /// Convierte timestamp en milisegundos a DateTime
  static DateTime fromTimestamp(int timestamp) {
    return DateTime.fromMillisecondsSinceEpoch(timestamp);
  }

  /// Formatea para mostrar en banner de "Sin conexión"
  /// Ejemplo: "Sin conexión - Mostrando datos de hace 3 horas"
  static String formatOfflineBanner(DateTime lastUpdate) {
    final now = DateTime.now();
    final difference = now.difference(lastUpdate);

    if (difference.inHours < 1) {
      return 'Sin conexión - Mostrando datos de hace ${difference.inMinutes} min';
    } else if (difference.inHours < 24) {
      return 'Sin conexión - Mostrando datos de hace ${difference.inHours} horas';
    } else {
      return 'Sin conexión - Mostrando datos de hace ${difference.inDays} días';
    }
  }

  /// Obtiene la hora local en formato legible
  /// Ejemplo: "Sábado, 30 de noviembre de 2024"
  static String formatLongDate(DateTime dateTime) {
    final formatter = DateFormat('EEEE, d \'de\' MMMM \'de\' yyyy', 'es');
    return formatter.format(dateTime);
  }
}
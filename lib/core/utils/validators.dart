/// Utilidades de validación para formularios
class Validators {
  Validators._(); // Constructor privado

  /// Valida que un campo no esté vacío
  static String? required(String? value, {String? fieldName}) {
    if (value == null || value.trim().isEmpty) {
      return '${fieldName ?? "Este campo"} es requerido';
    }
    return null;
  }

  /// Valida email
  static String? email(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email es requerido';
    }
    
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    
    if (!emailRegex.hasMatch(value)) {
      return 'Email inválido';
    }
    
    return null;
  }

  /// Valida número de teléfono venezolano
  static String? phoneVenezuela(String? value) {
    if (value == null || value.isEmpty) {
      return 'Teléfono es requerido';
    }
    
    // Remover espacios, guiones, paréntesis
    final cleaned = value.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    
    // Validar formato venezolano: +58XXXXXXXXXX o 0XXXXXXXXX
    final phoneRegex = RegExp(r'^(\+58|0)(4|2|3|5)\d{9}$');
    
    if (!phoneRegex.hasMatch(cleaned)) {
      return 'Teléfono venezolano inválido';
    }
    
    return null;
  }

  /// Valida longitud mínima
  static String? minLength(String? value, int minLength, {String? fieldName}) {
    if (value == null || value.isEmpty) {
      return '${fieldName ?? "Este campo"} es requerido';
    }
    
    if (value.length < minLength) {
      return '${fieldName ?? "Este campo"} debe tener al menos $minLength caracteres';
    }
    
    return null;
  }

  /// Valida longitud máxima
  static String? maxLength(String? value, int maxLength, {String? fieldName}) {
    if (value != null && value.length > maxLength) {
      return '${fieldName ?? "Este campo"} no puede tener más de $maxLength caracteres';
    }
    return null;
  }

  /// Valida número decimal
  static String? decimal(String? value, {String? fieldName}) {
    if (value == null || value.isEmpty) {
      return '${fieldName ?? "Este campo"} es requerido';
    }
    
    final number = double.tryParse(value.replaceAll(',', '.'));
    
    if (number == null) {
      return '${fieldName ?? "Este campo"} debe ser un número válido';
    }
    
    return null;
  }

  /// Valida número entero
  static String? integer(String? value, {String? fieldName}) {
    if (value == null || value.isEmpty) {
      return '${fieldName ?? "Este campo"} es requerido';
    }
    
    final number = int.tryParse(value);
    
    if (number == null) {
      return '${fieldName ?? "Este campo"} debe ser un número entero';
    }
    
    return null;
  }

  /// Valida rango numérico
  static String? range(
    String? value,
    double min,
    double max, {
    String? fieldName,
  }) {
    if (value == null || value.isEmpty) {
      return '${fieldName ?? "Este campo"} es requerido';
    }
    
    final number = double.tryParse(value.replaceAll(',', '.'));
    
    if (number == null) {
      return '${fieldName ?? "Este campo"} debe ser un número válido';
    }
    
    if (number < min || number > max) {
      return '${fieldName ?? "Este campo"} debe estar entre $min y $max';
    }
    
    return null;
  }

  /// Valida número positivo
  static String? positive(String? value, {String? fieldName}) {
    if (value == null || value.isEmpty) {
      return '${fieldName ?? "Este campo"} es requerido';
    }
    
    final number = double.tryParse(value.replaceAll(',', '.'));
    
    if (number == null) {
      return '${fieldName ?? "Este campo"} debe ser un número válido';
    }
    
    if (number <= 0) {
      return '${fieldName ?? "Este campo"} debe ser mayor a 0';
    }
    
    return null;
  }

  /// Valida que dos campos coincidan (ej: confirmar contraseña)
  static String? match(String? value, String? otherValue, {String? fieldName}) {
    if (value == null || value.isEmpty) {
      return '${fieldName ?? "Este campo"} es requerido';
    }
    
    if (value != otherValue) {
      return '${fieldName ?? "Los campos"} no coinciden';
    }
    
    return null;
  }

  /// Valida URL
  static String? url(String? value) {
    if (value == null || value.isEmpty) {
      return 'URL es requerida';
    }
    
    final urlRegex = RegExp(
      r'^https?:\/\/(www\.)?[-a-zA-Z0-9@:%._\+~#=]{2,256}\.[a-z]{2,6}\b([-a-zA-Z0-9@:%_\+.~#?&//=]*)$',
    );
    
    if (!urlRegex.hasMatch(value)) {
      return 'URL inválida';
    }
    
    return null;
  }

  /// Combinar múltiples validadores
  static String? Function(String?) combine(
    List<String? Function(String?)> validators,
  ) {
    return (String? value) {
      for (final validator in validators) {
        final result = validator(value);
        if (result != null) {
          return result;
        }
      }
      return null;
    };
  }
}

/// Ejemplo de uso:
/// 
/// TextFormField(
///   validator: Validators.combine([
///     (value) => Validators.required(value, fieldName: 'Email'),
///     Validators.email,
///   ]),
/// )
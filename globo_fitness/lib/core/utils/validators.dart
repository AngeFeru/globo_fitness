/// Validators - Validadores de formularios
///
/// Funciones para validar inputs de usuario en formularios.
///
/// ¿Por qué usar validadores?
/// - Evita datos inválidos en la app
/// - Proporciona feedback inmediato al usuario
/// - Previene errores en cálculos (ej: BMI con altura 0)
/// - Centraliza la lógica de validación
///
/// Ejemplo de uso en un TextFormField:
/// ```dart
/// TextFormField(
///   validator: (value) => Validators.required(value, 'Height'),
/// )
/// ```
class Validators {
  // Private constructor - Esta clase no debe ser instanciada
  Validators._();

  // ==================== General Validators ====================

  /// Valida que el campo no esté vacío
  ///
  /// Parámetros:
  /// - value: El texto a validar
  /// - fieldName: Nombre del campo para el mensaje de error (opcional)
  ///
  /// Retorna:
  /// - null si es válido
  /// - String con mensaje de error si es inválido
  ///
  /// Ejemplo:
  /// ```dart
  /// Validators.required('', 'Name') // 'Name is required'
  /// Validators.required('John') // null (válido)
  /// ```
  static String? required(String? value, [String? fieldName]) {
    if (value == null || value.trim().isEmpty) {
      return '${fieldName ?? 'This field'} is required';
    }
    return null;
  }

  /// Valida que sea un número válido
  ///
  /// Ejemplo:
  /// ```dart
  /// Validators.number('abc') // 'Please enter a valid number'
  /// Validators.number('123.45') // null (válido)
  /// ```
  static String? number(String? value, [String? fieldName]) {
    // Primero verificar que no esté vacío
    final requiredError = required(value, fieldName);
    if (requiredError != null) return requiredError;

    // Intentar convertir a número
    if (double.tryParse(value!) == null) {
      return 'Please enter a valid number';
    }

    return null;
  }

  /// Valida que un número esté dentro de un rango
  ///
  /// Parámetros:
  /// - value: El texto a validar
  /// - min: Valor mínimo permitido
  /// - max: Valor máximo permitido
  /// - fieldName: Nombre del campo (opcional)
  ///
  /// Ejemplo:
  /// ```dart
  /// Validators.range('150', 50, 100, 'Age')
  /// // 'Age must be between 50 and 100'
  /// ```
  static String? range(
    String? value,
    double min,
    double max, [
    String? fieldName,
  ]) {
    // Primero verificar que sea un número válido
    final numberError = number(value, fieldName);
    if (numberError != null) return numberError;

    // Verificar el rango
    final num = double.parse(value!);
    if (num < min || num > max) {
      return '${fieldName ?? 'Value'} must be between $min and $max';
    }

    return null;
  }

  // ==================== BMI Specific Validators ====================

  /// Valida la altura según el sistema de medida
  ///
  /// Rangos:
  /// - Métrico (metros): 0.5 - 3.0
  /// - Imperial (pulgadas): 20 - 120
  ///
  /// Ejemplo:
  /// ```dart
  /// Validators.height('1.75', true) // null (válido - métrico)
  /// Validators.height('72', false) // null (válido - imperial)
  /// Validators.height('0.3', true) // 'Height must be between 0.5 and 3.0'
  /// ```
  static String? height(String? value, bool isMetric) {
    if (isMetric) {
      // Métrico: entre 0.5m y 3.0m
      return range(value, 0.5, 3.0, 'Height');
    } else {
      // Imperial: entre 20 y 120 pulgadas
      return range(value, 20, 120, 'Height');
    }
  }

  /// Valida el peso según el sistema de medida
  ///
  /// Rangos:
  /// - Métrico (kg): 10 - 500
  /// - Imperial (libras): 20 - 1000
  ///
  /// Ejemplo:
  /// ```dart
  /// Validators.weight('70', true) // null (válido - métrico)
  /// Validators.weight('154', false) // null (válido - imperial)
  /// Validators.weight('5', true) // 'Weight must be between 10 and 500'
  /// ```
  static String? weight(String? value, bool isMetric) {
    if (isMetric) {
      // Métrico: entre 10kg y 500kg
      return range(value, 10, 500, 'Weight');
    } else {
      // Imperial: entre 20lb y 1000lb
      return range(value, 20, 1000, 'Weight');
    }
  }

  // ==================== Weather Specific Validators ====================

  /// Valida que el nombre de la ciudad no esté vacío
  ///
  /// Ejemplo:
  /// ```dart
  /// Validators.cityName('') // 'City name is required'
  /// Validators.cityName('Montevideo') // null (válido)
  /// ```
  static String? cityName(String? value) {
    return required(value, 'City name');
  }

  // ==================== Session Specific Validators ====================

  /// Valida la descripción de una sesión de entrenamiento
  ///
  /// Ejemplo:
  /// ```dart
  /// Validators.sessionDescription('') // 'Description is required'
  /// Validators.sessionDescription('Morning run') // null (válido)
  /// ```
  static String? sessionDescription(String? value) {
    return required(value, 'Description');
  }

  /// Valida que el tipo de ejercicio no esté vacío
  ///
  /// Ejemplo:
  /// ```dart
  /// Validators.exerciseType('') // 'Exercise type is required'
  /// Validators.exerciseType('Running') // null (válido)
  /// ```
  static String? exerciseType(String? value) {
    return required(value, 'Exercise type');
  }

  // ==================== Email Validator (para uso futuro) ====================

  /// Valida que sea un email con formato válido
  ///
  /// Ejemplo:
  /// ```dart
  /// Validators.email('test@example.com') // null (válido)
  /// Validators.email('invalid-email') // 'Please enter a valid email'
  /// ```
  static String? email(String? value) {
    final requiredError = required(value, 'Email');
    if (requiredError != null) return requiredError;

    // Regex simple para validar emails
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value!)) {
      return 'Please enter a valid email';
    }

    return null;
  }
}

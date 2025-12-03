import 'package:intl/intl.dart';

/// Extensions - Extensiones útiles
///
/// Las extensiones agregan métodos a clases existentes sin modificarlas.
///
/// ¿Por qué usar extensiones?
/// - Código más limpio y legible
/// - Métodos reutilizables
/// - Funcionan como si fueran parte de la clase original
///
/// Ejemplo antes:
/// ```dart
/// final formatted = text[0].toUpperCase() + text.substring(1);
/// ```
///
/// Ejemplo después (con extensión):
/// ```dart
/// final formatted = text.capitalize();
/// ```

// ==================== String Extensions ====================

/// Extensiones para String
extension StringExtensions on String {
  /// Capitaliza la primera letra de un string
  ///
  /// Ejemplo:
  /// ```dart
  /// 'hello'.capitalize() // 'Hello'
  /// 'world'.capitalize() // 'World'
  /// ''.capitalize() // ''
  /// ```
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }

  /// Capitaliza todas las palabras
  ///
  /// Ejemplo:
  /// ```dart
  /// 'hello world'.capitalizeWords() // 'Hello World'
  /// 'buenos aires'.capitalizeWords() // 'Buenos Aires'
  /// ```
  String capitalizeWords() {
    if (isEmpty) return this;
    return split(' ').map((word) => word.capitalize()).join(' ');
  }

  /// Verifica si es un email válido (validación básica)
  ///
  /// Ejemplo:
  /// ```dart
  /// 'test@example.com'.isValidEmail // true
  /// 'invalid-email'.isValidEmail // false
  /// ```
  bool get isValidEmail {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(this);
  }

  /// Verifica si es un número válido
  ///
  /// Ejemplo:
  /// ```dart
  /// '123'.isNumeric // true
  /// '12.5'.isNumeric // true
  /// 'abc'.isNumeric // false
  /// ```
  bool get isNumeric {
    return double.tryParse(this) != null;
  }

  /// Elimina todos los espacios en blanco
  ///
  /// Ejemplo:
  /// ```dart
  /// 'hello world'.removeWhitespace() // 'helloworld'
  /// '  test  '.removeWhitespace() // 'test'
  /// ```
  String removeWhitespace() {
    return replaceAll(RegExp(r'\s+'), '');
  }
}

// ==================== DateTime Extensions ====================

/// Extensiones para DateTime
extension DateTimeExtensions on DateTime {
  /// Formatea como "YYYY-MM-DD"
  ///
  /// Útil para APIs que requieren este formato
  ///
  /// Ejemplo:
  /// ```dart
  /// DateTime(2025, 12, 3).toDateString() // '2025-12-03'
  /// DateTime.now().toDateString() // '2025-12-03'
  /// ```
  String toDateString() {
    return DateFormat('yyyy-MM-dd').format(this);
  }

  /// Formatea como "DD/MM/YYYY"
  ///
  /// Formato amigable para mostrar al usuario
  ///
  /// Ejemplo:
  /// ```dart
  /// DateTime(2025, 12, 3).toDisplayDate() // '03/12/2025'
  /// ```
  String toDisplayDate() {
    return DateFormat('dd/MM/yyyy').format(this);
  }

  /// Formatea como "DD/MM/YYYY HH:mm"
  ///
  /// Incluye fecha y hora
  ///
  /// Ejemplo:
  /// ```dart
  /// DateTime(2025, 12, 3, 14, 30).toDisplayDateTime()
  /// // '03/12/2025 14:30'
  /// ```
  String toDisplayDateTime() {
    return DateFormat('dd/MM/yyyy HH:mm').format(this);
  }

  /// Formatea como "HH:mm"
  ///
  /// Solo la hora
  ///
  /// Ejemplo:
  /// ```dart
  /// DateTime(2025, 12, 3, 14, 30).toTimeString() // '14:30'
  /// ```
  String toTimeString() {
    return DateFormat('HH:mm').format(this);
  }

  /// Verifica si es hoy
  ///
  /// Ejemplo:
  /// ```dart
  /// DateTime.now().isToday // true
  /// DateTime(2025, 12, 2).isToday // false (si hoy es 3)
  /// ```
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  /// Verifica si es ayer
  ///
  /// Ejemplo:
  /// ```dart
  /// DateTime.now().subtract(Duration(days: 1)).isYesterday // true
  /// ```
  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year &&
        month == yesterday.month &&
        day == yesterday.day;
  }

  /// Obtiene el inicio del día (00:00:00)
  ///
  /// Ejemplo:
  /// ```dart
  /// DateTime(2025, 12, 3, 14, 30).startOfDay
  /// // DateTime(2025, 12, 3, 0, 0, 0)
  /// ```
  DateTime get startOfDay {
    return DateTime(year, month, day);
  }

  /// Obtiene el fin del día (23:59:59)
  ///
  /// Ejemplo:
  /// ```dart
  /// DateTime(2025, 12, 3, 14, 30).endOfDay
  /// // DateTime(2025, 12, 3, 23, 59, 59)
  /// ```
  DateTime get endOfDay {
    return DateTime(year, month, day, 23, 59, 59);
  }
}

// ==================== Double Extensions ====================

/// Extensiones para double
extension DoubleExtensions on double {
  /// Redondea a N decimales
  ///
  /// Parámetros:
  /// - decimals: Número de decimales a mantener
  ///
  /// Ejemplo:
  /// ```dart
  /// 3.14159.roundToDecimals(2) // 3.14
  /// 25.6789.roundToDecimals(1) // 25.7
  /// 10.5.roundToDecimals(0) // 11.0
  /// ```
  double roundToDecimals(int decimals) {
    final mod = 10.0 * decimals;
    return ((this * mod).round().toDouble()) / mod;
  }

  /// Convierte a String con N decimales
  ///
  /// Similar a roundToDecimals pero retorna String
  ///
  /// Ejemplo:
  /// ```dart
  /// 3.14159.toStringWithDecimals(2) // '3.14'
  /// 25.0.toStringWithDecimals(2) // '25.00'
  /// ```
  String toStringWithDecimals(int decimals) {
    return toStringAsFixed(decimals);
  }

  /// Verifica si es un número entero
  ///
  /// Ejemplo:
  /// ```dart
  /// 5.0.isInteger // true
  /// 5.5.isInteger // false
  /// ```
  bool get isInteger {
    return this == roundToDouble();
  }
}

// ==================== Int Extensions ====================

/// Extensiones para int
extension IntExtensions on int {
  /// Verifica si es par
  ///
  /// Ejemplo:
  /// ```dart
  /// 4.isEven // true
  /// 5.isEven // false
  /// ```
  ///
  /// Nota: Esta extensión ya existe en Dart, pero la incluimos
  /// aquí como ejemplo educativo

  /// Verifica si es impar
  ///
  /// Ejemplo:
  /// ```dart
  /// 5.isOdd // true
  /// 4.isOdd // false
  /// ```
  ///
  /// Nota: Esta extensión ya existe en Dart

  /// Convierte a Duration en días
  ///
  /// Ejemplo:
  /// ```dart
  /// 7.days // Duration(days: 7)
  /// 1.days // Duration(days: 1)
  /// ```
  Duration get days => Duration(days: this);

  /// Convierte a Duration en horas
  ///
  /// Ejemplo:
  /// ```dart
  /// 2.hours // Duration(hours: 2)
  /// ```
  Duration get hours => Duration(hours: this);

  /// Convierte a Duration en minutos
  ///
  /// Ejemplo:
  /// ```dart
  /// 30.minutes // Duration(minutes: 30)
  /// ```
  Duration get minutes => Duration(minutes: this);

  /// Convierte a Duration en segundos
  ///
  /// Ejemplo:
  /// ```dart
  /// 45.seconds // Duration(seconds: 45)
  /// ```
  Duration get seconds => Duration(seconds: this);
}

// ==================== List Extensions ====================

/// Extensiones para List
extension ListExtensions<T> on List<T> {
  /// Obtiene el primer elemento o null si está vacía
  ///
  /// Evita el error "Bad state: No element"
  ///
  /// Ejemplo:
  /// ```dart
  /// [1, 2, 3].firstOrNull // 1
  /// [].firstOrNull // null
  /// ```
  T? get firstOrNull {
    return isEmpty ? null : first;
  }

  /// Obtiene el último elemento o null si está vacía
  ///
  /// Ejemplo:
  /// ```dart
  /// [1, 2, 3].lastOrNull // 3
  /// [].lastOrNull // null
  /// ```
  T? get lastOrNull {
    return isEmpty ? null : last;
  }
}

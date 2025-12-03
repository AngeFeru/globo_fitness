import 'package:equatable/equatable.dart';

/// BMI Result Entity
///
/// Representa el resultado del cálculo de BMI.
///
/// En Clean Architecture, las entidades son objetos de negocio puros:
/// - No dependen de Flutter
/// - No tienen lógica de presentación
/// - Solo contienen datos y reglas de negocio básicas
///
/// ¿Por qué usar Equatable?
/// - Permite comparar objetos por valor en vez de referencia
/// - Útil para Riverpod (detecta cambios correctamente)
/// - Simplifica testing
///
/// Ejemplo:
/// ```dart
/// final result1 = BmiResult(bmi: 25.0, category: 'Normal');
/// final result2 = BmiResult(bmi: 25.0, category: 'Normal');
/// print(result1 == result2); // true (gracias a Equatable)
/// ```
class BmiResult extends Equatable {
  /// Valor del BMI calculado
  final double bmi;

  /// Categoría del BMI
  /// - Underweight (< 18.5)
  /// - Normal (18.5 - 24.9)
  /// - Overweight (25.0 - 29.9)
  /// - Obese (>= 30.0)
  final BmiCategory category;

  /// Mensaje descriptivo para el usuario
  final String message;

  const BmiResult({
    required this.bmi,
    required this.category,
    required this.message,
  });

  /// Lista de propiedades para comparación
  /// Equatable usa esto para determinar si dos objetos son iguales
  @override
  List<Object?> get props => [bmi, category, message];

  /// Representación en String (útil para debugging)
  @override
  String toString() {
    return 'BmiResult(bmi: ${bmi.toStringAsFixed(2)}, category: $category)';
  }
}

/// Categorías de BMI
///
/// Enum que representa las categorías según los estándares de la OMS
enum BmiCategory {
  /// BMI < 18.5 - Bajo peso
  underweight,

  /// BMI 18.5 - 24.9 - Peso normal
  normal,

  /// BMI 25.0 - 29.9 - Sobrepeso
  overweight,

  /// BMI >= 30.0 - Obesidad
  obese;

  /// Obtiene el label amigable de la categoría
  ///
  /// Ejemplo:
  /// ```dart
  /// BmiCategory.normal.label // 'Normal Weight'
  /// ```
  String get label {
    switch (this) {
      case BmiCategory.underweight:
        return 'Underweight';
      case BmiCategory.normal:
        return 'Normal Weight';
      case BmiCategory.overweight:
        return 'Overweight';
      case BmiCategory.obese:
        return 'Obese';
    }
  }

  /// Obtiene un mensaje descriptivo para la categoría
  ///
  /// Ejemplo:
  /// ```dart
  /// BmiCategory.normal.description
  /// // 'You have a healthy body weight!'
  /// ```
  String get description {
    switch (this) {
      case BmiCategory.underweight:
        return 'You may need to gain some weight. Consult with a healthcare professional.';
      case BmiCategory.normal:
        return 'You have a healthy body weight! Keep it up!';
      case BmiCategory.overweight:
        return 'You may need to lose some weight. Consider a balanced diet and exercise.';
      case BmiCategory.obese:
        return 'You should consult with a healthcare professional about your weight.';
    }
  }

  /// Determina la categoría basándose en el valor de BMI
  ///
  /// Parámetros:
  /// - bmi: El valor del BMI calculado
  ///
  /// Retorna:
  /// - La categoría correspondiente
  ///
  /// Ejemplo:
  /// ```dart
  /// BmiCategory.fromBmi(22.5) // BmiCategory.normal
  /// BmiCategory.fromBmi(17.0) // BmiCategory.underweight
  /// ```
  static BmiCategory fromBmi(double bmi) {
    if (bmi < 18.5) {
      return BmiCategory.underweight;
    } else if (bmi < 25.0) {
      return BmiCategory.normal;
    } else if (bmi < 30.0) {
      return BmiCategory.overweight;
    } else {
      return BmiCategory.obese;
    }
  }
}

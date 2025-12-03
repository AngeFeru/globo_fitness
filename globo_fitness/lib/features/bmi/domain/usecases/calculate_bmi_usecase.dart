import '../entities/bmi_result.dart';

/// Calculate BMI Use Case
///
/// Un Use Case representa una acción o funcionalidad específica de la app.
///
/// ¿Por qué usar Use Cases?
/// - Separa la lógica de negocio de la UI
/// - Reutilizable (puede usarse desde múltiples pantallas)
/// - Fácil de testear (no depende de widgets)
/// - Documenta las capacidades de la app
///
/// Flujo:
/// ```
/// UI (Screen) → Provider → Use Case → Entity
/// ```
///
/// Ejemplo de uso:
/// ```dart
/// final usecase = CalculateBmiUseCase();
/// final result = usecase.execute(
///   height: 1.75,
///   weight: 70,
///   isMetric: true,
/// );
/// print(result.bmi); // 22.86
/// print(result.category); // BmiCategory.normal
/// ```
class CalculateBmiUseCase {
  /// Ejecuta el cálculo del BMI
  ///
  /// Parámetros:
  /// - height: Altura (en metros si isMetric=true, en pulgadas si false)
  /// - weight: Peso (en kg si isMetric=true, en libras si false)
  /// - isMetric: true para sistema métrico, false para imperial
  ///
  /// Retorna:
  /// - BmiResult con el BMI calculado y su categoría
  ///
  /// Fórmulas:
  /// - Métrico: BMI = peso(kg) / altura(m)²
  /// - Imperial: BMI = peso(lb) × 703 / altura(in)²
  ///
  /// Ejemplo métrico:
  /// ```dart
  /// execute(height: 1.75, weight: 70, isMetric: true)
  /// // BMI = 70 / (1.75 * 1.75) = 22.86
  /// ```
  ///
  /// Ejemplo imperial:
  /// ```dart
  /// execute(height: 69, weight: 154, isMetric: false)
  /// // BMI = 154 * 703 / (69 * 69) = 22.75
  /// ```
  BmiResult execute({
    required double height,
    required double weight,
    required bool isMetric,
  }) {
    // ==================== Validación ====================

    // Validar que los valores sean positivos
    if (height <= 0 || weight <= 0) {
      throw ArgumentError('Height and weight must be positive numbers');
    }

    // ==================== Cálculo ====================

    // Calcular BMI según el sistema de medida
    final double bmi;
    if (isMetric) {
      // Fórmula métrica: BMI = peso(kg) / altura(m)²
      bmi = weight / (height * height);
    } else {
      // Fórmula imperial: BMI = peso(lb) × 703 / altura(in)²
      bmi = weight * 703 / (height * height);
    }

    // ==================== Categorización ====================

    // Determinar la categoría según el valor de BMI
    final category = BmiCategory.fromBmi(bmi);

    // Construir mensaje descriptivo
    final message = _buildMessage(bmi, category);

    // ==================== Resultado ====================

    // Retornar la entidad con los datos calculados
    return BmiResult(
      bmi: bmi,
      category: category,
      message: message,
    );
  }

  /// Construye un mensaje descriptivo basado en el BMI y la categoría
  ///
  /// Parámetros:
  /// - bmi: El valor del BMI
  /// - category: La categoría del BMI
  ///
  /// Retorna:
  /// - Un mensaje amigable para mostrar al usuario
  String _buildMessage(double bmi, BmiCategory category) {
    final bmiText = bmi.toStringAsFixed(2);
    final categoryLabel = category.label;
    final description = category.description;

    return 'Your BMI is $bmiText ($categoryLabel).\n$description';
  }
}

// ==================== Explicación Educativa ====================

/// ¿Por qué no usar un método static?
///
/// Podrías pensar: "¿Por qué no hacer esto simplemente?"
/// ```dart
/// static double calculateBmi(double height, double weight) { }
/// ```
///
/// Razones para usar una clase:
/// 1. **Testeable**: Podemos crear mocks para testing
/// 2. **Inyectable**: GetIt puede registrarla como dependencia
/// 3. **Extensible**: Podemos agregar más métodos relacionados
/// 4. **Patrón consistente**: Todos los use cases siguen la misma estructura

/// ¿Por qué no validar en la UI?
///
/// La validación en la UI es para UX (mostrar errores inmediatos).
/// La validación en el Use Case es para integridad de datos.
///
/// Ejemplo:
/// - UI valida: "El campo no puede estar vacío" → UX
/// - Use Case valida: "Height debe ser > 0" → Integridad de datos
///
/// Ambas son importantes y complementarias.

/// ¿Por qué retornar BmiResult en lugar de solo el número?
///
/// Retornar solo el número:
/// ```dart
/// double calculate(...) { return 22.86; }
/// ```
///
/// Problemas:
/// - La UI tiene que calcular la categoría
/// - La UI tiene que crear el mensaje
/// - Lógica de negocio mezclada con presentación
///
/// Retornar BmiResult:
/// ```dart
/// BmiResult calculate(...) { return BmiResult(...); }
/// ```
///
/// Ventajas:
/// - Toda la lógica en un solo lugar
/// - La UI solo muestra datos
/// - Más fácil de testear
/// - Más fácil de mantener

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/bmi_result.dart';
import '../../domain/usecases/calculate_bmi_usecase.dart';

/// BMI State
///
/// Representa el estado de la pantalla de BMI.
///
/// Estados posibles:
/// - initial: No se ha calculado nada
/// - loading: Calculando (aunque BMI es instantáneo, dejamos este estado por consistencia)
/// - success: Cálculo exitoso con resultado
/// - error: Error en el cálculo (altura/peso inválidos)
abstract class BmiState {}

/// Estado inicial
class BmiInitial extends BmiState {}

/// Estado de carga
class BmiLoading extends BmiState {}

/// Estado de éxito con resultado
class BmiSuccess extends BmiState {
  final BmiResult result;
  BmiSuccess(this.result);
}

/// Estado de error
class BmiError extends BmiState {
  final String message;
  BmiError(this.message);
}

/// BMI Notifier
///
/// Maneja el estado y la lógica de la pantalla de BMI.
///
/// ¿Por qué usar Notifier en lugar de StateProvider?
/// - StateNotifier: Para estado complejo con múltiples estados
/// - StateProvider: Para estado simple (ej: contador)
///
/// Flujo:
/// ```
/// User Input → Screen llama calculateBmi()
///   ↓
/// Notifier ejecuta use case
///   ↓
/// Notifier actualiza state
///   ↓
/// Screen se reconstruye automáticamente
/// ```
class BmiNotifier extends Notifier<BmiState> {
  /// Use case para calcular BMI
  /// Lo obtenemos por inyección de dependencias
  late final CalculateBmiUseCase _calculateBmiUseCase;

  @override
  BmiState build() {
    // Inicializar el use case
    // Nota: En una app más grande, esto vendría de GetIt
    _calculateBmiUseCase = CalculateBmiUseCase();

    // Estado inicial
    return BmiInitial();
  }

  /// Calcula el BMI
  ///
  /// Parámetros:
  /// - height: Altura como String (viene del TextField)
  /// - weight: Peso como String (viene del TextField)
  /// - isMetric: Sistema de medida
  ///
  /// Actualiza el state según el resultado
  void calculateBmi({
    required String height,
    required String weight,
    required bool isMetric,
  }) {
    // ==================== Validación ====================

    // Intentar parsear los inputs
    final heightValue = double.tryParse(height);
    final weightValue = double.tryParse(weight);

    // Validar que sean números válidos
    if (heightValue == null || weightValue == null) {
      state = BmiError('Please enter valid numbers');
      return;
    }

    // Validar que sean positivos
    if (heightValue <= 0 || weightValue <= 0) {
      state = BmiError('Height and weight must be positive');
      return;
    }

    // ==================== Cálculo ====================

    try {
      // Opcional: Mostrar loading (aunque es instantáneo)
      // state = BmiLoading();

      // Ejecutar el use case
      final result = _calculateBmiUseCase.execute(
        height: heightValue,
        weight: weightValue,
        isMetric: isMetric,
      );

      // Actualizar a estado de éxito
      state = BmiSuccess(result);
    } catch (e) {
      // Manejar cualquier error inesperado
      state = BmiError('Error calculating BMI: ${e.toString()}');
    }
  }

  /// Resetea el estado a inicial
  ///
  /// Útil cuando el usuario quiere calcular de nuevo
  void reset() {
    state = BmiInitial();
  }
}

/// Provider del notifier
///
/// Este es el provider que usaremos en la UI.
///
/// Ejemplo de uso en un widget:
/// ```dart
/// class BmiScreen extends ConsumerWidget {
///   @override
///   Widget build(BuildContext context, WidgetRef ref) {
///     // Observar el state
///     final state = ref.watch(bmiProvider);
///
///     // Obtener el notifier para llamar métodos
///     final notifier = ref.read(bmiProvider.notifier);
///
///     // Llamar calculateBmi cuando se presiona el botón
///     ElevatedButton(
///       onPressed: () => notifier.calculateBmi(
///         height: heightController.text,
///         weight: weightController.text,
///         isMetric: true,
///       ),
///       child: Text('Calculate'),
///     );
///   }
/// }
/// ```
final bmiProvider = NotifierProvider<BmiNotifier, BmiState>(
  () => BmiNotifier(),
);

// ==================== Explicación Educativa ====================

/// ¿Por qué sealed class para BmiState?
///
/// `sealed` es una característica de Dart 3 que permite pattern matching exhaustivo.
///
/// ANTES (sin sealed):
/// ```dart
/// if (state is BmiSuccess) {
///   // ...
/// } else if (state is BmiError) {
///   // ...
/// }
/// // ¿Qué pasa si olvidas un caso? El compilador no te avisa
/// ```
///
/// DESPUÉS (con sealed):
/// ```dart
/// switch (state) {
///   case BmiInitial(): // ...
///   case BmiLoading(): // ...
///   case BmiSuccess(): // ...
///   case BmiError(): // ...
/// }
/// // Si olvidas un caso, ¡error de compilación!
/// ```

/// ¿Por qué no poner la lógica directamente en el widget?
///
/// Podrías hacer esto:
/// ```dart
/// class _BmiScreenState extends State<BmiScreen> {
///   void calculateBmi() {
///     final bmi = weight / (height * height);
///     setState(() { result = bmi; });
///   }
/// }
/// ```
///
/// Problemas:
/// - Lógica mezclada con UI
/// - No reutilizable
/// - Difícil de testear
/// - No sigue Clean Architecture
///
/// Con el patrón actual:
/// - Lógica separada en use case
/// - State management con Riverpod
/// - Fácil de testear
/// - Sigue Clean Architecture

/// ¿Cómo testear este provider?
///
/// ```dart
/// test('calculateBmi with valid inputs returns success', () {
///   final container = ProviderContainer();
///   final notifier = container.read(bmiProvider.notifier);
///
///   notifier.calculateBmi(
///     height: '1.75',
///     weight: '70',
///     isMetric: true,
///   );
///
///   final state = container.read(bmiProvider);
///   expect(state, isA<BmiSuccess>());
/// });
/// ```

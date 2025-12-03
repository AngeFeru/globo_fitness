/// Route Names - Nombres de rutas
///
/// Define constantes para las rutas de navegación.
///
/// ¿Por qué usar constantes en lugar de strings directos?
///
/// ANTES (con strings):
/// ```dart
/// context.go('/bmi'); // ¿Qué pasa si hay un typo?
/// context.go('/bmi-calculator'); // ¿Cuál es el correcto?
/// ```
///
/// DESPUÉS (con constantes):
/// ```dart
/// context.go(RouteNames.bmi); // Type-safe, el IDE autocompleta
/// ```
///
/// Ventajas:
/// - El IDE detecta errores en compile time
/// - Autocompletado
/// - Fácil de refactorizar (cambias en un solo lugar)
/// - Documentación centralizada
class RouteNames {
  // Private constructor - Esta clase no debe ser instanciada
  RouteNames._();

  // ==================== Main Routes ====================

  /// Ruta inicial - Home/Intro screen
  ///
  /// Muestra las 3 opciones principales de la app:
  /// - BMI Calculator
  /// - Weather
  /// - Training Sessions
  static const String home = '/';

  /// Ruta de la calculadora de BMI
  ///
  /// Permite calcular el Índice de Masa Corporal
  static const String bmi = '/bmi';

  /// Ruta del clima
  ///
  /// Muestra el clima actual de una ciudad
  static const String weather = '/weather';

  /// Ruta de sesiones de entrenamiento
  ///
  /// Lista y gestiona las sesiones de entrenamiento
  static const String training = '/training';

  // ==================== Future Routes ====================

  // Si agregas más pantallas en el futuro:
  // static const String profile = '/profile';
  // static const String settings = '/settings';
}

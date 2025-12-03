import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Environment Configuration
///
/// Esta clase centraliza el acceso a las variables de entorno definidas en .env
///
/// ¿Por qué usamos esto?
/// - Seguridad: Las API keys no están en el código fuente
/// - Flexibilidad: Podemos tener diferentes .env para dev/prod
/// - Mantenibilidad: Un solo lugar para todas las variables
///
/// Ejemplo de uso:
/// ```dart
/// final apiKey = EnvConfig.weatherApiKey;
/// final baseUrl = EnvConfig.weatherApiBaseUrl;
/// ```
class EnvConfig {
  // Private constructor - Esta clase no debe ser instanciada
  // Solo usamos sus métodos estáticos
  EnvConfig._();

  /// Inicializa las variables de entorno
  /// Debe llamarse ANTES de runApp() en main.dart
  ///
  /// Ejemplo:
  /// ```dart
  /// await EnvConfig.initialize();
  /// runApp(MyApp());
  /// ```
  static Future<void> initialize() async {
    await dotenv.load(fileName: '.env');
  }

  // ==================== Weather API ====================

  /// API Key de OpenWeatherMap
  /// Se obtiene desde la variable WEATHER_API_KEY en .env
  ///
  /// Si no existe, retorna una cadena vacía (evita crashes)
  static String get weatherApiKey =>
      dotenv.env['WEATHER_API_KEY'] ?? '';

  /// URL base de la API de OpenWeatherMap
  /// Ejemplo: https://api.openweathermap.org
  static String get weatherApiBaseUrl =>
      dotenv.env['WEATHER_API_BASE_URL'] ?? 'https://api.openweathermap.org';

  // ==================== App Configuration ====================

  /// Nombre de la aplicación
  static String get appName =>
      dotenv.env['APP_NAME'] ?? 'Globo Fitness';

  /// Versión de la aplicación
  static String get appVersion =>
      dotenv.env['APP_VERSION'] ?? '1.0.0';

  // ==================== Validation ====================

  /// Verifica que todas las variables requeridas estén presentes
  /// Útil para debugging
  ///
  /// Ejemplo:
  /// ```dart
  /// if (!EnvConfig.isConfigured) {
  ///   print('ERROR: Falta configurar variables de entorno!');
  /// }
  /// ```
  static bool get isConfigured {
    return weatherApiKey.isNotEmpty && weatherApiBaseUrl.isNotEmpty;
  }

  /// Obtiene todas las variables como un mapa (para debugging)
  /// IMPORTANTE: No usar en producción - puede exponer secretos en logs
  static Map<String, String> get allVariables => dotenv.env;
}

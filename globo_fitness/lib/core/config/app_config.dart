/// App Configuration
///
/// Esta clase contiene todas las configuraciones y constantes de la aplicación
/// que NO son sensibles (no API keys - esas van en EnvConfig)
///
/// ¿Por qué usar esto?
/// - Centralización: Todas las constantes en un solo lugar
/// - Fácil de modificar: Cambias aquí y afecta toda la app
/// - Type-safe: Los IDEs autocompletarán estos valores
///
/// Ejemplo de uso:
/// ```dart
/// print(AppConfig.appName); // "Globo Fitness"
/// print(AppConfig.apiTimeout); // Duration(seconds: 30)
/// ```
class AppConfig {
  // Private constructor - Esta clase no debe ser instanciada
  AppConfig._();

  // ==================== App Info ====================

  /// Nombre de la aplicación
  static const String appName = 'Globo Fitness';

  /// Versión de la aplicación
  static const String appVersion = '1.0.0';

  /// Build number
  static const int buildNumber = 1;

  // ==================== API Configuration ====================

  /// Timeout para llamadas HTTP (en segundos)
  /// Si una llamada tarda más de esto, se cancela
  static const Duration apiTimeout = Duration(seconds: 30);

  /// Timeout para conexión (en segundos)
  /// Si no se conecta en este tiempo, falla
  static const Duration connectTimeout = Duration(seconds: 15);

  /// Timeout para recibir datos (en segundos)
  static const Duration receiveTimeout = Duration(seconds: 30);

  /// Reintentos en caso de fallo
  /// Si una llamada falla, se reintenta N veces
  static const int maxRetries = 3;

  // ==================== Local Storage Keys ====================

  /// Keys para SharedPreferences
  /// Usamos constantes para evitar typos
  ///
  /// Ejemplo:
  /// ```dart
  /// prefs.setString(AppConfig.sessionPrefix, data);
  /// ```
  static const String sessionPrefix = 'session_';
  static const String userPrefsKey = 'user_preferences';
  static const String themeKey = 'theme_mode';
  static const String languageKey = 'language';

  // ==================== BMI Configuration ====================

  /// Categorías de BMI según la OMS
  /// Underweight: < 18.5
  /// Normal: 18.5 - 24.9
  /// Overweight: 25 - 29.9
  /// Obese: >= 30
  static const double bmiUnderweightThreshold = 18.5;
  static const double bmiNormalThreshold = 25.0;
  static const double bmiOverweightThreshold = 30.0;

  // ==================== UI Configuration ====================

  /// Padding y spacing estándar
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
  static const double paddingExtraLarge = 32.0;

  /// Border radius estándar para elementos redondeados
  static const double borderRadiusSmall = 4.0;
  static const double borderRadiusMedium = 8.0;
  static const double borderRadiusLarge = 12.0;
  static const double borderRadiusExtraLarge = 16.0;

  /// Tamaños de fuente estándar
  static const double fontSizeSmall = 12.0;
  static const double fontSizeMedium = 16.0;
  static const double fontSizeLarge = 20.0;
  static const double fontSizeExtraLarge = 24.0;
  static const double fontSizeTitle = 28.0;

  /// Duración de animaciones
  static const Duration animationDurationFast = Duration(milliseconds: 200);
  static const Duration animationDurationNormal = Duration(milliseconds: 300);
  static const Duration animationDurationSlow = Duration(milliseconds: 500);

  // ==================== Validation ====================

  /// Longitud mínima de campos de texto
  static const int minPasswordLength = 6;
  static const int minNameLength = 2;

  /// Valores máximos para BMI
  static const double maxHeight = 3.0; // metros
  static const double maxWeight = 500.0; // kg
  static const double minHeight = 0.5; // metros
  static const double minWeight = 10.0; // kg

  // ==================== Debug ====================

  /// Flag para habilitar logs en debug
  /// En producción debería ser false
  static const bool enableDebugLogs = true;

  /// Flag para mostrar performance overlay
  static const bool showPerformanceOverlay = false;
}

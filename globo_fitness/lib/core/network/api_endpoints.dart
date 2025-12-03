/// API Endpoints
///
/// Centraliza todas las URLs de los endpoints de APIs externas.
///
/// ¿Por qué usar constantes en lugar de strings directos?
/// - Type-safe: El IDE detecta typos en compile time
/// - Fácil de mantener: Cambias aquí y afecta toda la app
/// - Documentado: Queda claro qué endpoints existen
///
/// Ejemplo de uso:
/// ```dart
/// final response = await dio.get(ApiEndpoints.weather);
/// ```
class ApiEndpoints {
  // Private constructor - Esta clase no debe ser instanciada
  ApiEndpoints._();

  // ==================== Weather API (OpenWeatherMap) ====================

  /// Obtener clima actual por ciudad
  /// Endpoint: /data/2.5/weather
  ///
  /// Query parameters:
  /// - q: Nombre de la ciudad (ej: "Montevideo")
  /// - appid: API key
  ///
  /// Ejemplo:
  /// ```dart
  /// final response = await dio.get(
  ///   ApiEndpoints.weather,
  ///   queryParameters: {
  ///     'q': 'Montevideo',
  ///     'appid': EnvConfig.weatherApiKey,
  ///   },
  /// );
  /// ```
  static const String weather = '/data/2.5/weather';

  /// Pronóstico de 5 días
  /// Endpoint: /data/2.5/forecast
  static const String weatherForecast = '/data/2.5/forecast';

  // ==================== Futuros Endpoints ====================

  // Si agregas nuevas APIs en el futuro, las defines aquí:
  // static const String userProfile = '/api/user/profile';
  // static const String updateWorkout = '/api/workout/update';
}

import 'package:dio/dio.dart';
import '../../../../core/config/env_config.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/weather_model.dart';

/// Weather Remote Data Source Interface
///
/// Define las operaciones de red para obtener datos del clima.
///
/// ¿Por qué usar una interfaz?
/// - Facilita testing (podemos crear mocks)
/// - Permite diferentes implementaciones (API real, mock, cache, etc.)
/// - Sigue el patrón de Clean Architecture
abstract class WeatherRemoteDataSource {
  /// Obtiene el clima de una ciudad desde la API
  ///
  /// Parámetros:
  /// - cityName: Nombre de la ciudad
  ///
  /// Retorna:
  /// - WeatherModel con los datos de la API
  ///
  /// Lanza:
  /// - NetworkException: Si no hay conexión o timeout
  /// - ServerException: Si la API retorna error (404, 500, etc.)
  Future<WeatherModel> getWeatherByCity(String cityName);
}

/// Implementación de Weather Remote Data Source
///
/// Implementa las llamadas reales a la API de OpenWeatherMap.
///
/// Ejemplo de URL que se construye:
/// https://api.openweathermap.org/data/2.5/weather?q=Montevideo&appid=API_KEY&units=metric
class WeatherRemoteDataSourceImpl implements WeatherRemoteDataSource {
  /// Cliente HTTP (Dio)
  final DioClient dioClient;

  /// Constructor con dependency injection
  WeatherRemoteDataSourceImpl(this.dioClient);

  @override
  Future<WeatherModel> getWeatherByCity(String cityName) async {
    try {
      // ==================== Preparar Request ====================

      // Construir los query parameters
      final queryParameters = {
        'q': cityName,                          // Nombre de la ciudad
        'appid': EnvConfig.weatherApiKey,       // API key desde .env
        'units': 'metric',                       // Celsius
      };

      // ==================== Hacer Request ====================

      // GET /data/2.5/weather?q=Montevideo&appid=xxx&units=metric
      final response = await dioClient.dio.get(
        ApiEndpoints.weather,
        queryParameters: queryParameters,
      );

      // ==================== Validar Response ====================

      // Verificar que el status code sea 200
      if (response.statusCode == 200) {
        // Parsear el JSON a WeatherModel
        final weatherModel = WeatherModel.fromJson(
          response.data as Map<String, dynamic>,
        );

        return weatherModel;
      } else {
        // Si el status code no es 200, lanzar excepción
        throw ServerException(
          'Failed to get weather data',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      // ==================== Manejo de Errores de Dio ====================

      // DioException es lanzado por Dio cuando hay problemas de red

      switch (e.type) {
        // Sin conexión a internet
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          throw NetworkException.timeout();

        // Error de conexión
        case DioExceptionType.connectionError:
          throw NetworkException.noConnection();

        // Respuesta del servidor con error
        case DioExceptionType.badResponse:
          final statusCode = e.response?.statusCode;

          // Ciudad no encontrada
          if (statusCode == 404) {
            throw ServerException(
              'City not found',
              statusCode: 404,
              code: 'CITY_NOT_FOUND',
            );
          }

          // API key inválida
          if (statusCode == 401) {
            throw ServerException(
              'Invalid API key',
              statusCode: 401,
              code: 'INVALID_API_KEY',
            );
          }

          // Otros errores del servidor
          throw ServerException(
            'Server error: ${e.response?.statusMessage ?? "Unknown"}',
            statusCode: statusCode,
          );

        // Error al cancelar request
        case DioExceptionType.cancel:
          throw const NetworkException(
            'Request was cancelled',
            code: 'REQUEST_CANCELLED',
          );

        // Otros errores de Dio
        default:
          throw NetworkException(
            'Network error: ${e.message}',
            originalException: e,
          );
      }
    } catch (e) {
      // ==================== Otros Errores ====================

      // Si es una excepción que ya lanzamos, la re-lanzamos
      if (e is AppException) {
        rethrow;
      }

      // Si es un error de parsing JSON u otro error inesperado
      throw ServerException(
        'Unexpected error: ${e.toString()}',
        originalException: e,
      );
    }
  }
}

// ==================== Explicación Educativa ====================

/// ¿Por qué separar DataSource de Repository?
///
/// DataSource:
/// - Hace las llamadas HTTP
/// - Parsea JSON
/// - Lanza Exceptions
/// - Solo se preocupa de la comunicación
///
/// Repository:
/// - Usa el DataSource
/// - Convierte Exceptions a Failures
/// - Retorna Either<Failure, Entity>
/// - Puede combinar múltiples data sources
///
/// Separación de responsabilidades:
/// ```
/// DataSource: "¿Cómo obtengo los datos?" (HTTP, base de datos, etc.)
/// Repository: "¿Qué datos necesito y cómo manejo errores?"
/// ```

/// ¿Por qué lanzar Exceptions en lugar de retornar Either?
///
/// En el Data Layer (DataSource):
/// - Lanzamos Exceptions porque es más natural para operaciones I/O
/// - Dio ya lanza excepciones, seguimos el mismo patrón
/// - Es más fácil de escribir y entender
///
/// En el Domain Layer (Repository):
/// - Convertimos Exceptions a Failures
/// - Retornamos Either<Failure, Entity>
/// - Es más funcional y type-safe
///
/// Flujo:
/// ```
/// DataSource → lanza NetworkException
///      ↓
/// Repository → catch exception → convierte a NetworkFailure
///      ↓
/// Use Case → recibe Either<NetworkFailure, Weather>
///      ↓
/// Provider → muestra mensaje de error
/// ```

/// ¿Qué errores puede haber?
///
/// 1. **NetworkException** (problemas de red):
///    - Sin internet
///    - Timeout
///    - DNS error
///    - SSL error
///
/// 2. **ServerException** (problemas del servidor):
///    - 404: Ciudad no encontrada
///    - 401: API key inválida
///    - 500: Error interno del servidor
///    - 429: Demasiadas requests (rate limit)
///
/// 3. **Parsing errors**:
///    - JSON malformado
///    - Campos faltantes
///    - Tipos incorrectos
///
/// Todos estos se manejan y se convierten en Failures
/// user-friendly en el Repository.

/// Estructura del JSON de OpenWeatherMap:
///
/// ```json
/// {
///   "coord": {"lon": -56.1645, "lat": -34.9011},
///   "weather": [
///     {
///       "id": 800,
///       "main": "Clear",
///       "description": "clear sky",
///       "icon": "01d"
///     }
///   ],
///   "base": "stations",
///   "main": {
///     "temp": 25.5,
///     "feels_like": 24.8,
///     "temp_min": 24.0,
///     "temp_max": 27.0,
///     "pressure": 1015,
///     "humidity": 60
///   },
///   "visibility": 10000,
///   "wind": {
///     "speed": 5.2,
///     "deg": 180
///   },
///   "clouds": {"all": 0},
///   "dt": 1638360000,
///   "sys": {
///     "type": 1,
///     "id": 8429,
///     "country": "UY",
///     "sunrise": 1638344400,
///     "sunset": 1638396000
///   },
///   "timezone": -10800,
///   "id": 3441575,
///   "name": "Montevideo",
///   "cod": 200
/// }
/// ```
///
/// Nosotros solo usamos los campos que necesitamos:
/// - name, main.temp, weather[0], wind.speed, dt

/// Ejemplo de uso completo:
///
/// ```dart
/// // 1. Crear el data source
/// final dioClient = DioClient();
/// final dataSource = WeatherRemoteDataSourceImpl(dioClient);
///
/// // 2. Hacer la llamada
/// try {
///   final weather = await dataSource.getWeatherByCity('Montevideo');
///   print('Temperature: ${weather.temperature}°C');
/// } on NetworkException catch (e) {
///   print('Network error: ${e.message}');
/// } on ServerException catch (e) {
///   print('Server error: ${e.message}');
/// }
/// ```
///
/// Pero normalmente NO usamos el DataSource directamente.
/// Lo usamos a través del Repository que maneja los errores
/// y retorna Either<Failure, Weather>.

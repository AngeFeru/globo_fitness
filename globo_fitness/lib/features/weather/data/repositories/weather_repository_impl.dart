import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/weather.dart';
import '../../domain/repositories/weather_repository.dart';
import '../datasources/weather_remote_datasource.dart';

/// Weather Repository Implementation
///
/// Implementa la interfaz WeatherRepository del Domain Layer.
///
/// Responsabilidades:
/// - Usar el DataSource para obtener datos
/// - Convertir Exceptions a Failures
/// - Retornar Either<Failure, Weather>
///
/// Este es el puente entre el Domain Layer y el Data Layer.
///
/// Flujo:
/// ```
/// Use Case → Repository Interface (contrato)
///               ↓
///         Repository Impl (este archivo)
///               ↓
///         Remote DataSource (API calls)
/// ```
class WeatherRepositoryImpl implements WeatherRepository {
  /// Data source remoto (API)
  final WeatherRemoteDataSource remoteDataSource;

  /// Constructor con dependency injection
  ///
  /// El data source se inyecta desde GetIt:
  /// ```dart
  /// final repository = WeatherRepositoryImpl(
  ///   getIt<WeatherRemoteDataSource>(),
  /// );
  /// ```
  WeatherRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, Weather>> getWeatherByCity(String cityName) async {
    try {
      // ==================== Obtener Datos ====================

      // Llamar al data source para obtener el clima
      // Si hay error, lanzará una Exception
      final weatherModel = await remoteDataSource.getWeatherByCity(cityName);

      // ==================== Retornar Success ====================

      // Convertir el WeatherModel a Weather entity
      // Como WeatherModel extiende Weather, ya es una Weather entity
      final weather = weatherModel.toEntity();

      // Retornar Right (éxito) con la entidad
      return Right(weather);

      // ==================== Manejo de Errores ====================
    } on NetworkException catch (e) {
      // Errores de red (sin internet, timeout, etc.)

      // Crear mensaje user-friendly según el código de error
      String message;
      switch (e.code) {
        case 'NO_CONNECTION':
          message = 'No internet connection. Please check your network.';
          break;
        case 'TIMEOUT':
          message = 'Connection timeout. Please try again.';
          break;
        case 'REQUEST_CANCELLED':
          message = 'Request was cancelled.';
          break;
        default:
          message = 'Network error. Please check your connection.';
      }

      // Retornar Left (error) con NetworkFailure
      return Left(NetworkFailure(message));
    } on ServerException catch (e) {
      // Errores del servidor (404, 500, etc.)

      // Crear mensaje user-friendly según el status code
      String message;
      switch (e.statusCode) {
        case 404:
          message = 'City not found. Please check the city name.';
          break;
        case 401:
          message = 'Invalid API key. Please contact support.';
          break;
        case 429:
          message = 'Too many requests. Please try again later.';
          break;
        case 500:
        case 502:
        case 503:
          message = 'Server error. Please try again later.';
          break;
        default:
          message = e.message;
      }

      // Retornar Left (error) con ServerFailure
      return Left(ServerFailure(message));
    } catch (e) {
      // Cualquier otro error inesperado

      // Log del error para debugging (en producción usar un logger real)
      print('Unexpected error in WeatherRepository: $e');

      // Retornar Left (error) con UnexpectedFailure
      return Left(
        UnexpectedFailure(
          'An unexpected error occurred. Please try again.',
        ),
      );
    }
  }
}

// ==================== Explicación Educativa ====================

/// ¿Por qué el Repository convierte Exceptions a Failures?
///
/// Excepciones (Data Layer):
/// - Son para errores técnicos (red, parsing, etc.)
/// - No son amigables para el usuario
/// - Ejemplo: "DioException: SocketException: Failed host lookup"
///
/// Failures (Domain Layer):
/// - Son para errores de negocio
/// - Tienen mensajes amigables para el usuario
/// - Ejemplo: "No internet connection. Please check your network."
///
/// El Repository es la frontera entre ambos mundos:
/// ```
/// Data Layer (Exceptions)
///       ↓ Repository convierte
/// Domain Layer (Failures)
/// ```

/// ¿Por qué usar Either<Failure, Weather>?
///
/// Sin Either (con try-catch):
/// ```dart
/// try {
///   final weather = await repository.getWeatherByCity('Montevideo');
///   showWeather(weather);
/// } catch (e) {
///   showError(e); // ¿Qué tipo de error? ❌
/// }
/// ```
///
/// Con Either (functional):
/// ```dart
/// final result = await repository.getWeatherByCity('Montevideo');
/// result.fold(
///   (failure) {
///     // Manejo tipo-safe de errores ✅
///     if (failure is NetworkFailure) {
///       showError('No internet');
///     } else if (failure is ServerFailure) {
///       showError('Server error');
///     }
///   },
///   (weather) {
///     // Caso de éxito ✅
///     showWeather(weather);
///   },
/// );
/// ```

/// Flujo completo de error:
///
/// 1. **API retorna 404**
///    ```
///    OpenWeatherMap API
///    → HTTP 404 "city not found"
///    ```
///
/// 2. **Dio lanza DioException**
///    ```
///    Dio
///    → DioException(type: badResponse, statusCode: 404)
///    ```
///
/// 3. **DataSource convierte a ServerException**
///    ```
///    WeatherRemoteDataSource
///    → throw ServerException('City not found', statusCode: 404)
///    ```
///
/// 4. **Repository convierte a ServerFailure**
///    ```
///    WeatherRepository
///    → catch ServerException
///    → return Left(ServerFailure('City not found. Please check...'))
///    ```
///
/// 5. **Use Case retorna Either**
///    ```
///    GetWeatherUseCase
///    → return Either<ServerFailure, Weather>
///    ```
///
/// 6. **Provider maneja el error**
///    ```
///    WeatherProvider
///    → result.fold(
///         (failure) => state = WeatherError(failure.message),
///         (weather) => state = WeatherSuccess(weather),
///       )
///    ```
///
/// 7. **UI muestra mensaje amigable**
///    ```
///    WeatherScreen
///    → "City not found. Please check the city name."
///    ```

/// ¿Qué pasa si agregamos cache en el futuro?
///
/// Con esta arquitectura, es fácil agregar cache:
///
/// ```dart
/// class WeatherRepositoryImpl implements WeatherRepository {
///   final WeatherRemoteDataSource remoteDataSource;
///   final WeatherLocalDataSource localDataSource; // Nuevo!
///
///   @override
///   Future<Either<Failure, Weather>> getWeatherByCity(String city) async {
///     try {
///       // 1. Intentar obtener de cache
///       final cachedWeather = await localDataSource.getCachedWeather(city);
///       if (cachedWeather != null && !cachedWeather.isExpired) {
///         return Right(cachedWeather);
///       }
///
///       // 2. Si no hay cache válido, obtener de API
///       final weather = await remoteDataSource.getWeatherByCity(city);
///
///       // 3. Guardar en cache para próxima vez
///       await localDataSource.cacheWeather(weather);
///
///       // 4. Retornar
///       return Right(weather.toEntity());
///     } catch (e) {
///       // Manejo de errores...
///     }
///   }
/// }
/// ```
///
/// ¡El Use Case ni se entera! Sigue funcionando igual.
/// Solo cambiamos la implementación del Repository.
/// Esto es el poder de Clean Architecture.

/// Tipos de Failures que podemos retornar:
///
/// - **NetworkFailure**: Sin internet, timeout, DNS error
/// - **ServerFailure**: Errores del servidor (404, 500, etc.)
/// - **CacheFailure**: Error al leer/escribir cache (si lo agregamos)
/// - **UnexpectedFailure**: Cualquier error inesperado
///
/// Todos estos están definidos en core/error/failures.dart
/// y tienen mensajes específicos para el usuario.

/// Testing del Repository:
///
/// ```dart
/// test('returns Weather when data source succeeds', () async {
///   // Arrange
///   final mockDataSource = MockWeatherRemoteDataSource();
///   final repository = WeatherRepositoryImpl(mockDataSource);
///
///   when(mockDataSource.getWeatherByCity('Montevideo'))
///     .thenAnswer((_) async => testWeatherModel);
///
///   // Act
///   final result = await repository.getWeatherByCity('Montevideo');
///
///   // Assert
///   expect(result, Right(testWeather));
/// });
///
/// test('returns NetworkFailure when has no connection', () async {
///   // Arrange
///   final mockDataSource = MockWeatherRemoteDataSource();
///   final repository = WeatherRepositoryImpl(mockDataSource);
///
///   when(mockDataSource.getWeatherByCity(any))
///     .thenThrow(NetworkException.noConnection());
///
///   // Act
///   final result = await repository.getWeatherByCity('Montevideo');
///
///   // Assert
///   expect(result.isLeft(), true);
///   result.fold(
///     (failure) => expect(failure, isA<NetworkFailure>()),
///     (_) => fail('Should return failure'),
///   );
/// });
/// ```

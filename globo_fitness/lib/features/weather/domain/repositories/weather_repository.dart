import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/weather.dart';

/// Weather Repository Interface
///
/// En Clean Architecture, el repositorio es una INTERFAZ (contrato)
/// que define QUÉ operaciones podemos hacer, no CÓMO se hacen.
///
/// ¿Por qué usar una interfaz?
/// - El Domain Layer no debe saber de dónde vienen los datos
/// - Podemos cambiar la implementación sin afectar el Use Case
/// - Facilita el testing (podemos crear mocks fácilmente)
///
/// Flujo:
/// ```
/// Use Case → Repository Interface (este archivo)
///              ↓
///         Repository Implementation (en Data Layer)
///              ↓
///         Data Source (API, base de datos, etc.)
/// ```
abstract class WeatherRepository {
  /// Obtiene el clima para una ciudad
  ///
  /// Parámetros:
  /// - cityName: Nombre de la ciudad (ej: "Montevideo", "Buenos Aires")
  ///
  /// Retorna:
  /// - Either<Failure, Weather>
  ///   - Left(Failure): Si hubo un error
  ///   - Right(Weather): Si fue exitoso
  ///
  /// Ejemplo de uso en Use Case:
  /// ```dart
  /// final result = await repository.getWeatherByCity('Montevideo');
  /// result.fold(
  ///   (failure) => print('Error: ${failure.message}'),
  ///   (weather) => print('Temp: ${weather.temperature}°C'),
  /// );
  /// ```
  Future<Either<Failure, Weather>> getWeatherByCity(String cityName);
}

// ==================== Explicación Educativa ====================

/// ¿Por qué Either<Failure, Weather> en lugar de solo Weather?
///
/// OPCIÓN 1 (sin Either - con excepciones):
/// ```dart
/// Future<Weather> getWeatherByCity(String cityName); // ❌
///
/// // Uso:
/// try {
///   final weather = await repository.getWeatherByCity('Montevideo');
///   print(weather.temperature);
/// } catch (e) {
///   print('Error: $e'); // ¿Qué tipo de error? No sabemos
/// }
/// ```
/// Problemas:
/// - No sabemos qué errores pueden ocurrir
/// - El compilador no nos obliga a manejar errores
/// - Código menos legible
///
/// OPCIÓN 2 (con Either - functional programming):
/// ```dart
/// Future<Either<Failure, Weather>> getWeatherByCity(String cityName); // ✅
///
/// // Uso:
/// final result = await repository.getWeatherByCity('Montevideo');
/// result.fold(
///   (failure) {
///     // El compilador nos OBLIGA a manejar el error
///     if (failure is NetworkFailure) {
///       print('No internet');
///     } else if (failure is NotFoundFailure) {
///       print('City not found');
///     }
///   },
///   (weather) {
///     // Success case
///     print(weather.temperature);
///   },
/// );
/// ```
/// Ventajas:
/// - Type-safe: sabemos exactamente qué puede retornar
/// - El compilador nos obliga a manejar ambos casos
/// - Código más limpio y predecible
/// - Fácil de testear

/// ¿Por qué usar abstract class en lugar de implementar directamente?
///
/// Sin interfaz (implementación directa):
/// ```dart
/// class WeatherRepository {
///   Future<Either<Failure, Weather>> getWeatherByCity(String cityName) {
///     // Llamada a la API aquí... ❌
///     // El Domain Layer no debe saber de APIs!
///   }
/// }
/// ```
/// Problema: El Use Case depende de una implementación concreta (acoplamiento)
///
/// Con interfaz:
/// ```dart
/// // Domain Layer (este archivo)
/// abstract class WeatherRepository {
///   Future<Either<Failure, Weather>> getWeatherByCity(String cityName);
/// }
///
/// // Data Layer (otro archivo)
/// class WeatherRepositoryImpl implements WeatherRepository {
///   @override
///   Future<Either<Failure, Weather>> getWeatherByCity(String cityName) {
///     // Implementación con API
///   }
/// }
/// ```
/// Ventajas:
/// - Inversión de dependencias (Dependency Inversion Principle)
/// - El Use Case solo conoce la interfaz, no la implementación
/// - Fácil cambiar la implementación (de API a mock, por ejemplo)
/// - Fácil de testear

/// ¿Qué es Dependency Inversion Principle?
///
/// ANTES (dependencia directa):
/// ```
/// Use Case → Repository Impl → API
///           (depende de implementación concreta)
/// ```
///
/// DESPUÉS (inversión de dependencias):
/// ```
/// Use Case → Repository Interface ← Repository Impl
///           (depende de abstracción)      ↓
///                                         API
/// ```
///
/// El Use Case depende de una ABSTRACCIÓN (interfaz),
/// no de una IMPLEMENTACIÓN concreta. Esto es uno de los
/// principios SOLID más importantes.

/// Analogía del mundo real:
///
/// Imagina que quieres conducir un coche:
///
/// MAL (sin interfaz):
/// - Tienes que saber cómo funciona el motor
/// - Tienes que conocer el sistema de frenos
/// - Si cambias de coche, tienes que aprender todo de nuevo
///
/// BIEN (con interfaz):
/// - Solo necesitas saber usar el volante, pedales y palanca
/// - No importa si es un Toyota o un BMW
/// - La INTERFAZ (volante, pedales) es la misma
/// - La IMPLEMENTACIÓN (motor, frenos) puede ser diferente
///
/// WeatherRepository es como el volante:
/// - Define QUÉ puedes hacer (getWeatherByCity)
/// - No importa CÓMO se hace (API, cache, mock, etc.)
/// - Puedes cambiar la implementación sin cambiar el Use Case

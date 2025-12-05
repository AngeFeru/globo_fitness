import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/weather.dart';
import '../repositories/weather_repository.dart';

/// Get Weather Use Case
///
/// Un Use Case encapsula una operación de negocio específica.
///
/// En este caso: "Obtener el clima de una ciudad"
///
/// ¿Por qué usar Use Cases?
/// - Separa la lógica de negocio de la UI
/// - Reutilizable desde múltiples lugares
/// - Fácil de testear
/// - Documenta las capacidades de la app
///
/// Flujo completo:
/// ```
/// UI (Screen)
///   ↓
/// Provider
///   ↓
/// Use Case (este archivo)
///   ↓
/// Repository Interface
///   ↓
/// Repository Implementation
///   ↓
/// Data Source (API)
/// ```
class GetWeatherUseCase {
  /// Repositorio de clima (inyectado)
  final WeatherRepository repository;

  /// Constructor con dependency injection
  ///
  /// El repository se inyecta desde GetIt:
  /// ```dart
  /// final usecase = GetWeatherUseCase(getIt<WeatherRepository>());
  /// ```
  GetWeatherUseCase(this.repository);

  /// Ejecuta el caso de uso
  ///
  /// Parámetros:
  /// - cityName: Nombre de la ciudad
  ///
  /// Retorna:
  /// - Either<Failure, Weather>
  ///   - Left(InvalidInputFailure): Si el nombre de la ciudad es inválido
  ///   - Left(NetworkFailure): Si no hay conexión
  ///   - Left(NotFoundFailure): Si la ciudad no existe
  ///   - Left(ServerFailure): Si hay error en el servidor
  ///   - Right(Weather): Si todo fue exitoso
  ///
  /// Ejemplo de uso:
  /// ```dart
  /// final usecase = GetWeatherUseCase(repository);
  /// final result = await usecase.execute('Montevideo');
  ///
  /// result.fold(
  ///   (failure) => print('Error: ${failure.message}'),
  ///   (weather) => print('Temperature: ${weather.temperature}°C'),
  /// );
  /// ```
  Future<Either<Failure, Weather>> execute(String cityName) async {
    // ==================== Validación ====================

    // Validar que el nombre de la ciudad no esté vacío
    if (cityName.trim().isEmpty) {
      return const Left(
        InvalidInputFailure('City name cannot be empty'),
      );
    }

    // Validar longitud mínima (al menos 2 caracteres)
    if (cityName.trim().length < 2) {
      return const Left(
        InvalidInputFailure('City name must be at least 2 characters'),
      );
    }

    // ==================== Ejecución ====================

    // Limpiar el nombre de la ciudad (trim spaces)
    final cleanCityName = cityName.trim();

    // Llamar al repositorio
    // El repositorio se encarga de:
    // - Hacer la llamada a la API
    // - Convertir el JSON a Weather entity
    // - Manejar errores y convertirlos a Failures
    final result = await repository.getWeatherByCity(cleanCityName);

    // Retornar el resultado (Either<Failure, Weather>)
    return result;
  }

  /// Ejecuta el caso de uso con validación adicional de caracteres
  ///
  /// Versión alternativa que valida caracteres especiales
  ///
  /// Parámetros:
  /// - cityName: Nombre de la ciudad
  ///
  /// Retorna:
  /// - Either<Failure, Weather>
  Future<Either<Failure, Weather>> executeWithValidation(
    String cityName,
  ) async {
    // Validaciones básicas
    if (cityName.trim().isEmpty) {
      return const Left(
        InvalidInputFailure('City name cannot be empty'),
      );
    }

    if (cityName.trim().length < 2) {
      return const Left(
        InvalidInputFailure('City name must be at least 2 characters'),
      );
    }

    // Validar que solo contenga letras, espacios y guiones
    final validNameRegex = RegExp(r'^[a-zA-Z\s\-]+$');
    if (!validNameRegex.hasMatch(cityName.trim())) {
      return const Left(
        InvalidInputFailure(
          'City name can only contain letters, spaces and hyphens',
        ),
      );
    }

    // Ejecutar
    final cleanCityName = cityName.trim();
    return await repository.getWeatherByCity(cleanCityName);
  }
}

// ==================== Explicación Educativa ====================

/// ¿Por qué crear una clase Use Case en lugar de llamar al repository directamente?
///
/// OPCIÓN 1 (sin Use Case):
/// ```dart
/// // En el Provider
/// final weather = await repository.getWeatherByCity(cityName);
/// // Ups, olvidé validar el input ❌
/// // La validación está duplicada en varios providers ❌
/// ```
///
/// OPCIÓN 2 (con Use Case):
/// ```dart
/// // En el Provider
/// final weather = await usecase.execute(cityName);
/// // La validación está centralizada ✅
/// // Reutilizable ✅
/// // Testeable ✅
/// ```

/// ¿Por qué validar en el Use Case si ya validamos en la UI?
///
/// Validación en capas:
/// 1. **UI (TextFormField validator)**:
///    - Feedback inmediato al usuario
///    - Evita envíos innecesarios
///    - Mejora UX
///
/// 2. **Use Case (este archivo)**:
///    - Garantiza integridad de datos
///    - Protege contra llamadas incorrectas
///    - Documenta las reglas de negocio
///
/// 3. **API (servidor)**:
///    - Última línea de defensa
///    - Protege contra clientes maliciosos
///
/// ¡TODAS son importantes y complementarias!

/// ¿Por qué inyectar el repository en lugar de crearlo aquí?
///
/// SIN Dependency Injection:
/// ```dart
/// class GetWeatherUseCase {
///   final repository = WeatherRepositoryImpl(); // ❌ Acoplado
///
///   Future<Either<Failure, Weather>> execute(String city) {
///     return repository.getWeatherByCity(city);
///   }
/// }
/// ```
/// Problemas:
/// - Acoplado a una implementación concreta
/// - Difícil de testear (no puedes usar mocks)
/// - No puedes cambiar la implementación fácilmente
///
/// CON Dependency Injection:
/// ```dart
/// class GetWeatherUseCase {
///   final WeatherRepository repository; // ✅ Interfaz
///
///   GetWeatherUseCase(this.repository); // Inyectado
///
///   Future<Either<Failure, Weather>> execute(String city) {
///     return repository.getWeatherByCity(city);
///   }
/// }
/// ```
/// Ventajas:
/// - Desacoplado (depende de interfaz, no implementación)
/// - Fácil de testear (puedes inyectar mocks)
/// - Flexible (puedes cambiar la implementación)

/// Analogía del mundo real:
///
/// Imagina que quieres pedir comida:
///
/// SIN Use Case (llamar al restaurante directamente):
/// - Tienes que recordar el número de teléfono
/// - Tienes que saber el menú
/// - Tienes que validar la dirección
/// - Si cambias de restaurante, tienes que aprender todo de nuevo
///
/// CON Use Case (usar una app de delivery):
/// - La app valida todo por ti
/// - La app maneja diferentes restaurantes
/// - Tú solo dices "quiero pizza"
/// - La lógica está centralizada
///
/// El Use Case es como la app de delivery:
/// - Valida los datos
/// - Maneja la complejidad
/// - Te da una interfaz simple
/// - Reutilizable y consistente

/// ¿Cuándo crear un nuevo Use Case?
///
/// Crea un Use Case cuando:
/// - Hay lógica de negocio que ejecutar
/// - Hay validaciones que hacer
/// - Hay múltiples pasos que coordinar
/// - Quieres que sea reutilizable
///
/// NO necesitas Use Case si:
/// - Es solo obtener datos sin lógica (aunque puedes igual)
/// - Es algo muy simple y único
///
/// Regla general: Si dudas, créalo. Es mejor tener Use Cases
/// aunque sean simples que tener lógica mezclada en la UI.

import 'package:equatable/equatable.dart';

/// Failures (Fallos)
///
/// Representan errores que pueden ocurrir en la app.
/// Son parte del Domain Layer - la UI puede mostrarlos al usuario.
///
/// ¿Por qué usar Failures en lugar de Exceptions?
/// - Las Exceptions son para errores técnicos (sin internet, error de servidor)
/// - Los Failures son para la lógica de negocio (datos inválidos, no encontrado)
/// - Los Failures se pueden mostrar al usuario de forma amigable
///
/// Usamos Equatable para poder compararlos fácilmente en tests:
/// ```dart
/// expect(result, Left(NetworkFailure()));
/// ```
abstract class Failure extends Equatable {
  final String message;

  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

// ==================== Network Failures ====================

/// Error de red (sin internet, timeout, etc.)
///
/// Ejemplo de uso:
/// ```dart
/// try {
///   final response = await dio.get(...);
/// } on DioException catch (e) {
///   if (e.type == DioExceptionType.connectionTimeout) {
///     return Left(NetworkFailure('Connection timeout'));
///   }
/// }
/// ```
class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Network error. Please check your connection.']);
}

/// Error del servidor (500, 503, etc.)
class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Server error. Please try again later.']);
}

// ==================== Data Failures ====================

/// Error al parsear datos (JSON inválido, formato incorrecto)
///
/// Ejemplo:
/// ```dart
/// try {
///   final model = WeatherModel.fromJson(json);
/// } catch (e) {
///   return Left(DataParsingFailure('Invalid weather data'));
/// }
/// ```
class DataParsingFailure extends Failure {
  const DataParsingFailure([super.message = 'Error parsing data']);
}

/// Error al guardar/leer del almacenamiento local
class StorageFailure extends Failure {
  const StorageFailure([super.message = 'Error accessing local storage']);
}

// ==================== Business Logic Failures ====================

/// Datos de entrada inválidos
///
/// Ejemplo en BMI:
/// ```dart
/// if (height <= 0) {
///   return Left(InvalidInputFailure('Height must be positive'));
/// }
/// ```
class InvalidInputFailure extends Failure {
  const InvalidInputFailure([super.message = 'Invalid input data']);
}

/// Recurso no encontrado (404)
///
/// Ejemplo en Weather:
/// ```dart
/// if (response.statusCode == 404) {
///   return Left(NotFoundFailure('City not found'));
/// }
/// ```
class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Resource not found']);
}

// ==================== Authentication Failures ====================

/// No autenticado
class UnauthenticatedFailure extends Failure {
  const UnauthenticatedFailure([super.message = 'Please log in to continue']);
}

/// Sin permisos
class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([super.message = 'You don\'t have permission to do this']);
}

// ==================== Generic Failures ====================

/// Fallo inesperado/desconocido
///
/// Úsalo como último recurso cuando no sepas qué tipo de error es
class UnexpectedFailure extends Failure {
  const UnexpectedFailure([super.message = 'An unexpected error occurred']);
}

// ==================== Helper Extensions ====================

/// Extensión para convertir status codes en Failures
///
/// Ejemplo:
/// ```dart
/// if (response.statusCode != 200) {
///   return Left(response.statusCode.toFailure());
/// }
/// ```
extension StatusCodeFailure on int {
  Failure toFailure() {
    switch (this) {
      case 400:
        return const InvalidInputFailure('Bad request');
      case 401:
        return const UnauthenticatedFailure();
      case 403:
        return const UnauthorizedFailure();
      case 404:
        return const NotFoundFailure();
      case 500:
      case 502:
      case 503:
        return const ServerFailure();
      default:
        return UnexpectedFailure('Error: Status code $this');
    }
  }
}

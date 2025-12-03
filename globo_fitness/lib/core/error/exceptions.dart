/// Exceptions (Excepciones)
///
/// Representan errores técnicos que ocurren en la capa de datos.
/// Se lanzan desde DataSources y se capturan en Repositories.
/// Los Repositories las convierten en Failures.
///
/// ¿Cuál es la diferencia con Failures?
/// - Exceptions: Errores técnicos (red, servidor, parsing)
/// - Failures: Errores de negocio (para mostrar al usuario)
///
/// Flujo:
/// ```
/// DataSource lanza Exception
///     ↓
/// Repository captura Exception
///     ↓
/// Repository retorna Failure
///     ↓
/// UseCase retorna Failure
///     ↓
/// UI muestra mensaje amigable
/// ```

// ==================== Base Exception ====================

/// Excepción base para todas las excepciones custom de la app
class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalException;

  const AppException(
    this.message, {
    this.code,
    this.originalException,
  });

  @override
  String toString() {
    if (code != null) {
      return 'AppException [$code]: $message';
    }
    return 'AppException: $message';
  }
}

// ==================== Network Exceptions ====================

/// Error de red (sin internet, timeout, DNS, etc.)
///
/// Ejemplo de uso:
/// ```dart
/// try {
///   final response = await dio.get(...);
/// } on DioException catch (e) {
///   if (e.type == DioExceptionType.connectionTimeout) {
///     throw NetworkException('Connection timeout');
///   }
/// }
/// ```
class NetworkException extends AppException {
  const NetworkException(
    super.message, {
    super.code,
    super.originalException,
  });

  /// Sin conexión a internet
  factory NetworkException.noConnection() {
    return const NetworkException(
      'No internet connection',
      code: 'NO_CONNECTION',
    );
  }

  /// Timeout de conexión
  factory NetworkException.timeout() {
    return const NetworkException(
      'Connection timeout',
      code: 'TIMEOUT',
    );
  }

  /// Timeout al recibir datos
  factory NetworkException.receiveTimeout() {
    return const NetworkException(
      'Receive timeout',
      code: 'RECEIVE_TIMEOUT',
    );
  }
}

/// Error del servidor (500, 502, 503, etc.)
///
/// Ejemplo:
/// ```dart
/// if (response.statusCode >= 500) {
///   throw ServerException('Server error: ${response.statusCode}');
/// }
/// ```
class ServerException extends AppException {
  final int? statusCode;

  const ServerException(
    super.message, {
    this.statusCode,
    super.code,
    super.originalException,
  });

  /// Internal Server Error (500)
  factory ServerException.internalError() {
    return const ServerException(
      'Internal server error',
      statusCode: 500,
      code: 'SERVER_ERROR',
    );
  }

  /// Service Unavailable (503)
  factory ServerException.serviceUnavailable() {
    return const ServerException(
      'Service temporarily unavailable',
      statusCode: 503,
      code: 'SERVICE_UNAVAILABLE',
    );
  }
}

// ==================== Data Exceptions ====================

/// Error al parsear JSON
///
/// Ejemplo:
/// ```dart
/// try {
///   final model = WeatherModel.fromJson(json);
/// } catch (e) {
///   throw DataParsingException('Invalid JSON structure', originalException: e);
/// }
/// ```
class DataParsingException extends AppException {
  const DataParsingException(
    super.message, {
    super.code = 'DATA_PARSING_ERROR',
    super.originalException,
  });
}

/// Error con el almacenamiento local (SharedPreferences, SecureStorage)
///
/// Ejemplo:
/// ```dart
/// try {
///   await prefs.setString(key, value);
/// } catch (e) {
///   throw StorageException('Failed to save data', originalException: e);
/// }
/// ```
class StorageException extends AppException {
  const StorageException(
    super.message, {
    super.code = 'STORAGE_ERROR',
    super.originalException,
  });
}

// ==================== Auth Exceptions ====================

/// No autenticado (401)
class UnauthenticatedException extends AppException {
  const UnauthenticatedException([
    super.message = 'User not authenticated',
  ]) : super(code: 'UNAUTHENTICATED');
}

/// Sin permisos (403)
class UnauthorizedException extends AppException {
  const UnauthorizedException([
    super.message = 'User not authorized',
  ]) : super(code: 'UNAUTHORIZED');
}

// ==================== Resource Exceptions ====================

/// Recurso no encontrado (404)
///
/// Ejemplo en Weather:
/// ```dart
/// if (response.statusCode == 404) {
///   throw NotFoundException('City not found');
/// }
/// ```
class NotFoundException extends AppException {
  const NotFoundException(
    super.message, {
    super.code = 'NOT_FOUND',
    super.originalException,
  });
}

/// Datos inválidos (400)
class InvalidDataException extends AppException {
  const InvalidDataException(
    super.message, {
    super.code = 'INVALID_DATA',
    super.originalException,
  });
}

// ==================== Generic Exception ====================

/// Excepción inesperada
///
/// Úsala como último recurso cuando no sepas qué tipo de error es
class UnexpectedException extends AppException {
  const UnexpectedException(
    super.message, {
    super.code = 'UNEXPECTED_ERROR',
    super.originalException,
  });
}

// ==================== Helper Extensions ====================

/// Extensión para convertir status codes HTTP en Exceptions
///
/// Ejemplo:
/// ```dart
/// if (response.statusCode != 200) {
///   throw response.statusCode.toException();
/// }
/// ```
extension StatusCodeException on int {
  AppException toException() {
    switch (this) {
      case 400:
        return InvalidDataException('Bad request (400)');
      case 401:
        return const UnauthenticatedException();
      case 403:
        return const UnauthorizedException();
      case 404:
        return NotFoundException('Resource not found (404)');
      case 500:
        return ServerException.internalError();
      case 503:
        return ServerException.serviceUnavailable();
      default:
        return UnexpectedException('HTTP Error: $this');
    }
  }
}

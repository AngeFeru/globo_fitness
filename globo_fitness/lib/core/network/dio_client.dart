import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import '../config/app_config.dart';
import '../config/env_config.dart';

/// DioClient - Cliente HTTP configurado
///
/// Este cliente HTTP está configurado con:
/// - Timeouts automáticos
/// - Interceptors para logging
/// - Manejo de errores
/// - Headers por defecto
///
/// ¿Por qué usar Dio en lugar del paquete 'http'?
/// - Interceptors: Podemos modificar requests/responses antes de enviar/recibir
/// - Timeouts configurables: Evita que la app se quede colgada
/// - Retry automático: Si falla, reintenta automáticamente
/// - Better error handling: Errores más descriptivos
///
/// Ejemplo de uso:
/// ```dart
/// final dio = DioClient().dio;
/// final response = await dio.get('/data/2.5/weather');
/// ```
class DioClient {
  late final Dio _dio;
  final Logger _logger = Logger();

  /// Getter para acceder al cliente Dio configurado
  Dio get dio => _dio;

  /// Constructor - Configura el cliente Dio
  DioClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: EnvConfig.weatherApiBaseUrl,
        connectTimeout: AppConfig.connectTimeout,
        receiveTimeout: AppConfig.receiveTimeout,
        sendTimeout: AppConfig.apiTimeout,

        /// Headers por defecto para todas las requests
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },

        /// Formato de respuesta
        responseType: ResponseType.json,
      ),
    );

    // Agregar interceptors solo en debug mode
    if (AppConfig.enableDebugLogs) {
      _dio.interceptors.add(_loggingInterceptor());
    }

    // Agregar error interceptor
    _dio.interceptors.add(_errorInterceptor());
  }

  /// Interceptor para logging
  ///
  /// Registra en consola:
  /// - Requests que se envían (URL, método, headers, body)
  /// - Responses que se reciben (status, data)
  /// - Errores que ocurren
  ///
  /// Esto es SUPER útil para debugging!
  Interceptor _loggingInterceptor() {
    return InterceptorsWrapper(
      /// Se ejecuta ANTES de enviar la request
      onRequest: (options, handler) {
        _logger.i('''
╔════════════════════════════════════════════════════════
║ REQUEST
╠════════════════════════════════════════════════════════
║ Method: ${options.method}
║ URL: ${options.uri}
║ Headers: ${options.headers}
║ Body: ${options.data}
╚════════════════════════════════════════════════════════
''');
        return handler.next(options); // Continuar con la request
      },

      /// Se ejecuta cuando la response llega exitosamente
      onResponse: (response, handler) {
        _logger.i('''
╔════════════════════════════════════════════════════════
║ RESPONSE
╠════════════════════════════════════════════════════════
║ Status Code: ${response.statusCode}
║ URL: ${response.requestOptions.uri}
║ Data: ${response.data}
╚════════════════════════════════════════════════════════
''');
        return handler.next(response); // Continuar con la response
      },

      /// Se ejecuta cuando hay un error
      onError: (error, handler) {
        _logger.e('''
╔════════════════════════════════════════════════════════
║ ERROR
╠════════════════════════════════════════════════════════
║ Type: ${error.type}
║ Message: ${error.message}
║ URL: ${error.requestOptions.uri}
║ Response: ${error.response?.data}
╚════════════════════════════════════════════════════════
''');
        return handler.next(error); // Continuar con el error
      },
    );
  }

  /// Interceptor para manejo de errores
  ///
  /// Convierte los errores de Dio en mensajes más amigables
  /// y maneja casos especiales (sin internet, timeout, etc.)
  Interceptor _errorInterceptor() {
    return InterceptorsWrapper(
      onError: (error, handler) {
        // Aquí puedes agregar lógica custom para errores
        // Por ejemplo: mostrar un snackbar, reintentar automáticamente, etc.

        String errorMessage;

        switch (error.type) {
          case DioExceptionType.connectionTimeout:
            errorMessage = 'Connection timeout. Please check your internet.';
            break;
          case DioExceptionType.sendTimeout:
            errorMessage = 'Send timeout. Please try again.';
            break;
          case DioExceptionType.receiveTimeout:
            errorMessage = 'Receive timeout. Server is taking too long.';
            break;
          case DioExceptionType.badCertificate:
            errorMessage = 'Certificate error. Connection is not secure.';
            break;
          case DioExceptionType.badResponse:
            // Error con respuesta del servidor (4xx, 5xx)
            final statusCode = error.response?.statusCode;
            errorMessage = _getMessageFromStatusCode(statusCode);
            break;
          case DioExceptionType.cancel:
            errorMessage = 'Request was cancelled';
            break;
          case DioExceptionType.connectionError:
            errorMessage = 'No internet connection';
            break;
          case DioExceptionType.unknown:
          default:
            errorMessage = 'Unexpected error: ${error.message}';
        }

        // Crear un nuevo error con mensaje amigable
        final modifiedError = DioException(
          requestOptions: error.requestOptions,
          response: error.response,
          type: error.type,
          error: error.error,
          message: errorMessage,
        );

        return handler.next(modifiedError);
      },
    );
  }

  /// Convierte status codes HTTP en mensajes amigables
  String _getMessageFromStatusCode(int? statusCode) {
    if (statusCode == null) return 'Unknown error';

    switch (statusCode) {
      case 400:
        return 'Bad request. Please check your input.';
      case 401:
        return 'Unauthorized. Please log in.';
      case 403:
        return 'Forbidden. You don\'t have permission.';
      case 404:
        return 'Not found. The requested resource doesn\'t exist.';
      case 408:
        return 'Request timeout. Please try again.';
      case 429:
        return 'Too many requests. Please wait a moment.';
      case 500:
        return 'Server error. Please try again later.';
      case 502:
        return 'Bad gateway. Server is temporarily unavailable.';
      case 503:
        return 'Service unavailable. Please try again later.';
      case 504:
        return 'Gateway timeout. Server is taking too long.';
      default:
        return 'Error $statusCode occurred';
    }
  }
}

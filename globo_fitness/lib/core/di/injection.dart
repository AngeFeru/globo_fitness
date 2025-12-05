import 'dart:async';

import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/weather/data/datasources/weather_remote_datasource.dart';
import '../../features/weather/data/repositories/weather_repository_impl.dart';
import '../../features/weather/domain/repositories/weather_repository.dart';
import '../../features/weather/domain/usecases/get_weather_usecase.dart';
import '../network/dio_client.dart';

/// Service Locator - Inyección de Dependencias
///
/// GetIt es un Service Locator que nos permite:
/// - Registrar dependencias una sola vez
/// - Acceder a ellas desde cualquier parte de la app
/// - Facilitar testing (podemos reemplazar con mocks)
///
/// ¿Por qué usar Dependency Injection?
///
/// ANTES (sin DI):
/// ```dart
/// class WeatherScreen extends StatelessWidget {
///   @override
///   Widget build(BuildContext context) {
///     final dio = Dio(); // Creamos una nueva instancia cada vez
///     final datasource = WeatherDataSource(dio);
///     final repository = WeatherRepository(datasource);
///     final usecase = GetWeatherUseCase(repository);
///     // ... mucho código repetitivo
///   }
/// }
/// ```
///
/// DESPUÉS (con DI):
/// ```dart
/// class WeatherScreen extends StatelessWidget {
///   @override
///   Widget build(BuildContext context) {
///     final usecase = getIt<GetWeatherUseCase>(); // ¡Listo!
///   }
/// }
/// ```
///
/// Ventajas:
/// - Código más limpio
/// - Reutilización de instancias (singleton)
/// - Fácil de testear
/// - Bajo acoplamiento

/// Instancia global de GetIt
///
/// Esta es la única instancia que usaremos en toda la app
final getIt = GetIt.instance;

/// Configura todas las dependencias de la app
///
/// IMPORTANTE: Debe llamarse UNA VEZ al inicio en main.dart:
/// ```dart
/// void main() async {
///   WidgetsFlutterBinding.ensureInitialized();
///   await setupDependencies();
///   runApp(MyApp());
/// }
/// ```
///
/// ¿Qué hace esta función?
/// 1. Registra dependencias externas (SharedPreferences, Dio)
/// 2. Registra data sources
/// 3. Registra repositories
/// 4. Registra use cases
///
/// Tipos de registro:
/// - Singleton: Una sola instancia para toda la app (ej: Dio)
/// - Factory: Nueva instancia cada vez que se solicita (ej: use cases)
/// - Lazy Singleton: Se crea solo cuando se necesita por primera vez
Future<void> setupDependencies() async {
  // ==================== External Dependencies ====================

  // SharedPreferences - Necesita await porque es async
  // Se usa para guardar datos localmente (sesiones de entrenamiento, preferencias)
  final sharedPreferences = await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPreferences>(sharedPreferences);

  // Dio Client - Cliente HTTP
  // Singleton porque queremos una sola instancia con los interceptors configurados
  final dioClient = DioClient();
  getIt.registerSingleton<DioClient>(dioClient);

  // ==================== Data Sources ====================

  // Weather Remote Data Source
  // Lazy Singleton: Se crea solo cuando se necesita por primera vez
  // Una sola instancia porque no necesitamos múltiples clientes API
  getIt.registerLazySingleton<WeatherRemoteDataSource>(
    () => WeatherRemoteDataSourceImpl(getIt<DioClient>()),
  );

  // Ejemplo de cómo se registrará Training local data source:
  // getIt.registerLazySingleton<SessionLocalDataSource>(
  //   () => SessionLocalDataSourceImpl(getIt<SharedPreferences>()),
  // );

  // ==================== Repositories ====================

  // Weather Repository
  // Lazy Singleton: Una sola instancia del repository
  // Nota: Registramos la interfaz (WeatherRepository) con la implementación
  getIt.registerLazySingleton<WeatherRepository>(
    () => WeatherRepositoryImpl(getIt<WeatherRemoteDataSource>()),
  );

  // Ejemplo de cómo se registrará Training repository:
  // getIt.registerLazySingleton<SessionRepository>(
  //   () => SessionRepositoryImpl(getIt<SessionLocalDataSource>()),
  // );

  // ==================== Use Cases ====================

  // Weather Use Case
  // Factory: Nueva instancia cada vez (lightweight, sin estado)
  // Los use cases son stateless, no necesitamos singleton
  getIt.registerFactory<GetWeatherUseCase>(
    () => GetWeatherUseCase(getIt<WeatherRepository>()),
  );

  // Ejemplo de cómo se registrará Training use cases:
  // getIt.registerFactory<GetSessionsUseCase>(
  //   () => GetSessionsUseCase(getIt<SessionRepository>()),
  // );
  // getIt.registerFactory<SaveSessionUseCase>(
  //   () => SaveSessionUseCase(getIt<SessionRepository>()),
  // );
}

/// Resetea todas las dependencias
///
/// Útil para testing - permite limpiar el estado entre tests
///
/// Ejemplo:
/// ```dart
/// tearDown(() async {
///   await resetDependencies();
/// });
/// ```
Future<void> resetDependencies() async {
  await getIt.reset();
}

/// Verifica si una dependencia está registrada
///
/// Útil para debugging
///
/// Ejemplo:
/// ```dart
/// if (getIt.isRegistered<DioClient>()) {
///   print('DioClient está registrado');
/// }
/// ```
bool isRegistered<T extends Object>() {
  return getIt.isRegistered<T>();
}

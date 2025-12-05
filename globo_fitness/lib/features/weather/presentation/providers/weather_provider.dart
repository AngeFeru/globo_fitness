import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/di/injection.dart';
import '../../domain/entities/weather.dart';
import '../../domain/usecases/get_weather_usecase.dart';

/// Weather State
///
/// Representa el estado de la pantalla de Weather.
///
/// Estados posibles:
/// - initial: No se ha buscado ninguna ciudad
/// - loading: Buscando el clima (llamada API en progreso)
/// - success: Clima obtenido exitosamente
/// - error: Error al obtener el clima
abstract class WeatherState {}

/// Estado inicial
class WeatherInitial extends WeatherState {}

/// Estado de carga
class WeatherLoading extends WeatherState {}

/// Estado de éxito con resultado
class WeatherSuccess extends WeatherState {
  final Weather weather;
  WeatherSuccess(this.weather);
}

/// Estado de error
class WeatherError extends WeatherState {
  final String message;
  WeatherError(this.message);
}

/// Weather Notifier
///
/// Maneja el estado y la lógica de la pantalla de Weather.
///
/// Flujo:
/// ```
/// User Input (city name) → Screen llama getWeather()
///   ↓
/// Notifier ejecuta use case
///   ↓
/// Notifier actualiza state
///   ↓
/// Screen se reconstruye automáticamente
/// ```
class WeatherNotifier extends Notifier<WeatherState> {
  /// Use case para obtener clima
  late final GetWeatherUseCase _getWeatherUseCase;

  @override
  WeatherState build() {
    // Inicializar el use case desde GetIt
    _getWeatherUseCase = getIt<GetWeatherUseCase>();

    // Estado inicial
    return WeatherInitial();
  }

  /// Obtiene el clima para una ciudad
  ///
  /// Parámetros:
  /// - cityName: Nombre de la ciudad
  ///
  /// Actualiza el state según el resultado:
  /// - WeatherLoading: Mientras busca
  /// - WeatherSuccess: Si encuentra
  /// - WeatherError: Si hay error
  ///
  /// Ejemplo de uso desde la UI:
  /// ```dart
  /// ElevatedButton(
  ///   onPressed: () {
  ///     ref.read(weatherProvider.notifier).getWeather('Montevideo');
  ///   },
  ///   child: Text('Search'),
  /// );
  /// ```
  Future<void> getWeather(String cityName) async {
    // ==================== Mostrar Loading ====================

    // Cambiar a estado de loading
    state = WeatherLoading();

    // ==================== Ejecutar Use Case ====================

    // Ejecutar el use case
    // Esto llama a: Use Case → Repository → DataSource → API
    final result = await _getWeatherUseCase.execute(cityName);

    // ==================== Manejar Resultado ====================

    // Either<Failure, Weather> se maneja con fold
    result.fold(
      // Caso de error (Left)
      (failure) {
        // Actualizar a estado de error con el mensaje del failure
        state = WeatherError(failure.message);
      },
      // Caso de éxito (Right)
      (weather) {
        // Actualizar a estado de éxito con el clima
        state = WeatherSuccess(weather);
      },
    );
  }

  /// Resetea el estado a inicial
  ///
  /// Útil cuando el usuario quiere buscar otra ciudad
  /// o cuando queremos limpiar la pantalla
  ///
  /// Ejemplo:
  /// ```dart
  /// IconButton(
  ///   icon: Icon(Icons.clear),
  ///   onPressed: () {
  ///     ref.read(weatherProvider.notifier).reset();
  ///   },
  /// );
  /// ```
  void reset() {
    state = WeatherInitial();
  }
}

/// Provider del notifier
///
/// Este es el provider que usaremos en la UI.
///
/// Ejemplo de uso en un widget:
/// ```dart
/// class WeatherScreen extends ConsumerWidget {
///   @override
///   Widget build(BuildContext context, WidgetRef ref) {
///     // Observar el state
///     final state = ref.watch(weatherProvider);
///
///     // Obtener el notifier para llamar métodos
///     final notifier = ref.read(weatherProvider.notifier);
///
///     // Llamar getWeather cuando se presiona el botón
///     ElevatedButton(
///       onPressed: () => notifier.getWeather(cityController.text),
///       child: Text('Search'),
///     );
///   }
/// }
/// ```
final weatherProvider = NotifierProvider<WeatherNotifier, WeatherState>(
  () => WeatherNotifier(),
);

// ==================== Explicación Educativa ====================

/// ¿Por qué usar Riverpod en lugar de setState?
///
/// CON setState (Flutter básico):
/// ```dart
/// class _WeatherScreenState extends State<WeatherScreen> {
///   bool isLoading = false;
///   Weather? weather;
///   String? error;
///
///   Future<void> getWeather(String city) async {
///     setState(() { isLoading = true; });
///
///     final result = await usecase.execute(city);
///     result.fold(
///       (failure) => setState(() {
///         isLoading = false;
///         error = failure.message;
///       }),
///       (w) => setState(() {
///         isLoading = false;
///         weather = w;
///       }),
///     );
///   }
/// }
/// ```
/// Problemas:
/// - Estado mezclado (isLoading, weather, error)
/// - Fácil olvidar actualizar flags
/// - No reutilizable
/// - Difícil de testear
///
/// CON Riverpod (estado tipado):
/// ```dart
/// class WeatherNotifier extends Notifier<WeatherState> {
///   Future<void> getWeather(String city) async {
///     state = WeatherLoading(); // ✅ Estado claro
///     final result = await usecase.execute(city);
///     result.fold(
///       (failure) => state = WeatherError(failure.message),
///       (weather) => state = WeatherSuccess(weather),
///     );
///   }
/// }
/// ```
/// Ventajas:
/// - Estado tipado (solo un estado a la vez)
/// - Imposible tener estados inconsistentes
/// - Reutilizable desde cualquier widget
/// - Fácil de testear

/// ¿Por qué usar abstract class para WeatherState?
///
/// Permite definir estados mutuamente excluyentes:
/// - NO puedes estar en Loading Y Success al mismo tiempo
/// - NO puedes olvidarte de manejar un estado
/// - El compilador te ayuda con pattern matching
///
/// Ejemplo de uso en la UI:
/// ```dart
/// final state = ref.watch(weatherProvider);
///
/// if (state is WeatherInitial) {
///   return Text('Search for a city');
/// } else if (state is WeatherLoading) {
///   return CircularProgressIndicator();
/// } else if (state is WeatherSuccess) {
///   return WeatherDisplay(weather: state.weather);
/// } else if (state is WeatherError) {
///   return ErrorMessage(message: state.message);
/// }
/// ```

/// Flujo completo de datos:
///
/// ```
/// 1. User escribe "Montevideo" y presiona Search
///    ↓
/// 2. Screen llama: weatherProvider.notifier.getWeather('Montevideo')
///    ↓
/// 3. WeatherNotifier ejecuta:
///    - state = WeatherLoading()  (UI muestra loading)
///    - await getWeatherUseCase.execute('Montevideo')
///    ↓
/// 4. GetWeatherUseCase:
///    - Valida input
///    - Llama al repository
///    ↓
/// 5. WeatherRepository:
///    - Llama al data source
///    - Convierte Exceptions a Failures
///    - Retorna Either<Failure, Weather>
///    ↓
/// 6. WeatherRemoteDataSource:
///    - Hace GET request a API
///    - Parsea JSON
///    - Retorna WeatherModel
///    ↓
/// 7. API Response:
///    {name: "Montevideo", main: {temp: 25.5}, ...}
///    ↓
/// 8. Back to WeatherNotifier:
///    - result.fold(...)
///    - state = WeatherSuccess(weather)  (UI muestra clima)
///    ↓
/// 9. Screen se reconstruye automáticamente
///    - Muestra temperatura, descripción, etc.
/// ```
///
/// ¡TODO esto con Clean Architecture y type-safety!

/// ¿Cómo testear este provider?
///
/// ```dart
/// test('getWeather emits success when usecase succeeds', () async {
///   // Arrange
///   final mockUseCase = MockGetWeatherUseCase();
///   when(mockUseCase.execute('Montevideo'))
///     .thenAnswer((_) async => Right(testWeather));
///
///   final container = ProviderContainer(
///     overrides: [
///       // Override del use case con mock
///       // En producción usamos GetIt, en tests usamos mock
///     ],
///   );
///
///   final notifier = container.read(weatherProvider.notifier);
///
///   // Act
///   await notifier.getWeather('Montevideo');
///
///   // Assert
///   final state = container.read(weatherProvider);
///   expect(state, isA<WeatherSuccess>());
///   expect((state as WeatherSuccess).weather, equals(testWeather));
/// });
/// ```

/// ¿Por qué inyectar el use case en build() en lugar del constructor?
///
/// Con Riverpod Notifier:
/// - build() se llama automáticamente cuando se crea el provider
/// - Es el lugar correcto para inicializar dependencias
/// - Permite reiniciar el provider limpiamente
///
/// Alternativa (sin GetIt):
/// ```dart
/// final weatherProvider = NotifierProvider<WeatherNotifier, WeatherState>(
///   () => WeatherNotifier(GetWeatherUseCase(...)),
/// );
/// ```
/// Pero esto requiere pasar todas las dependencias manualmente.
/// Con GetIt, simplemente hacemos getIt<GetWeatherUseCase>() y listo!

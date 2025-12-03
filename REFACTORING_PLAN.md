# Plan de Refactorización - Globo Fitness App

## Análisis del Estado Actual

### Problemas Identificados

#### 1. **Flutter y Dependencias Desactualizadas**
- **Flutter**: 3.3.2 (2022) → Última versión estable: 3.27+ (2024/2025)
- **SDK Dart**: 2.18.0 → Última versión: 3.5+
- **Paquetes desactualizados**:
  - `http: ^0.13.5` → `^1.6.0`
  - `shared_preferences: ^2.0.15` → `^2.5.3`
  - `flutter_lints: ^2.0.0` → `^6.0.0`
  - Paquetes discontinuados: `js`, `shared_preferences_macos`

#### 2. **Arquitectura y Estructura del Código**
- **Sin arquitectura definida**: Código mezclado sin separación clara de responsabilidades
- **Lógica de negocio en widgets**: Toda la lógica está en los StatefulWidgets
- **Sin gestión de estado**: No usa Provider, Riverpod, BLoC, GetX, etc.
- **Sin inyección de dependencias**: Instancias hardcodeadas en widgets
- **Sin manejo de errores centralizado**
- **Sin networking layer organizado**

#### 3. **Estructura de Carpetas Inadecuada**
```
lib/
├── data/           # Mezcla models, services y helpers
├── screens/        # UI con lógica de negocio incluida
└── shared/         # Widgets compartidos sin organización
```

#### 4. **Problemas de Código**
- **API Key expuesta** en `http_helper.dart:12` (¡CRÍTICO!)
- **Código comentado** y TODOs pendientes
- **Typos**: `MenuBotton` → debería ser `MenuButton`, `toogleMeasure` → `toggleMeasure`
- **Concatenación de strings** con `+` en lugar de interpolación
- **Comentarios con `// ignore`** en lugar de resolver los warnings
- **setState mal implementado** en `session_screen.dart:18-23`
- **Navegación inconsistente**: Mezcla de `Navigator.push` y `Navigator.pushNamed`
- **Sin validación de inputs**
- **Sin tests unitarios ni de integración**

#### 5. **Seguridad y Mejores Prácticas**
- API key hardcodeada (OpenWeatherMap)
- Sin manejo de secrets/environment variables
- Sin manejo de permisos
- Sin offline-first approach

---

## Plan de Refactorización

### FASE 1: Actualización del Entorno y Dependencias

#### 1.1 Actualizar Flutter y Dart
```bash
flutter upgrade
flutter pub upgrade --major-versions
```

#### 1.2 Actualizar pubspec.yaml
**Antes:**
```yaml
environment:
  sdk: '>=2.18.0 <3.0.0'

dependencies:
  cupertino_icons: ^1.0.2
  shared_preferences: ^2.0.15

dev_dependencies:
  http: ^0.13.5
  flutter_lints: ^2.0.0
```

**Después:**
```yaml
environment:
  sdk: '>=3.5.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter

  # UI
  cupertino_icons: ^1.0.8

  # State Management
  flutter_riverpod: ^2.6.1

  # Networking
  dio: ^5.7.0
  retrofit: ^4.5.0

  # Local Storage
  shared_preferences: ^2.5.3
  flutter_secure_storage: ^9.2.2

  # Dependency Injection
  get_it: ^8.0.4
  injectable: ^2.5.0

  # Utilities
  freezed_annotation: ^2.4.4
  json_annotation: ^4.9.0
  logger: ^2.4.0
  intl: ^0.19.0

  # Environment Variables
  flutter_dotenv: ^5.2.1

dev_dependencies:
  flutter_test:
    sdk: flutter

  # Linting
  flutter_lints: ^6.0.0
  very_good_analysis: ^6.0.0

  # Code Generation
  build_runner: ^2.4.15
  freezed: ^2.5.7
  json_serializable: ^6.9.2
  retrofit_generator: ^9.1.4
  injectable_generator: ^2.6.2

  # Testing
  mockito: ^5.4.4
```

---

### FASE 2: Nueva Arquitectura - Clean Architecture + MVVM

#### 2.1 Estructura de Carpetas Propuesta

```
lib/
├── main.dart
├── app.dart
│
├── core/
│   ├── config/
│   │   ├── env_config.dart
│   │   └── app_config.dart
│   ├── di/
│   │   └── injection.dart
│   ├── error/
│   │   ├── failures.dart
│   │   └── exceptions.dart
│   ├── network/
│   │   ├── dio_client.dart
│   │   └── api_endpoints.dart
│   ├── routes/
│   │   ├── app_router.dart
│   │   └── route_names.dart
│   ├── theme/
│   │   ├── app_theme.dart
│   │   └── app_colors.dart
│   └── utils/
│       ├── validators.dart
│       ├── extensions.dart
│       └── constants.dart
│
├── features/
│   ├── home/
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   ├── models/
│   │   │   └── repositories/
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   ├── repositories/
│   │   │   └── usecases/
│   │   └── presentation/
│   │       ├── providers/
│   │       ├── screens/
│   │       └── widgets/
│   │
│   ├── bmi/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │
│   ├── weather/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │
│   └── training/
│       ├── data/
│       ├── domain/
│       └── presentation/
│
└── shared/
    ├── widgets/
    │   ├── custom_button.dart
    │   ├── loading_indicator.dart
    │   └── error_widget.dart
    └── providers/
        └── app_lifecycle_provider.dart
```

#### 2.2 Capas de la Arquitectura

**Domain Layer (Lógica de Negocio)**
- Entities: Modelos de dominio puros
- Repositories: Interfaces (contratos)
- Use Cases: Casos de uso específicos

**Data Layer (Acceso a Datos)**
- Models: DTOs con JSON serialization
- Data Sources: Local (SharedPrefs) y Remote (API)
- Repository Implementations: Implementación de interfaces

**Presentation Layer (UI)**
- Providers: Estado con Riverpod
- Screens: Páginas de la app
- Widgets: Componentes reutilizables

---

### FASE 3: Implementación por Features

#### 3.1 Feature: BMI Calculator

**Domain Layer:**
```dart
// entities/bmi_result.dart
class BmiResult {
  final double value;
  final String category;
  final String advice;

  BmiResult({required this.value, required this.category, required this.advice});
}

// usecases/calculate_bmi_usecase.dart
class CalculateBmiUseCase {
  BmiResult call({
    required double height,
    required double weight,
    required bool isMetric,
  }) {
    // Lógica de cálculo
  }
}
```

**Presentation Layer:**
```dart
// providers/bmi_provider.dart
@riverpod
class BmiNotifier extends _$BmiNotifier {
  @override
  AsyncValue<BmiResult?> build() => const AsyncValue.data(null);

  Future<void> calculateBmi({
    required double height,
    required double weight,
    required bool isMetric,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final useCase = ref.read(calculateBmiUseCaseProvider);
      return useCase(height: height, weight: weight, isMetric: isMetric);
    });
  }
}
```

#### 3.2 Feature: Weather

**Data Layer:**
```dart
// data/datasources/weather_remote_datasource.dart
@RestApi()
abstract class WeatherRemoteDataSource {
  factory WeatherRemoteDataSource(Dio dio) = _WeatherRemoteDataSource;

  @GET('/data/2.5/weather')
  Future<WeatherModel> getWeather(
    @Query('q') String location,
    @Query('appid') String apiKey,
  );
}

// data/models/weather_model.dart
@freezed
class WeatherModel with _$WeatherModel {
  const factory WeatherModel({
    required String name,
    required String description,
    required double temperature,
    required double perceived,
    required int pressure,
    required int humidity,
  }) = _WeatherModel;

  factory WeatherModel.fromJson(Map<String, dynamic> json) =>
      _$WeatherModelFromJson(json);
}

// data/repositories/weather_repository_impl.dart
class WeatherRepositoryImpl implements WeatherRepository {
  final WeatherRemoteDataSource remoteDataSource;

  WeatherRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, Weather>> getWeather(String location) async {
    try {
      final model = await remoteDataSource.getWeather(location, EnvConfig.weatherApiKey);
      return Right(model.toEntity());
    } on DioException catch (e) {
      return Left(ServerFailure(e.message ?? 'Server error'));
    }
  }
}
```

**Domain Layer:**
```dart
// domain/entities/weather.dart
class Weather {
  final String name;
  final String description;
  final double temperature;
  final double perceived;
  final int pressure;
  final int humidity;

  Weather({...});
}

// domain/repositories/weather_repository.dart
abstract class WeatherRepository {
  Future<Either<Failure, Weather>> getWeather(String location);
}

// domain/usecases/get_weather_usecase.dart
class GetWeatherUseCase {
  final WeatherRepository repository;

  GetWeatherUseCase(this.repository);

  Future<Either<Failure, Weather>> call(String location) {
    return repository.getWeather(location);
  }
}
```

**Presentation Layer:**
```dart
// presentation/providers/weather_provider.dart
@riverpod
class WeatherNotifier extends _$WeatherNotifier {
  @override
  AsyncValue<Weather?> build() => const AsyncValue.data(null);

  Future<void> fetchWeather(String location) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final useCase = ref.read(getWeatherUseCaseProvider);
      final result = await useCase(location);
      return result.fold(
        (failure) => throw Exception(failure.message),
        (weather) => weather,
      );
    });
  }
}

// presentation/screens/weather_screen.dart
class WeatherScreen extends ConsumerWidget {
  const WeatherScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weatherState = ref.watch(weatherNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Weather')),
      body: weatherState.when(
        data: (weather) => weather != null
            ? WeatherDisplay(weather: weather)
            : const EmptyWeatherWidget(),
        loading: () => const LoadingIndicator(),
        error: (error, stack) => ErrorWidget(message: error.toString()),
      ),
    );
  }
}
```

#### 3.3 Feature: Training Sessions

**Migración a Clean Architecture:**

**Local Storage con mejor arquitectura:**
```dart
// data/datasources/session_local_datasource.dart
abstract class SessionLocalDataSource {
  Future<List<SessionModel>> getSessions();
  Future<void> saveSession(SessionModel session);
  Future<void> deleteSession(int id);
}

class SessionLocalDataSourceImpl implements SessionLocalDataSource {
  final SharedPreferences prefs;

  SessionLocalDataSourceImpl(this.prefs);

  @override
  Future<List<SessionModel>> getSessions() async {
    final keys = prefs.getKeys().where((key) => key.startsWith('session_'));
    return keys.map((key) {
      final json = prefs.getString(key);
      return SessionModel.fromJson(jsonDecode(json!));
    }).toList();
  }

  @override
  Future<void> saveSession(SessionModel session) async {
    await prefs.setString(
      'session_${session.id}',
      jsonEncode(session.toJson()),
    );
  }

  @override
  Future<void> deleteSession(int id) async {
    await prefs.remove('session_$id');
  }
}
```

---

### FASE 4: Mejoras de Seguridad

#### 4.1 Variables de Entorno

**Crear archivo `.env` en la raíz:**
```env
WEATHER_API_KEY=0b9105a71b7acf2304c30c34eae6fd75
API_BASE_URL=https://api.openweathermap.org
```

**Agregar `.env` al `.gitignore`:**
```gitignore
.env
.env.local
.env.production
```

**Crear `.env.example`:**
```env
WEATHER_API_KEY=your_api_key_here
API_BASE_URL=https://api.openweathermap.org
```

**Cargar en la app:**
```dart
// core/config/env_config.dart
import 'package:flutter_dotenv/flutter_dotenv.dart';

class EnvConfig {
  static String get weatherApiKey => dotenv.env['WEATHER_API_KEY'] ?? '';
  static String get apiBaseUrl => dotenv.env['API_BASE_URL'] ?? '';
}

// main.dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  runApp(const GloboApp());
}
```

---

### FASE 5: Navegación Moderna

#### 5.1 Sistema de Rutas con Go Router

```dart
// core/routes/app_router.dart
import 'package:go_router/go_router.dart';

final appRouter = GoRouter(
  initialLocation: RouteNames.home,
  routes: [
    GoRoute(
      path: RouteNames.home,
      name: RouteNames.home,
      builder: (context, state) => const IntroScreen(),
    ),
    GoRoute(
      path: RouteNames.bmi,
      name: RouteNames.bmi,
      builder: (context, state) => const BmiScreen(),
    ),
    GoRoute(
      path: RouteNames.weather,
      name: RouteNames.weather,
      builder: (context, state) => const WeatherScreen(),
    ),
    GoRoute(
      path: RouteNames.training,
      name: RouteNames.training,
      builder: (context, state) => const SessionScreen(),
    ),
  ],
);

// core/routes/route_names.dart
class RouteNames {
  static const home = '/';
  static const bmi = '/bmi';
  static const weather = '/weather';
  static const training = '/training';
}
```

---

### FASE 6: UI/UX Improvements

#### 6.1 Tema Consistente

```dart
// core/theme/app_theme.dart
class AppTheme {
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.blueGrey,
      brightness: Brightness.light,
    ),
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      elevation: 0,
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      filled: true,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.blueGrey,
      brightness: Brightness.dark,
    ),
    // ... similar configuration
  );
}
```

#### 6.2 Widgets Reutilizables

```dart
// shared/widgets/custom_text_field.dart
class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.label,
    this.validator,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label),
      keyboardType: keyboardType,
      validator: validator,
    );
  }
}

// shared/widgets/loading_indicator.dart
class LoadingIndicator extends StatelessWidget {
  const LoadingIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(),
    );
  }
}
```

---

### FASE 7: Testing

#### 7.1 Tests Unitarios

```dart
// test/features/bmi/domain/usecases/calculate_bmi_usecase_test.dart
void main() {
  late CalculateBmiUseCase useCase;

  setUp(() {
    useCase = CalculateBmiUseCase();
  });

  group('CalculateBmiUseCase', () {
    test('should calculate BMI correctly for metric system', () {
      // Arrange
      const height = 1.75; // meters
      const weight = 70.0; // kg

      // Act
      final result = useCase(
        height: height,
        weight: weight,
        isMetric: true,
      );

      // Assert
      expect(result.value, closeTo(22.86, 0.01));
      expect(result.category, 'Normal weight');
    });

    test('should calculate BMI correctly for imperial system', () {
      // Similar test for imperial
    });
  });
}
```

#### 7.2 Widget Tests

```dart
// test/features/bmi/presentation/screens/bmi_screen_test.dart
void main() {
  testWidgets('BmiScreen displays correctly', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: BmiScreen(),
        ),
      ),
    );

    expect(find.text('BMI Calculator'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));
    expect(find.text('Calculate BMI'), findsOneWidget);
  });
}
```

---

### FASE 8: Documentación y DevOps

#### 8.1 README Actualizado

```markdown
# Globo Fitness

A modern Flutter fitness tracking application.

## Features
- BMI Calculator
- Weather Information
- Training Session Tracking

## Architecture
- Clean Architecture
- MVVM Pattern
- Riverpod for State Management

## Setup
1. Clone the repository
2. Copy `.env.example` to `.env` and add your API keys
3. Run `flutter pub get`
4. Run `flutter pub run build_runner build`
5. Run `flutter run`

## Testing
- Unit tests: `flutter test`
- Coverage: `flutter test --coverage`
```

#### 8.2 CI/CD con GitHub Actions

```yaml
# .github/workflows/ci.yml
name: CI

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.27.0'
      - run: flutter pub get
      - run: flutter analyze
      - run: flutter test
```

---

## Orden de Implementación Recomendado

### Semana 1: Fundamentos
1. ✅ Actualizar Flutter y dependencias
2. ✅ Crear nueva estructura de carpetas
3. ✅ Setup de variables de entorno
4. ✅ Configurar Dio y networking
5. ✅ Setup de Riverpod y DI

### Semana 2: Refactorizar Features
6. ✅ Migrar BMI Calculator a Clean Architecture
7. ✅ Migrar Weather a Clean Architecture
8. ✅ Migrar Training Sessions a Clean Architecture
9. ✅ Implementar navegación con GoRouter

### Semana 3: UI/UX y Testing
10. ✅ Crear tema consistente
11. ✅ Implementar widgets reutilizables
12. ✅ Agregar validaciones
13. ✅ Escribir tests unitarios
14. ✅ Escribir widget tests

### Semana 4: Polish y Deploy
15. ✅ Manejo de errores mejorado
16. ✅ Loading states
17. ✅ Documentación
18. ✅ CI/CD setup

---

## Beneficios de la Refactorización

### Técnicos
- ✅ Código modular y testeable
- ✅ Separación de responsabilidades
- ✅ Facilidad de mantenimiento
- ✅ Escalabilidad
- ✅ Type-safety mejorado
- ✅ Null-safety completo

### Seguridad
- ✅ API keys protegidas
- ✅ Manejo seguro de datos sensibles
- ✅ Validación de inputs

### Developer Experience
- ✅ Hot reload más rápido
- ✅ Mejor autocompletado
- ✅ Code generation reduce boilerplate
- ✅ Debugging simplificado

### Performance
- ✅ Carga lazy de dependencias
- ✅ Optimización de rebuilds con Riverpod
- ✅ Caching eficiente

---

## Notas Importantes

### Breaking Changes
- Cambio de arquitectura completo
- Nueva gestión de estado
- Nuevas dependencias

### Migración Gradual
Es posible hacer la migración feature por feature para minimizar riesgo:
1. Primero BMI (más simple)
2. Luego Weather (tiene API)
3. Finalmente Training (tiene local storage)
4. Por último Home (solo UI)

### Testing
Escribir tests ANTES de refactorizar cada feature para asegurar que la funcionalidad se mantiene.

---

## Checklist de Refactorización

- [ ] Actualizar Flutter SDK
- [ ] Actualizar pubspec.yaml
- [ ] Crear estructura de carpetas
- [ ] Setup variables de entorno
- [ ] Configurar DI con GetIt/Injectable
- [ ] Migrar BMI feature
- [ ] Migrar Weather feature
- [ ] Migrar Training feature
- [ ] Refactorizar Home
- [ ] Implementar GoRouter
- [ ] Crear tema custom
- [ ] Widgets reutilizables
- [ ] Tests unitarios
- [ ] Widget tests
- [ ] Documentación
- [ ] CI/CD

---

## Recursos

- [Flutter Documentation](https://flutter.dev/docs)
- [Riverpod Documentation](https://riverpod.dev)
- [Clean Architecture in Flutter](https://resocoder.com/flutter-clean-architecture-tdd/)
- [GoRouter Documentation](https://pub.dev/packages/go_router)

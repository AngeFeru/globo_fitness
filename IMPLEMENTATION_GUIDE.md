# Guía de Implementación - Globo Fitness Refactoring
## Para Principiantes en Flutter

Esta guía explica **qué** estamos haciendo, **por qué** lo hacemos, y **cómo** funciona cada parte.

---

## 🎯 Objetivo General

Transformar tu app de una estructura simple a una **arquitectura profesional** que:
- Sea fácil de mantener
- Permita agregar features sin romper el código existente
- Separe la lógica de negocio de la interfaz
- Sea testeable
- Siga las mejores prácticas de Flutter 2025

---

## 📚 Conceptos Clave que Aprenderás

### 1. Clean Architecture (Arquitectura Limpia)
**¿Qué es?** Una forma de organizar el código en capas independientes.

**¿Por qué?** Si quieres cambiar la UI, no afectas la lógica. Si cambias la API, no afectas la UI.

**Las 3 capas:**
```
┌─────────────────────────────────────┐
│  PRESENTATION (UI - lo que ve el   │
│  usuario: botones, pantallas)       │
└─────────────────────────────────────┘
           ↓ ↑
┌─────────────────────────────────────┐
│  DOMAIN (Lógica de negocio: reglas │
│  de tu app, cálculos)                │
└─────────────────────────────────────┘
           ↓ ↑
┌─────────────────────────────────────┐
│  DATA (Fuentes de datos: API,      │
│  base de datos local)                │
└─────────────────────────────────────┘
```

**Ejemplo con BMI:**
- **Presentation**: El widget que muestra el formulario y el resultado
- **Domain**: La fórmula `BMI = peso / (altura × altura)`
- **Data**: Guardar el historial en SharedPreferences

---

### 2. State Management con Riverpod
**¿Qué es?** Una forma de manejar el "estado" (datos que cambian) en tu app.

**Antes (sin state management):**
```dart
class _BmiScreenState extends State<BmiScreen> {
  String resultado = ''; // ❌ El estado está atrapado en el widget

  void calcular() {
    setState(() {
      resultado = '...'; // ❌ Solo este widget puede usar esto
    });
  }
}
```

**Después (con Riverpod):**
```dart
// ✅ El estado está separado, cualquier widget puede usarlo
@riverpod
class BmiNotifier extends _$BmiNotifier {
  AsyncValue<BmiResult?> build() => const AsyncValue.data(null);

  void calculate(...) {
    // La lógica está aquí, no en el widget
  }
}

// En el widget solo "observas" el estado
class BmiScreen extends ConsumerWidget {
  Widget build(context, ref) {
    final bmi = ref.watch(bmiNotifierProvider); // ✅ Observamos
    return Text('BMI: ${bmi.value}');
  }
}
```

**Beneficio:** Múltiples pantallas pueden usar el mismo estado, y cuando cambia, todas se actualizan automáticamente.

---

### 3. Dependency Injection (Inyección de Dependencias)
**¿Qué es?** En lugar de crear objetos dentro de clases, los "inyectamos" desde afuera.

**Antes:**
```dart
class WeatherScreen extends StatelessWidget {
  Widget build(context) {
    HttpHelper helper = HttpHelper(); // ❌ Creado aquí, difícil de testear
    helper.getWeather(...);
  }
}
```

**Después:**
```dart
// Registramos las dependencias una vez
@injectable
class WeatherRepository {
  final WeatherRemoteDataSource dataSource;
  WeatherRepository(this.dataSource); // ✅ Se inyecta
}

// GetIt las proporciona automáticamente
final repo = getIt<WeatherRepository>(); // ✅ Ya configurado
```

**Beneficio:** En tests, puedes inyectar versiones "falsas" (mocks) sin tocar el código real.

---

### 4. Environment Variables (Variables de Entorno)
**¿Qué es?** Guardar información sensible (API keys) fuera del código.

**Antes:**
```dart
final String apiKey = '0b9105a71b7acf2304c30c34eae6fd75'; // ❌ ¡Visible en GitHub!
```

**Después:**
```dart
// .env (NO se sube a GitHub)
WEATHER_API_KEY=0b9105a71b7acf2304c30c34eae6fd75

// En el código
final apiKey = EnvConfig.weatherApiKey; // ✅ Seguro
```

**Beneficio:** Puedes tener diferentes API keys para desarrollo/producción, y no expones secretos.

---

## 🛠️ Pasos de Implementación

### PASO 1: Actualizar el Entorno ⏱️ 30 min

**Qué haremos:**
1. Actualizar Flutter
2. Actualizar `pubspec.yaml` con nuevas dependencias
3. Ejecutar `flutter pub get`

**Por qué:** Las versiones nuevas tienen mejoras de performance, seguridad, y nuevas features.

**Nuevas dependencias que agregaremos:**
- `flutter_riverpod`: State management
- `dio`: HTTP client moderno (mejor que `http`)
- `get_it`: Dependency injection
- `flutter_dotenv`: Variables de entorno
- `go_router`: Navegación moderna
- `freezed`: Code generation para models

---

### PASO 2: Crear Variables de Entorno ⏱️ 15 min

**Qué haremos:**
1. Crear archivo `.env`
2. Mover la API key ahí
3. Agregar `.env` al `.gitignore`
4. Cargar las variables en `main.dart`

**Archivos que crearemos:**
```
.env                  # ❌ NO se sube a GitHub
.env.example          # ✅ Template para otros desarrolladores
.gitignore            # Actualizado para ignorar .env
```

---

### PASO 3: Nueva Estructura de Carpetas ⏱️ 20 min

**Qué haremos:**
Crear la estructura de carpetas para Clean Architecture.

**Estructura nueva:**
```
lib/
├── core/              # Cosas compartidas por toda la app
│   ├── config/        # Configuración (env, constantes)
│   ├── di/            # Dependency Injection
│   ├── network/       # Cliente HTTP (Dio)
│   ├── routes/        # Navegación
│   └── theme/         # Tema de la app
│
├── features/          # Cada funcionalidad por separado
│   ├── bmi/
│   │   ├── data/      # Cómo obtenemos/guardamos datos
│   │   ├── domain/    # Lógica de negocio
│   │   └── presentation/ # UI (widgets, screens)
│   ├── weather/
│   ├── training/
│   └── home/
│
└── shared/            # Widgets reutilizables
    └── widgets/
```

**Por qué esta estructura:**
- **features/**: Cada feature es independiente, puedes trabajar en BMI sin tocar Weather
- **core/**: Cosas que todas las features necesitan
- **data/domain/presentation**: Las 3 capas de Clean Architecture

---

### PASO 4: Setup de Dependency Injection ⏱️ 30 min

**Qué haremos:**
Configurar GetIt para manejar todas las dependencias.

**Archivo que crearemos:**
```dart
// core/di/injection.dart
final getIt = GetIt.instance;

void setupDependencies() {
  // Registramos el cliente HTTP
  getIt.registerSingleton<Dio>(Dio());

  // Registramos los data sources
  getIt.registerLazySingleton<WeatherRemoteDataSource>(
    () => WeatherRemoteDataSource(getIt<Dio>())
  );

  // Registramos los repositories
  getIt.registerLazySingleton<WeatherRepository>(
    () => WeatherRepositoryImpl(getIt<WeatherRemoteDataSource>())
  );

  // Y así sucesivamente...
}
```

**Qué significa:**
- `registerSingleton`: Crea UNA instancia que se usa en toda la app
- `registerLazySingleton`: Solo se crea cuando alguien la pide (ahorra memoria)

---

### PASO 5: Migrar Feature BMI ⏱️ 2 horas

**Por qué empezamos con BMI:**
- Es la feature más simple
- No usa API ni base de datos
- Solo cálculos matemáticos

**Estructura de BMI:**
```
features/bmi/
├── data/
│   ├── models/
│   │   └── bmi_model.dart           # DTO (Data Transfer Object)
│   └── repositories/
│       └── bmi_repository_impl.dart
│
├── domain/
│   ├── entities/
│   │   └── bmi_result.dart          # Entidad de dominio
│   ├── repositories/
│   │   └── bmi_repository.dart      # Interface
│   └── usecases/
│       └── calculate_bmi_usecase.dart
│
└── presentation/
    ├── providers/
    │   └── bmi_provider.dart        # Estado con Riverpod
    ├── screens/
    │   └── bmi_screen.dart          # UI
    └── widgets/
        └── bmi_result_card.dart     # Componentes
```

**Flujo de datos:**
```
Usuario ingresa peso/altura
    ↓
Widget llama a provider
    ↓
Provider llama a UseCase
    ↓
UseCase ejecuta la lógica (fórmula BMI)
    ↓
Devuelve resultado
    ↓
Provider actualiza estado
    ↓
Widget se reconstruye automáticamente
```

---

### PASO 6: Migrar Feature Weather ⏱️ 2 horas

**Por qué Weather es más compleja:**
- Usa API externa
- Maneja errores de red
- Requiere parsing de JSON

**Qué aprenderás:**
- Cómo hacer llamadas HTTP con Dio
- Cómo manejar errores (sin internet, API caída, etc.)
- Cómo convertir JSON a objetos Dart

**Ejemplo de Data Source:**
```dart
abstract class WeatherRemoteDataSource {
  Future<WeatherModel> getWeather(String location);
}

class WeatherRemoteDataSourceImpl implements WeatherRemoteDataSource {
  final Dio dio;

  WeatherRemoteDataSourceImpl(this.dio);

  @override
  Future<WeatherModel> getWeather(String location) async {
    try {
      final response = await dio.get(
        '/data/2.5/weather',
        queryParameters: {
          'q': location,
          'appid': EnvConfig.weatherApiKey,
        },
      );
      return WeatherModel.fromJson(response.data);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout) {
        throw NetworkException('Connection timeout');
      }
      throw ServerException('Server error');
    }
  }
}
```

**Estados que manejaremos:**
- **Initial**: Aún no se buscó nada
- **Loading**: Cargando datos de la API
- **Success**: Datos recibidos correctamente
- **Error**: Algo salió mal (sin internet, ciudad no encontrada, etc.)

---

### PASO 7: Migrar Feature Training ⏱️ 2 horas

**Por qué Training es diferente:**
- Usa almacenamiento local (SharedPreferences)
- Tiene operaciones CRUD (Create, Read, Update, Delete)
- Trabaja con listas

**Qué aprenderás:**
- Cómo separar lógica de almacenamiento local
- Cómo manejar listas reactivas
- Cómo serializar/deserializar objetos

---

### PASO 8: Navegación con GoRouter ⏱️ 1 hora

**Por qué cambiar la navegación:**

**Antes:**
```dart
Navigator.push(context, MaterialPageRoute(...)); // ❌ Mucho código repetido
Navigator.pushNamed(context, '/bmi'); // ❌ Strings mágicos, errores en runtime
```

**Después:**
```dart
context.go(RouteNames.bmi); // ✅ Simple y type-safe
context.push(RouteNames.weather); // ✅ Si la ruta no existe, error en compile time
```

**Beneficios:**
- URLs amigables (importante para web)
- Deep linking (abrir la app en una pantalla específica desde un link)
- Navegación declarativa
- Type-safe (errores se detectan antes de ejecutar)

---

### PASO 9: UI/UX Mejorado ⏱️ 2 horas

**Qué mejoraremos:**

1. **Tema consistente**
   - Mismo estilo de botones en toda la app
   - Colores coherentes
   - Tipografía uniforme

2. **Validaciones**
   ```dart
   // Antes: Sin validación
   double.tryParse(txtAltura.text) ?? 0; // Si ponen "abc", es 0

   // Después: Con validación
   validator: (value) {
     if (value == null || value.isEmpty) {
       return 'Por favor ingresa tu altura';
     }
     if (double.tryParse(value) == null) {
       return 'Ingresa un número válido';
     }
     return null;
   }
   ```

3. **Estados de carga**
   ```dart
   weatherState.when(
     data: (weather) => WeatherDisplay(weather: weather),
     loading: () => CircularProgressIndicator(),
     error: (error, stack) => ErrorWidget(message: error.toString()),
   );
   ```

4. **Widgets reutilizables**
   - Crear un `CustomButton` que se use en toda la app
   - Crear un `CustomTextField` con validación
   - Crear un `LoadingOverlay`

---

### PASO 10: Testing ⏱️ 2 horas

**Por qué testear:**
- Asegura que el código funciona
- Evita que cambios futuros rompan features existentes
- Documenta cómo se debe usar el código

**Tipos de tests:**

1. **Unit Tests** (prueban una función aislada)
   ```dart
   test('CalculateBmiUseCase calcula correctamente', () {
     final useCase = CalculateBmiUseCase();
     final result = useCase(height: 1.75, weight: 70, isMetric: true);
     expect(result.value, closeTo(22.86, 0.01));
   });
   ```

2. **Widget Tests** (prueban un widget)
   ```dart
   testWidgets('BmiScreen muestra el formulario', (tester) async {
     await tester.pumpWidget(BmiScreen());
     expect(find.text('BMI Calculator'), findsOneWidget);
     expect(find.byType(TextField), findsNWidgets(2));
   });
   ```

---

## 🎓 Glosario de Términos

### Provider
Un objeto que "provee" datos a los widgets. Los widgets pueden "observar" (watch) el provider y reconstruirse cuando cambia.

### Use Case
Una clase que representa UNA acción específica del usuario. Ejemplo: `CalculateBmiUseCase`, `GetWeatherUseCase`, `SaveSessionUseCase`.

### Repository
Una interfaz que define CÓMO obtener datos, sin importar DE DÓNDE vienen (API, base de datos, cache).

### Data Source
La implementación concreta de dónde vienen los datos (API específica, SharedPreferences, SQLite, etc.).

### Entity
Un objeto de dominio puro, sin dependencias de Flutter o paquetes externos. Representa un concepto de tu negocio.

### Model (DTO)
Un objeto que representa los datos tal como vienen de la fuente (JSON de API, formato de base de datos). Se convierte a Entity para usar en la app.

### State
Los datos que pueden cambiar en tu app (texto de un campo, resultado de un cálculo, datos de una API).

### Immutable
Un objeto que no puede cambiar después de creado. En lugar de modificarlo, creas uno nuevo.

---

## 📊 Antes vs Después

### Antes: Todo en un Widget
```dart
class _BmiScreenState extends State<BmiScreen> {
  String resultado = '';

  void findBMI() {
    double bmi = 0;
    double height = double.tryParse(txtAltura.text) ?? 0;
    double weight = double.tryParse(txtPeso.text) ?? 0;

    if (esMetrico) {
      bmi = weight / (height * height);
    } else {
      bmi = weight * 703 / (height * height);
    }

    setState(() {
      resultado = 'Your BMI is ${bmi.toStringAsFixed(2)}';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(...); // 100 líneas más
  }
}
```

**Problemas:**
- ❌ Lógica mezclada con UI
- ❌ Difícil de testear
- ❌ No se puede reutilizar en otra pantalla
- ❌ Sin manejo de errores

---

### Después: Separado en Capas

**Domain (Lógica):**
```dart
class CalculateBmiUseCase {
  BmiResult call({
    required double height,
    required double weight,
    required bool isMetric,
  }) {
    if (height <= 0 || weight <= 0) {
      throw InvalidInputException('Height and weight must be positive');
    }

    final bmi = isMetric
      ? weight / (height * height)
      : weight * 703 / (height * height);

    return BmiResult(
      value: bmi,
      category: _getCategory(bmi),
      advice: _getAdvice(bmi),
    );
  }

  String _getCategory(double bmi) {
    if (bmi < 18.5) return 'Underweight';
    if (bmi < 25) return 'Normal weight';
    if (bmi < 30) return 'Overweight';
    return 'Obese';
  }

  String _getAdvice(double bmi) {
    if (bmi < 18.5) return 'Consider consulting a nutritionist';
    if (bmi < 25) return 'Great! Keep maintaining your weight';
    return 'Consider a balanced diet and exercise';
  }
}
```

**Presentation (Estado):**
```dart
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

**Presentation (UI):**
```dart
class BmiScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bmiState = ref.watch(bmiNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('BMI Calculator')),
      body: Column(
        children: [
          BmiForm(
            onCalculate: (height, weight, isMetric) {
              ref.read(bmiNotifierProvider.notifier).calculateBmi(
                height: height,
                weight: weight,
                isMetric: isMetric,
              );
            },
          ),
          bmiState.when(
            data: (result) => result != null
              ? BmiResultCard(result: result)
              : const SizedBox(),
            loading: () => const CircularProgressIndicator(),
            error: (error, _) => ErrorMessage(error.toString()),
          ),
        ],
      ),
    );
  }
}
```

**Beneficios:**
- ✅ Lógica separada y testeable
- ✅ UI simple y enfocada en mostrar datos
- ✅ Manejo automático de estados (loading, error, success)
- ✅ Reutilizable en cualquier parte de la app
- ✅ Cada clase tiene una responsabilidad clara

---

## 🔄 Flujo Completo de un Feature

Veamos el flujo completo de la feature Weather para entender cómo se conecta todo:

```
1. Usuario escribe "Montevideo" y presiona buscar
   ↓
2. WeatherScreen captura el evento
   ↓
3. Widget llama al provider:
   ref.read(weatherNotifierProvider.notifier).fetchWeather('Montevideo')
   ↓
4. Provider cambia estado a "loading"
   → UI muestra CircularProgressIndicator
   ↓
5. Provider llama al UseCase:
   getWeatherUseCase.call('Montevideo')
   ↓
6. UseCase llama al Repository:
   weatherRepository.getWeather('Montevideo')
   ↓
7. Repository llama al DataSource:
   remoteDataSource.getWeather('Montevideo')
   ↓
8. DataSource hace la llamada HTTP:
   dio.get('api.openweathermap.org/...?q=Montevideo')
   ↓
9. API responde con JSON
   ↓
10. DataSource convierte JSON → WeatherModel
    ↓
11. Repository convierte WeatherModel → Weather (entity)
    ↓
12. UseCase devuelve Weather al Provider
    ↓
13. Provider actualiza estado con los datos
    → UI se reconstruye automáticamente y muestra el clima
```

**Si hay error en cualquier paso:**
```
Error en paso 8 (sin internet)
   ↓
DataSource lanza NetworkException
   ↓
Repository captura y devuelve Left(NetworkFailure())
   ↓
UseCase propaga el failure
   ↓
Provider actualiza estado a "error"
   → UI muestra mensaje de error amigable
```

---

## 💡 Tips para Explicar a Otros

### Usa Analogías

**Clean Architecture es como un restaurante:**
- **Presentation**: El mesero (toma tu orden, te trae la comida)
- **Domain**: El chef (sabe CÓMO cocinar, las recetas)
- **Data**: La despensa (de DÓNDE vienen los ingredientes)

**Riverpod es como Netflix:**
- El "estado" es el catálogo de películas
- Los "providers" son como suscripciones
- Cuando Netflix agrega una película, todos los dispositivos suscritos la ven automáticamente

**Dependency Injection es como un enchufe:**
- No importa QUÉ aparato conectes (lámpara, TV, cargador)
- El enchufe siempre provee electricidad
- Puedes cambiar el aparato sin cambiar el enchufe

### Muestra el Valor

**"Antes era difícil hacer X, ahora es fácil":**

Ejemplo: "Antes, si queríamos agregar un historial de búsquedas de clima, tendríamos que modificar `WeatherScreen` y arriesgarnos a romper la UI. Ahora solo creamos un nuevo `SaveWeatherHistoryUseCase` sin tocar nada más."

### Demuestra con Tests

Muestra cómo un test simple prueba que la lógica funciona:

```dart
test('BMI se calcula correctamente', () {
  final useCase = CalculateBmiUseCase();
  final result = useCase(height: 1.75, weight: 70, isMetric: true);
  expect(result.value, 22.86);
});
```

"Este test verifica que la fórmula de BMI es correcta. Sin Clean Architecture, tendríamos que abrir toda la app y llenar formularios manualmente cada vez."

---

## 📝 Checklist para Cada Feature

Cuando migres una feature, sigue este orden:

1. ✅ Crear carpetas `data/`, `domain/`, `presentation/`
2. ✅ Crear la entity en `domain/entities/`
3. ✅ Crear el use case en `domain/usecases/`
4. ✅ Si usa API/BD: crear el model en `data/models/`
5. ✅ Si usa API/BD: crear el data source en `data/datasources/`
6. ✅ Crear el repository en `data/repositories/`
7. ✅ Crear el provider en `presentation/providers/`
8. ✅ Refactorizar el screen en `presentation/screens/`
9. ✅ Crear widgets reutilizables en `presentation/widgets/`
10. ✅ Registrar dependencias en `core/di/`
11. ✅ Escribir tests en `test/features/[nombre]/`

---

## 🎉 Resultado Final

Al terminar tendrás:

- ✅ Una app con arquitectura profesional
- ✅ Código organizado y fácil de mantener
- ✅ Features independientes
- ✅ Tests que aseguran calidad
- ✅ Seguridad mejorada (API keys protegidas)
- ✅ Conocimiento para explicar cada parte

**Y lo más importante:** Entenderás CÓMO y POR QUÉ funciona cada cosa, no solo copiar y pegar código.

---

## 📚 Recursos para Aprender Más

- [Flutter Official Docs](https://flutter.dev/docs)
- [Riverpod Documentation](https://riverpod.dev)
- [Clean Architecture by Uncle Bob](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html)
- [Reso Coder Flutter TDD](https://resocoder.com/flutter-clean-architecture-tdd/)

---

¡Empecemos! 🚀

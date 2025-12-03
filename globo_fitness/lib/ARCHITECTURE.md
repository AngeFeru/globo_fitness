# Arquitectura del Proyecto - Globo Fitness

## 📁 Estructura de Carpetas

```
lib/
├── main.dart                    # Punto de entrada de la aplicación
├── app.dart                     # Configuración principal de la app
│
├── core/                        # Funcionalidad compartida por toda la app
│   ├── config/                  # Configuración (variables de entorno, constantes)
│   ├── di/                      # Dependency Injection (GetIt setup)
│   ├── error/                   # Manejo de errores (Failures, Exceptions)
│   ├── network/                 # Cliente HTTP (Dio configuration)
│   ├── routes/                  # Navegación (GoRouter setup)
│   ├── theme/                   # Tema de la app (colores, estilos)
│   └── utils/                   # Utilidades (validators, extensions, constants)
│
├── features/                    # Features de la app (cada uno independiente)
│   ├── bmi/                     # Feature: Calculadora de BMI
│   ├── weather/                 # Feature: Información del clima
│   ├── training/                # Feature: Sesiones de entrenamiento
│   └── home/                    # Feature: Pantalla principal
│
└── shared/                      # Widgets y providers compartidos
    ├── widgets/                 # Widgets reutilizables
    └── providers/               # Providers compartidos
```

---

## 🏗️ Estructura de un Feature

Cada feature sigue Clean Architecture con 3 capas:

```
features/[nombre_feature]/
├── data/                        # CAPA DE DATOS
│   ├── datasources/             # Fuentes de datos (API, BD local)
│   ├── models/                  # DTOs (objetos que vienen de la API/BD)
│   └── repositories/            # Implementación de repositorios
│
├── domain/                      # CAPA DE DOMINIO (Lógica de negocio)
│   ├── entities/                # Entidades de dominio (objetos puros)
│   ├── repositories/            # Interfaces de repositorios
│   └── usecases/                # Casos de uso (acciones específicas)
│
└── presentation/                # CAPA DE PRESENTACIÓN (UI)
    ├── providers/               # Estado (Riverpod providers)
    ├── screens/                 # Pantallas completas
    └── widgets/                 # Componentes de UI específicos del feature
```

---

## 🎯 Responsabilidades de cada Capa

### 1. Domain Layer (Dominio) - El "Cerebro"

**¿Qué hace?** Contiene la lógica de negocio pura, independiente de Flutter.

**Ejemplo en BMI:**
- **Entity**: `BmiResult` - El resultado del cálculo (valor, categoría, consejo)
- **Use Case**: `CalculateBmiUseCase` - La fórmula de cálculo del BMI
- **Repository Interface**: `BmiRepository` - Contrato de cómo guardar/obtener datos

**Regla de oro:** El código aquí NO debe importar nada de Flutter ni paquetes externos (excepto Dart puro).

---

### 2. Data Layer (Datos) - El "Almacén"

**¿Qué hace?** Maneja de DÓNDE vienen los datos (API, base de datos, cache).

**Ejemplo en Weather:**
- **Model**: `WeatherModel` - Representa el JSON que viene de la API
- **Data Source**: `WeatherRemoteDataSource` - Hace la llamada HTTP a OpenWeatherMap
- **Repository Implementation**: `WeatherRepositoryImpl` - Implementa la interfaz del domain

**Flujo:**
```
API → Data Source → Model → Repository → Entity (Domain)
```

---

### 3. Presentation Layer (Presentación) - La "Cara"

**¿Qué hace?** Todo lo visual y de interacción con el usuario.

**Ejemplo en BMI:**
- **Provider**: `BmiNotifier` - Maneja el estado (loading, success, error)
- **Screen**: `BmiScreen` - La pantalla completa con formulario y resultado
- **Widgets**: `BmiResultCard`, `BmiForm` - Componentes reutilizables

**Regla de oro:** Los widgets solo MUESTRAN datos, no tienen lógica de negocio.

---

## 🔄 Flujo de Datos Completo

Veamos un ejemplo completo del feature Weather:

### Paso a Paso:

1. **Usuario escribe "Montevideo" y presiona buscar**
   ```dart
   // En WeatherScreen (UI)
   onPressed: () {
     ref.read(weatherNotifierProvider.notifier).fetchWeather('Montevideo');
   }
   ```

2. **Provider cambia el estado a "loading"**
   ```dart
   // En WeatherNotifier (Presentation)
   Future<void> fetchWeather(String location) async {
     state = const AsyncValue.loading(); // ← UI muestra loading
     ...
   }
   ```

3. **Provider llama al Use Case**
   ```dart
   // En WeatherNotifier
   final useCase = ref.read(getWeatherUseCaseProvider);
   final result = await useCase(location);
   ```

4. **Use Case llama al Repository**
   ```dart
   // En GetWeatherUseCase (Domain)
   Future<Either<Failure, Weather>> call(String location) {
     return repository.getWeather(location);
   }
   ```

5. **Repository llama al Data Source**
   ```dart
   // En WeatherRepositoryImpl (Data)
   final model = await remoteDataSource.getWeather(location);
   ```

6. **Data Source hace la llamada HTTP**
   ```dart
   // En WeatherRemoteDataSource (Data)
   final response = await dio.get('/data/2.5/weather',
     queryParameters: {'q': location}
   );
   ```

7. **API responde con JSON → Model → Entity → Provider → UI**
   ```dart
   JSON → WeatherModel → Weather → Provider updates state → UI rebuilds
   ```

---

## 🧩 Componentes del Core

### core/config/
Configuración de la app (variables de entorno, constantes).

**Archivos:**
- `env_config.dart`: Carga variables del `.env`
- `app_config.dart`: Constantes de la app

### core/di/
Dependency Injection con GetIt.

**Archivo:**
- `injection.dart`: Registra todas las dependencias

**Ejemplo:**
```dart
getIt.registerLazySingleton<WeatherRepository>(
  () => WeatherRepositoryImpl(getIt<WeatherRemoteDataSource>())
);
```

### core/error/
Manejo centralizado de errores.

**Archivos:**
- `failures.dart`: Tipos de fallos (NetworkFailure, ServerFailure, etc.)
- `exceptions.dart`: Excepciones custom

### core/network/
Configuración del cliente HTTP (Dio).

**Archivos:**
- `dio_client.dart`: Setup de Dio con interceptors, timeout, etc.
- `api_endpoints.dart`: URLs de la API

### core/routes/
Sistema de navegación con GoRouter.

**Archivos:**
- `app_router.dart`: Definición de rutas
- `route_names.dart`: Nombres de rutas (type-safe)

### core/theme/
Tema visual de la app.

**Archivos:**
- `app_theme.dart`: ThemeData (colores, estilos, etc.)
- `app_colors.dart`: Paleta de colores

### core/utils/
Utilidades diversas.

**Archivos:**
- `validators.dart`: Validadores de formularios
- `extensions.dart`: Extensiones de Dart (String, DateTime, etc.)
- `constants.dart`: Constantes globales

---

## 🎨 Shared (Compartido)

### shared/widgets/
Widgets que se usan en múltiples features.

**Ejemplos:**
- `custom_button.dart`: Botón con estilo consistente
- `custom_text_field.dart`: Campo de texto con validación
- `loading_indicator.dart`: Indicador de carga
- `error_widget.dart`: Widget para mostrar errores

### shared/providers/
Providers compartidos entre features.

**Ejemplos:**
- `app_lifecycle_provider.dart`: Estado del ciclo de vida de la app
- `connectivity_provider.dart`: Estado de la conexión a internet

---

## 📐 Principios de Clean Architecture

### 1. Separation of Concerns (Separación de Responsabilidades)
Cada capa tiene una responsabilidad clara. No mezcles UI con lógica de negocio.

### 2. Dependency Rule (Regla de Dependencia)
Las dependencias apuntan hacia adentro:
```
Presentation → Domain ← Data
```
- **Domain** no conoce a Presentation ni Data
- **Presentation** y **Data** conocen a Domain

### 3. Testability (Testeabilidad)
Cada capa se puede testear de forma aislada.

**Ejemplo:**
```dart
// Test del Use Case (sin necesidad de API ni UI)
test('CalculateBmiUseCase calcula correctamente', () {
  final useCase = CalculateBmiUseCase();
  final result = useCase(height: 1.75, weight: 70, isMetric: true);
  expect(result.value, closeTo(22.86, 0.01));
});
```

### 4. Independence (Independencia)
Cada feature es independiente. Puedes desarrollar BMI sin tocar Weather.

---

## 🚀 Ventajas de esta Arquitectura

### ✅ Mantenibilidad
Código organizado, fácil de encontrar y modificar.

### ✅ Escalabilidad
Agregar features nuevas es simple, solo creas una nueva carpeta.

### ✅ Testeabilidad
Cada parte se puede testear aisladamente.

### ✅ Reutilización
Lógica de negocio reutilizable en diferentes UIs (móvil, web, desktop).

### ✅ Trabajo en Equipo
Múltiples developers pueden trabajar en features diferentes sin conflictos.

### ✅ Flexibilidad
Cambiar de API, base de datos o UI no afecta las otras capas.

---

## 🎓 Para Explicar a Otros

### Analogía: Restaurante

**Presentation (UI)** = Mesero
- Toma tu orden
- Te trae la comida
- Presenta el plato bonito

**Domain (Lógica)** = Chef
- Sabe CÓMO cocinar
- Conoce las recetas
- Ejecuta la lógica

**Data (Datos)** = Despensa
- Guarda los ingredientes
- Sabe DÓNDE conseguirlos
- Provee lo necesario

---

## 📚 Recursos

- [Clean Architecture by Uncle Bob](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html)
- [Flutter Clean Architecture Guide](https://resocoder.com/flutter-clean-architecture-tdd/)
- [Riverpod Documentation](https://riverpod.dev)
- [GoRouter Documentation](https://pub.dev/packages/go_router)

---

¡Bienvenido a Clean Architecture! 🎉

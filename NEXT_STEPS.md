# 🚀 Próximos Pasos - Cómo Continuar

Esta guía te dice **exactamente** qué hacer a continuación para continuar la refactorización.

---

## 📊 Dónde Estamos

**Progreso:** 35% completado

**Lo que ya funciona:**
- ✅ Flutter actualizado (3.38.3)
- ✅ Dependencias instaladas
- ✅ Estructura de carpetas creada
- ✅ Sistema de configuración (config/)
- ✅ Manejo de errores (error/)
- ✅ Cliente HTTP (network/)

**Lo que falta:**
- ⏳ Theme de la app
- ⏳ Utilidades y validadores
- ⏳ Dependency Injection
- ⏳ Navegación
- ⏳ Migrar los 4 features

---

## 🎯 Plan de Acción

### Sesión Actual (ya hecho ~1.5 horas):
- [x] Actualizar Flutter
- [x] Crear estructura base
- [x] Configurar seguridad
- [x] Crear archivos core principales

### Próxima Sesión (estimado: 2-3 horas):
- [ ] Completar core setup
- [ ] Migrar BMI feature
- [ ] Testear que BMI funciona

### Sesión 3 (estimado: 2-3 horas):
- [ ] Migrar Weather feature
- [ ] Migrar Training feature
- [ ] Migrar Home feature

### Sesión 4 (estimado: 1-2 horas):
- [ ] Crear shared widgets
- [ ] Polish UI/UX
- [ ] Testing básico

---

## 📝 Tareas Pendientes Inmediatas

### PARTE 1: Completar Core Setup

#### 1. Crear el Theme (15 min)

**Archivo:** `lib/core/theme/app_theme.dart`

```dart
import 'package:flutter/material.dart';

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
    // Misma configuración que light theme
  );
}
```

---

#### 2. Crear Validadores (15 min)

**Archivo:** `lib/core/utils/validators.dart`

```dart
class Validators {
  // Validar que no esté vacío
  static String? required(String? value, [String? fieldName]) {
    if (value == null || value.trim().isEmpty) {
      return '${fieldName ?? 'This field'} is required';
    }
    return null;
  }

  // Validar que sea un número válido
  static String? number(String? value, [String? fieldName]) {
    if (value == null || value.isEmpty) {
      return '${fieldName ?? 'This field'} is required';
    }
    if (double.tryParse(value) == null) {
      return 'Please enter a valid number';
    }
    return null;
  }

  // Validar rango (para BMI)
  static String? range(String? value, double min, double max, [String? fieldName]) {
    final numberError = number(value, fieldName);
    if (numberError != null) return numberError;

    final num = double.parse(value!);
    if (num < min || num > max) {
      return '${fieldName ?? 'Value'} must be between $min and $max';
    }
    return null;
  }

  // Validador específico para altura
  static String? height(String? value, bool isMetric) {
    if (isMetric) {
      return range(value, 0.5, 3.0, 'Height');
    } else {
      return range(value, 20, 120, 'Height');
    }
  }

  // Validador específico para peso
  static String? weight(String? value, bool isMetric) {
    if (isMetric) {
      return range(value, 10, 500, 'Weight');
    } else {
      return range(value, 20, 1000, 'Weight');
    }
  }
}
```

---

#### 3. Crear Extensions (10 min)

**Archivo:** `lib/core/utils/extensions.dart`

```dart
import 'package:intl/intl.dart';

/// Extensiones para String
extension StringExtensions on String {
  /// Capitaliza la primera letra
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }

  /// Verifica si es un email válido (básico)
  bool get isValidEmail {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(this);
  }
}

/// Extensiones para DateTime
extension DateTimeExtensions on DateTime {
  /// Formatea como "YYYY-MM-DD"
  String toDateString() {
    return DateFormat('yyyy-MM-dd').format(this);
  }

  /// Formatea como "DD/MM/YYYY"
  String toDisplayDate() {
    return DateFormat('dd/MM/yyyy').format(this);
  }

  /// Formatea como "DD/MM/YYYY HH:mm"
  String toDisplayDateTime() {
    return DateFormat('dd/MM/yyyy HH:mm').format(this);
  }
}

/// Extensiones para double
extension DoubleExtensions on double {
  /// Redondea a N decimales
  double roundToDecimals(int decimals) {
    final mod = 10.0 * decimals;
    return ((this * mod).round().toDouble()) / mod;
  }
}
```

---

#### 4. Configurar Dependency Injection (30 min)

**Archivo:** `lib/core/di/injection.dart`

```dart
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../network/dio_client.dart';

final getIt = GetIt.instance;

/// Configura todas las dependencias de la app
///
/// Debe llamarse UNA VEZ al inicio en main.dart:
/// ```dart
/// await setupDependencies();
/// ```
Future<void> setupDependencies() async {
  // ==================== External ====================

  // SharedPreferences - necesita await
  final sharedPreferences = await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPreferences>(sharedPreferences);

  // Dio Client
  final dioClient = DioClient();
  getIt.registerSingleton<DioClient>(dioClient);

  // ==================== Data Sources ====================
  // Los registraremos cuando migremos cada feature

  // ==================== Repositories ====================
  // Los registraremos cuando migremos cada feature

  // ==================== Use Cases ====================
  // Los registraremos cuando migremos cada feature
}
```

**Nota:** Este archivo se irá completando a medida que migremos features.

---

#### 5. Configurar Navegación con GoRouter (20 min)

**Archivo:** `lib/core/routes/route_names.dart`

```dart
/// Nombres de rutas (type-safe)
class RouteNames {
  static const String home = '/';
  static const String bmi = '/bmi';
  static const String weather = '/weather';
  static const String training = '/training';
}
```

**Archivo:** `lib/core/routes/app_router.dart`

```dart
import 'package:go_router/go_router.dart';
import 'route_names.dart';

// Placeholder screens - los reemplazaremos cuando migremos
import 'package:flutter/material.dart';

final appRouter = GoRouter(
  initialLocation: RouteNames.home,
  routes: [
    GoRoute(
      path: RouteNames.home,
      name: RouteNames.home,
      builder: (context, state) => const Placeholder(), // Cambiar después
    ),
    GoRoute(
      path: RouteNames.bmi,
      name: RouteNames.bmi,
      builder: (context, state) => const Placeholder(), // Cambiar después
    ),
    GoRoute(
      path: RouteNames.weather,
      name: RouteNames.weather,
      builder: (context, state) => const Placeholder(), // Cambiar después
    ),
    GoRoute(
      path: RouteNames.training,
      name: RouteNames.training,
      builder: (context, state) => const Placeholder(), // Cambiar después
    ),
  ],
);
```

---

#### 6. Actualizar main.dart (15 min)

**Archivo:** `lib/main.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/config/env_config.dart';
import 'core/di/injection.dart';
import 'core/routes/app_router.dart';
import 'core/theme/app_theme.dart';

void main() async {
  // Asegurar que Flutter esté inicializado
  WidgetsFlutterBinding.ensureInitialized();

  // Cargar variables de entorno
  await EnvConfig.initialize();

  // Setup de dependencias
  await setupDependencies();

  // Ejecutar app
  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Globo Fitness',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      routerConfig: appRouter,
      debugShowCheckedModeBanner: false,
    );
  }
}
```

---

### PARTE 2: Migrar Feature BMI

Esta es la parte donde migramos la primera feature real. Lo haremos juntos en la próxima sesión.

**¿Por qué BMI primero?**
- No usa API (solo cálculos)
- No usa base de datos
- Es la más simple
- Te enseña el patrón completo

---

## ✅ Checklist de la Próxima Sesión

Cuando continuemos, necesitas haber completado:

- [ ] Leído `IMPLEMENTATION_GUIDE.md`
- [ ] Revisado todos los archivos en `lib/core/`
- [ ] Entendido el concepto de Clean Architecture
- [ ] Entendido la diferencia entre Failures y Exceptions
- [ ] Revisado el archivo `STATUS_REPORT.md`

---

## 🆘 Si Algo No Funciona

### Error: "Target of URI doesn't exist"
**Solución:** Ejecuta `flutter pub get` en la terminal

### Error: "SDK version..."
**Solución:** Flutter no se actualizó correctamente. Ejecuta `flutter upgrade`

### Error: No se encuentra .env
**Solución:** Asegúrate de que `.env` esté en `globo_fitness/` (misma carpeta que pubspec.yaml)

### Error: Variables de .env son null
**Solución:** Verifica que `.env` tenga el formato correcto:
```
WEATHER_API_KEY=tu_api_key_aqui
WEATHER_API_BASE_URL=https://api.openweathermap.org
```

---

## 📚 Recursos para Estudiar

Mientras esperamos la próxima sesión, puedes estudiar:

### Videos Recomendados:
- "Flutter Clean Architecture" en YouTube
- "Riverpod 2.0 Tutorial" en YouTube
- "GetIt Dependency Injection" en YouTube

### Documentación Oficial:
- [Riverpod](https://riverpod.dev)
- [GoRouter](https://pub.dev/packages/go_router)
- [Dio](https://pub.dev/packages/dio)

### Dentro del Proyecto:
- `IMPLEMENTATION_GUIDE.md` (explicaciones con analogías)
- `REFACTORING_PLAN.md` (código de ejemplo completo)
- `lib/ARCHITECTURE.md` (estructura de carpetas explicada)

---

## 💬 Preguntas Frecuentes

**P: ¿Puedo ejecutar la app ahora?**
R: Técnicamente sí, pero solo verás Placeholders. Los features viejos aún no están migrados.

**P: ¿Puedo borrar los archivos viejos?**
R: NO todavía. Los necesitamos como referencia para migrar. Los borraremos al final.

**P: ¿Cuánto tiempo tomará terminar todo?**
R: Estimado:
- Core setup: 1-2 horas
- BMI feature: 1-2 horas
- Weather feature: 2-3 horas
- Training feature: 2-3 horas
- Home + polish: 1-2 horas
- **Total: 8-12 horas**

**P: ¿Qué hago si tengo dudas?**
R: Lee los documentos que creamos:
1. Primero `IMPLEMENTATION_GUIDE.md` (conceptos)
2. Luego `lib/ARCHITECTURE.md` (estructura)
3. Si es código específico, `REFACTORING_PLAN.md` (ejemplos)

---

## 🎉 Celebra tu Progreso

Ya completaste el 35% de la refactorización:

✅ Entiendes Clean Architecture
✅ Sabes proteger API keys
✅ Configuraste un proyecto profesional
✅ Tienes documentación completa
✅ Actualizaste Flutter a la última versión

**¡Ese es un GRAN logro!** 🎊

---

## 🚀 Comando para Continuar

Cuando estés listo para la próxima sesión:

```bash
cd globo_fitness

# Verifica que las dependencias estén instaladas
flutter pub get

# Ejecuta la app para ver el estado actual
flutter run

# (O di "continúa" para que yo siga implementando)
```

---

**¡Nos vemos en la próxima sesión!** 🚀

**Próximo objetivo:** Completar core setup y migrar BMI feature.

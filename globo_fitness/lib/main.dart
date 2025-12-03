import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/config/env_config.dart';
import 'core/di/injection.dart';
import 'core/routes/app_router.dart';
import 'core/theme/app_theme.dart';

/// Punto de entrada de la aplicación
///
/// Esta función se ejecuta cuando la app inicia.
///
/// Flujo de inicialización:
/// 1. Asegura que Flutter esté inicializado
/// 2. Carga variables de entorno (.env)
/// 3. Configura dependency injection (GetIt)
/// 4. Ejecuta la app con Riverpod
///
/// IMPORTANTE:
/// - Debe ser async porque cargamos .env y SharedPreferences
/// - WidgetsFlutterBinding.ensureInitialized() es necesario antes de
///   cualquier operación async en main()
void main() async {
  // ==================== Step 1: Initialize Flutter ====================

  /// Asegura que Flutter esté completamente inicializado
  /// DEBE llamarse antes de cualquier operación async en main()
  WidgetsFlutterBinding.ensureInitialized();

  // ==================== Step 2: Load Environment Variables ====================

  /// Carga el archivo .env con las API keys
  /// Si falla, la app no debe continuar (sin API keys no funciona Weather)
  await EnvConfig.initialize();

  // ==================== Step 3: Setup Dependency Injection ====================

  /// Registra todas las dependencias (Dio, SharedPreferences, etc.)
  /// Esto permite usar getIt<T>() en cualquier parte de la app
  await setupDependencies();

  // ==================== Step 4: Run App ====================

  /// ProviderScope es necesario para que Riverpod funcione
  /// Envuelve toda la app y permite usar providers en cualquier lugar
  runApp(
    const ProviderScope(
      child: GloboFitnessApp(),
    ),
  );
}

/// Widget principal de la aplicación
///
/// Este es el widget raíz que configura:
/// - Tema de la app (light y dark mode)
/// - Sistema de navegación (GoRouter)
/// - Título de la app
class GloboFitnessApp extends StatelessWidget {
  const GloboFitnessApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      // ==================== App Info ====================

      /// Título de la app (aparece en task switcher)
      title: 'Globo Fitness',

      /// Oculta el banner de "DEBUG" en esquina superior
      debugShowCheckedModeBanner: false,

      // ==================== Theme ====================

      /// Tema claro - se usa por defecto
      theme: AppTheme.lightTheme,

      /// Tema oscuro - se usa si el sistema está en dark mode
      darkTheme: AppTheme.darkTheme,

      /// Define cuándo usar dark theme
      /// - system: Sigue la configuración del sistema
      /// - light: Siempre usa light theme
      /// - dark: Siempre usa dark theme
      themeMode: ThemeMode.system,

      // ==================== Routing ====================

      /// Configuración de GoRouter
      /// Define todas las rutas y navegación de la app
      routerConfig: appRouter,
    );
  }
}

// ==================== Comentarios Educativos ====================

/// ¿Por qué Riverpod?
///
/// Riverpod es un sistema de state management que nos permite:
/// - Gestionar el estado de la app de forma reactiva
/// - Compartir datos entre pantallas sin complicaciones
/// - Testing más fácil
/// - Menos boilerplate que Provider
///
/// Ejemplo:
/// ```dart
/// // Definir un provider
/// final counterProvider = StateProvider((ref) => 0);
///
/// // Usar en un widget
/// class MyWidget extends ConsumerWidget {
///   @override
///   Widget build(BuildContext context, WidgetRef ref) {
///     final count = ref.watch(counterProvider);
///     return Text('Count: $count');
///   }
/// }
/// ```

/// ¿Por qué MaterialApp.router en lugar de MaterialApp?
///
/// MaterialApp.router es necesario para GoRouter.
///
/// Diferencias:
/// - MaterialApp: Usa Navigator tradicional con routes: {}
/// - MaterialApp.router: Usa GoRouter con routerConfig
///
/// Ventajas de MaterialApp.router:
/// - Deep linking automático
/// - URLs en web
/// - Navegación más moderna y declarativa

/// ¿Por qué async/await en main()?
///
/// Necesitamos cargar datos antes de que la app inicie:
/// - Variables de entorno (.env)
/// - SharedPreferences
/// - Otras configuraciones que requieren I/O
///
/// Sin async:
/// ```dart
/// void main() {
///   EnvConfig.initialize(); // ❌ Error: await solo funciona en async
///   runApp(MyApp());
/// }
/// ```
///
/// Con async:
/// ```dart
/// void main() async {
///   await EnvConfig.initialize(); // ✅ Correcto
///   runApp(MyApp());
/// }
/// ```

/// ¿Por qué WidgetsFlutterBinding.ensureInitialized()?
///
/// Cuando usamos async en main(), debemos inicializar Flutter manualmente.
///
/// Flutter normalmente se inicializa automáticamente en runApp(),
/// pero si ejecutamos código async ANTES de runApp(), debemos
/// llamar a ensureInitialized() primero.
///
/// Regla simple:
/// - Si main() es async → Necesitas ensureInitialized()
/// - Si main() NO es async → No lo necesitas

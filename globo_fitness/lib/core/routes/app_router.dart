import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/bmi/presentation/screens/bmi_screen.dart';
import '../../features/home/presentation/screens/intro_screen.dart';
import 'route_names.dart';

/// App Router - Configuración de navegación
///
/// GoRouter es un paquete de navegación moderno que ofrece:
/// - Navegación type-safe con rutas nombradas
/// - Deep linking automático
/// - Manejo de URLs web
/// - Navegación declarativa
///
/// ¿Por qué GoRouter en lugar de Navigator.push?
///
/// ANTES (Navigator tradicional):
/// ```dart
/// Navigator.push(
///   context,
///   MaterialPageRoute(builder: (context) => BmiScreen()),
/// );
/// ```
///
/// DESPUÉS (GoRouter):
/// ```dart
/// context.go(RouteNames.bmi);
/// // O con nombre:
/// context.goNamed(RouteNames.bmi);
/// ```
///
/// Ventajas:
/// - Más simple y legible
/// - Funciona con URLs (para web)
/// - Deep linking automático
/// - Navegación declarativa

/// Configuración principal del router
///
/// Esta instancia se usa en MaterialApp.router en main.dart:
/// ```dart
/// MaterialApp.router(
///   routerConfig: appRouter,
/// )
/// ```
final appRouter = GoRouter(
  // Ruta inicial cuando se abre la app
  initialLocation: RouteNames.home,

  // Lista de todas las rutas de la app
  routes: [
    // ==================== Home Route ====================
    GoRoute(
      path: RouteNames.home,
      name: 'home', // Nombre para navegación con goNamed()
      builder: (context, state) {
        // IntroScreen - Pantalla de bienvenida
        return const IntroScreen();
      },
    ),

    // ==================== BMI Route ====================
    GoRoute(
      path: RouteNames.bmi,
      name: 'bmi',
      builder: (context, state) {
        // BMI Screen - Ya migrado a Clean Architecture!
        return const BmiScreen();
      },
    ),

    // ==================== Weather Route ====================
    GoRoute(
      path: RouteNames.weather,
      name: 'weather',
      builder: (context, state) {
        // Placeholder - reemplazaremos con WeatherScreen
        return const _PlaceholderScreen(
          title: 'Weather',
          message: 'Weather screen coming soon...',
          icon: Icons.wb_sunny,
        );
      },
    ),

    // ==================== Training Route ====================
    GoRoute(
      path: RouteNames.training,
      name: 'training',
      builder: (context, state) {
        // Placeholder - reemplazaremos con SessionScreen
        return const _PlaceholderScreen(
          title: 'Training Sessions',
          message: 'Training sessions coming soon...',
          icon: Icons.fitness_center,
        );
      },
    ),
  ],

  // Manejo de errores - ruta no encontrada (404)
  errorBuilder: (context, state) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Error'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 80,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            const Text(
              'Page not found',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Route: ${state.uri.path}',
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => context.go(RouteNames.home),
              icon: const Icon(Icons.home),
              label: const Text('Go to Home'),
            ),
          ],
        ),
      ),
    );
  },
);

// ==================== Placeholder Screen ====================

/// Pantalla placeholder mientras migramos las features
///
/// Esta es una pantalla temporal que usamos mientras desarrollamos.
/// La borraremos una vez que migremos todas las screens reales.
class _PlaceholderScreen extends StatelessWidget {
  final String title;
  final String message;
  final IconData icon;

  const _PlaceholderScreen({
    required this.title,
    required this.message,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 100,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.grey,
                  ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => context.go(RouteNames.home),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Back to Home'),
            ),
          ],
        ),
      ),
    );
  }
}

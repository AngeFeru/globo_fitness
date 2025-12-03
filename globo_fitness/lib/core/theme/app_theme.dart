import 'package:flutter/material.dart';

/// App Theme Configuration
///
/// Configura el tema visual de la aplicación usando Material 3.
///
/// ¿Por qué Material 3?
/// - Diseño más moderno y consistente
/// - Mejor soporte para dark mode
/// - Componentes más accesibles
/// - Colores dinámicos y adaptativos
///
/// Ejemplo de uso en main.dart:
/// ```dart
/// MaterialApp(
///   theme: AppTheme.lightTheme,
///   darkTheme: AppTheme.darkTheme,
/// )
/// ```
class AppTheme {
  // Private constructor - Esta clase no debe ser instanciada
  AppTheme._();

  // ==================== Light Theme ====================

  /// Tema claro de la aplicación
  static ThemeData lightTheme = ThemeData(
    // Habilitar Material 3
    useMaterial3: true,

    // Esquema de colores generado desde un color base
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.blueGrey, // Color principal de la app
      brightness: Brightness.light,
    ),

    // ==================== AppBar ====================
    appBarTheme: const AppBarTheme(
      centerTitle: true, // Título centrado
      elevation: 0, // Sin sombra
    ),

    // ==================== Input Fields ====================
    inputDecorationTheme: InputDecorationTheme(
      // Bordes redondeados
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      // Fondo relleno
      filled: true,
      // Padding interno
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 16,
      ),
    ),

    // ==================== Buttons ====================
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        // Padding interno del botón
        padding: const EdgeInsets.symmetric(
          horizontal: 32,
          vertical: 16,
        ),
        // Bordes redondeados
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        // Tamaño mínimo del botón
        minimumSize: const Size(120, 48),
      ),
    ),

    // ==================== Cards ====================
    cardTheme: CardThemeData(
      elevation: 2, // Sombra sutil
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      margin: const EdgeInsets.all(8),
    ),

    // ==================== Dividers ====================
    dividerTheme: const DividerThemeData(
      thickness: 1,
      space: 16,
    ),
  );

  // ==================== Dark Theme ====================

  /// Tema oscuro de la aplicación
  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,

    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.blueGrey,
      brightness: Brightness.dark, // Modo oscuro
    ),

    // Mismas configuraciones que light theme
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      elevation: 0,
    ),

    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      filled: true,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 16,
      ),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(
          horizontal: 32,
          vertical: 16,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        minimumSize: const Size(120, 48),
      ),
    ),

    cardTheme: CardThemeData(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      margin: const EdgeInsets.all(8),
    ),

    dividerTheme: const DividerThemeData(
      thickness: 1,
      space: 16,
    ),
  );
}

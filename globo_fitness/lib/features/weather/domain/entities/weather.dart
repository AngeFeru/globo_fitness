import 'package:equatable/equatable.dart';

/// Weather Entity
///
/// Representa los datos del clima en Clean Architecture.
///
/// En el Domain Layer, las entidades son objetos de negocio puros:
/// - No saben de dónde vienen los datos (API, base de datos, etc.)
/// - No tienen dependencias de Flutter
/// - Solo representan conceptos del dominio
///
/// Ejemplo de uso:
/// ```dart
/// final weather = Weather(
///   cityName: 'Montevideo',
///   temperature: 25.5,
///   description: 'Clear sky',
///   humidity: 60,
///   windSpeed: 5.2,
/// );
/// print(weather.temperature); // 25.5
/// ```
class Weather extends Equatable {
  /// Nombre de la ciudad
  final String cityName;

  /// Temperatura en Celsius
  final double temperature;

  /// Descripción del clima (ej: "Clear sky", "Cloudy", etc.)
  final String description;

  /// Ícono del clima (código de OpenWeatherMap, ej: "01d")
  final String iconCode;

  /// Humedad (0-100%)
  final int humidity;

  /// Velocidad del viento (m/s)
  final double windSpeed;

  /// Timestamp cuando se obtuvo el dato
  final DateTime timestamp;

  const Weather({
    required this.cityName,
    required this.temperature,
    required this.description,
    required this.iconCode,
    required this.humidity,
    required this.windSpeed,
    required this.timestamp,
  });

  /// Lista de propiedades para comparación (Equatable)
  @override
  List<Object?> get props => [
        cityName,
        temperature,
        description,
        iconCode,
        humidity,
        windSpeed,
        timestamp,
      ];

  /// URL del ícono del clima
  ///
  /// OpenWeatherMap proporciona íconos en:
  /// https://openweathermap.org/img/wn/{icon}@2x.png
  ///
  /// Ejemplo:
  /// ```dart
  /// weather.iconUrl // 'https://openweathermap.org/img/wn/01d@2x.png'
  /// ```
  String get iconUrl => 'https://openweathermap.org/img/wn/$iconCode@2x.png';

  /// Temperatura en Fahrenheit
  ///
  /// Fórmula: F = C × 9/5 + 32
  ///
  /// Ejemplo:
  /// ```dart
  /// final weather = Weather(temperature: 25.0, ...);
  /// weather.temperatureF // 77.0
  /// ```
  double get temperatureF => (temperature * 9 / 5) + 32;

  /// Descripción capitalizada
  ///
  /// La API a veces retorna en minúsculas, esta propiedad
  /// capitaliza la primera letra de cada palabra.
  ///
  /// Ejemplo:
  /// ```dart
  /// Weather(description: 'clear sky', ...).capitalizedDescription
  /// // 'Clear Sky'
  /// ```
  String get capitalizedDescription {
    return description
        .split(' ')
        .map((word) => word.isEmpty
            ? ''
            : '${word[0].toUpperCase()}${word.substring(1)}')
        .join(' ');
  }

  /// Representación en String para debugging
  @override
  String toString() {
    return 'Weather(city: $cityName, temp: ${temperature.toStringAsFixed(1)}°C, desc: $description)';
  }

  /// Copia el objeto con algunos campos modificados
  ///
  /// Útil para crear una versión modificada del objeto inmutable
  ///
  /// Ejemplo:
  /// ```dart
  /// final newWeather = weather.copyWith(temperature: 30.0);
  /// ```
  Weather copyWith({
    String? cityName,
    double? temperature,
    String? description,
    String? iconCode,
    int? humidity,
    double? windSpeed,
    DateTime? timestamp,
  }) {
    return Weather(
      cityName: cityName ?? this.cityName,
      temperature: temperature ?? this.temperature,
      description: description ?? this.description,
      iconCode: iconCode ?? this.iconCode,
      humidity: humidity ?? this.humidity,
      windSpeed: windSpeed ?? this.windSpeed,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}

// ==================== Explicación Educativa ====================

/// ¿Por qué usar una clase en lugar de Map<String, dynamic>?
///
/// ANTES (con Map):
/// ```dart
/// final weather = {'city': 'Montevideo', 'temp': 25.5};
/// print(weather['temp']); // ¿Qué pasa si escribo mal 'temp'? ❌
/// print(weather['temperature']); // null - Error silencioso ❌
/// ```
///
/// DESPUÉS (con clase):
/// ```dart
/// final weather = Weather(cityName: 'Montevideo', temperature: 25.5, ...);
/// print(weather.temperature); // Type-safe, el IDE autocompleta ✅
/// print(weather.temp); // Error de compilación - lo detectas inmediatamente ✅
/// ```

/// ¿Por qué usar Equatable?
///
/// Sin Equatable:
/// ```dart
/// final w1 = Weather(cityName: 'Montevideo', temperature: 25.5);
/// final w2 = Weather(cityName: 'Montevideo', temperature: 25.5);
/// print(w1 == w2); // false ❌ (compara referencias, no valores)
/// ```
///
/// Con Equatable:
/// ```dart
/// final w1 = Weather(cityName: 'Montevideo', temperature: 25.5);
/// final w2 = Weather(cityName: 'Montevideo', temperature: 25.5);
/// print(w1 == w2); // true ✅ (compara valores)
/// ```
///
/// Esto es importante para:
/// - Riverpod (detecta cambios correctamente)
/// - Testing (comparaciones de objetos)
/// - Collections (Set, Map keys)

/// ¿Por qué métodos getter en lugar de funciones?
///
/// Con función:
/// ```dart
/// double getTemperatureF(double celsius) { ... }
/// final f = getTemperatureF(weather.temperature); // Separado del objeto
/// ```
///
/// Con getter:
/// ```dart
/// double get temperatureF => ...; // Dentro de la clase
/// final f = weather.temperatureF; // Parte del objeto ✅
/// ```
///
/// Ventajas:
/// - Más limpio y orientado a objetos
/// - El IDE muestra las propiedades disponibles
/// - Fácil de usar y descubrir

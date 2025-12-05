import '../../domain/entities/weather.dart';

/// Weather Model
///
/// Modelo de datos que mapea el JSON de la API a un objeto Dart.
///
/// ¿Por qué separar Model (Data Layer) de Entity (Domain Layer)?
/// - Model: Sabe cómo convertir JSON ↔ Objeto (serialización)
/// - Entity: Solo representa el concepto de negocio (puro)
///
/// Ejemplo de JSON de OpenWeatherMap:
/// ```json
/// {
///   "name": "Montevideo",
///   "main": {
///     "temp": 25.5,
///     "humidity": 60
///   },
///   "weather": [{
///     "description": "clear sky",
///     "icon": "01d"
///   }],
///   "wind": {
///     "speed": 5.2
///   },
///   "dt": 1638360000
/// }
/// ```
class WeatherModel extends Weather {
  /// Constructor privado que extiende Weather
  const WeatherModel({
    required super.cityName,
    required super.temperature,
    required super.description,
    required super.iconCode,
    required super.humidity,
    required super.windSpeed,
    required super.timestamp,
  });

  /// Crea un WeatherModel desde JSON
  ///
  /// Este método parsea el JSON de la API de OpenWeatherMap
  /// y lo convierte en un objeto WeatherModel.
  ///
  /// Parámetros:
  /// - json: Map<String, dynamic> del JSON de la API
  ///
  /// Retorna:
  /// - WeatherModel con los datos parseados
  ///
  /// Ejemplo de uso:
  /// ```dart
  /// final json = await api.getWeather('Montevideo');
  /// final model = WeatherModel.fromJson(json);
  /// print(model.temperature); // 25.5
  /// ```
  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    return WeatherModel(
      // Nombre de la ciudad viene directamente en el JSON
      cityName: json['name'] as String,

      // Temperatura viene en main.temp
      // La API retorna en Kelvin, pero con units=metric retorna Celsius
      temperature: (json['main']['temp'] as num).toDouble(),

      // Descripción viene en weather[0].description
      // weather es un array, tomamos el primer elemento
      description: json['weather'][0]['description'] as String,

      // Código del ícono viene en weather[0].icon
      iconCode: json['weather'][0]['icon'] as String,

      // Humedad viene en main.humidity
      humidity: json['main']['humidity'] as int,

      // Velocidad del viento viene en wind.speed
      windSpeed: (json['wind']['speed'] as num).toDouble(),

      // Timestamp viene en 'dt' (Unix timestamp en segundos)
      // Lo convertimos a DateTime
      timestamp: DateTime.fromMillisecondsSinceEpoch(
        (json['dt'] as int) * 1000, // Multiplicar por 1000 para ms
      ),
    );
  }

  /// Convierte el modelo a JSON
  ///
  /// Útil si queremos guardar en cache local o enviar a otra API
  ///
  /// Retorna:
  /// - Map<String, dynamic> en formato JSON
  ///
  /// Ejemplo:
  /// ```dart
  /// final model = WeatherModel(...);
  /// final json = model.toJson();
  /// // Guardar en SharedPreferences, por ejemplo
  /// ```
  Map<String, dynamic> toJson() {
    return {
      'name': cityName,
      'main': {
        'temp': temperature,
        'humidity': humidity,
      },
      'weather': [
        {
          'description': description,
          'icon': iconCode,
        }
      ],
      'wind': {
        'speed': windSpeed,
      },
      'dt': timestamp.millisecondsSinceEpoch ~/ 1000,
    };
  }

  /// Convierte el modelo a entidad de dominio
  ///
  /// Como WeatherModel extiende Weather, ya ES una Weather entity,
  /// pero este método está aquí por si en el futuro necesitamos
  /// hacer alguna transformación adicional.
  ///
  /// Retorna:
  /// - Weather entity
  Weather toEntity() {
    return Weather(
      cityName: cityName,
      temperature: temperature,
      description: description,
      iconCode: iconCode,
      humidity: humidity,
      windSpeed: windSpeed,
      timestamp: timestamp,
    );
  }

  /// Crea un WeatherModel desde una Weather entity
  ///
  /// Útil para testing o cuando queremos convertir en la dirección inversa
  ///
  /// Parámetros:
  /// - weather: Weather entity
  ///
  /// Retorna:
  /// - WeatherModel
  factory WeatherModel.fromEntity(Weather weather) {
    return WeatherModel(
      cityName: weather.cityName,
      temperature: weather.temperature,
      description: weather.description,
      iconCode: weather.iconCode,
      humidity: weather.humidity,
      windSpeed: weather.windSpeed,
      timestamp: weather.timestamp,
    );
  }
}

// ==================== Explicación Educativa ====================

/// ¿Por qué separar Model de Entity?
///
/// OPCIÓN 1 (sin separación - todo en uno):
/// ```dart
/// class Weather {
///   final String cityName;
///   final double temperature;
///
///   Weather.fromJson(Map<String, dynamic> json) : ... // ❌
///   Map<String, dynamic> toJson() => {...};              // ❌
/// }
/// ```
/// Problemas:
/// - La entidad de negocio está acoplada al formato JSON
/// - Si cambia la API, tienes que cambiar la entidad
/// - El Domain Layer depende del Data Layer (¡al revés!)
///
/// OPCIÓN 2 (con separación - Clean Architecture):
/// ```dart
/// // Domain Layer
/// class Weather {
///   final String cityName;
///   final double temperature;
///   // Solo datos de negocio, sin JSON ✅
/// }
///
/// // Data Layer
/// class WeatherModel extends Weather {
///   WeatherModel.fromJson(...);  // Conversión JSON aquí ✅
///   Map<String, dynamic> toJson();
/// }
/// ```
/// Ventajas:
/// - Domain Layer puro (no sabe de JSON, APIs, etc.)
/// - Fácil cambiar el formato de datos sin afectar la lógica
/// - Testeable (puedes crear Weather sin JSON)
/// - Sigue Clean Architecture

/// ¿Por qué usar factory constructor?
///
/// Constructor normal:
/// ```dart
/// WeatherModel(this.cityName, ...); // ❌ No puede procesar JSON
/// ```
///
/// Factory constructor:
/// ```dart
/// factory WeatherModel.fromJson(Map<String, dynamic> json) {
///   // Puede hacer lógica compleja ✅
///   // Puede retornar diferentes instancias
///   // Puede hacer validaciones
///   return WeatherModel(...);
/// }
/// ```
///
/// Los factory constructors son como funciones que retornan
/// una instancia de la clase, pero pueden hacer procesamiento primero.

/// ¿Cómo maneja la API las unidades?
///
/// OpenWeatherMap API soporta diferentes sistemas de unidades:
///
/// - Sin parámetro: Temperatura en Kelvin
///   GET /weather?q=Montevideo
///   → temp: 298.65 K
///
/// - units=metric: Temperatura en Celsius
///   GET /weather?q=Montevideo&units=metric
///   → temp: 25.5°C ✅ (usamos este)
///
/// - units=imperial: Temperatura en Fahrenheit
///   GET /weather?q=Montevideo&units=imperial
///   → temp: 77.9°F
///
/// Nosotros usamos units=metric y convertimos a Fahrenheit
/// en la entidad si es necesario (con el getter temperatureF).

/// ¿Qué pasa si falta un campo en el JSON?
///
/// Si la API retorna un JSON incompleto:
/// ```dart
/// final json = {'name': 'Montevideo'}; // Falta 'main', 'weather', etc.
/// final model = WeatherModel.fromJson(json); // ❌ Throw exception
/// ```
///
/// Esto es BUENO porque:
/// - Detectamos errores de la API inmediatamente
/// - No creamos objetos con datos inválidos
/// - El error se convierte en Failure en el repository
///
/// En producción, el Repository Implementation maneja estas excepciones
/// y las convierte en Failures que la UI puede mostrar.

/// Flujo completo de datos:
///
/// ```
/// API Response (JSON)
///   ↓
/// WeatherModel.fromJson() (parsea JSON)
///   ↓
/// WeatherModel (extiende Weather)
///   ↓
/// Repository (retorna como Weather entity)
///   ↓
/// Use Case (trabaja con Weather entity)
///   ↓
/// Provider (maneja Weather entity)
///   ↓
/// UI (muestra Weather entity)
/// ```
///
/// ¡El JSON solo existe en el Data Layer!
/// El resto de la app trabaja con objetos type-safe.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/utils/validators.dart';
import '../providers/weather_provider.dart';

/// Weather Screen
///
/// Pantalla para consultar el clima de cualquier ciudad del mundo.
///
/// Características:
/// - Buscar por nombre de ciudad
/// - Muestra temperatura, descripción, humedad, viento
/// - Soporta métrico y fahrenheit
/// - Manejo de errores (ciudad no encontrada, sin internet, etc.)
class WeatherScreen extends ConsumerStatefulWidget {
  const WeatherScreen({super.key});

  @override
  ConsumerState<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends ConsumerState<WeatherScreen> {
  // ==================== Controllers ====================

  /// Controlador para el campo de búsqueda
  final TextEditingController _cityController = TextEditingController();

  /// Key del formulario para validación
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // ==================== State ====================

  /// Usar Fahrenheit en lugar de Celsius
  bool _useFahrenheit = false;

  // ==================== Lifecycle ====================

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  // ==================== Build ====================

  @override
  Widget build(BuildContext context) {
    // Observar el estado del weather provider
    final weatherState = ref.watch(weatherProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather'),
        centerTitle: true,
        actions: [
          // Botón para limpiar/resetear
          if (weatherState is! WeatherInitial)
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () {
                ref.read(weatherProvider.notifier).reset();
                _cityController.clear();
              },
              tooltip: 'Clear',
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ==================== Header ====================
            _buildHeader(),
            const SizedBox(height: 32),

            // ==================== Search Form ====================
            _buildSearchForm(),
            const SizedBox(height: 24),

            // ==================== Temperature Unit Toggle ====================
            _buildUnitToggle(),
            const SizedBox(height: 32),

            // ==================== Result Display ====================
            _buildResult(weatherState),
          ],
        ),
      ),
    );
  }

  // ==================== Widgets ====================

  /// Header con ícono y descripción
  Widget _buildHeader() {
    return Column(
      children: [
        Icon(
          Icons.wb_sunny,
          size: 80,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: 16),
        Text(
          'Check the Weather',
          style: Theme.of(context).textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'Enter a city name to get current weather conditions',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  /// Formulario de búsqueda
  Widget _buildSearchForm() {
    return Form(
      key: _formKey,
      child: Row(
        children: [
          // Campo de texto
          Expanded(
            child: TextFormField(
              controller: _cityController,
              decoration: const InputDecoration(
                labelText: 'City Name',
                hintText: 'e.g., Montevideo, Buenos Aires',
                prefixIcon: Icon(Icons.location_city),
              ),
              validator: Validators.cityName,
              textInputAction: TextInputAction.search,
              onFieldSubmitted: (_) => _onSearchPressed(),
            ),
          ),
          const SizedBox(width: 16),

          // Botón de buscar
          ElevatedButton.icon(
            onPressed: _onSearchPressed,
            icon: const Icon(Icons.search),
            label: const Text('Search'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Toggle para cambiar entre Celsius y Fahrenheit
  Widget _buildUnitToggle() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text('Temperature Unit:'),
        const SizedBox(width: 16),
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment<bool>(
              value: false,
              label: Text('°C'),
              icon: Icon(Icons.thermostat),
            ),
            ButtonSegment<bool>(
              value: true,
              label: Text('°F'),
              icon: Icon(Icons.thermostat),
            ),
          ],
          selected: {_useFahrenheit},
          onSelectionChanged: (Set<bool> newSelection) {
            setState(() {
              _useFahrenheit = newSelection.first;
            });
          },
        ),
      ],
    );
  }

  /// Muestra el resultado según el estado
  Widget _buildResult(WeatherState state) {
    if (state is WeatherInitial) {
      return const SizedBox.shrink();
    } else if (state is WeatherLoading) {
      return const Center(
        child: Column(
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Fetching weather data...'),
          ],
        ),
      );
    } else if (state is WeatherSuccess) {
      return _buildSuccessResult(state);
    } else if (state is WeatherError) {
      return _buildErrorResult(state);
    } else {
      return const SizedBox.shrink();
    }
  }

  /// Resultado exitoso
  Widget _buildSuccessResult(WeatherSuccess state) {
    final weather = state.weather;
    final temp = _useFahrenheit ? weather.temperatureF : weather.temperature;
    final unit = _useFahrenheit ? '°F' : '°C';

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // Ciudad
            Text(
              weather.cityName,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),

            // Fecha/hora
            Text(
              weather.timestamp.toDisplayDateTime(),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
            const SizedBox(height: 24),

            // Ícono del clima
            Image.network(
              weather.iconUrl,
              width: 100,
              height: 100,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(Icons.wb_sunny, size: 100);
              },
            ),
            const SizedBox(height: 16),

            // Temperatura
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  temp.toStringAsFixed(1),
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                ),
                Text(
                  unit,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Descripción
            Text(
              weather.capitalizedDescription,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 24),

            // Detalles en grid
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 2.5,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              children: [
                _buildDetailTile(
                  icon: Icons.water_drop,
                  label: 'Humidity',
                  value: '${weather.humidity}%',
                ),
                _buildDetailTile(
                  icon: Icons.air,
                  label: 'Wind Speed',
                  value: '${weather.windSpeed.toStringAsFixed(1)} m/s',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Tile para mostrar un detalle
  Widget _buildDetailTile({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 24),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Resultado de error
  Widget _buildErrorResult(WeatherError state) {
    return Card(
      color: Colors.red.shade50,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red.shade700,
            ),
            const SizedBox(height: 16),
            Text(
              'Error',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.red.shade700,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              state.message,
              style: TextStyle(
                color: Colors.red.shade700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                ref.read(weatherProvider.notifier).reset();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== Actions ====================

  /// Maneja el evento del botón Search
  void _onSearchPressed() {
    // Validar el formulario
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Obtener el notifier y ejecutar búsqueda
    ref.read(weatherProvider.notifier).getWeather(
          _cityController.text.trim(),
        );
  }
}

// ==================== Explicación Educativa ====================

/// ¿Por qué ConsumerStatefulWidget?
///
/// Combinamos:
/// - StatefulWidget: Para manejar el TextController y el toggle
/// - Consumer: Para leer el weatherProvider
///
/// Alternativas:
/// - ConsumerWidget: Si no necesitas estado local
/// - StatefulWidget + Consumer widget: Más verboso
///
/// ConsumerStatefulWidget es lo mejor de ambos mundos.

/// Extensiones usadas del core/utils/extensions.dart:
///
/// - weather.timestamp.toDisplayDateTime()
///   → Formatea el DateTime a "DD/MM/YYYY HH:mm"
///
/// - weather.capitalizedDescription
///   → Capitaliza "clear sky" → "Clear Sky"
///
/// - temp.toStringAsFixed(1)
///   → Formatea 25.567 → "25.6"

/// Flujo de interacción:
///
/// ```
/// 1. User escribe "Montevideo"
/// 2. User presiona Search (o Enter)
/// 3. _onSearchPressed() valida el formulario
/// 4. Llama weatherProvider.notifier.getWeather('Montevideo')
/// 5. Provider cambia a WeatherLoading
/// 6. UI muestra CircularProgressIndicator
/// 7. Provider ejecuta el use case (llama API)
/// 8. API retorna datos
/// 9. Provider cambia a WeatherSuccess(weather)
/// 10. UI reconstruye automáticamente
/// 11. Muestra el card con el clima
/// ```
///
/// ¡TODO esto es reactivo gracias a Riverpod!

/// Manejo de errores user-friendly:
///
/// - "City not found" → "City not found. Please check the city name."
/// - "No internet" → "No internet connection. Please check your network."
/// - "Timeout" → "Connection timeout. Please try again."
///
/// Estos mensajes vienen del Repository que convierte
/// las Exceptions técnicas en Failures amigables.

/// ¿Por qué usar Image.network con errorBuilder?
///
/// La URL del ícono viene de OpenWeatherMap:
/// https://openweathermap.org/img/wn/01d@2x.png
///
/// Puede fallar si:
/// - No hay internet
/// - El servidor de íconos está caído
/// - El código del ícono es inválido
///
/// El errorBuilder muestra un ícono de fallback
/// en lugar de romper la UI.

/// ¿Por qué usar GridView para los detalles?
///
/// Podríamos usar Row, pero GridView:
/// - Se adapta mejor a diferentes tamaños de pantalla
/// - Más fácil agregar más detalles después
/// - Más limpio visualmente
///
/// Si agregamos más detalles (feels like, pressure, etc.),
/// solo agregamos más items al children.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/validators.dart';
import '../../domain/entities/bmi_result.dart';
import '../providers/bmi_provider.dart';

/// BMI Calculator Screen
///
/// Pantalla para calcular el Índice de Masa Corporal (BMI).
///
/// Características:
/// - Soporta sistema métrico (kg/m) e imperial (lb/in)
/// - Validación de inputs
/// - Muestra resultado con categoría y mensaje
/// - UI moderna con Material 3
///
/// Flujo:
/// 1. Usuario ingresa altura y peso
/// 2. Usuario selecciona sistema de medida
/// 3. Usuario presiona "Calculate BMI"
/// 4. Provider ejecuta use case
/// 5. Screen muestra el resultado
class BmiScreen extends ConsumerStatefulWidget {
  const BmiScreen({super.key});

  @override
  ConsumerState<BmiScreen> createState() => _BmiScreenState();
}

class _BmiScreenState extends ConsumerState<BmiScreen> {
  // ==================== Controllers ====================

  /// Controlador para el campo de altura
  final TextEditingController _heightController = TextEditingController();

  /// Controlador para el campo de peso
  final TextEditingController _weightController = TextEditingController();

  /// Key del formulario para validación
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // ==================== State ====================

  /// Sistema de medida: true = métrico, false = imperial
  bool _isMetric = true;

  // ==================== Lifecycle ====================

  @override
  void dispose() {
    // Limpiar controladores cuando el widget se destruye
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  // ==================== Build ====================

  @override
  Widget build(BuildContext context) {
    // Observar el estado del BMI provider
    final bmiState = ref.watch(bmiProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('BMI Calculator'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ==================== Header ====================
              _buildHeader(),
              const SizedBox(height: 32),

              // ==================== System Toggle ====================
              _buildSystemToggle(),
              const SizedBox(height: 32),

              // ==================== Height Input ====================
              _buildHeightField(),
              const SizedBox(height: 24),

              // ==================== Weight Input ====================
              _buildWeightField(),
              const SizedBox(height: 32),

              // ==================== Calculate Button ====================
              _buildCalculateButton(),
              const SizedBox(height: 32),

              // ==================== Result Display ====================
              _buildResult(bmiState),
            ],
          ),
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
          Icons.calculate,
          size: 80,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: 16),
        Text(
          'Calculate Your BMI',
          style: Theme.of(context).textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'Body Mass Index is a measure of body fat based on height and weight',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  /// Toggle para cambiar entre métrico e imperial
  Widget _buildSystemToggle() {
    return SegmentedButton<bool>(
      segments: const [
        ButtonSegment<bool>(
          value: true,
          label: Text('Metric'),
          icon: Icon(Icons.straighten),
        ),
        ButtonSegment<bool>(
          value: false,
          label: Text('Imperial'),
          icon: Icon(Icons.square_foot),
        ),
      ],
      selected: {_isMetric},
      onSelectionChanged: (Set<bool> newSelection) {
        setState(() {
          _isMetric = newSelection.first;
          // Limpiar el formulario cuando cambia el sistema
          _formKey.currentState?.reset();
          _heightController.clear();
          _weightController.clear();
          // Resetear el state del provider
          ref.read(bmiProvider.notifier).reset();
        });
      },
    );
  }

  /// Campo de texto para altura
  Widget _buildHeightField() {
    final unit = _isMetric ? 'meters' : 'inches';
    final hint = _isMetric ? 'e.g., 1.75' : 'e.g., 69';

    return TextFormField(
      controller: _heightController,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: 'Height',
        hintText: hint,
        suffixText: unit,
        prefixIcon: const Icon(Icons.height),
      ),
      validator: (value) => Validators.height(value, _isMetric),
    );
  }

  /// Campo de texto para peso
  Widget _buildWeightField() {
    final unit = _isMetric ? 'kg' : 'pounds';
    final hint = _isMetric ? 'e.g., 70' : 'e.g., 154';

    return TextFormField(
      controller: _weightController,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: 'Weight',
        hintText: hint,
        suffixText: unit,
        prefixIcon: const Icon(Icons.monitor_weight),
      ),
      validator: (value) => Validators.weight(value, _isMetric),
    );
  }

  /// Botón de calcular
  Widget _buildCalculateButton() {
    return ElevatedButton.icon(
      onPressed: _onCalculatePressed,
      icon: const Icon(Icons.calculate),
      label: const Text('Calculate BMI'),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
      ),
    );
  }

  /// Muestra el resultado según el estado
  Widget _buildResult(BmiState state) {
    if (state is BmiInitial) {
      return const SizedBox.shrink();
    } else if (state is BmiLoading) {
      return const Center(child: CircularProgressIndicator());
    } else if (state is BmiSuccess) {
      return _buildSuccessResult(state);
    } else if (state is BmiError) {
      return _buildErrorResult(state);
    } else {
      return const SizedBox.shrink();
    }
  }

  /// Resultado exitoso
  Widget _buildSuccessResult(BmiSuccess state) {
    final result = state.result;

    // Color según la categoría
    final Color categoryColor;
    switch (result.category) {
      case BmiCategory.underweight:
        categoryColor = Colors.blue;
        break;
      case BmiCategory.normal:
        categoryColor = Colors.green;
        break;
      case BmiCategory.overweight:
        categoryColor = Colors.orange;
        break;
      case BmiCategory.obese:
        categoryColor = Colors.red;
        break;
    }

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // Título
            Text(
              'Your Result',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),

            // BMI valor
            Text(
              result.bmi.toStringAsFixed(2),
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    color: categoryColor,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),

            // Categoría
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: categoryColor.withAlpha(25),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: categoryColor),
              ),
              child: Text(
                result.category.label,
                style: TextStyle(
                  color: categoryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Mensaje descriptivo
            Text(
              result.message,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 16),

            // Botón para calcular de nuevo
            TextButton.icon(
              onPressed: () {
                ref.read(bmiProvider.notifier).reset();
                _formKey.currentState?.reset();
                _heightController.clear();
                _weightController.clear();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Calculate Again'),
            ),
          ],
        ),
      ),
    );
  }

  /// Resultado de error
  Widget _buildErrorResult(BmiError state) {
    return Card(
      color: Colors.red.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(Icons.error_outline, color: Colors.red.shade700),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                state.message,
                style: TextStyle(
                  color: Colors.red.shade700,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== Actions ====================

  /// Maneja el evento del botón Calculate
  void _onCalculatePressed() {
    // Validar el formulario
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Obtener el notifier y ejecutar cálculo
    ref.read(bmiProvider.notifier).calculateBmi(
          height: _heightController.text,
          weight: _weightController.text,
          isMetric: _isMetric,
        );
  }
}

// ==================== Explicación Educativa ====================

/// ¿Por qué ConsumerStatefulWidget en lugar de StatefulWidget?
///
/// ConsumerStatefulWidget es la versión de Riverpod de StatefulWidget.
/// Nos da acceso a `ref` para leer providers.
///
/// Tipos de widgets en Riverpod:
/// - ConsumerWidget: Equivalente a StatelessWidget
/// - ConsumerStatefulWidget: Equivalente a StatefulWidget
/// - Consumer: Widget builder que da acceso a ref

/// ¿Por qué usar controllers para TextFields?
///
/// Los TextEditingController nos permiten:
/// - Leer el valor actual del campo
/// - Modificar el valor programáticamente
/// - Limpiar el campo con .clear()
/// - Escuchar cambios con addListener()
///
/// IMPORTANTE: Siempre hacer dispose() de los controllers para evitar memory leaks.

/// ¿Por qué GlobalKey<FormState>?
///
/// El FormKey nos permite:
/// - Validar todos los campos del formulario con validate()
/// - Resetear el formulario con reset()
/// - Guardar valores con save()
///
/// Es el patrón estándar de Flutter para manejar formularios.

/// ¿Por qué switch expression en lugar de if-else?
///
/// ANTES (if-else):
/// ```dart
/// if (state is BmiInitial) {
///   return SizedBox.shrink();
/// } else if (state is BmiSuccess) {
///   return _buildSuccess(state);
/// } // ... etc
/// ```
///
/// DESPUÉS (switch expression):
/// ```dart
/// return switch (state) {
///   BmiInitial() => SizedBox.shrink(),
///   BmiSuccess() => _buildSuccess(state),
///   // ...
/// };
/// ```
///
/// Ventajas:
/// - Más conciso
/// - Pattern matching exhaustivo
/// - Mejor performance

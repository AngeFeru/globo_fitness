import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routes/route_names.dart';

/// Intro Screen - Pantalla inicial
///
/// Pantalla de bienvenida que muestra las opciones principales de la app:
/// - BMI Calculator
/// - Weather
/// - Training Sessions
class IntroScreen extends StatelessWidget {
  const IntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Globo Fitness'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ==================== Logo/Icon ====================
            Icon(
              Icons.fitness_center,
              size: 120,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 24),

            // ==================== Title ====================
            Text(
              'Welcome to Globo Fitness',
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),

            // ==================== Subtitle ====================
            Text(
              'Your health and fitness companion',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.grey[600],
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 48),

            // ==================== BMI Button ====================
            _FeatureCard(
              icon: Icons.calculate,
              title: 'BMI Calculator',
              description: 'Calculate your Body Mass Index',
              color: Colors.blue,
              onTap: () => context.go(RouteNames.bmi),
            ),
            const SizedBox(height: 16),

            // ==================== Weather Button ====================
            _FeatureCard(
              icon: Icons.wb_sunny,
              title: 'Weather',
              description: 'Check the weather for your workout',
              color: Colors.orange,
              onTap: () => context.go(RouteNames.weather),
            ),
            const SizedBox(height: 16),

            // ==================== Training Button ====================
            _FeatureCard(
              icon: Icons.fitness_center,
              title: 'Training Sessions',
              description: 'Track your workout sessions',
              color: Colors.green,
              onTap: () => context.go(RouteNames.training),
            ),
          ],
        ),
      ),
    );
  }
}

/// Feature Card Widget
///
/// Card reutilizable para mostrar cada feature de la app
class _FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color color;
  final VoidCallback onTap;

  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              // Icon
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withAlpha(25),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  size: 32,
                  color: color,
                ),
              ),
              const SizedBox(width: 16),

              // Text
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey[600],
                          ),
                    ),
                  ],
                ),
              ),

              // Arrow
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Colors.grey[400],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../model/weather_model.dart';
import '../viewmodel/weather_viewmodel.dart';
import '../widgets/weather_animations.dart';

/// Main Weather View - Single screen weather app with rich UI
class WeatherView extends StatefulWidget {
  const WeatherView({super.key});

  @override
  State<WeatherView> createState() => _WeatherViewState();
}

class _WeatherViewState extends State<WeatherView>
    with SingleTickerProviderStateMixin {
  late AnimationController _sunController;
  final TextEditingController _cityController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Animation controller for rotating sun
    _sunController = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _sunController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<WeatherViewModel>(
        builder: (context, viewModel, child) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 800),
            decoration: BoxDecoration(
              gradient: _getBackgroundGradient(viewModel),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Weather animations layer (behind content)
                WeatherAnimationLayer(weather: viewModel.weather),
                // Main content
                SafeArea(
                  child: Column(
                    children: [
                      _buildAppBar(context, viewModel),
                      Expanded(
                        child: _buildContent(viewModel),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Get dynamic background gradient based on weather condition
  LinearGradient _getBackgroundGradient(WeatherViewModel viewModel) {
    if (viewModel.weather == null) {
      return const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFE3F2FD), Color(0xFFF5F5F5)],
      );
    }

    final weather = viewModel.weather!;
    
    // Night mode gradients
    if (weather.isNight) {
      if (weather.isRainy) {
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1A237E), Color(0xFF283593), Color(0xFF3949AB)],
        );
      } else if (weather.isCloudy) {
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF263238), Color(0xFF37474F), Color(0xFF455A64)],
        );
      } else {
        // Clear night
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0D1B2A), Color(0xFF1B263B), Color(0xFF415A77)],
        );
      }
    }
    
    // Day mode gradients
    if (weather.isRainy) {
      return const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF546E7A), Color(0xFF90A4AE), Color(0xFFCFD8DC)],
      );
    } else if (weather.isCloudy) {
      return const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFB0BEC5), Color(0xFFE0E0E0), Color(0xFFF5F5F5)],
      );
    } else if (weather.isSnowy) {
      return const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFCFD8DC), Color(0xFFECEFF1), Color(0xFFF5F5F5)],
      );
    } else {
      // Sunny / Clear
      return const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFBBDEFB), Color(0xFFE3F2FD), Color(0xFFF5F5F5)],
      );
    }
  }

  /// Custom App Bar with city selector
  Widget _buildAppBar(BuildContext context, WeatherViewModel viewModel) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Menu icon
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.grid_view_rounded, color: Colors.black54),
          ),
          // City chip - tap to change city
          GestureDetector(
            onTap: () => _showCityDialog(context, viewModel),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.location_on, color: Colors.blue, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    viewModel.displayCity,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Settings icon
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.settings_outlined, color: Colors.black54),
          ),
        ],
      ),
    );
  }

  /// Main content area
  Widget _buildContent(WeatherViewModel viewModel) {
    if (viewModel.isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.blue),
            SizedBox(height: 16),
            Text('Cargando clima...', style: TextStyle(color: Colors.black54)),
          ],
        ),
      );
    }

    if (viewModel.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              viewModel.error!,
              style: const TextStyle(color: Colors.black54, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: viewModel.refresh,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final weather = viewModel.weather!;
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            const SizedBox(height: 40),
            // Animated Weather Icon
            _buildWeatherIcon(weather),
            const SizedBox(height: 32),
            // Temperature
            _buildTemperature(weather),
            const SizedBox(height: 8),
            // Description
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              child: Text(
                weather.descriptionEs,
                key: ValueKey(weather.description),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w400,
                  color: Colors.black87,
                ),
              ),
            ),
            const SizedBox(height: 8),
            // Min/Max temperature
            Text(
              'Máx: ${weather.tempMax.round()}°  •  Mín: ${weather.tempMin.round()}°',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 60),
            // Info cards
            _buildInfoCards(weather),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  /// Animated weather icon (rotating sun with rays)
  Widget _buildWeatherIcon(WeatherModel weather) {
    if (weather.isSunny) {
      return AnimatedBuilder(
        animation: _sunController,
        builder: (context, child) {
          return Transform.rotate(
            angle: _sunController.value * 2 * math.pi,
            child: _buildSunIcon(),
          );
        },
      );
    } else if (weather.isRainy) {
      return _buildRainIcon();
    } else if (weather.isCloudy) {
      return _buildCloudIcon();
    } else {
      return _buildSunIcon();
    }
  }

  /// Sun icon with rays
  Widget _buildSunIcon() {
    return SizedBox(
      width: 160,
      height: 160,
      child: CustomPaint(
        painter: SunPainter(),
      ),
    );
  }

  /// Cloud icon
  Widget _buildCloudIcon() {
    return ShaderMask(
      shaderCallback: (bounds) => const LinearGradient(
        colors: [Color(0xFF90A4AE), Color(0xFFB0BEC5)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(bounds),
      child: const Icon(
        Icons.cloud,
        size: 140,
        color: Colors.white,
      ),
    );
  }

  /// Rain icon
  Widget _buildRainIcon() {
    return ShaderMask(
      shaderCallback: (bounds) => const LinearGradient(
        colors: [Color(0xFF5C6BC0), Color(0xFF7986CB)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(bounds),
      child: const Icon(
        Icons.thunderstorm,
        size: 140,
        color: Colors.white,
      ),
    );
  }

  /// Large temperature display
  Widget _buildTemperature(WeatherModel weather) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 500),
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.2),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: Text(
        '${weather.temperature.round()}°',
        key: ValueKey(weather.temperature),
        style: const TextStyle(
          fontSize: 96,
          fontWeight: FontWeight.w200,
          color: Colors.black87,
          height: 1,
        ),
      ),
    );
  }

  /// Info cards row (humidity, wind, feels like)
  Widget _buildInfoCards(WeatherModel weather) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildInfoCard(
          icon: Icons.water_drop_outlined,
          iconColor: Colors.blue,
          label: 'HUMEDAD',
          value: '${weather.humidity}%',
        ),
        _buildInfoCard(
          icon: Icons.air,
          iconColor: Colors.blue,
          label: 'VIENTO',
          value: '${weather.windSpeed.round()} km/h',
        ),
        _buildInfoCard(
          icon: Icons.thermostat_outlined,
          iconColor: Colors.blue,
          label: 'SENSACIÓN',
          value: '${weather.feelsLike.round()}°',
        ),
      ],
    );
  }

  /// Single info card with icon and value
  Widget _buildInfoCard({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 100,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(height: 12),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: Colors.grey[600],
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Show dialog to change city
  void _showCityDialog(BuildContext context, WeatherViewModel viewModel) {
    _cityController.text = '';
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Cambiar Ciudad'),
        content: TextField(
          controller: _cityController,
          decoration: InputDecoration(
            hintText: 'Ej: Ciudad de México',
            prefixIcon: const Icon(Icons.search),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onSubmitted: (value) {
            if (value.isNotEmpty) {
              viewModel.changeCity(value);
              Navigator.pop(context);
            }
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              if (_cityController.text.isNotEmpty) {
                viewModel.changeCity(_cityController.text);
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Buscar'),
          ),
        ],
      ),
    );
  }
}

/// Custom painter for animated sun with rays
class SunPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.25;

    // Sun gradient
    final sunPaint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFFFFEB3B), Color(0xFFFFC107), Color(0xFFFF9800)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    // Draw sun circle
    canvas.drawCircle(center, radius, sunPaint);

    // Ray paint
    final rayPaint = Paint()
      ..color = const Color(0xFFFFC107)
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;

    // Draw rays
    const rayCount = 8;
    const rayLength = 20.0;
    final rayStart = radius + 12;
    final rayEnd = rayStart + rayLength;

    for (int i = 0; i < rayCount; i++) {
      final angle = (i * 2 * math.pi) / rayCount;
      final startX = center.dx + rayStart * math.cos(angle);
      final startY = center.dy + rayStart * math.sin(angle);
      final endX = center.dx + rayEnd * math.cos(angle);
      final endY = center.dy + rayEnd * math.sin(angle);

      canvas.drawLine(
        Offset(startX, startY),
        Offset(endX, endY),
        rayPaint,
      );
    }

    // Draw small rays between main rays
    final smallRayPaint = Paint()
      ..color = const Color(0xFFFFCA28)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    const smallRayLength = 12.0;
    final smallRayStart = radius + 14;
    final smallRayEnd = smallRayStart + smallRayLength;

    for (int i = 0; i < rayCount; i++) {
      final angle = ((i + 0.5) * 2 * math.pi) / rayCount;
      final startX = center.dx + smallRayStart * math.cos(angle);
      final startY = center.dy + smallRayStart * math.sin(angle);
      final endX = center.dx + smallRayEnd * math.cos(angle);
      final endY = center.dy + smallRayEnd * math.sin(angle);

      canvas.drawLine(
        Offset(startX, startY),
        Offset(endX, endY),
        smallRayPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

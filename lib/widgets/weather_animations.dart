import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../model/weather_model.dart';

/// ============================================================
/// WEATHER ANIMATION LAYER - Composite widget for all animations
/// ============================================================

class WeatherAnimationLayer extends StatelessWidget {
  final WeatherModel? weather;

  const WeatherAnimationLayer({super.key, this.weather});

  @override
  Widget build(BuildContext context) {
    if (weather == null) return const SizedBox.shrink();

    return Stack(
      fit: StackFit.expand,
      children: [
        // Night stars (behind everything)
        if (weather!.isNight) const StarsAnimation(),

        // Clouds (mid-layer, semi-transparent)
        if (weather!.isCloudy || weather!.isRainy) const CloudAnimation(),

        // Sun rays (for sunny days)
        if (weather!.isSunny && !weather!.isNight) const SunRaysAnimation(),

        // Rain drops (front layer)
        if (weather!.isRainy) const RainAnimation(),

        // Snow flakes
        if (weather!.isSnowy) const SnowAnimation(),

        // Mist/Fog overlay
        if (weather!.isMisty) const MistAnimation(),
      ],
    );
  }
}

/// ============================================================
/// RAIN ANIMATION - Falling rain drops
/// ============================================================

class RainAnimation extends StatefulWidget {
  const RainAnimation({super.key});

  @override
  State<RainAnimation> createState() => _RainAnimationState();
}

class _RainAnimationState extends State<RainAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<RainDrop> _drops;
  final math.Random _random = math.Random();

  @override
  void initState() {
    super.initState();
    _drops = List.generate(80, (_) => RainDrop.random(_random));
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: RainPainter(
            drops: _drops,
            progress: _controller.value,
          ),
          size: Size.infinite,
        );
      },
    );
  }
}

class RainDrop {
  double x; // 0.0 - 1.0 normalized position
  double y; // starting y position
  double speed; // fall speed multiplier
  double length; // drop length

  RainDrop({
    required this.x,
    required this.y,
    required this.speed,
    required this.length,
  });

  factory RainDrop.random(math.Random random) {
    return RainDrop(
      x: random.nextDouble(),
      y: random.nextDouble(),
      speed: 0.5 + random.nextDouble() * 0.5,
      length: 15 + random.nextDouble() * 20,
    );
  }
}

class RainPainter extends CustomPainter {
  final List<RainDrop> drops;
  final double progress;

  RainPainter({required this.drops, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.4)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    for (var drop in drops) {
      final x = drop.x * size.width;
      // Calculate y position with wrapping
      final normalizedY = (drop.y + progress * drop.speed * 2) % 1.2;
      final y = normalizedY * size.height;

      canvas.drawLine(
        Offset(x, y),
        Offset(x - 2, y + drop.length),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(RainPainter oldDelegate) => oldDelegate.progress != progress;
}

/// ============================================================
/// CLOUD ANIMATION - Floating semi-transparent clouds
/// ============================================================

class CloudAnimation extends StatefulWidget {
  const CloudAnimation({super.key});

  @override
  State<CloudAnimation> createState() => _CloudAnimationState();
}

class _CloudAnimationState extends State<CloudAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<CloudParticle> _clouds;
  final math.Random _random = math.Random();

  @override
  void initState() {
    super.initState();
    _clouds = List.generate(6, (_) => CloudParticle.random(_random));
    _controller = AnimationController(
      duration: const Duration(seconds: 60),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: CloudPainter(
            clouds: _clouds,
            progress: _controller.value,
          ),
          size: Size.infinite,
        );
      },
    );
  }
}

class CloudParticle {
  double x;
  double y;
  double size;
  double speed;
  double opacity;

  CloudParticle({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.opacity,
  });

  factory CloudParticle.random(math.Random random) {
    return CloudParticle(
      x: random.nextDouble(),
      y: 0.05 + random.nextDouble() * 0.35,
      size: 80 + random.nextDouble() * 120,
      speed: 0.3 + random.nextDouble() * 0.7,
      opacity: 0.15 + random.nextDouble() * 0.2,
    );
  }
}

class CloudPainter extends CustomPainter {
  final List<CloudParticle> clouds;
  final double progress;

  CloudPainter({required this.clouds, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    for (var cloud in clouds) {
      final x = ((cloud.x + progress * cloud.speed) % 1.3 - 0.15) * size.width;
      final y = cloud.y * size.height;

      _drawCloud(canvas, Offset(x, y), cloud.size, cloud.opacity);
    }
  }

  void _drawCloud(Canvas canvas, Offset center, double cloudSize, double opacity) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: opacity)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);

    // Draw multiple overlapping circles to form a cloud
    canvas.drawCircle(center, cloudSize * 0.5, paint);
    canvas.drawCircle(center + Offset(cloudSize * 0.4, cloudSize * 0.1), cloudSize * 0.4, paint);
    canvas.drawCircle(center + Offset(-cloudSize * 0.35, cloudSize * 0.05), cloudSize * 0.35, paint);
    canvas.drawCircle(center + Offset(cloudSize * 0.15, -cloudSize * 0.2), cloudSize * 0.3, paint);
  }

  @override
  bool shouldRepaint(CloudPainter oldDelegate) => oldDelegate.progress != progress;
}

/// ============================================================
/// SUN RAYS ANIMATION - Pulsing light rays
/// ============================================================

class SunRaysAnimation extends StatefulWidget {
  const SunRaysAnimation({super.key});

  @override
  State<SunRaysAnimation> createState() => _SunRaysAnimationState();
}

class _SunRaysAnimationState extends State<SunRaysAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: SunRaysPainter(progress: _controller.value),
          size: Size.infinite,
        );
      },
    );
  }
}

class SunRaysPainter extends CustomPainter {
  final double progress;

  SunRaysPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.85, size.height * 0.08);
    final maxRadius = size.width * 0.5;

    // Pulsing glow
    final glowRadius = maxRadius * (0.6 + 0.4 * progress);
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.yellow.withValues(alpha: 0.15 + 0.1 * progress),
          Colors.orange.withValues(alpha: 0.05),
          Colors.transparent,
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: glowRadius));

    canvas.drawCircle(center, glowRadius, paint);

    // Inner bright core
    final corePaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: 0.3),
          Colors.yellow.withValues(alpha: 0.1),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: maxRadius * 0.3));

    canvas.drawCircle(center, maxRadius * 0.3, corePaint);
  }

  @override
  bool shouldRepaint(SunRaysPainter oldDelegate) => oldDelegate.progress != progress;
}

/// ============================================================
/// STARS ANIMATION - Twinkling stars for night
/// ============================================================

class StarsAnimation extends StatefulWidget {
  const StarsAnimation({super.key});

  @override
  State<StarsAnimation> createState() => _StarsAnimationState();
}

class _StarsAnimationState extends State<StarsAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<Star> _stars;
  final math.Random _random = math.Random();

  @override
  void initState() {
    super.initState();
    _stars = List.generate(60, (_) => Star.random(_random));
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: StarsPainter(
            stars: _stars,
            progress: _controller.value,
          ),
          size: Size.infinite,
        );
      },
    );
  }
}

class Star {
  double x;
  double y;
  double size;
  double twinkleOffset; // Phase offset for twinkling
  double brightness;

  Star({
    required this.x,
    required this.y,
    required this.size,
    required this.twinkleOffset,
    required this.brightness,
  });

  factory Star.random(math.Random random) {
    return Star(
      x: random.nextDouble(),
      y: random.nextDouble() * 0.6, // Stars in upper 60%
      size: 1 + random.nextDouble() * 2.5,
      twinkleOffset: random.nextDouble() * math.pi * 2,
      brightness: 0.4 + random.nextDouble() * 0.6,
    );
  }
}

class StarsPainter extends CustomPainter {
  final List<Star> stars;
  final double progress;

  StarsPainter({required this.stars, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    for (var star in stars) {
      // Calculate twinkling alpha
      final twinkle = math.sin(progress * math.pi * 2 + star.twinkleOffset);
      final alpha = star.brightness * (0.5 + 0.5 * twinkle);

      final paint = Paint()
        ..color = Colors.white.withValues(alpha: alpha)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1);

      canvas.drawCircle(
        Offset(star.x * size.width, star.y * size.height),
        star.size,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(StarsPainter oldDelegate) => oldDelegate.progress != progress;
}

/// ============================================================
/// SNOW ANIMATION - Falling snowflakes
/// ============================================================

class SnowAnimation extends StatefulWidget {
  const SnowAnimation({super.key});

  @override
  State<SnowAnimation> createState() => _SnowAnimationState();
}

class _SnowAnimationState extends State<SnowAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<Snowflake> _flakes;
  final math.Random _random = math.Random();

  @override
  void initState() {
    super.initState();
    _flakes = List.generate(50, (_) => Snowflake.random(_random));
    _controller = AnimationController(
      duration: const Duration(seconds: 10),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: SnowPainter(
            flakes: _flakes,
            progress: _controller.value,
          ),
          size: Size.infinite,
        );
      },
    );
  }
}

class Snowflake {
  double x;
  double y;
  double size;
  double speed;
  double wobble; // Horizontal drift

  Snowflake({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.wobble,
  });

  factory Snowflake.random(math.Random random) {
    return Snowflake(
      x: random.nextDouble(),
      y: random.nextDouble(),
      size: 2 + random.nextDouble() * 4,
      speed: 0.3 + random.nextDouble() * 0.7,
      wobble: random.nextDouble() * math.pi * 2,
    );
  }
}

class SnowPainter extends CustomPainter {
  final List<Snowflake> flakes;
  final double progress;

  SnowPainter({required this.flakes, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.8)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1);

    for (var flake in flakes) {
      final normalizedY = (flake.y + progress * flake.speed) % 1.1;
      final y = normalizedY * size.height;

      // Add horizontal wobble
      final wobbleX = math.sin(progress * math.pi * 4 + flake.wobble) * 20;
      final x = flake.x * size.width + wobbleX;

      canvas.drawCircle(Offset(x, y), flake.size, paint);
    }
  }

  @override
  bool shouldRepaint(SnowPainter oldDelegate) => oldDelegate.progress != progress;
}

/// ============================================================
/// MIST ANIMATION - Foggy overlay
/// ============================================================

class MistAnimation extends StatefulWidget {
  const MistAnimation({super.key});

  @override
  State<MistAnimation> createState() => _MistAnimationState();
}

class _MistAnimationState extends State<MistAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: MistPainter(progress: _controller.value),
          size: Size.infinite,
        );
      },
    );
  }
}

class MistPainter extends CustomPainter {
  final double progress;

  MistPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    // Multiple fog layers with movement
    for (int i = 0; i < 3; i++) {
      final yOffset = size.height * (0.3 + i * 0.25);
      final xOffset = (progress - 0.5) * 100 * (i + 1);

      final paint = Paint()
        ..color = Colors.white.withValues(alpha: 0.1 - i * 0.02)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40);

      final rect = Rect.fromLTWH(
        -50 + xOffset,
        yOffset - 50,
        size.width + 100,
        100,
      );

      canvas.drawOval(rect, paint);
    }
  }

  @override
  bool shouldRepaint(MistPainter oldDelegate) => oldDelegate.progress != progress;
}

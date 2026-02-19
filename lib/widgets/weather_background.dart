import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/weather_type.dart';

/// Animated background that changes with weather type and light/dark mode.
class WeatherBackground extends StatefulWidget {
  const WeatherBackground({
    super.key,
    required this.weatherType,
    required this.isDarkMode,
  });

  final WeatherType weatherType;
  final bool isDarkMode;

  @override
  State<WeatherBackground> createState() => _WeatherBackgroundState();
}

class _WeatherBackgroundState extends State<WeatherBackground>
    with TickerProviderStateMixin {
  late AnimationController _skyController;
  late AnimationController _rainController;
  late AnimationController _snowController;
  late AnimationController _birdController;
  late AnimationController _cloudController;

  @override
  void initState() {
    super.initState();
    _skyController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();

    _rainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat();

    _snowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    _birdController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();

    _cloudController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
  }

  @override
  void dispose() {
    _skyController.dispose();
    _rainController.dispose();
    _snowController.dispose();
    _birdController.dispose();
    _cloudController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 800),
      child: _buildBackground(key: ValueKey('${widget.weatherType}_${widget.isDarkMode}')),
    );
  }

  Widget _buildBackground({required Key key}) {
    switch (widget.weatherType) {
      case WeatherType.sunny:
        return _SunnyBackground(
          key: key,
          isDarkMode: widget.isDarkMode,
          skyAnimation: _skyController,
          birdAnimation: _birdController,
        );
      case WeatherType.partlyCloudy:
        return _PartlyCloudyBackground(
          key: key,
          isDarkMode: widget.isDarkMode,
          skyAnimation: _skyController,
          cloudAnimation: _cloudController,
        );
      case WeatherType.cloudy:
        return _CloudyBackground(
          key: key,
          isDarkMode: widget.isDarkMode,
          cloudAnimation: _cloudController,
        );
      case WeatherType.rainy:
        return _RainyBackground(
          key: key,
          isDarkMode: widget.isDarkMode,
          rainAnimation: _rainController,
        );
      case WeatherType.snowy:
        return _SnowyBackground(
          key: key,
          isDarkMode: widget.isDarkMode,
          snowAnimation: _snowController,
        );
      case WeatherType.stormy:
        return _StormyBackground(key: key, isDarkMode: widget.isDarkMode);
      case WeatherType.foggy:
        return _FoggyBackground(key: key, isDarkMode: widget.isDarkMode);
    }
  }
}

// ---- Sunny: bright sky, sun, birds ----
class _SunnyBackground extends StatelessWidget {
  const _SunnyBackground({
    super.key,
    required this.isDarkMode,
    required this.skyAnimation,
    required this.birdAnimation,
  });

  final bool isDarkMode;
  final Animation<double> skyAnimation;
  final Animation<double> birdAnimation;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    // Light: warm sky blue → cream/yellow at horizon. Dark: deep indigo → soft blue
    final topColor = isDarkMode
        ? const Color(0xFF1B2838)
        : const Color(0xFF87CEEB); // sky blue
    final bottomColor = isDarkMode
        ? const Color(0xFF2C3E50)
        : const Color(0xFFFFE4B5); // moccasin / warm horizon

    return Stack(
      fit: StackFit.expand,
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [topColor, bottomColor],
            ),
          ),
        ),
        // Subtle sun glow
        AnimatedBuilder(
          animation: skyAnimation,
          builder: (context, child) {
            final pulse = 0.92 + 0.08 * math.sin(skyAnimation.value * 2 * math.pi);
            return CustomPaint(
              painter: _SunPainter(
                isDarkMode: isDarkMode,
                progress: skyAnimation.value,
                sunScale: pulse,
              ),
              size: size,
            );
          },
        ),
        // Birds (only in light mode for visibility)
        if (!isDarkMode)
          AnimatedBuilder(
            animation: birdAnimation,
            builder: (context, child) {
              return CustomPaint(
                painter: _BirdsPainter(progress: birdAnimation.value),
                size: size,
              );
            },
          ),
      ],
    );
  }
}

class _SunPainter extends CustomPainter {
  _SunPainter({
    required this.isDarkMode,
    required this.progress,
    required this.sunScale,
  });

  final bool isDarkMode;
  final double progress;
  final double sunScale;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.78, size.height * 0.22);
    final sunRadius = 48.0 * sunScale;
    final glowRadius = 90.0 * sunScale;

    // Glow
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: isDarkMode
            ? [
                const Color(0xFFF4D03F).withValues(alpha: 0.5),
                const Color(0xFFF4D03F).withValues(alpha: 0.0),
              ]
            : [
                const Color(0xFFFFF8DC).withValues(alpha: 0.9),
                const Color(0xFFFFD700).withValues(alpha: 0.4),
                const Color(0xFFFFA500).withValues(alpha: 0.0),
              ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: glowRadius));
    canvas.drawCircle(center, glowRadius, glowPaint);

    // Sun disc
    final sunColor = isDarkMode ? const Color(0xFFF4D03F) : const Color(0xFFFFD700);
    canvas.drawCircle(center, sunRadius, Paint()..color = sunColor);

    // Rays (light mode only, rotating)
    if (!isDarkMode) {
      final rayPaint = Paint()
        ..color = const Color(0xFFFFE4B5).withValues(alpha: 0.6)
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke;
      for (var i = 0; i < 8; i++) {
        final angle = progress * 2 * math.pi + (i * math.pi / 4);
        final dx = math.cos(angle) * (sunRadius + 20);
        final dy = math.sin(angle) * (sunRadius + 20);
        canvas.drawLine(center, center + Offset(dx, dy), rayPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SunPainter old) =>
      old.progress != progress || old.sunScale != sunScale || old.isDarkMode != isDarkMode;
}

class _BirdsPainter extends CustomPainter {
  _BirdsPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF5D4E37).withValues(alpha: 0.7)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Bird 1
    final x1 = (progress * size.width + 50) % (size.width + 80) - 40;
    final y1 = size.height * 0.18 + 8 * math.sin(progress * 4 * math.pi);
    _drawBird(canvas, Offset(x1, y1), paint);

    // Bird 2
    final x2 = (progress * size.width * 0.7 + 120) % (size.width + 80) - 40;
    final y2 = size.height * 0.22 + 6 * math.sin(progress * 4 * math.pi + 1);
    _drawBird(canvas, Offset(x2, y2), paint);

    // Bird 3
    final x3 = (progress * size.width * 1.2 + 200) % (size.width + 80) - 40;
    final y3 = size.height * 0.15 + 10 * math.sin(progress * 4 * math.pi + 2);
    _drawBird(canvas, Offset(x3, y3), paint);
  }

  void _drawBird(Canvas canvas, Offset at, Paint paint) {
    const wingSpan = 12.0;
    canvas.drawArc(
      Rect.fromCircle(center: at, radius: wingSpan),
      -0.2 * math.pi,
      0.4 * math.pi,
      false,
      paint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: at + const Offset(wingSpan * 1.2, 0), radius: wingSpan),
      0.8 * math.pi,
      0.4 * math.pi,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _BirdsPainter old) => old.progress != progress;
}

// ---- Partly cloudy ----
class _PartlyCloudyBackground extends StatelessWidget {
  const _PartlyCloudyBackground({
    super.key,
    required this.isDarkMode,
    required this.skyAnimation,
    required this.cloudAnimation,
  });

  final bool isDarkMode;
  final Animation<double> skyAnimation;
  final Animation<double> cloudAnimation;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final topColor = isDarkMode ? const Color(0xFF2C3E50) : const Color(0xFFB8D4E8);
    final bottomColor = isDarkMode ? const Color(0xFF3D5A6C) : const Color(0xFFE8F4F8);

    return Stack(
      fit: StackFit.expand,
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [topColor, bottomColor],
            ),
          ),
        ),
        AnimatedBuilder(
          animation: cloudAnimation,
          builder: (context, child) {
            return CustomPaint(
              painter: _CloudsPainter(
                progress: cloudAnimation.value,
                isDarkMode: isDarkMode,
                cloudCount: 4,
                cloudOpacity: 0.85,
              ),
              size: size,
            );
          },
        ),
        // Small sun behind clouds
        AnimatedBuilder(
          animation: skyAnimation,
          builder: (context, child) {
            return CustomPaint(
              painter: _SunPainter(
                isDarkMode: isDarkMode,
                progress: skyAnimation.value,
                sunScale: 0.85,
              ),
              size: size,
            );
          },
        ),
      ],
    );
  }
}

// ---- Cloudy ----
class _CloudyBackground extends StatelessWidget {
  const _CloudyBackground({
    super.key,
    required this.isDarkMode,
    required this.cloudAnimation,
  });

  final bool isDarkMode;
  final Animation<double> cloudAnimation;

  @override
  Widget build(BuildContext context) {
    final topColor = isDarkMode ? const Color(0xFF4A6572) : const Color(0xFF9BA8B4);
    final bottomColor = isDarkMode ? const Color(0xFF5D7A8C) : const Color(0xFFB8C5D0);

    return Stack(
      fit: StackFit.expand,
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [topColor, bottomColor],
            ),
          ),
        ),
        AnimatedBuilder(
          animation: cloudAnimation,
          builder: (context, child) {
            return CustomPaint(
              painter: _CloudsPainter(
                progress: cloudAnimation.value,
                isDarkMode: isDarkMode,
                cloudCount: 6,
                cloudOpacity: 0.95,
              ),
              size: MediaQuery.sizeOf(context),
            );
          },
        ),
      ],
    );
  }
}

class _CloudsPainter extends CustomPainter {
  _CloudsPainter({
    required this.progress,
    required this.isDarkMode,
    required this.cloudCount,
    required this.cloudOpacity,
  });

  final double progress;
  final bool isDarkMode;
  final int cloudCount;
  final double cloudOpacity;

  @override
  void paint(Canvas canvas, Size size) {
    final cloudColor = isDarkMode
        ? const Color(0xFF7A8B99).withValues(alpha: cloudOpacity)
        : Colors.white.withValues(alpha: cloudOpacity);

    for (var i = 0; i < cloudCount; i++) {
      final t = (progress + i / cloudCount) % 1.0;
      final x = (t * (size.width + 200)) - 100;
      final y = size.height * (0.15 + (i % 3) * 0.2) + 20 * math.sin(t * 4 * math.pi);
      _drawCloud(canvas, Offset(x, y), cloudColor, 0.8 + (i % 3) * 0.2);
    }
  }

  void _drawCloud(Canvas canvas, Offset base, Color color, double scale) {
    final paint = Paint()..color = color;
    final r = 24.0 * scale;
    canvas.drawCircle(base + Offset(0, 0), r, paint);
    canvas.drawCircle(base + Offset(r * 1.2, -r * 0.3), r * 0.9, paint);
    canvas.drawCircle(base + Offset(r * 2, 0), r * 1.0, paint);
    canvas.drawCircle(base + Offset(r * 0.6, r * 0.4), r * 0.85, paint);
  }

  @override
  bool shouldRepaint(covariant _CloudsPainter old) =>
      old.progress != progress || old.isDarkMode != isDarkMode;
}

// ---- Rainy ----
class _RainyBackground extends StatelessWidget {
  const _RainyBackground({
    super.key,
    required this.isDarkMode,
    required this.rainAnimation,
  });

  final bool isDarkMode;
  final Animation<double> rainAnimation;

  @override
  Widget build(BuildContext context) {
    final topColor = isDarkMode ? const Color(0xFF3D5A6C) : const Color(0xFF6B8E9E);
    final bottomColor = isDarkMode ? const Color(0xFF5D7A8C) : const Color(0xFF8FA4B2);

    return Stack(
      fit: StackFit.expand,
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [topColor, bottomColor],
            ),
          ),
        ),
        AnimatedBuilder(
          animation: rainAnimation,
          builder: (context, child) {
            return CustomPaint(
              painter: _RainPainter(progress: rainAnimation.value, isDarkMode: isDarkMode),
              size: MediaQuery.sizeOf(context),
            );
          },
        ),
      ],
    );
  }
}

class _RainPainter extends CustomPainter {
  _RainPainter({required this.progress, required this.isDarkMode});

  final double progress;
  final bool isDarkMode;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = (isDarkMode ? Colors.white : Colors.white).withValues(alpha: 0.5)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    const count = 80;
    for (var i = 0; i < count; i++) {
      final seed = (i * 1.7).toDouble();
      final x = (seed * 47) % (size.width + 20) - 10;
      final y = (progress * size.height * 1.5 + seed * 31) % (size.height + 30) - 15;
      canvas.drawLine(
        Offset(x, y),
        Offset(x + 8, y + 24),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RainPainter old) =>
      old.progress != progress || old.isDarkMode != isDarkMode;
}

// ---- Snowy ----
class _SnowyBackground extends StatelessWidget {
  const _SnowyBackground({
    super.key,
    required this.isDarkMode,
    required this.snowAnimation,
  });

  final bool isDarkMode;
  final Animation<double> snowAnimation;

  @override
  Widget build(BuildContext context) {
    final topColor = isDarkMode ? const Color(0xFF4A5568) : const Color(0xFFD1DAE0);
    final bottomColor = isDarkMode ? const Color(0xFF718096) : const Color(0xFFE8EEF2);

    return Stack(
      fit: StackFit.expand,
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [topColor, bottomColor],
            ),
          ),
        ),
        AnimatedBuilder(
          animation: snowAnimation,
          builder: (context, child) {
            return CustomPaint(
              painter: _SnowPainter(progress: snowAnimation.value, isDarkMode: isDarkMode),
              size: MediaQuery.sizeOf(context),
            );
          },
        ),
      ],
    );
  }
}

class _SnowPainter extends CustomPainter {
  _SnowPainter({required this.progress, required this.isDarkMode});

  final double progress;
  final bool isDarkMode;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: isDarkMode ? 0.9 : 0.85);

    for (var i = 0; i < 60; i++) {
      final seed = (i * 2.3).toDouble();
      final x = (seed * 37 + progress * 100) % (size.width + 20) - 10;
      final y = (progress * size.height * 1.2 + seed * 41) % (size.height + 20) - 10;
      canvas.drawCircle(Offset(x, y), 2.5, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SnowPainter old) =>
      old.progress != progress || old.isDarkMode != isDarkMode;
}

// ---- Stormy ----
class _StormyBackground extends StatelessWidget {
  const _StormyBackground({super.key, required this.isDarkMode});

  final bool isDarkMode;

  @override
  Widget build(BuildContext context) {
    final topColor = const Color(0xFF5D6D7E);
    final bottomColor = const Color(0xFF7F8C8D);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [topColor, bottomColor],
        ),
      ),
    );
  }
}

// ---- Foggy ----
class _FoggyBackground extends StatelessWidget {
  const _FoggyBackground({super.key, required this.isDarkMode});

  final bool isDarkMode;

  @override
  Widget build(BuildContext context) {
    final base = isDarkMode ? const Color(0xFF6B7B8C) : const Color(0xFFB8C5D0);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            base,
            base.withValues(alpha: 0.95),
            base.withValues(alpha: 0.9),
          ],
          stops: const [0.0, 0.5, 1.0],
        ),
      ),
    );
  }
}

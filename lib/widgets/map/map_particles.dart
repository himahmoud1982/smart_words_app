import 'dart:math' as math;
import 'package:flutter/material.dart';

enum ParticleType { star, leaf, bubble, snowflake, ember, sparkle, rain }

class MapParticleSystem extends StatefulWidget {
  final String theme; // forest, desert, ocean, magical, volcano
  final int particleCount;
  final bool isCurrentLevelArea; // If true, behaves more like localized sparkles

  const MapParticleSystem({
    super.key,
    required this.theme,
    this.particleCount = 40,
    this.isCurrentLevelArea = false,
  });

  @override
  State<MapParticleSystem> createState() => _MapParticleSystemState();
}

class _MapParticleSystemState extends State<MapParticleSystem> with SingleTickerProviderStateMixin {
  late List<Particle> _particles;
  late AnimationController _controller;
  final math.Random _random = math.Random();

  @override
  void initState() {
    super.initState();
    _particles = List.generate(widget.particleCount, (index) => _createParticle());
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();
  }

  Particle _createParticle() {
    return Particle(
      position: Offset(_random.nextDouble(), _random.nextDouble()),
      velocity: Offset((_random.nextDouble() - 0.5) * 0.001, (_random.nextDouble() * 0.002) + 0.001), // 🐌 10x Slower
      size: _random.nextDouble() * 5 + 2,
      opacity: _random.nextDouble() * 0.6 + 0.2,
      rotation: _random.nextDouble() * math.pi * 2,
      type: _getThemeParticleType(),
      color: _getThemeColor(),
    );
  }

  ParticleType _getThemeParticleType() {
    if (widget.isCurrentLevelArea) return ParticleType.sparkle;
    switch (widget.theme.toLowerCase()) {
      case 'forest': return ParticleType.leaf;
      case 'ocean': return ParticleType.bubble;
      case 'volcano': return ParticleType.ember;
      case 'magical': return ParticleType.star;
      case 'desert': return ParticleType.ember; // Or dust
      case 'rain': return ParticleType.rain;
      default: return ParticleType.sparkle;
    }
  }

  Color _getThemeColor() {
    switch (widget.theme.toLowerCase()) {
      case 'forest': return Colors.greenAccent;
      case 'ocean': return Colors.lightBlueAccent;
      case 'volcano': return Colors.orangeAccent;
      case 'magical': return Colors.purpleAccent;
      case 'desert': return Colors.amberAccent;
      case 'rain': return Colors.white;
      default: return Colors.white;
    }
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
        _updateParticles();
        return CustomPaint(
          painter: _ParticlePainter(particles: _particles, type: _getThemeParticleType()),
          size: Size.infinite,
        );
      },
    );
  }

  void _updateParticles() {
    for (var particle in _particles) {
      particle.position += particle.velocity;
      particle.rotation += 0.002; // 🐌 Much slower rotation

      // Wrap around screen
      if (particle.position.dy > 1.0) {
        particle.position = Offset(_random.nextDouble(), -0.1);
      }
      if (particle.position.dx > 1.0) particle.position = Offset(-0.1, particle.position.dy);
      if (particle.position.dx < -0.1) particle.position = Offset(1.0, particle.position.dy);
    }
  }
}

class Particle {
  Offset position; // Normalized 0.0 to 1.0
  Offset velocity;
  double size;
  double opacity;
  double rotation;
  Color color;
  ParticleType type;

  Particle({
    required this.position,
    required this.velocity,
    required this.size,
    required this.opacity,
    required this.rotation,
    required this.color,
    required this.type,
  });
}

class _ParticlePainter extends CustomPainter {
  final List<Particle> particles;
  final ParticleType type;

  _ParticlePainter({required this.particles, required this.type});

  @override
  void paint(Canvas canvas, Size size) {
    for (var particle in particles) {
      final paint = Paint()
        ..color = particle.color.withOpacity(particle.opacity)
        ..style = PaintingStyle.fill;

      final pos = Offset(particle.position.dx * size.width, particle.position.dy * size.height);

      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(particle.rotation);

      switch (type) {
        case ParticleType.leaf:
          _drawLeaf(canvas, particle.size, paint);
          break;
        case ParticleType.bubble:
          canvas.drawCircle(Offset.zero, particle.size, paint..style = PaintingStyle.stroke..strokeWidth = 1);
          break;
        case ParticleType.star:
          _drawStar(canvas, particle.size, paint);
          break;
        case ParticleType.ember:
        case ParticleType.sparkle:
          canvas.drawCircle(Offset.zero, particle.size, paint);
          break;
        case ParticleType.snowflake:
          _drawSnowflake(canvas, particle.size, paint);
          break;
        case ParticleType.rain:
          _drawRain(canvas, particle.size, paint);
          break;
      }
      canvas.restore();
    }
  }

  void _drawRain(Canvas canvas, double size, Paint paint) {
    canvas.drawLine(Offset.zero, Offset(0, size * 4), paint..strokeWidth = 1);
  }

  void _drawLeaf(Canvas canvas, double size, Paint paint) {
    final path = Path()
      ..moveTo(0, -size)
      ..quadraticBezierTo(size, 0, 0, size)
      ..quadraticBezierTo(-size, 0, 0, -size);
    canvas.drawPath(path, paint);
  }

  void _drawStar(Canvas canvas, double size, Paint paint) {
    final path = Path();
    for (int i = 0; i < 5; i++) {
      double angle = (i * 72 - 90) * math.pi / 180;
      Offset outer = Offset(math.cos(angle) * size, math.sin(angle) * size);
      if (i == 0) path.moveTo(outer.dx, outer.dy); else path.lineTo(outer.dx, outer.dy);
      
      double innerAngle = (i * 72 - 54) * math.pi / 180;
      Offset inner = Offset(math.cos(innerAngle) * (size * 0.4), math.sin(innerAngle) * (size * 0.4));
      path.lineTo(inner.dx, inner.dy);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  void _drawSnowflake(Canvas canvas, double size, Paint paint) {
    for (int i = 0; i < 6; i++) {
      canvas.drawLine(Offset.zero, Offset(0, size), paint..strokeWidth = 1);
      canvas.rotate(math.pi / 3);
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter oldDelegate) => true;
}

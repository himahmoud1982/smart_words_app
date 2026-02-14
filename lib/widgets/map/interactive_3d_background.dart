// ═══════════════════════════════════════════════════════════════
// 🎨 INTERACTIVE 3D BACKGROUND - خلفية 3D تفاعلية
// ═══════════════════════════════════════════════════════════════

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Interactive 3D Background with parallax mountains, particles, and dynamic lighting
class Interactive3DBackground extends StatefulWidget {
  final double scrollOffset;
  final String theme;

  const Interactive3DBackground({
    super.key,
    required this.scrollOffset,
    this.theme = 'default',
  });

  @override
  State<Interactive3DBackground> createState() => _Interactive3DBackgroundState();
}

class _Interactive3DBackgroundState extends State<Interactive3DBackground>
    with TickerProviderStateMixin {
  late AnimationController _particleController;
  late AnimationController _lightController;
  final math.Random _random = math.Random(42);

  @override
  void initState() {
    super.initState();
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
    _lightController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();
  }

  @override
  void dispose() {
    _particleController.dispose();
    _lightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Base gradient background
        _buildBaseGradient(),
        
        // 3D Mountains with parallax
        _build3DMountains(),
        
        // Floating particles (fireflies)
        _buildParticleSystem(),
        
        // Dynamic lighting overlay
        _buildLightingOverlay(),
      ],
    );
  }

  /// Build the base gradient background
  Widget _buildBaseGradient() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: _getThemeColors(),
        ),
      ),
    );
  }

  /// Get theme colors based on current theme
  List<Color> _getThemeColors() {
    switch (widget.theme) {
      case 'spring':
        return [const Color(0xFF2D1B4E), const Color(0xFF1A1A2E)];
      case 'summer':
        return [const Color(0xFF1E3A5F), const Color(0xFF0F172A)];
      case 'autumn':
        return [const Color(0xFF4A1C1C), const Color(0xFF1A1A2E)];
      case 'winter':
        return [const Color(0xFF1A2A3A), const Color(0xFF0F172A)];
      default:
        return [const Color(0xFF1E1B4B), const Color(0xFF0F172A)];
    }
  }

  /// Build 3D Mountains with parallax effect
  Widget _build3DMountains() {
    return Stack(
      children: [
        // Far mountains (slow parallax)
        _buildMountainLayer(
          depth: 0.1,
          color: Colors.blue.withOpacity(0.15),
          height: 0.3,
          yOffset: 0.4,
        ),
        // Mid mountains (medium parallax)
        _buildMountainLayer(
          depth: 0.2,
          color: Colors.purple.withOpacity(0.2),
          height: 0.4,
          yOffset: 0.5,
        ),
        // Near mountains (fast parallax)
        _buildMountainLayer(
          depth: 0.3,
          color: Colors.indigo.withOpacity(0.25),
          height: 0.5,
          yOffset: 0.6,
        ),
      ],
    );
  }

  /// Build a single mountain layer with parallax
  Widget _buildMountainLayer({
    required double depth,
    required Color color,
    required double height,
    required double yOffset,
  }) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    
    return AnimatedBuilder(
      animation: _particleController,
      builder: (context, child) {
        final parallaxOffset = widget.scrollOffset * depth;
        
        return CustomPaint(
          size: Size(screenWidth, screenHeight),
          painter: MountainPainter(
            color: color,
            height: height,
            yOffset: yOffset,
            parallaxOffset: parallaxOffset,
            seed: _random.nextInt(1000),
          ),
        );
      },
    );
  }

  /// Build floating particle system (fireflies)
  Widget _buildParticleSystem() {
    return AnimatedBuilder(
      animation: _particleController,
      builder: (context, child) {
        return CustomPaint(
          size: Size.infinite,
          painter: ParticlePainter(
            animationValue: _particleController.value,
            particleCount: 50,
            theme: widget.theme,
          ),
        );
      },
    );
  }

  /// Build dynamic lighting overlay
  Widget _buildLightingOverlay() {
    return AnimatedBuilder(
      animation: _lightController,
      builder: (context, child) {
        final lightIntensity = 0.1 + (_lightController.value * 0.1);
        
        return Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.topCenter,
              radius: 1.5,
              colors: [
                Colors.white.withOpacity(lightIntensity),
                Colors.transparent,
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Custom painter for 3D mountains
class MountainPainter extends CustomPainter {
  final Color color;
  final double height;
  final double yOffset;
  final double parallaxOffset;
  final int seed;

  MountainPainter({
    required this.color,
    required this.height,
    required this.yOffset,
    required this.parallaxOffset,
    required this.seed,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    final random = math.Random(seed);

    // Start from bottom left
    path.moveTo(0, size.height);

    // Generate mountain peaks
    final peakCount = 5 + random.nextInt(3);
    final segmentWidth = size.width / peakCount;

    for (int i = 0; i <= peakCount; i++) {
      final x = (i * segmentWidth) + parallaxOffset;
      final peakHeight = size.height * height * (0.7 + random.nextDouble() * 0.3);
      final y = size.height * yOffset - peakHeight;

      if (i == 0) {
        path.lineTo(x, y);
      } else {
        // Smooth curve between peaks
        final prevX = ((i - 1) * segmentWidth) + parallaxOffset;
        final prevY = size.height * yOffset - 
                     (size.height * height * (0.7 + math.Random(seed + i - 1).nextDouble() * 0.3));
        
        final cp1X = (prevX + x) / 2;
        final cp1Y = prevY - 50;
        final cp2X = (prevX + x) / 2;
        final cp2Y = y - 50;

        path.cubicTo(cp1X, cp1Y, cp2X, cp2Y, x, y);
      }
    }

    // Close path at bottom right
    path.lineTo(size.width, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant MountainPainter oldDelegate) =>
      oldDelegate.parallaxOffset != parallaxOffset;
}

/// Custom painter for floating particles (fireflies)
class ParticlePainter extends CustomPainter {
  final double animationValue;
  final int particleCount;
  final String theme;

  ParticlePainter({
    required this.animationValue,
    required this.particleCount,
    required this.theme,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(42);

    for (int i = 0; i < particleCount; i++) {
      final progress = (animationValue + (i * 0.02)) % 1.0;
      
      // Calculate particle position
      final x = (random.nextDouble() * size.width);
      final y = (random.nextDouble() * size.height * 0.8) + (size.height * 0.1);
      
      // Floating animation
      final floatY = y + math.sin(progress * math.pi * 2 + i) * 20;
      
      // Particle color based on theme
      Color particleColor;
      switch (theme) {
        case 'spring':
          particleColor = Color.lerp(Colors.pinkAccent, Colors.greenAccent, random.nextDouble())!;
          break;
        case 'summer':
          particleColor = Color.lerp(Colors.yellowAccent, Colors.orangeAccent, random.nextDouble())!;
          break;
        case 'autumn':
          particleColor = Color.lerp(Colors.orangeAccent, Colors.redAccent, random.nextDouble())!;
          break;
        case 'winter':
          particleColor = Color.lerp(Colors.blueAccent, Colors.cyanAccent, random.nextDouble())!;
          break;
        default:
          particleColor = Color.lerp(Colors.purpleAccent, Colors.cyanAccent, random.nextDouble())!;
      }

      // Draw particle with glow
      final glowPaint = Paint()
        ..color = particleColor.withOpacity(0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8.0);
      
      final corePaint = Paint()
        ..color = particleColor.withOpacity(0.8);

      final particleSize = 2.0 + random.nextDouble() * 3.0;
      
      canvas.drawCircle(Offset(x, floatY), particleSize * 2, glowPaint);
      canvas.drawCircle(Offset(x, floatY), particleSize, corePaint);
    }
  }

  @override
  bool shouldRepaint(covariant ParticlePainter oldDelegate) =>
      oldDelegate.animationValue != animationValue;
}

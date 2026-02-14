import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:ui' as ui;

class MapPathPainter extends CustomPainter {
  final double startX;
  final double endX;
  final Color color;
  final bool isUnlocked;
  final bool isDanger;
  final bool isSecret;
  final double animationValue;

  MapPathPainter({
    required this.startX,
    required this.endX,
    required this.color,
    required this.isUnlocked,
    this.isDanger = false,
    this.isSecret = false,
    this.animationValue = 0.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final halfHeight = size.height / 2;
    final itemHeight = size.height;
    
    final startPoint = Offset(startX, halfHeight);
    final endPoint = Offset(endX, halfHeight + itemHeight);

    final path = Path();
    path.moveTo(startPoint.dx, startPoint.dy);

    // 🎯 VERTICAL BIAS SOLUTION: Multi-segment path
    // First 20% is vertical, Middle 60% is a cubic curve, Last 20% is vertical
    final vStartLineHeight = itemHeight * 0.20;
    final vEndLineHeight = itemHeight * 0.20;
    
    final p1 = Offset(startPoint.dx, startPoint.dy + vStartLineHeight);
    final p2 = Offset(endPoint.dx, endPoint.dy - vEndLineHeight);

    // Start Vertical
    path.lineTo(p1.dx, p1.dy);

    // 🎯 RADICAL FIX: Straight diagonal line instead of cubic plateau
    // This makes the path look "slanted" and never horizontal.
    path.lineTo(p2.dx, p2.dy);

    // End Vertical
    path.lineTo(endPoint.dx, endPoint.dy);

    // 1. Glow Base (For Unlocked Paths)
    if (isUnlocked) {
      final glowColor = isSecret 
        ? Colors.purpleAccent 
        : (isDanger ? Colors.redAccent : color);
      final glowPaint = Paint()
        ..color = glowColor.withOpacity(0.5) // 🔥 Much more visible
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14.0 // 🔥 Thicker glow
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8.0);
      canvas.drawPath(path, glowPaint);
    }

    // 2. Main Path Paint
    final lockedColor = Colors.white.withOpacity(0.4); // 📈 Better visibility for locked
    final mainColor = isSecret 
      ? Colors.purpleAccent 
      : (isDanger ? Colors.orangeAccent : (isUnlocked ? Colors.cyanAccent : lockedColor));
    final paint = Paint()
      ..color = isUnlocked ? mainColor.withOpacity(0.9) : lockedColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = isUnlocked ? 10.0 : 4.5 // 🔥 Ultra Heavy bold paths
      ..strokeCap = StrokeCap.round;

    if (isUnlocked) {
      if (isSecret) {
        // 🗝️ Secret Path Gradient (Purple to Pink)
        paint.shader = ui.Gradient.linear(
          startPoint,
          endPoint,
          [Colors.purple, Colors.purpleAccent, Colors.pinkAccent],
        );
      } else if (isDanger) {
        paint.shader = ui.Gradient.linear(
          startPoint,
          endPoint,
          [Colors.red, Colors.orangeAccent, Colors.yellow],
        );
      } else {
        paint.shader = ui.Gradient.linear(
          startPoint,
          endPoint,
          [Colors.blueAccent, Colors.cyanAccent, Colors.white],
        );
      }
    }

    if (!isUnlocked) {
      // Dotted Path logic
      _drawDashedPath(canvas, path, paint);
    } else {
      // Solid Path logic
      canvas.drawPath(path, paint);
      
      // ⚡ Energy Orbs, 🔥 Fire Particles, or 🗝️ Secret Particles
      if (isSecret) {
        _drawSecretParticles(canvas, path);
      } else if (isDanger) {
        _drawFireParticles(canvas, path);
      } else {
        _drawEnergyOrbs(canvas, path);
      }
    }
  }

  void _drawDashedPath(Canvas canvas, Path path, Paint paint) {
    const double dashWidth = 12.0; // 🔥 Slightly longer
    const double dashSpace = 8.0;
    
    final pathMetrics = path.computeMetrics();
    for (final metric in pathMetrics) {
      double distance = 0.0;
      while (distance < metric.length) {
        final extract = metric.extractPath(distance, distance + dashWidth);
        canvas.drawPath(extract, paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  void _drawEnergyOrbs(Canvas canvas, Path path) {
    final orbPaint = Paint()
      ..color = Colors.white.withOpacity(0.9)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5.0);

    final pathMetrics = path.computeMetrics();
    for (final metric in pathMetrics) {
      // ⚡ Increased to 4 orbs for better flow
      for (int i = 0; i < 4; i++) {
        final progress = (animationValue + (i * 0.25)) % 1.0;
        final tangent = metric.getTangentForOffset(metric.length * progress);
        
        if (tangent != null) {
          final position = tangent.position;
          
          // Pulsating scale based on animation
          final pulse = 1.0 + 0.3 * math.sin(animationValue * 2 * math.pi + i);
          
          // Glow layer
          canvas.drawCircle(
            position, 
            8.0 * pulse, 
            Paint()
              ..color = Colors.cyanAccent.withOpacity(0.4)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10.0)
          );
          
          canvas.drawCircle(position, 6.5 * pulse, orbPaint); 
          canvas.drawCircle(position, 2.5, Paint()..color = Colors.white);
        }
      }
    }
  }

  void _drawFireParticles(Canvas canvas, Path path) {
    final pathMetrics = path.computeMetrics();
    final random = math.Random(42);

    for (final metric in pathMetrics) {
      // 🔥 Increased particle count for "Hellish" look
      for (int i = 0; i < 15; i++) {
        final progress = (animationValue + (i * 0.06)) % 1.0;
        final tangent = metric.getTangentForOffset(metric.length * progress);
        
        if (tangent != null) {
          final position = tangent.position;
          final particleSize = 1.5 + random.nextDouble() * 5.0;
          
          // Floating offset for smoke/fire effect
          final double offsetX = (random.nextDouble() - 0.5) * 15;
          final double offsetY = -random.nextDouble() * 10; // Rising effect
          
          final firePaint = Paint()
            ..color = Color.lerp(
              random.nextDouble() > 0.3 ? Colors.orangeAccent : Colors.redAccent, 
              Colors.yellow, 
              random.nextDouble()
            )!.withOpacity(0.8)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5);
            
          canvas.drawCircle(
            Offset(position.dx + offsetX, position.dy + offsetY), 
            particleSize, 
            firePaint
          );
          
          // Add a tiny core for some particles
          if (random.nextDouble() > 0.7) {
            canvas.drawCircle(
              Offset(position.dx + offsetX, position.dy + offsetY), 
              1.0, 
              Paint()..color = Colors.white.withOpacity(0.5)
            );
          }
        }
      }
    }
  }

  // 🗝️ Draw Secret Path Particles (Mystical Purple Sparkles)
  void _drawSecretParticles(Canvas canvas, Path path) {
    final pathMetrics = path.computeMetrics();
    final random = math.Random(42);

    for (final metric in pathMetrics) {
      // 🗝️ Secret particles - mystical sparkles
      for (int i = 0; i < 8; i++) {
        final progress = (animationValue + (i * 0.125)) % 1.0;
        final tangent = metric.getTangentForOffset(metric.length * progress);
        
        if (tangent != null) {
          final position = tangent.position;
          final particleSize = 2.0 + random.nextDouble() * 4.0;
          
          // Floating offset for mystical effect
          final double offsetX = (random.nextDouble() - 0.5) * 20;
          final double offsetY = (random.nextDouble() - 0.5) * 20;
          
          // Purple to Pink gradient for secret particles
          final secretPaint = Paint()
            ..color = Color.lerp(
              Colors.purpleAccent,
              Colors.pinkAccent,
              random.nextDouble()
            )!.withOpacity(0.7)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0);
            
          canvas.drawCircle(
            Offset(position.dx + offsetX, position.dy + offsetY), 
            particleSize, 
            secretPaint
          );
          
          // Add a bright core for sparkle effect
          if (random.nextDouble() > 0.5) {
            canvas.drawCircle(
              Offset(position.dx + offsetX, position.dy + offsetY), 
              1.5, 
              Paint()..color = Colors.white.withOpacity(0.8)
            );
          }
          
          // Add occasional star shape
          if (random.nextDouble() > 0.8) {
            _drawStar(canvas, Offset(position.dx + offsetX, position.dy + offsetY), 3.0);
          }
        }
      }
    }
  }

  // 🗝️ Draw Star Shape for Secret Particles
  void _drawStar(Canvas canvas, Offset center, double size) {
    final path = Path();
    final points = 5;
    final innerRadius = size * 0.4;
    final outerRadius = size;
    
    for (int i = 0; i < points * 2; i++) {
      final radius = i % 2 == 0 ? outerRadius : innerRadius;
      final angle = (i * math.pi) / points - math.pi / 2;
      final x = center.dx + radius * math.cos(angle);
      final y = center.dy + radius * math.sin(angle);
      
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white.withOpacity(0.9)
        ..style = PaintingStyle.fill
    );
  }

  @override
  bool shouldRepaint(covariant MapPathPainter oldDelegate) =>
      oldDelegate.animationValue != animationValue ||
      oldDelegate.isUnlocked != isUnlocked ||
      oldDelegate.color != color ||
      oldDelegate.startX != startX ||
      oldDelegate.isDanger != isDanger ||
      oldDelegate.isSecret != isSecret ||
      oldDelegate.endX != endX;
}

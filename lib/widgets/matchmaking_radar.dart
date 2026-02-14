import 'dart:math';
import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../services/haptic_service.dart';
import 'dart:async';

class MatchmakingRadar extends StatefulWidget {
  final double size;
  final Color color;

  const MatchmakingRadar({
    super.key,
    this.size = 200,
    this.color = AppColors.primary,
  });

  @override
  State<MatchmakingRadar> createState() => _MatchmakingRadarState();
}

class _MatchmakingRadarState extends State<MatchmakingRadar>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  Timer? _hapticTimer;
  double _hapticInterval = 1000.0; // ms

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
    _startHapticHeartbeat();
  }

  void _startHapticHeartbeat() {
    _hapticTimer = Timer.periodic(Duration(milliseconds: _hapticInterval.toInt()), (timer) {
      if (!mounted) return;
      HapticService.light();
      
      // Accelerate heartbeat
      _hapticInterval = (_hapticInterval * 0.95).clamp(300.0, 1000.0);
      
      timer.cancel(); // Cancel current and start new with updated interval
      _startHapticHeartbeat();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _hapticTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return CustomPaint(
            painter: RadarPainter(
              animationValue: _controller.value,
              color: widget.color,
            ),
          );
        },
      ),
    );
  }
}

class RadarPainter extends CustomPainter {
  final double animationValue;
  final Color color;

  RadarPainter({required this.animationValue, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width / 2, size.height / 2);

    final paint = Paint()
      ..color = color.withOpacity(0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    // Draw static circles
    canvas.drawCircle(center, radius * 0.3, paint);
    canvas.drawCircle(center, radius * 0.6, paint);
    canvas.drawCircle(center, radius * 0.9, paint);

    // Draw scanning sweep
    final sweepPaint = Paint()
      ..shader = SweepGradient(
        center: Alignment.center,
        startAngle: 0.0,
        endAngle: pi * 2,
        colors: [
          color.withOpacity(0.0),
          color.withOpacity(0.5),
        ],
        stops: const [0.75, 1.0],
        transform: GradientRotation(animationValue * pi * 2),
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawCircle(center, radius, sweepPaint);

    // Draw pulsating circles
    for (int i = 0; i < 3; i++) {
      final pulseValue = (animationValue + i / 3) % 1.0;
      final pulsePaint = Paint()
        ..color = color.withOpacity(0.5 * (1.0 - pulseValue))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;
      canvas.drawCircle(center, radius * pulseValue, pulsePaint);
    }

    // Draw center point
    canvas.drawCircle(center, 4, Paint()..color = color);
  }

  @override
  bool shouldRepaint(RadarPainter oldDelegate) => true;
}

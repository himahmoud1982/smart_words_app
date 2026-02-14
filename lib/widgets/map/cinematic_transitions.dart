// ═══════════════════════════════════════════════════════════════
// 🎬 CINEMATIC TRANSITIONS - تأثيرات انتقال سينمائية
// ═══════════════════════════════════════════════════════════════

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Cinematic level transition with particle explosion and smooth animations
class CinematicLevelTransition extends StatelessWidget {
  final int fromLevel;
  final int toLevel;
  final Widget child;
  final VoidCallback? onComplete;

  const CinematicLevelTransition({
    super.key,
    required this.fromLevel,
    required this.toLevel,
    required this.child,
    this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(seconds: 2),
      transitionBuilder: (child, animation) {
        return Stack(
          children: [
            // Fade out old level
            FadeTransition(
              opacity: Tween(begin: 1.0, end: 0.0).animate(animation),
              child: ScaleTransition(
                scale: Tween(begin: 1.0, end: 0.8).animate(animation),
                child: _buildLevelNode(fromLevel),
              ),
            ),
            // Scale in new level
            ScaleTransition(
              scale: Tween(begin: 0.5, end: 1.0).animate(
                CurvedAnimation(
                  parent: animation,
                  curve: const Interval(0.3, 1.0, curve: Curves.elasticOut),
                ),
              ),
              child: FadeTransition(
                opacity: Tween(begin: 0.0, end: 1.0).animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: const Interval(0.3, 1.0),
                  ),
                ),
                child: child,
              ),
            ),
            // Particle explosion
            if (animation.value > 0.5)
              _buildParticleExplosion(animation.value),
          ],
        );
      },
      child: child,
    );
  }

  Widget _buildLevelNode(int level) {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            Colors.blueAccent,
            Colors.purpleAccent,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.blueAccent.withOpacity(0.5),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Center(
        child: Text(
          '$level',
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildParticleExplosion(double animationValue) {
    final progress = (animationValue - 0.5) * 2;
    
    return CustomPaint(
      size: Size.infinite,
      painter: ExplosionPainter(progress: progress),
    );
  }
}

/// Custom painter for particle explosion effect
class ExplosionPainter extends CustomPainter {
  final double progress;

  ExplosionPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final particleCount = 20;
    final random = math.Random(42);

    for (int i = 0; i < particleCount; i++) {
      final angle = (i / particleCount) * 2 * math.pi;
      final distance = progress * 200;
      final x = center.dx + math.cos(angle) * distance;
      final y = center.dy + math.sin(angle) * distance;
      final opacity = 1.0 - progress;
      final size = 5.0 * (1.0 - progress);

      final paint = Paint()
        ..color = Colors.amber.withOpacity(opacity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0);

      canvas.drawCircle(Offset(x, y), size, paint);
    }
  }

  @override
  bool shouldRepaint(covariant ExplosionPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Cinematic chapter transition with dramatic reveal
class CinematicChapterTransition extends StatelessWidget {
  final String chapterTitle;
  final int chapterNumber;
  final Widget child;
  final VoidCallback? onComplete;

  const CinematicChapterTransition({
    super.key,
    required this.chapterTitle,
    required this.chapterNumber,
    required this.child,
    this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 1500),
      transitionBuilder: (child, animation) {
        return Stack(
          children: [
            // Dramatic reveal effect
            _buildChapterReveal(animation),
            // Fade in content
            FadeTransition(
              opacity: Tween(begin: 0.0, end: 1.0).animate(
                CurvedAnimation(
                  parent: animation,
                  curve: const Interval(0.5, 1.0),
                ),
              ),
              child: child,
            ),
          ],
        );
      },
      child: child,
    );
  }

  Widget _buildChapterReveal(Animation<double> animation) {
    return Positioned.fill(
      child: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: animation.value * 2,
            colors: [
              Colors.purple.withOpacity(0.3 * (1.0 - animation.value)),
              Colors.transparent,
            ],
          ),
        ),
        child: Center(
          child: ScaleTransition(
            scale: Tween(begin: 0.0, end: 1.0).animate(
              CurvedAnimation(
                parent: animation,
                curve: const Interval(0.0, 0.5, curve: Curves.elasticOut),
              ),
            ),
            child: Opacity(
              opacity: 1.0 - animation.value,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'World $chapterNumber',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 4,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      chapterTitle,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Cinematic overlay for special events
class CinematicOverlay extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback? onDismiss;

  const CinematicOverlay({
    super.key,
    required this.title,
    this.subtitle,
    required this.icon,
    required this.color,
    this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withOpacity(0.8),
      child: Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 40),
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                color.withOpacity(0.2),
                color.withOpacity(0.1),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: color.withOpacity(0.5), width: 2),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.3),
                blurRadius: 30,
                spreadRadius: 10,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 80)
                  .animate()
                  .scale(duration: 500.ms, curve: Curves.elasticOut)
                  .then()
                  .shimmer(duration: 2.seconds),
              const SizedBox(height: 24),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.3, end: 0),
              if (subtitle != null) ...[
                const SizedBox(height: 12),
                Text(
                  subtitle!,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                  ),
                  textAlign: TextAlign.center,
                ).animate().fadeIn(delay: 200.ms, duration: 500.ms),
              ],
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: onDismiss ?? () => Navigator.pop(context),
                icon: const Icon(Icons.check_circle),
                label: const Text('Continue'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: color,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ).animate().fadeIn(delay: 400.ms, duration: 500.ms),
            ],
          ),
        ),
      ),
    );
  }
}

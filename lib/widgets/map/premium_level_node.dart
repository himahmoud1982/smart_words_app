import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/level_model.dart';
import '../../utils/constants.dart';

class PremiumLevelNode extends StatelessWidget {
  final GameLevel level;
  final bool isUnlocked;
  final bool isCurrent;
  final int stars;
  final Color themeColor;
  final bool isDanger;
  final VoidCallback onTap;

  const PremiumLevelNode({
    super.key,
    required this.level,
    required this.isUnlocked,
    required this.isCurrent,
    required this.stars,
    required this.themeColor,
    this.isDanger = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isBoss = level.levelNumber % 10 == 0;
    final size = isBoss ? 100.0 : 85.0;
    
    // تأكد من أن الـ bounds محدود
    return GestureDetector(
        onTap: onTap,
        child: Semantics(
          label: '${level.type == 'anagram' ? 'Anagram' : 'Word Builder'} Level ${level.levelNumber}, ${isUnlocked ? 'Unlocked' : 'Locked'}, $stars stars',
          button: true,
          enabled: isUnlocked,
          child: SizedBox(
            width: size + 40, // مساحة كافية للأيقونات والظلال
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    // 1. External Pulse (Current Level Only)
                    if (isCurrent && isUnlocked)
                      _PulseEffect(size: size + 20, color: Colors.amber),

                    // 2. Progress Ring
                    if (isUnlocked)
                      SizedBox(
                        width: size + 16,
                        height: size + 16,
                        child: CustomPaint(
                          painter: _ProgressRingPainter(
                            progress: stars / 3.0,
                            color: isCurrent ? Colors.amber : themeColor,
                            isCurrent: isCurrent,
                          ),
                        ),
                      ),

                    // 3. Main Node Body
                    Container(
                      width: size,
                      height: size,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: isUnlocked
                            ? LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: isCurrent
                                    ? [const Color(0xFFFFD700), const Color(0xFFF59E0B)]
                                    : (isDanger 
                                        ? [const Color(0xFFEF4444), const Color(0xFF991B1B)]
                                        : [themeColor.withOpacity(0.8), themeColor]),
                              )
                            : const LinearGradient(
                                colors: [Color(0xFF475569), Color(0xFF1E293B)],
                              ),
                        boxShadow: [
                          if (isUnlocked)
                            BoxShadow(
                              color: (isCurrent ? Colors.amber : (isDanger ? Colors.redAccent : themeColor)).withOpacity(0.5),
                              blurRadius: 20,
                              spreadRadius: 2,
                              offset: const Offset(0, 6),
                            ),
                          const BoxShadow(
                            color: Colors.black45,
                            offset: Offset(0, 10),
                            blurRadius: 15,
                          ),
                        ],
                        border: Border.all(
                          color: isCurrent ? Colors.white : Colors.white.withOpacity(0.3),
                          width: isCurrent ? 5 : 3,
                        ),
                      ),
                      child: ClipOval(
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Inner Glow / Gloss
                            Positioned(
                              top: -size * 0.4,
                              left: -size * 0.2,
                              child: Container(
                                width: size,
                                height: size,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withOpacity(0.15),
                                ),
                              ),
                            ),
                            
                            // Content: Level Number or Lock
                            isUnlocked
                                ? Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      // Level Type Icon (Minimalist)
                                       Icon(
                                        isDanger ? Icons.local_fire_department_rounded : (level.type == 'anagram' 
                                          ? Icons.abc_rounded 
                                          : Icons.grid_view_rounded),
                                        size: isBoss ? 20 : 16,
                                        color: isDanger ? Colors.orangeAccent : Colors.white.withOpacity(0.7),
                                      ).animate(onPlay: (c) => c.repeat(reverse: true))
                                       .moveY(begin: 0, end: -2, duration: 2.seconds)
                                       .tint(color: isDanger ? Colors.orange : null),
                                      
                                      Text(
                                        '${level.levelNumber}',
                                        style: GoogleFonts.manrope(
                                          fontSize: isBoss ? 32 : 28,
                                          height: 1.0,
                                          fontWeight: FontWeight.w900,
                                          color: Colors.white,
                                          shadows: [
                                            Shadow(
                                              color: Colors.black.withOpacity(0.3),
                                              offset: const Offset(0, 2),
                                              blurRadius: 4,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  )
                                : Container(
                                    color: Colors.black12,
                                    child: const Icon(Icons.lock_rounded, color: Colors.white38, size: 32),
                                  ),
                          ],
                        ),
                      ),
                    ).animate(onPlay: (c) => isCurrent ? c.repeat(reverse: true) : null)
                     .scale(duration: 1.seconds, begin: const Offset(1, 1), end: const Offset(1.05, 1.05), curve: Curves.easeInOut),
                  ],
                ),
                
                // 4. Stars Strip (3D Depth Effect)
                if (isUnlocked)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Transform(
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.001) // perspective
                        ..rotateX(0.1),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(3, (i) {
                          final hasStar = i < stars;
                          return Icon(
                            Icons.star_rounded,
                            size: isBoss ? 26 : 22,
                            color: hasStar ? Colors.amber : Colors.white.withOpacity(0.1),
                            shadows: [
                              if (hasStar)
                                BoxShadow(
                                  color: Colors.amber.withOpacity(0.4),
                                  blurRadius: 8,
                                  spreadRadius: 2,
                                ),
                            ],
                           ).animate(target: (hasStar && isCurrent) ? 1 : 0)
                            .scale(duration: 400.ms, curve: Curves.elasticOut)
                            .shimmer(duration: 2.seconds, color: Colors.white24);
                        }),
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ),
    );
  }
}

class _PulseEffect extends StatelessWidget {
  final double size;
  final Color color;
  const _PulseEffect({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color.withOpacity(0.5), width: 3),
      ),
    ).animate(onPlay: (c) => c.repeat())
     .scale(duration: 2.seconds, begin: const Offset(0.8, 0.8), end: const Offset(1.3, 1.3), curve: Curves.easeOut)
     .fadeOut(duration: 2.seconds);
  }
}

class _ProgressRingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final bool isCurrent;

  _ProgressRingPainter({
    required this.progress,
    required this.color,
    required this.isCurrent,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final strokeWidth = isCurrent ? 4.0 : 3.0;

    final paint = Paint()
      ..color = color.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    // Draw Background circle
    canvas.drawCircle(center, radius, paint);

    // Draw Progress Arc
    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..maskFilter = MaskFilter.blur(BlurStyle.solid, isCurrent ? 4 : 0);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ProgressRingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/language_provider.dart';
import '../../widgets/modern_widgets.dart';

class DailyPortal extends StatelessWidget {
  final bool hasCompleted;
  final int streakDays;
  final VoidCallback onTap;

  const DailyPortal({
    super.key,
    required this.hasCompleted,
    required this.streakDays,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final lang = context.read<LanguageProvider>();
    final isRTL = lang.isRTL;

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // 1. Outer Glow Aura
          _PortalGlow(hasCompleted: hasCompleted),

          // 2. Main Portal Body
          Container(
            width: 85, // 📏 Bigger
            height: 85,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: SweepGradient(
                colors: hasCompleted
                    ? [Colors.blueGrey, Colors.indigo.shade900, Colors.blueGrey]
                    : [Colors.amber, Colors.orangeAccent, Colors.redAccent, Colors.amber], // 🔥 More vibrant
              ),
              boxShadow: [
                BoxShadow(
                  color: (hasCompleted ? Colors.blueGrey : Colors.orangeAccent).withOpacity(0.8),
                  blurRadius: 25,
                  spreadRadius: 5,
                ),
                if (!hasCompleted)
                  const BoxShadow(
                    color: Colors.white24,
                    blurRadius: 10,
                    spreadRadius: -2,
                  ),
              ],
              border: Border.all(color: Colors.white.withOpacity(0.8), width: 3),
            ),
            child: Icon(
              hasCompleted ? Icons.check_circle_rounded : Icons.door_front_door_rounded, // 🚪 Clear PORTAL icon as requested
              color: Colors.white,
              size: 48, // 📏 Visible and clear
            ),
          ).animate(onPlay: (c) => c.repeat())
           .shimmer(duration: 2.seconds, color: Colors.white38)
           .rotate(duration: 8.seconds, begin: 0, end: 1),

          // 3. Floating Label
          Positioned(
            top: -35,
            child: GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              borderRadius: BorderRadius.circular(15),
              color: Colors.black,
              opacity: 0.6,
              borderColor: Colors.transparent, // 🔴 Removed border to avoid horizontal line artifacts
              child: Row(
                children: [
                  Text(
                    hasCompleted ? (isRTL ? 'مكتمل' : 'DONE') : (isRTL ? 'بوابة' : 'PORTAL'),
                    style: GoogleFonts.manrope(
                      color: hasCompleted ? Colors.grey : Colors.amberAccent,
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(width: 4),
                  if (streakDays > 0)
                    Text(
                      '🔥 $streakDays',
                      style: GoogleFonts.manrope(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
            ),
          ).animate(onPlay: (c) => c.repeat(reverse: true))
           .moveY(begin: 0, end: -5, duration: 1200.ms, curve: Curves.easeInOutSine),
        ],
      ),
    );
  }
}

class _PortalGlow extends StatelessWidget {
  final bool hasCompleted;
  const _PortalGlow({required this.hasCompleted});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: (hasCompleted ? Colors.blueGrey : Colors.amber).withOpacity(0.3),
          width: 2,
        ),
      ),
    ).animate(onPlay: (c) => c.repeat())
     .scale(duration: 2.seconds, begin: const Offset(0.8, 0.8), end: const Offset(1.2, 1.2))
     .fadeOut(duration: 2.seconds);
  }
}

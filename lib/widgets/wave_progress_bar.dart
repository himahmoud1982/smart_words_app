import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/game_provider.dart';
import '../providers/language_provider.dart';

class WaveProgressBar extends StatelessWidget {
  const WaveProgressBar({super.key});

  @override
  Widget build(BuildContext context) {
    final gameProvider = context.watch<GameProvider>();
    final lang = context.watch<LanguageProvider>();
    final total = gameProvider.totalWaves;
    final current = gameProvider.currentWaveIndex;

    if (total <= 1) return const SizedBox.shrink();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 🔢 Questions Counter
        Text(
          lang.isRTL 
              ? 'السؤال ${current + 1} من $total' 
              : 'Question ${current + 1} of $total',
          style: GoogleFonts.cairo(
            color: Colors.white70,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        
        // 🫧 Bubbles Row
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(total, (index) {
            final isActive = index == current;
            final isCompleted = index < current;

            return _buildIndicator(index, isActive, isCompleted);
          }),
        ),
      ],
    );
  }

  Widget _buildIndicator(int index, bool isActive, bool isCompleted) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      child: isCompleted
          ? const Icon(Icons.check_circle, color: Colors.green, size: 20)
              .animate()
              .scale(duration: 400.ms, curve: Curves.elasticOut)
          : isActive
              ? const Icon(Icons.circle, color: Colors.amber, size: 20)
                  .animate(onPlay: (controller) => controller.repeat(reverse: true))
                  .scale(begin: const Offset(1, 1), end: const Offset(1.2, 1.2), duration: 800.ms)
                  .shimmer(color: Colors.white)
              : Icon(
                  Icons.circle_outlined, 
                  color: Colors.white.withOpacity(0.3), 
                  size: 18
                ),
    );
  }
}

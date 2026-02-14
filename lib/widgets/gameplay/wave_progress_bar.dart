import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class WaveProgressBar extends StatelessWidget {
  final int currentWave;
  final int totalWaves;
  final Color activeColor;

  const WaveProgressBar({
    super.key,
    required this.currentWave,
    required this.totalWaves,
    this.activeColor = Colors.amber,
  });

  @override
  Widget build(BuildContext context) {
    if (totalWaves <= 1) return const SizedBox.shrink();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(totalWaves, (index) {
        final isCompleted = index < (currentWave - 1);
        final isCurrent = index == (currentWave - 1);
        
        return Container(
          width: isCurrent ? 35 : 25,
          height: 6,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(3),
            color: isCompleted
                ? activeColor
                : isCurrent
                    ? activeColor.withOpacity(0.4)
                    : Colors.white.withOpacity(0.1),
            boxShadow: [
              if (isCurrent || isCompleted)
                BoxShadow(
                  color: activeColor.withOpacity(0.3),
                  blurRadius: 4,
                  spreadRadius: 1,
                ),
            ],
          ),
          child: isCurrent
              ? Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(3),
                    gradient: LinearGradient(
                      colors: [
                        activeColor.withOpacity(0),
                        Colors.white.withOpacity(0.5),
                        activeColor.withOpacity(0),
                      ],
                    ),
                  ),
                ).animate(onPlay: (c) => c.repeat())
                 .shimmer(duration: 1500.ms, curve: Curves.easeInOut)
              : null,
        ).animate(target: isCurrent ? 1 : 0)
         .scaleX(begin: 1.0, end: 1.2, duration: 400.ms);
      }),
    );
  }
}

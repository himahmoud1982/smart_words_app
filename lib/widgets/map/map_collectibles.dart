import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../widgets/modern_widgets.dart';

class MapTreasureChest extends StatelessWidget {
  final VoidCallback onTap;
  final bool isOpened;
  const MapTreasureChest({super.key, required this.onTap, this.isOpened = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Icon(
            isOpened ? Icons.lock_open_rounded : Icons.card_giftcard_rounded,
            size: 40,
            color: isOpened ? Colors.grey : Colors.amber,
          ).animate(onPlay: (c) => !isOpened ? c.repeat(reverse: true) : null, target: !isOpened ? 1 : 0)
           .scale(duration: 800.ms, begin: const Offset(1, 1), end: const Offset(1.2, 1.2))
           .shimmer(),
          if (!isOpened)
            Text(
              'GIFT!',
              style: GoogleFonts.manrope(color: Colors.amberAccent, fontSize: 10, fontWeight: FontWeight.bold),
            ).animate(onPlay: (c) => c.repeat()).fadeOut(duration: 1.seconds),
        ],
      ),
    );
  }
}

class MapNPC extends StatelessWidget {
  final String dialogue;
  final String name;
  const MapNPC({super.key, required this.name, required this.dialogue});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Speech Bubble
        GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          borderRadius: BorderRadius.circular(10),
          color: Colors.white,
          opacity: 0.8,
          child: Text(
            dialogue,
            style: GoogleFonts.cairo(fontSize: 10, color: Colors.black87),
          ),
        ).animate().scale(duration: 400.ms, curve: Curves.elasticOut),
        
        const SizedBox(height: 4),
        
        // Character Icon
        Container(
          padding: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
            color: Colors.blueAccent,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 5)],
          ),
          child: const Icon(Icons.face_retouching_natural_rounded, color: Colors.white, size: 24),
        ).animate(onPlay: (c) => c.repeat(reverse: true)).moveY(begin: 0, end: -5, duration: 1.seconds),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class MapCinematics {
  static Future<void> playLevelStartAnimation({
    required BuildContext context,
    required Offset nodePosition,
    required VoidCallback onComplete,
  }) async {
    // Show a rapid zoom-in flash overlay or similar cinematic effect
    final overlay = OverlayEntry(
      builder: (context) => IgnorePointer(
        child: Container(
          color: Colors.white.withOpacity(0),
        ).animate().fadeOut(duration: 400.ms, begin: 0.8),
      ),
    );

    Overlay.of(context).insert(overlay);
    
    // Artificial delay for the visual "zoom" feeling
    await Future.delayed(300.ms);
    
    overlay.remove();
    onComplete();
  }
}

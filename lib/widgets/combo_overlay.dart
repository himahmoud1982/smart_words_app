import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/game_provider.dart';
import '../utils/constants.dart';

class ComboOverlay extends StatelessWidget {
  final Widget child;

  const ComboOverlay({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Consumer<GameProvider>(
      builder: (context, game, _) {
        final comboCount = game.comboCount;
        final isComboActive = game.isComboActive;
        final message = game.comboMessage;

        return Stack(
          children: [
            // Base layer with optional shake
            child
                .animate(
                  target: (isComboActive && comboCount > 2) ? 1 : 0,
                  onComplete: (controller) {
                    if (isComboActive && comboCount > 2) {
                      controller.repeat(reverse: true);
                    }
                  },
                )
                .shake(
                  duration: 400.ms,
                  hz: 3,
                  curve: Curves.easeInOut,
                ),

            // Combo Text Overlay
            if (isComboActive && message.isNotEmpty)
              Center(
                child: IgnorePointer(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "${game.scoreMultiplier}x COMBO!",
                        style: GoogleFonts.cairo(
                          fontSize: 48,
                          fontWeight: FontWeight.w900,
                          color: Colors.amber,
                          shadows: [
                            const Shadow(
                              blurRadius: 10,
                              color: Colors.black26,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                      )
                          .animate(key: ValueKey('combo_text_$comboCount'))
                          .scale(
                            begin: const Offset(0.5, 0.5),
                            end: const Offset(1.2, 1.2),
                            duration: 300.ms,
                            curve: Curves.elasticOut,
                          )
                          .then()
                          .fadeOut(delay: 800.ms, duration: 400.ms),
                      
                      Text(
                        message,
                        style: GoogleFonts.cairo(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          fontStyle: FontStyle.italic,
                          shadows: [
                            const Shadow(
                              blurRadius: 8,
                              color: Colors.black26,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                      )
                          .animate(key: ValueKey('combo_msg_$comboCount'))
                          .slideY(begin: 1.0, end: 0, duration: 400.ms, curve: Curves.easeOutBack)
                          .fadeIn()
                          .then()
                          .fadeOut(delay: 600.ms, duration: 400.ms),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

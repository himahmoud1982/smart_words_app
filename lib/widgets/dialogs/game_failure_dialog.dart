import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/language_provider.dart';
import '../../providers/game_provider.dart';
import '../../utils/constants.dart';
import '../modern_widgets.dart';
import 'package:provider/provider.dart';

class GameFailureDialog extends StatelessWidget {
  final VoidCallback onRetry;
  final VoidCallback onHome;
  final VoidCallback onMap;
  final bool isDangerPath;

  const GameFailureDialog({
    super.key,
    required this.onRetry,
    required this.onHome,
    required this.onMap,
    this.isDangerPath = false,
  });

  @override
  Widget build(BuildContext context) {
    final lp = Provider.of<LanguageProvider>(context);
    
    return Dialog(
      backgroundColor: Colors.transparent,
      child: GlassCard(
        padding: const EdgeInsets.all(AppSizes.paddingL),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ❌ ICON
            Icon(
              Icons.sentiment_very_dissatisfied_rounded,
              size: 80,
              color: Colors.redAccent,
            ).animate().shake(duration: 500.ms),

            const SizedBox(height: AppSizes.paddingM),

            // 📢 TITLE
            Text(
              lp.isRTL ? 'حاول مرة أخرى!' : 'Try Again!',
              style: GoogleFonts.cairo(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: AppSizes.paddingS),

            // 📝 MESSAGE
            Text(
              isDangerPath 
                ? (lp.isRTL ? 'مسار الخطر صعب، أليس كذلك؟ يمكنك المحاولة مرة أخرى أو اختيار مسار أسهل.' : 'Danger path is tough! Try again or pick a safer route.')
                : (lp.isRTL ? 'انتهى الوقت أو المحاولات. لا تستسلم!' : 'Time or attempts ran out. Don\'t give up!'),
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(color: Colors.white70),
            ),

            const SizedBox(height: AppSizes.paddingL),

            // 🔄 RETRY BUTTON
            Builder(
              builder: (context) {
                final showChoice = context.select<GameProvider, bool>((p) => p.shouldShowDifficultyChoice);
                
                return JuicyButton(
                  label: showChoice
                    ? (lp.isRTL ? 'مسار أكثر أماناً' : 'Take Safer Path')
                    : (lp.isRTL ? 'إعادة المحاولة' : 'Try Again'),
                  icon: showChoice ? Icons.map_outlined : Icons.refresh_rounded,
                  color: showChoice ? Colors.orange : AppColors.primary,
                  onPressed: onRetry,
                );
              }
            ),

            const SizedBox(height: AppSizes.paddingM),

            // 🏠 MAP/HOME BUTTONS
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: onMap,
                    child: Text(
                      lp.isRTL ? 'الخريطة' : 'Map',
                      style: GoogleFonts.cairo(color: Colors.white60),
                    ),
                  ),
                ),
                Expanded(
                  child: TextButton(
                    onPressed: onHome,
                    child: Text(
                      lp.isRTL ? 'الرئيسية' : 'Home',
                      style: GoogleFonts.cairo(color: Colors.white60),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

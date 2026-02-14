import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../providers/game_provider.dart';
import '../providers/user_provider.dart';
import '../utils/constants.dart';
import '../widgets/modern_widgets.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

class SaveMeDialog extends StatefulWidget {
  final int gemCost;
  final VoidCallback onExit;

  const SaveMeDialog({
    super.key,
    required this.gemCost,
    required this.onExit,
  });

  @override
  State<SaveMeDialog> createState() => _SaveMeDialogState();
}

class _SaveMeDialogState extends State<SaveMeDialog> {
  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    final isRTL = Directionality.of(context) == TextDirection.rtl;
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final hasEnoughGems = (userProvider.currency?.diamonds ?? 0) >= widget.gemCost;

    return Dialog(
      backgroundColor: Colors.transparent,
      child: GlassCard(
        color: const Color(0xFF0F172A), // Deep Navy - ممتاز للتباين مع الأخضر والذهبي
        opacity: 0.95,
        blur: 20,
        borderColor: Colors.white.withOpacity(0.1),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.hourglass_bottom_rounded, size: 80, color: Colors.orange)
                .animate(onPlay: (c) => c.repeat())
                .shake(duration: 2.seconds),
            const SizedBox(height: 16),
            Text(
              isRTL ? 'أنقذني!' : 'Save Me!',
              style: GoogleFonts.cairo(fontSize: 32, fontWeight: FontWeight.w900, color: Colors.white),
            ),
            const SizedBox(height: 8),
            Text(
              isRTL ? 'هل تريد المتابعة وعدم خسارة التقدم؟' : 'Do you want to continue and save your progress?',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 18),
            ),
            const SizedBox(height: 32),
            JuicyButton(
              label: isRTL ? 'مشاهدة إعلان (+15 ثانية)' : 'Watch Ad (+15s)',
              icon: Icons.play_circle_fill,
              color: Colors.green,
              onPressed: _isProcessing ? null : () => _handleWatchAd(context, gameProvider),
            ),
            const SizedBox(height: 12),
            JuicyButton(
              label: isRTL ? 'ادفع ${widget.gemCost} ماسة' : 'Pay ${widget.gemCost} Gems',
              icon: Icons.diamond,
              color: hasEnoughGems ? Colors.amber : Colors.grey,
              onPressed: _isProcessing || !hasEnoughGems ? null : () => _handlePayGems(context, gameProvider),
            ),
            const SizedBox(height: 24),
            TextButton(
              onPressed: _isProcessing ? null : widget.onExit,
              child: Text(
                isRTL ? 'لا شكراً، اخرج' : 'No thanks, exit',
                style: const TextStyle(color: Colors.white54, fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleWatchAd(BuildContext context, GameProvider gameProvider) async {
    setState(() => _isProcessing = true);

    try {
      final success = await gameProvider.saveStreakWithAd(context: context);

      if (mounted) {
        setState(() => _isProcessing = false);

        if (success) {
          // Close dialog and continue playing
          Navigator.of(context).pop();
          
          // Show success message
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '✅ تم إنقاذ التقدم!',
                style: GoogleFonts.cairo(),
              ),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          // Show error message
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '❌ فشل مشاهدة الإعلان',
                style: GoogleFonts.cairo(),
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '❌ حدث خطأ: $e',
              style: GoogleFonts.cairo(),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _handlePayGems(BuildContext context, GameProvider gameProvider) async {
    setState(() => _isProcessing = true);

    try {
      final success = await gameProvider.saveStreakWithGems(
        gemCost: widget.gemCost,
        context: context,
      );

      if (mounted) {
        setState(() => _isProcessing = false);

        if (success) {
          // Close dialog and continue playing
          Navigator.of(context).pop();
          
          // Show success message
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '✅ تم إنقاذ التقدم!',
                style: GoogleFonts.cairo(),
              ),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          // Show error message
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '❌ ليس لديك ماس كافٍ',
                style: GoogleFonts.cairo(),
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '❌ حدث خطأ: $e',
              style: GoogleFonts.cairo(),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}

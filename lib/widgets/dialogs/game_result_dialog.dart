import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:vibration/vibration.dart';

import '../../providers/game_provider.dart';
import '../../providers/language_provider.dart';
import '../../services/ad_service.dart';
import '../../services/audio_service.dart';
import '../../providers/theme_provider.dart';
import '../../services/social_share_service.dart';
import '../../utils/constants.dart';
import '../modern_widgets.dart';

class GameResultDialog extends StatefulWidget {
  final bool isLevelMode;
  final VoidCallback? onNextLevel;
  final VoidCallback? onNextPuzzle;
  final VoidCallback? onHome;
  final VoidCallback? onMap;
  final VoidCallback? onRetry; // 🔄 Added for replaying
  final int? scoreOverride; // 🏆 Added for replaying levels

  const GameResultDialog({
    super.key,
    required this.isLevelMode,
    this.onNextLevel,
    this.onNextPuzzle,
    this.onHome,
    this.onMap,
    this.onRetry,
    this.scoreOverride,
  });

  @override
  State<GameResultDialog> createState() => _GameResultDialogState();
}

class _GameResultDialogState extends State<GameResultDialog> {
  @override
  void initState() {
    super.initState();
    final audioService = AudioService();
    audioService.playWin();
  }

  @override
  Widget build(BuildContext context) {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false); // Use for low graphics
    final adService = AdService();
    final stars = gameProvider.getStars();

    return Dialog(
      backgroundColor: Colors.transparent,
      child: GlassCard(
        padding: const EdgeInsets.all(AppSizes.paddingL),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 🏆 TITLE
            Text(
              languageProvider.isRTL ? 'أحسنت!' : 'Well Done!',
              style: GoogleFonts.cairo(
                fontSize: 32,
                fontWeight: FontWeight.w900,
                color: AppColors.primary,
              ),
            ).animate().scale(duration: 600.ms, curve: Curves.elasticOut)
             .shimmer(duration: 2.seconds, color: Colors.white.withOpacity(0.5)),
            
            if (stars == 3) // 🌟 Pro Status Badge
              Container(
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.amber,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  languageProvider.isRTL ? 'أداء احترافي' : 'PRO PERFORMANCE',
                  style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black),
                ),
              ).animate().fadeIn().moveY(begin: 10, end: 0).shake(),

            const SizedBox(height: AppSizes.paddingM),
            
            // 🌟 ANIMATED STARS
            Stack(
              alignment: Alignment.center,
              children: [
                if (!themeProvider.lowGraphicsMode)
                  Container(
                    width: 150,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: AppColors.coin.withOpacity(0.2), blurRadius: 40, spreadRadius: 10),
                      ],
                    ),
                  ).animate(onPlay: (c) => c.repeat(reverse: true))
                   .scale(begin: const Offset(0.8, 0.8), end: const Offset(1.2, 1.2), duration: 2.seconds),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(3, (index) {
                    final isFilled = index < stars;
                    return Icon(
                      isFilled ? Icons.star_rounded : Icons.star_outline_rounded,
                      color: isFilled ? AppColors.coin : Colors.grey.withOpacity(0.3),
                      size: index == 1 ? 80 : 60, // Middle star larger
                    ).animate(delay: (400 + index * 200).ms)
                     .scale(duration: 600.ms, curve: Curves.elasticOut)
                     .shimmer(delay: 1.seconds);
                  }),
                ),
              ],
            ),
            
            const SizedBox(height: AppSizes.paddingL),
            
            // 📊 SCORE BREAKDOWN TABLE
            Container(
              padding: const EdgeInsets.all(AppSizes.paddingM),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.5),
                borderRadius: BorderRadius.circular(AppSizes.radiusM),
                border: Border.all(color: AppColors.primary.withOpacity(0.1)),
              ),
              child: Column(
                children: [
                  _buildJuicyScoreRow(
                    languageProvider.isRTL ? 'النقاط الأساسية' : 'Base Points', 
                    gameProvider.lastBasePoints, 
                    Colors.blue,
                    languageProvider,
                  ),
                  if (gameProvider.lastSpeedBonus > 0)
                    _buildJuicyScoreRow(
                      languageProvider.isRTL ? 'مكافأة السرعة' : 'Speed Bonus', 
                      gameProvider.lastSpeedBonus, 
                      Colors.green,
                      languageProvider,
                    ),
                  if (gameProvider.lastNoHintBonus > 0)
                    _buildJuicyScoreRow(
                      languageProvider.isRTL ? 'مكافأة الذكاء' : 'Smart Bonus', 
                      gameProvider.lastNoHintBonus, 
                      Colors.purple,
                      languageProvider,
                    ),
                  if (gameProvider.lastHintPenalty > 0)
                    _buildJuicyScoreRow(
                      languageProvider.isRTL ? 'تلميحات (-)' : 'Hint Penalty', 
                      -gameProvider.lastHintPenalty, 
                      Colors.red,
                      languageProvider,
                    ),
                  const Divider(height: 16),
                  _buildJuicyScoreRow(
                    languageProvider.t('total') ?? 'Total', 
                    widget.scoreOverride ?? gameProvider.currentScore, 
                    AppColors.coin, 
                    languageProvider,
                    isTotal: true
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSizes.paddingL),

            // 📢 SHARE BUTTON
            JuicyButton(
              label: languageProvider.isRTL ? 'مشاركة النتيجة' : 'Share Score',
              icon: Icons.share_rounded,
              color: AppColors.accent,
              onPressed: () {
                SocialShareService.shareLevelSuccess(
                  context: context,
                  levelNumber: gameProvider.levelNumber ?? 0,
                  score: gameProvider.currentScore,
                  stars: stars,
                );
              },
            ),

            const SizedBox(height: AppSizes.paddingM),
            
            // 🎬 MAIN ACTIONS
            if (widget.isLevelMode) ...[
              // Saga Mode Level Success Actions
               JuicyButton(
                label: languageProvider.isRTL ? 'المستوى التالي' : 'Next Level',
                icon: Icons.navigate_next_rounded,
                onPressed: () {
                  if (widget.onNextLevel != null) {
                    widget.onNextLevel!();
                  } else {
                    Navigator.of(context).pop('next_level');
                  }
                },
              ).animate(onPlay: (c) => c.repeat(reverse: true))
               .scale(begin: const Offset(1, 1), end: const Offset(1.05, 1.05), duration: 1.seconds)
               .shimmer(duration: 2.seconds),
               
               const SizedBox(height: AppSizes.paddingS),

               // 🔄 RETRY BUTTON
               JuicyButton(
                label: languageProvider.isRTL ? 'إعادة اللعب' : 'Retry',
                icon: Icons.replay_rounded,
                color: Colors.blueGrey,
                onPressed: () {
                  if (widget.onRetry != null) {
                    widget.onRetry!();
                  } else {
                    Navigator.of(context).pop('retry');
                  }
                },
              ),
               
               const SizedBox(height: AppSizes.paddingM),
               
               // 🏠 MAP BUTTON
               TextButton(
                onPressed: () {
                   Navigator.of(context).pop();
                   if (widget.onMap != null) {
                     widget.onMap!();
                   } else if (widget.onHome != null) {
                     widget.onHome!();
                   }
                },
                child: Text(
                  languageProvider.isRTL ? 'الخريطة' : 'Map',
                  style: GoogleFonts.cairo(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ] else ...[
              // Random/Classic Mode Actions
              JuicyButton(
                label: languageProvider.t('next_puzzle'),
                icon: Icons.skip_next_rounded,
                onPressed: () async {
                  if (adService.shouldShowInterstitialAd()) {
                    await adService.showInterstitialAd();
                  }
                  if (widget.onNextPuzzle != null) {
                    widget.onNextPuzzle!();
                  } else {
                     Navigator.of(context).pop('next_puzzle');
                  }
                },
              ).animate(onPlay: (c) => c.repeat(reverse: true))
               .scale(begin: const Offset(1, 1), end: const Offset(1.05, 1.05), duration: 1.seconds),
              
              const SizedBox(height: AppSizes.paddingM),
              
              TextButton(
                onPressed: () {
                   if (widget.onHome != null) {
                     widget.onHome!();
                   } else {
                     Navigator.of(context).pop('home');
                   }
                },
                child: Text(
                  languageProvider.isRTL ? 'الرئيسية' : 'Home',
                  style: GoogleFonts.cairo(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildJuicyScoreRow(String label, int points, Color color, LanguageProvider lang, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.cairo(
              color: AppColors.textSecondary,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
              fontSize: isTotal ? 18 : 14,
            ),
          ),
          Row(
            children: [
               Text(
                '$points',
                style: GoogleFonts.cairo(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: isTotal ? 22 : 16,
                ),
              ).animate()
               .custom(
                 duration: 1.seconds,
                 builder: (context, value, child) => Text(
                   '${(value * points).toInt()}',
                   style: GoogleFonts.cairo(
                      color: color,
                      fontWeight: FontWeight.bold,
                      fontSize: isTotal ? 22 : 16,
                   )
                 ),
               ),
               const SizedBox(width: 4),
               Icon(Icons.stars_rounded, size: isTotal ? 20 : 14, color: AppColors.coin),
            ],
          ),
        ],
      ),
    );
  }
}

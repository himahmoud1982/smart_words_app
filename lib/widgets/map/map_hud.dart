import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/level_provider.dart';
import '../../models/chapter_model.dart';
import '../../widgets/modern_widgets.dart';
import '../../utils/constants.dart';
import '../../widgets/gameplay/advanced_game_widgets.dart'; // 🔄 Added this import
import 'map_enhancements.dart';
import '../game/victory_vault_dialog.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../player_avatar.dart'; // 🔄 Added this

class MapHUD extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback? onCenterMap; // 🎯 Added this
  final bool isRaining;
  final double weatherModifier;
  
  const MapHUD({
    super.key, 
    required this.onBack,
    this.onCenterMap,
    this.isRaining = false,
    this.weatherModifier = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    // 🚀 Performance Optimization: Use granular selectors
    final hearts = context.select<UserProvider, int>((p) => p.energy?.currentHearts ?? 0);
    final coins = context.select<UserProvider, int>((p) => p.currency?.coins ?? 0);
    final isRTL = context.select<LanguageProvider, bool>((p) => p.isRTL);
    
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _HUDButton(icon: Icons.home_rounded, onTap: onBack),
                const SizedBox(width: 8),
                const _PlayerAvatarSlot(), // 👤 Added Profile Picture
                const Spacer(),
                _HUDSlot(
                  icon: Icons.favorite_rounded, 
                  value: '$hearts', 
                  color: AppColors.energy
                ),
                const SizedBox(width: 8),
                _HUDSlot(
                  icon: Icons.monetization_on_rounded, 
                  value: '$coins', 
                  color: AppColors.coin
                ),
                const SizedBox(width: 8),
                const VaultButton(),
                const SizedBox(width: 8),
                if (isRaining)
                  _WeatherIndicator(modifier: weatherModifier),
                if (isRaining)
                  const SizedBox(width: 8),
                const MiniMap(),
              ],
            ),
          ),
          // 📜 Daily Quests
          DailyQuestWidget().animate().slideX(begin: 1.0, end: 0, duration: 800.ms, curve: Curves.easeOutBack),
        ],
      ),
    );
  }
}

class _HUDButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _HUDButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: GlassCard(
        padding: const EdgeInsets.all(12),
        borderRadius: BorderRadius.circular(15),
        color: Colors.black,
        opacity: 0.4,
        borderColor: Colors.white.withOpacity(0.2),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }
}

class _HUDSlot extends StatelessWidget {
  final IconData icon;
  final String value;
  final Color color;
  const _HUDSlot({required this.icon, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      borderRadius: BorderRadius.circular(15),
      color: Colors.black,
      opacity: 0.4,
      borderColor: Colors.white.withOpacity(0.2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 6),
          Text(value, style: GoogleFonts.manrope(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)),
        ],
      ),
    );
  }
}

class MiniMap extends StatelessWidget {
  const MiniMap({super.key});

  @override
  Widget build(BuildContext context) {
    // 🚀 Performance Optimization: Use granular selectors
    final totalLevels = context.select<LevelProvider, int>((p) => p.totalLevels);
    final currentLevel = context.select<UserProvider, int>((p) => p.progress?.currentLevel ?? 1);
    
    final safeTotalLevels = math.max(1, totalLevels);
    final progress = (currentLevel / safeTotalLevels).clamp(0.0, 1.0);

    return GestureDetector(
      onTap: () {
        final onCenterMap = context.findAncestorWidgetOfExactType<MapHUD>()?.onCenterMap;
        if (onCenterMap != null) onCenterMap();
      },
      child: GlassCard(
        padding: const EdgeInsets.all(6),
        borderRadius: BorderRadius.circular(15),
        color: Colors.black,
        opacity: 0.4,
        borderColor: Colors.white.withOpacity(0.2),
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 36,
              height: 36,
              child: CircularProgressIndicator(
                value: progress,
                strokeWidth: 3,
                backgroundColor: Colors.white12,
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
              ),
            ),
            Icon(Icons.map_rounded, color: Colors.white.withOpacity(0.7), size: 16),
          ],
        ),
      ),
    );
  }
}

class ChapterProgressBar extends StatelessWidget {
  const ChapterProgressBar({super.key});

  @override
  Widget build(BuildContext context) {
    // 🚀 Performance Optimization: Use granular selectors
    final currentLevel = context.select<UserProvider, int>((p) => p.progress?.currentLevel ?? 1);
    final chapter = context.select<LevelProvider, Chapter?>((p) => p.getChapterForLevel(currentLevel));
    final isRTL = context.select<LanguageProvider, bool>((p) => p.isRTL);
    
    if (chapter == null) return const SizedBox.shrink();

    final levelsInChapter = chapter.levels;
    if (levelsInChapter.isEmpty) return const SizedBox.shrink();
    
    final firstLevel = levelsInChapter.first.levelNumber;
    final lastLevel = levelsInChapter.last.levelNumber;
    final totalInChapter = math.max(1, (lastLevel - firstLevel) + 1);
    final completedInChapter = (currentLevel - firstLevel + 1).clamp(0, totalInChapter);
    final progress = completedInChapter / totalInChapter;

    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      borderRadius: BorderRadius.circular(20),
      color: Colors.black,
      opacity: 0.4,
      borderColor: Colors.white.withOpacity(0.1),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              isRTL ? '${chapter.title}' : chapter.title,
              style: GoogleFonts.cairo(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 6,
                backgroundColor: Colors.white10,
                valueColor: AlwaysStoppedAnimation<Color>(chapter.themeColor),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '$completedInChapter/$totalInChapter',
            style: GoogleFonts.manrope(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}

class VaultButton extends StatelessWidget {
  const VaultButton({super.key});

  @override
  Widget build(BuildContext context) {
    final vaultProgress = context.select<UserProvider, double>((p) => p.progress?.victoryVaultProgress ?? 0.0);
    final isReady = vaultProgress >= 0.8; // Ready at 80%

    return GestureDetector(
      onTap: () {
        showDialog(
          context: context,
          builder: (context) => VictoryVaultDialog(
            progress: vaultProgress,
            isReady: isReady,
            onOpen: () async {
              Navigator.pop(context); // Close summary dialog
              _claimVault(context);
            },
          ),
        );
      },
      child: GlassCard(
        padding: const EdgeInsets.all(8),
        borderRadius: BorderRadius.circular(15),
        color: isReady ? Colors.amber : Colors.black,
        opacity: isReady ? 0.3 : 0.4,
        borderColor: isReady ? Colors.amberAccent : Colors.white24,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 32,
              height: 32,
              child: CircularProgressIndicator(
                value: vaultProgress,
                strokeWidth: 2,
                backgroundColor: Colors.white10,
                valueColor: AlwaysStoppedAnimation<Color>(isReady ? Colors.white : Colors.amber),
              ),
            ),
            Icon(
              isReady ? Icons.card_giftcard_rounded : Icons.lock_rounded, 
              color: isReady ? Colors.white : Colors.white54, 
              size: 16
            ).animate(target: isReady ? 1 : 0)
             .shake(duration: 500.ms),
          ],
        ),
      ),
    );
  }

  Future<void> _claimVault(BuildContext context) async {
    final up = context.read<UserProvider>();
    
    // 1. Logic Call
    final result = await up.openVictoryVault();
    
    if (result['success'] == true) {
      if (context.mounted) {
        // 2. Show the JUICY reward dialog from advanced_game_widgets
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => VictoryVaultRewardDialog(
            coins: result['coins'],
            diamonds: result['diamonds'],
          ),
        );
      }
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${result['error']}')),
        );
      }
    }
  }
}

class _WeatherIndicator extends StatelessWidget {
  final double modifier;
  const _WeatherIndicator({required this.modifier});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      borderRadius: BorderRadius.circular(15),
      color: Colors.blue,
      opacity: 0.3,
      borderColor: Colors.lightBlueAccent.withOpacity(0.3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.water_drop, color: Colors.lightBlueAccent, size: 16)
            .animate(onPlay: (c) => c.repeat())
            .fadeIn(duration: 500.ms)
            .fadeOut(duration: 500.ms),
          const SizedBox(width: 4),
          Text(
            '${((modifier - 1) * 100).toInt()}%',
            style: GoogleFonts.manrope(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
class _PlayerAvatarSlot extends StatelessWidget {
  const _PlayerAvatarSlot();

  @override
  Widget build(BuildContext context) {
    final photoURL = context.select<UserProvider, String?>((p) => p.profile?.photoURL);
    final fallbackEmoji = context.select<UserProvider, String?>((p) => p.profile?.avatar);
    
    return PlayerAvatar(
      photoURL: photoURL,
      fallbackEmoji: fallbackEmoji,
      size: 45,
      isCurrentPlayer: true,
      showBorder: true,
      borderColor: Colors.white24,
    );
  }
}

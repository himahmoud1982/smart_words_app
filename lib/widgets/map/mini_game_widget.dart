import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../providers/language_provider.dart';
import '../../widgets/modern_widgets.dart';
import '../../services/haptic_service.dart';

/// 🎮 Mini-Game Type Enum
enum MiniGameType {
  wordScramble,
  speedTyping,
  memoryMatch,
  wordSearch,
  trivia,
}

/// 🎮 Mini-Game Widget - Displays mini-games on the map
/// Shows available mini-games that players can play for bonus rewards
class MiniGameWidget extends StatelessWidget {
  final List<MiniGameData> games;
  final VoidCallback? onShowAll;

  const MiniGameWidget({
    super.key,
    required this.games,
    this.onShowAll,
  });

  @override
  Widget build(BuildContext context) {
    final lp = context.watch<LanguageProvider>();
    final isRTL = lp.isRTL;

    if (games.isEmpty) {
      return const SizedBox.shrink();
    }

    return Positioned(
      bottom: 380,
      right: isRTL ? null : 16,
      left: isRTL ? 16 : null,
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        borderRadius: BorderRadius.circular(20),
        color: Colors.orange.withOpacity(0.3),
        borderColor: Colors.amberAccent.withOpacity(0.3),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.amberAccent.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.videogame_asset,
                    color: Colors.amberAccent,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    isRTL ? 'ألعاب مصغرة' : 'Mini Games',
                    style: GoogleFonts.cairo(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                if (onShowAll != null)
                  GestureDetector(
                    onTap: onShowAll,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Text(
                        isRTL ? 'عرض الكل' : 'View All',
                        style: GoogleFonts.cairo(
                          fontSize: 12,
                          color: Colors.amberAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            
            // Mini Game Cards (max 3)
            ...games.take(3).map((game) => 
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: MiniGameCard(
                  game: game,
                  onTap: () => _startMiniGame(context, game),
                ),
              ),
            ),
          ],
        ),
      ),
    ).animate().slideY(
      begin: 1.0,
      end: 0.0,
      duration: 500.ms,
      curve: Curves.easeOutCubic,
    ).fadeIn();
  }

  void _startMiniGame(BuildContext context, MiniGameData game) {
    HapticService.selection();
    
    // Show game start dialog
    showDialog(
      context: context,
      builder: (ctx) => MiniGameStartDialog(game: game),
    );
  }
}

/// 🎴 Mini Game Card - Individual mini-game display
class MiniGameCard extends StatelessWidget {
  final MiniGameData game;
  final VoidCallback onTap;

  const MiniGameCard({
    super.key,
    required this.game,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final lp = context.watch<LanguageProvider>();
    final isRTL = lp.isRTL;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: game.color.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            // Game Icon
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    game.color.withOpacity(0.3),
                    game.color.withOpacity(0.1),
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                game.icon,
                color: game.color,
                size: 28,
              ),
            ),
            const SizedBox(width: 12),
            
            // Game Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isRTL ? game.titleAr : game.title,
                    style: GoogleFonts.cairo(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isRTL ? game.descriptionAr : game.description,
                    style: GoogleFonts.cairo(
                      fontSize: 11,
                      color: Colors.white70,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.timer, color: Colors.cyanAccent, size: 12),
                      const SizedBox(width: 4),
                      Text(
                        '${game.duration}s',
                        style: GoogleFonts.cairo(
                          fontSize: 10,
                          color: Colors.white54,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(Icons.emoji_events, color: Colors.amber, size: 12),
                      const SizedBox(width: 4),
                      Text(
                        '+${game.rewardCoins}',
                        style: GoogleFonts.cairo(
                          fontSize: 10,
                          color: Colors.white54,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Play Button
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: game.color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.play_arrow,
                color: game.color,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 🎮 Mini Game Start Dialog
class MiniGameStartDialog extends StatelessWidget {
  final MiniGameData game;

  const MiniGameStartDialog({
    super.key,
    required this.game,
  });

  @override
  Widget build(BuildContext context) {
    final lp = context.watch<LanguageProvider>();
    final isRTL = lp.isRTL;

    return Dialog(
      backgroundColor: Colors.transparent,
      child: GlassCard(
        padding: const EdgeInsets.all(24),
        borderRadius: BorderRadius.circular(25),
        color: game.color.withOpacity(0.2),
        borderColor: game.color.withOpacity(0.4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Game Icon
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    game.color.withOpacity(0.4),
                    game.color.withOpacity(0.2),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                game.icon,
                color: game.color,
                size: 60,
              ),
            ),
            const SizedBox(height: 20),
            
            // Title
            Text(
              isRTL ? game.titleAr : game.title,
              style: GoogleFonts.cairo(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            
            // Description
            Text(
              isRTL ? game.descriptionAr : game.description,
              style: GoogleFonts.cairo(
                fontSize: 14,
                color: Colors.white70,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            
            // Rewards
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildRewardItem(
                  icon: Icons.emoji_events,
                  label: isRTL ? 'عملات' : 'Coins',
                  value: '+${game.rewardCoins}',
                  color: Colors.amber,
                ),
                const SizedBox(width: 20),
                _buildRewardItem(
                  icon: Icons.timer,
                  label: isRTL ? 'وقت' : 'Time',
                  value: '${game.duration}s',
                  color: Colors.cyanAccent,
                ),
              ],
            ),
            const SizedBox(height: 24),
            
            // Buttons
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      isRTL ? 'إلغاء' : 'Cancel',
                      style: GoogleFonts.cairo(
                        color: Colors.white54,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      // Start the mini-game
                      _launchMiniGame(context, game);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: game.color,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: Text(
                      isRTL ? 'ابدأ اللعب' : 'Start Playing',
                      style: GoogleFonts.cairo(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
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

  Widget _buildRewardItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: GoogleFonts.cairo(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                label,
                style: GoogleFonts.cairo(
                  fontSize: 10,
                  color: Colors.white54,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _launchMiniGame(BuildContext context, MiniGameData game) {
    // This would navigate to the actual mini-game screen
    // For now, we'll show a placeholder
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Starting ${game.title}...'),
        backgroundColor: game.color,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

/// 📊 Mini Game Data Model
class MiniGameData {
  final String id;
  final String title;
  final String titleAr;
  final String description;
  final String descriptionAr;
  final MiniGameType type;
  final IconData icon;
  final Color color;
  final int duration; // in seconds
  final int rewardCoins;
  final int rewardXP;
  final bool isUnlocked;
  final int unlockLevel;

  MiniGameData({
    required this.id,
    required this.title,
    required this.titleAr,
    required this.description,
    required this.descriptionAr,
    required this.type,
    required this.icon,
    required this.color,
    required this.duration,
    required this.rewardCoins,
    required this.rewardXP,
    this.isUnlocked = true,
    this.unlockLevel = 1,
  });

  /// Get all available mini-games
  static List<MiniGameData> getAllMiniGames() {
    return [
      MiniGameData(
        id: 'word_scramble',
        title: 'Word Scramble',
        titleAr: 'ترتيب الكلمات',
        description: 'Unscramble the letters to form the correct word',
        descriptionAr: 'رتب الحروف لتكوين الكلمة الصحيحة',
        type: MiniGameType.wordScramble,
        icon: Icons.shuffle,
        color: Colors.blueAccent,
        duration: 60,
        rewardCoins: 50,
        rewardXP: 100,
        unlockLevel: 1,
      ),
      MiniGameData(
        id: 'speed_typing',
        title: 'Speed Typing',
        titleAr: 'الطباعة السريعة',
        description: 'Type the words as fast as you can',
        descriptionAr: 'اكتب الكلمات بأسرع ما يمكن',
        type: MiniGameType.speedTyping,
        icon: Icons.keyboard,
        color: Colors.greenAccent,
        duration: 45,
        rewardCoins: 75,
        rewardXP: 150,
        unlockLevel: 3,
      ),
      MiniGameData(
        id: 'memory_match',
        title: 'Memory Match',
        titleAr: 'تطابق الذاكرة',
        description: 'Match pairs of cards to test your memory',
        descriptionAr: 'طابق أزواج البطاقات لاختبار ذاكرتك',
        type: MiniGameType.memoryMatch,
        icon: Icons.psychology,
        color: Colors.purpleAccent,
        duration: 90,
        rewardCoins: 100,
        rewardXP: 200,
        unlockLevel: 5,
      ),
      MiniGameData(
        id: 'word_search',
        title: 'Word Search',
        titleAr: 'البحث عن الكلمات',
        description: 'Find hidden words in the letter grid',
        descriptionAr: 'ابحث عن الكلمات المخفية في شبكة الحروف',
        type: MiniGameType.wordSearch,
        icon: Icons.grid_on,
        color: Colors.orangeAccent,
        duration: 120,
        rewardCoins: 150,
        rewardXP: 300,
        unlockLevel: 7,
      ),
      MiniGameData(
        id: 'trivia',
        title: 'Word Trivia',
        titleAr: 'معلومات الكلمات',
        description: 'Answer questions about words and meanings',
        descriptionAr: 'أجب عن أسئلة حول الكلمات ومعانيها',
        type: MiniGameType.trivia,
        icon: Icons.quiz,
        color: Colors.redAccent,
        duration: 60,
        rewardCoins: 80,
        rewardXP: 160,
        unlockLevel: 10,
      ),
    ];
  }

  /// Get unlocked mini-games for a given level
  static List<MiniGameData> getUnlockedMiniGames(int currentLevel) {
    final allGames = getAllMiniGames();
    return allGames.where((game) => game.unlockLevel <= currentLevel).toList();
  }
}

/// 🎮 Mini Game Result Dialog
class MiniGameResultDialog extends StatelessWidget {
  final MiniGameData game;
  final int score;
  final int coinsEarned;
  final int xpEarned;
  final bool isNewHighScore;
  final VoidCallback onPlayAgain;
  final VoidCallback onReturnToMap;

  const MiniGameResultDialog({
    super.key,
    required this.game,
    required this.score,
    required this.coinsEarned,
    required this.xpEarned,
    this.isNewHighScore = false,
    required this.onPlayAgain,
    required this.onReturnToMap,
  });

  @override
  Widget build(BuildContext context) {
    final lp = context.watch<LanguageProvider>();
    final isRTL = lp.isRTL;

    return Dialog(
      backgroundColor: Colors.transparent,
      child: GlassCard(
        padding: const EdgeInsets.all(24),
        borderRadius: BorderRadius.circular(25),
        color: game.color.withOpacity(0.2),
        borderColor: game.color.withOpacity(0.4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // New High Score Badge
            if (isNewHighScore)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.amber,
                      Colors.orange,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.new_releases, color: Colors.white, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      isRTL ? 'رقم قياسي جديد!' : 'New High Score!',
                      style: GoogleFonts.cairo(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ).animate().scale(duration: 500.ms, curve: Curves.elasticOut),
            
            const SizedBox(height: 20),
            
            // Game Icon
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    game.color.withOpacity(0.4),
                    game.color.withOpacity(0.2),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                game.icon,
                color: game.color,
                size: 60,
              ),
            ),
            const SizedBox(height: 20),
            
            // Score
            Text(
              isRTL ? 'النتيجة' : 'Score',
              style: GoogleFonts.cairo(
                fontSize: 16,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$score',
              style: GoogleFonts.cairo(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 24),
            
            // Rewards
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildRewardItem(
                  icon: Icons.monetization_on,
                  label: isRTL ? 'عملات' : 'Coins',
                  value: '+$coinsEarned',
                  color: Colors.amber,
                ),
                const SizedBox(width: 20),
                _buildRewardItem(
                  icon: Icons.star,
                  label: 'XP',
                  value: '+$xpEarned',
                  color: Colors.purpleAccent,
                ),
              ],
            ),
            const SizedBox(height: 24),
            
            // Buttons
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: onReturnToMap,
                    child: Text(
                      isRTL ? 'الخريطة' : 'Map',
                      style: GoogleFonts.cairo(
                        color: Colors.white54,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: onPlayAgain,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: game.color,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: Text(
                      isRTL ? 'العب مرة أخرى' : 'Play Again',
                      style: GoogleFonts.cairo(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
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

  Widget _buildRewardItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: GoogleFonts.cairo(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                label,
                style: GoogleFonts.cairo(
                  fontSize: 11,
                  color: Colors.white54,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

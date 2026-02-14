import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../models/achievement_model.dart';
import '../../providers/achievement_provider.dart';
import '../../providers/language_provider.dart';
import '../modern_widgets/glass_card.dart';

/// Widget for displaying a single achievement card
class AchievementCard extends StatelessWidget {
  final Achievement achievement;
  final VoidCallback? onTap;
  final bool showProgress;

  const AchievementCard({
    Key? key,
    required this.achievement,
    this.onTap,
    this.showProgress = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final languageProvider = context.watch<LanguageProvider>();
    final isArabic = languageProvider.currentLocale.languageCode == 'ar';

    return GestureDetector(
      onTap: onTap,
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Achievement icon with glow effect
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: achievement.rarity.color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(16),
                boxShadow: achievement.rarity.glowIntensity > 0
                    ? [
                        BoxShadow(
                          color: achievement.rarity.color.withOpacity(
                            achievement.rarity.glowIntensity,
                          ),
                          blurRadius: 12,
                          spreadRadius: 2,
                        ),
                      ]
                    : null,
              ),
              child: Center(
                child: Text(
                  achievement.icon,
                  style: const TextStyle(fontSize: 28),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Achievement info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title and rarity badge
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          isArabic ? achievement.titleAr : achievement.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: achievement.rarity.color.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          isArabic
                              ? achievement.rarity.displayName
                              : achievement.rarity.displayNameEn,
                          style: TextStyle(
                            fontSize: 10,
                            color: achievement.rarity.color,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  // Description
                  Text(
                    isArabic
                        ? achievement.descriptionAr
                        : achievement.description,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.7),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  // Progress bar
                  if (showProgress && !achievement.isUnlocked) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: achievement.progress.progress,
                              backgroundColor:
                                  Colors.white.withOpacity(0.2),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                achievement.rarity.color,
                              ),
                              minHeight: 4,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          achievement.formattedProgress,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.8),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                  // Completed badge
                  if (achievement.isUnlocked) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.check_circle,
                          color: Colors.green,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isArabic ? 'مكتمل' : 'Completed',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn().slideX(begin: -0.1);
  }
}

/// Widget for displaying achievement showcase on map
class AchievementShowcase extends StatelessWidget {
  const AchievementShowcase({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final achievementProvider = context.watch<AchievementProvider>();
    final recentAchievements = achievementProvider.recentAchievements;

    if (recentAchievements.isEmpty) {
      return const SizedBox.shrink();
    }

    return Positioned(
      top: 140,
      right: 16,
      child: GestureDetector(
        onTap: () => _showAchievementsScreen(context),
        child: GlassCard(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  const Icon(
                    Icons.emoji_events,
                    color: Colors.amber,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'الإنجازات',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.amber.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${recentAchievements.length}',
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.amber,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Recent achievements carousel
              SizedBox(
                width: 200,
                height: 80,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: recentAchievements.take(3).length,
                  itemBuilder: (context, index) {
                    final achievement = recentAchievements[index];
                    return Container(
                      width: 60,
                      margin: EdgeInsets.only(
                        right: index == 0 ? 0 : 8,
                        left: index == 2 ? 0 : 0,
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: achievement.rarity.color.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: achievement.rarity.glowIntensity > 0
                                  ? [
                                      BoxShadow(
                                        color: achievement.rarity.color
                                            .withOpacity(
                                              achievement.rarity.glowIntensity,
                                            ),
                                        blurRadius: 8,
                                        spreadRadius: 1,
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Center(
                              child: Text(
                                achievement.icon,
                                style: const TextStyle(fontSize: 24),
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            achievement.rarity.displayNameEn,
                            style: TextStyle(
                              fontSize: 8,
                              color: achievement.rarity.color,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ).animate().scale(duration: 300.ms).then().shake(hz: 4, curve: Curves.easeInOut),
    );
  }

  void _showAchievementsScreen(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => const AchievementsScreen(),
    );
  }
}

/// Full achievements screen
class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final achievementProvider = context.watch<AchievementProvider>();
    final languageProvider = context.watch<LanguageProvider>();
    final isArabic = languageProvider.currentLocale.languageCode == 'ar';
    final stats = achievementProvider.stats;

    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.95),
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(24),
            ),
          ),
          child: Column(
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Header with stats
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    // Title
                    Row(
                      children: [
                        const Icon(
                          Icons.emoji_events,
                          color: Colors.amber,
                          size: 28,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          isArabic ? 'الإنجازات' : 'Achievements',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const Spacer(),
                        // Close button
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.close,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Stats cards
                    Row(
                      children: [
                        // Total achievements
                        Expanded(
                          child: _buildStatCard(
                            context,
                            Icons.emoji_events,
                            isArabic ? 'الإجمالي' : 'Total',
                            '${stats.totalAchievements}',
                            Colors.blue,
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Unlocked
                        Expanded(
                          child: _buildStatCard(
                            context,
                            Icons.check_circle,
                            isArabic ? 'مكتمل' : 'Unlocked',
                            '${stats.unlockedAchievements}',
                            Colors.green,
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Points
                        Expanded(
                          child: _buildStatCard(
                            context,
                            Icons.star,
                            isArabic ? 'النقاط' : 'Points',
                            '${stats.unlockedPoints}',
                            Colors.amber,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Progress bar
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              isArabic ? 'التقدم الكلي' : 'Overall Progress',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white.withOpacity(0.7),
                              ),
                            ),
                            Text(
                              stats.formattedOverallCompletionPercentage,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: stats.overallCompletionPercentage,
                            backgroundColor: Colors.white.withOpacity(0.2),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              Colors.amber,
                            ),
                            minHeight: 8,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Category tabs
                    SizedBox(
                      height: 40,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: AchievementCategory.values.length,
                        itemBuilder: (context, index) {
                          final category = AchievementCategory.values[index];
                          final categoryStats = stats.categoryStats[index];
                          return Container(
                            margin: EdgeInsets.only(
                              right: index == 0 ? 0 : 8,
                              left: index == AchievementCategory.values.length - 1 ? 0 : 0,
                            ),
                            child: _buildCategoryChip(
                              category,
                              categoryStats,
                              isArabic,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Achievements list
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    // Unlocked achievements
                    if (achievementProvider.unlockedAchievements.isNotEmpty) ...[
                      Text(
                        isArabic ? 'الإنجازات المكتملة' : 'Completed',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...achievementProvider.unlockedAchievements.map((a) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: AchievementCard(
                              achievement: a,
                              showProgress: false,
                              onTap: () => _showAchievementDetails(context, a),
                            ),
                          )),
                      const SizedBox(height: 20),
                    ],
                    // In-progress achievements
                    if (achievementProvider.inProgressAchievements.isNotEmpty) ...[
                      Text(
                        isArabic ? 'قيد التقدم' : 'In Progress',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...achievementProvider.inProgressAchievements.map((a) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: AchievementCard(
                              achievement: a,
                              onTap: () => _showAchievementDetails(context, a),
                            ),
                          )),
                      const SizedBox(height: 20),
                    ],
                    // Locked achievements
                    if (achievementProvider.lockedAchievements.isNotEmpty) ...[
                      Text(
                        isArabic ? 'مقفل' : 'Locked',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...achievementProvider.lockedAchievements.take(5).map((a) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: AchievementCard(
                              achievement: a,
                              onTap: () => _showAchievementDetails(context, a),
                            ),
                          )),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    IconData icon,
    String label,
    String value,
    Color color,
  ) {
    return GlassCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: Colors.white.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(
    AchievementCategory category,
    AchievementCategoryStats stats,
    bool isArabic,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: category.color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: category.color.withOpacity(0.5),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            category.emoji,
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(width: 6),
          Text(
            isArabic ? category.displayName : category.displayNameEn,
            style: TextStyle(
              fontSize: 12,
              color: category.color,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '${stats.completed}/${stats.total}',
            style: TextStyle(
              fontSize: 10,
              color: Colors.white.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  void _showAchievementDetails(BuildContext context, Achievement achievement) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => AchievementDetailsSheet(achievement: achievement),
    );
  }
}

/// Bottom sheet for achievement details
class AchievementDetailsSheet extends StatelessWidget {
  final Achievement achievement;

  const AchievementDetailsSheet({
    Key? key,
    required this.achievement,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final languageProvider = context.watch<LanguageProvider>();
    final isArabic = languageProvider.currentLocale.languageCode == 'ar';

    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.95),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Achievement icon
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: achievement.rarity.color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(24),
              boxShadow: achievement.rarity.glowIntensity > 0
                  ? [
                      BoxShadow(
                        color: achievement.rarity.color.withOpacity(
                          achievement.rarity.glowIntensity,
                        ),
                        blurRadius: 20,
                        spreadRadius: 4,
                      ),
                    ]
                  : null,
            ),
            child: Center(
              child: Text(
                achievement.icon,
                style: const TextStyle(fontSize: 50),
              ),
            ),
          ),
          const SizedBox(height: 20),
          // Title and rarity
          Row(
            children: [
              Expanded(
                child: Text(
                  isArabic ? achievement.titleAr : achievement.title,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: achievement.rarity.color.withOpacity(0.3),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                isArabic
                    ? achievement.rarity.displayName
                    : achievement.rarity.displayNameEn,
                style: TextStyle(
                  fontSize: 14,
                  color: achievement.rarity.color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Description
          Text(
            isArabic ? achievement.descriptionAr : achievement.description,
            style: TextStyle(
              fontSize: 16,
              color: Colors.white.withOpacity(0.9),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          // Progress
          if (!achievement.isUnlocked) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isArabic ? 'التقدم' : 'Progress',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
                Text(
                  achievement.formattedProgress,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: achievement.progress.progress,
                backgroundColor: Colors.white.withOpacity(0.2),
                valueColor: AlwaysStoppedAnimation<Color>(
                  achievement.rarity.color,
                ),
                minHeight: 10,
              ),
            ),
            const SizedBox(height: 20),
          ],
          // Rewards
          Text(
            isArabic ? 'الجوائز' : 'Rewards',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          ...achievement.rewards.map((reward) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Text(
                        reward.type.emoji,
                        style: const TextStyle(fontSize: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isArabic
                                  ? reward.type.displayName
                                  : reward.type.displayNameEn,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.white70,
                              ),
                            ),
                            if (reward.itemName != null)
                              Text(
                                isArabic
                                    ? reward.itemNameAr!
                                    : reward.itemName!,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.white70,
                                ),
                              ),
                          ],
                        ),
                      ),
                      Text(
                        '${reward.amount}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              )),
          const SizedBox(height: 20),
          // Close button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: achievement.rarity.color,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                isArabic ? 'إغلاق' : 'Close',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

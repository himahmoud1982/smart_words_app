import 'package:flutter/material.dart';
import '../models/achievement_model.dart';

/// Provider for managing achievements
class AchievementProvider extends ChangeNotifier {
  List<Achievement> _achievements = [];
  bool _isLoading = false;
  String? _error;

  AchievementProvider() {
    _initializeAchievements();
  }

  /// Get all achievements
  List<Achievement> get achievements => _achievements;

  /// Get visible achievements (not hidden or unlocked)
  List<Achievement> get visibleAchievements =>
      _achievements.where((a) => a.canDisplay).toList();

  /// Get unlocked achievements
  List<Achievement> get unlockedAchievements =>
      _achievements.where((a) => a.isUnlocked).toList();

  /// Get in-progress achievements
  List<Achievement> get inProgressAchievements =>
      _achievements.where((a) => !a.isUnlocked && a.progress.current > 0).toList();

  /// Get locked achievements
  List<Achievement> get lockedAchievements =>
      _achievements.where((a) => !a.isUnlocked && a.progress.current == 0).toList();

  /// Get recent achievements (last 5 unlocked)
  List<Achievement> get recentAchievements {
    final unlocked = unlockedAchievements
        .where((a) => a.unlockedAt != null)
        .toList()
      ..sort((a, b) => b.unlockedAt!.compareTo(a.unlockedAt!));
    return unlocked.take(5).toList();
  }

  /// Get loading state
  bool get isLoading => _isLoading;

  /// Get error message
  String? get error => _error;

  /// Get achievement stats
  AchievementStats get stats {
    final total = _achievements.length;
    final unlocked = unlockedAchievements.length;
    final inProgress = inProgressAchievements.length;
    final locked = lockedAchievements.length;

    // Calculate category stats
    final categoryStats = <AchievementCategoryStats>[];
    for (final category in AchievementCategory.values) {
      final categoryAchievements = _achievements.where((a) => a.category == category).toList();
      final categoryTotal = categoryAchievements.length;
      final categoryCompleted = categoryAchievements.where((a) => a.isUnlocked).length;
      final categoryInProgress = categoryAchievements.where((a) => !a.isUnlocked && a.progress.current > 0).length;

      categoryStats.add(AchievementCategoryStats(
        category: category,
        total: categoryTotal,
        completed: categoryCompleted,
        inProgress: categoryInProgress,
      ));
    }

    // Calculate points
    int totalPoints = 0;
    int unlockedPoints = 0;
    for (final achievement in _achievements) {
      final points = _getPointsForRarity(achievement.rarity);
      totalPoints += points;
      if (achievement.isUnlocked) {
        unlockedPoints += points;
      }
    }

    return AchievementStats(
      totalAchievements: total,
      unlockedAchievements: unlocked,
      inProgressAchievements: inProgress,
      lockedAchievements: locked,
      categoryStats: categoryStats,
      totalPoints: totalPoints,
      unlockedPoints: unlockedPoints,
    );
  }

  /// Get points for achievement rarity
  int _getPointsForRarity(AchievementRarity rarity) {
    switch (rarity) {
      case AchievementRarity.common:
        return 10;
      case AchievementRarity.rare:
        return 25;
      case AchievementRarity.epic:
        return 50;
      case AchievementRarity.legendary:
        return 100;
      case AchievementRarity.mythic:
        return 200;
    }
  }

  /// Initialize with sample achievements
  void _initializeAchievements() {
    final now = DateTime.now();
    _achievements = [
      // Gameplay Achievements
      Achievement(
        id: 'first_win',
        title: 'First Victory',
        titleAr: 'أول انتصار',
        description: 'Complete your first level',
        descriptionAr: 'أكمل أول مستوى لك',
        category: AchievementCategory.gameplay,
        rarity: AchievementRarity.common,
        icon: '🎯',
        rewards: [
          AchievementReward(type: AchievementRewardType.coins, amount: 100),
          AchievementReward(type: AchievementRewardType.experience, amount: 50),
        ],
        progress: AchievementProgress(current: 1, target: 1, completedAt: now.subtract(const Duration(days: 5))),
        unlockedAt: now.subtract(const Duration(days: 5)),
        displayOrder: 1,
      ),
      Achievement(
        id: 'level_master',
        title: 'Level Master',
        titleAr: 'سيد المستويات',
        description: 'Complete 50 levels',
        descriptionAr: 'أكمل 50 مستوى',
        category: AchievementCategory.gameplay,
        rarity: AchievementRarity.rare,
        icon: '🏆',
        rewards: [
          AchievementReward(type: AchievementRewardType.coins, amount: 1000),
          AchievementReward(type: AchievementRewardType.gems, amount: 50),
        ],
        progress: AchievementProgress(current: 32, target: 50),
        displayOrder: 2,
      ),
      Achievement(
        id: 'speed_demon',
        title: 'Speed Demon',
        titleAr: 'شيطان السرعة',
        description: 'Complete a level in under 30 seconds',
        descriptionAr: 'أكمل مستوى في أقل من 30 ثانية',
        category: AchievementCategory.gameplay,
        rarity: AchievementRarity.epic,
        icon: '⚡',
        rewards: [
          AchievementReward(type: AchievementRewardType.coins, amount: 500),
          AchievementReward(type: AchievementRewardType.powerUps, amount: 5),
        ],
        progress: AchievementProgress(current: 0, target: 1),
        displayOrder: 3,
      ),
      Achievement(
        id: 'perfect_score',
        title: 'Perfect Score',
        titleAr: 'نتيجة مثالية',
        description: 'Get 3 stars on 10 levels',
        descriptionAr: 'احصل على 3 نجوم في 10 مستويات',
        category: AchievementCategory.gameplay,
        rarity: AchievementRarity.rare,
        icon: '⭐',
        rewards: [
          AchievementReward(type: AchievementRewardType.coins, amount: 750),
          AchievementReward(type: AchievementRewardType.stars, amount: 30),
        ],
        progress: AchievementProgress(current: 7, target: 10),
        displayOrder: 4,
      ),
      // Social Achievements
      Achievement(
        id: 'social_butterfly',
        title: 'Social Butterfly',
        titleAr: 'فراشة اجتماعية',
        description: 'Add 10 friends',
        descriptionAr: 'أضف 10 أصدقاء',
        category: AchievementCategory.social,
        rarity: AchievementRarity.common,
        icon: '👥',
        rewards: [
          AchievementReward(type: AchievementRewardType.coins, amount: 200),
          AchievementReward(type: AchievementRewardType.specialItems, amount: 1),
        ],
        progress: AchievementProgress(current: 5, target: 10),
        displayOrder: 5,
      ),
      Achievement(
        id: 'challenge_master',
        title: 'Challenge Master',
        titleAr: 'سيد التحديات',
        description: 'Win 10 friend challenges',
        descriptionAr: 'اربح 10 تحديات أصدقاء',
        category: AchievementCategory.social,
        rarity: AchievementRarity.rare,
        icon: '🎮',
        rewards: [
          AchievementReward(type: AchievementRewardType.coins, amount: 800),
          AchievementReward(type: AchievementRewardType.gems, amount: 30),
        ],
        progress: AchievementProgress(current: 3, target: 10),
        displayOrder: 6,
      ),
      // Collection Achievements
      Achievement(
        id: 'word_collector',
        title: 'Word Collector',
        titleAr: 'جامع الكلمات',
        description: 'Collect 1000 unique words',
        descriptionAr: 'اجمع 1000 كلمة فريدة',
        category: AchievementCategory.collection,
        rarity: AchievementRarity.epic,
        icon: '📚',
        rewards: [
          AchievementReward(type: AchievementRewardType.coins, amount: 2000),
          AchievementReward(type: AchievementRewardType.gems, amount: 100),
        ],
        progress: AchievementProgress(current: 654, target: 1000),
        displayOrder: 7,
      ),
      Achievement(
        id: 'treasure_hunter',
        title: 'Treasure Hunter',
        titleAr: 'صياد الكنوز',
        description: 'Find 50 hidden gifts',
        descriptionAr: 'ابحث عن 50 هدية مخفية',
        category: AchievementCategory.collection,
        rarity: AchievementRarity.rare,
        icon: '💎',
        rewards: [
          AchievementReward(type: AchievementRewardType.coins, amount: 1500),
          AchievementReward(type: AchievementRewardType.specialItems, amount: 3),
        ],
        progress: AchievementProgress(current: 23, target: 50),
        displayOrder: 8,
      ),
      // Milestone Achievements
      Achievement(
        id: 'world_explorer',
        title: 'World Explorer',
        titleAr: 'مستكشف العوالم',
        description: 'Reach World 5',
        descriptionAr: 'وصل للعالم الخامس',
        category: AchievementCategory.milestones,
        rarity: AchievementRarity.legendary,
        icon: '🌍',
        itemName: 'World Explorer',
        itemNameAr: 'مستكشف العوالم',
        rewards: [
          AchievementReward(type: AchievementRewardType.coins, amount: 5000),
          AchievementReward(type: AchievementRewardType.gems, amount: 200),
          AchievementReward(type: AchievementRewardType.titles, amount: 1),
        ],
        progress: AchievementProgress(current: 3, target: 5),
        displayOrder: 9,
      ),
      Achievement(
        id: 'millionaire',
        title: 'Millionaire',
        titleAr: 'مليونير',
        description: 'Earn 1,000,000 coins',
        descriptionAr: 'اكسب مليون عملة',
        category: AchievementCategory.milestones,
        rarity: AchievementRarity.legendary,
        icon: '💰',
        itemName: 'Golden Avatar',
        itemNameAr: 'صورة رمزية ذهبية',
        rewards: [
          AchievementReward(type: AchievementRewardType.coins, amount: 10000),
          AchievementReward(type: AchievementRewardType.gems, amount: 500),
          AchievementReward(type: AchievementRewardType.avatars, amount: 1),
        ],
        progress: AchievementProgress(current: 750000, target: 1000000),
        displayOrder: 10,
      ),
      // Special Achievements
      Achievement(
        id: 'secret_finder',
        title: 'Secret Finder',
        titleAr: 'مكتشف الأسرار',
        description: 'Discover a secret level',
        descriptionAr: 'اكتشف مستوى سري',
        category: AchievementCategory.special,
        rarity: AchievementRarity.epic,
        icon: '🗝️',
        rewards: [
          AchievementReward(type: AchievementRewardType.coins, amount: 3000),
          AchievementReward(type: AchievementRewardType.gems, amount: 150),
        ],
        progress: AchievementProgress(current: 0, target: 1),
        isSecret: true,
        hint: 'Complete levels with 3 stars in record time',
        hintAr: 'أكمل المستويات بـ 3 نجوم في وقت قياسي',
        displayOrder: 11,
      ),
      Achievement(
        id: 'legendary_player',
        title: 'Legendary Player',
        titleAr: 'لاعب أسطوري',
        description: 'Unlock all achievements',
        descriptionAr: 'افتح جميع الإنجازات',
        category: AchievementCategory.special,
        rarity: AchievementRarity.mythic,
        icon: '👑',
        itemName: 'Legendary',
        itemNameAr: 'أسطوري',
        rewards: [
          AchievementReward(type: AchievementRewardType.coins, amount: 50000),
          AchievementReward(type: AchievementRewardType.gems, amount: 1000),
          AchievementReward(type: AchievementRewardType.titles, amount: 1),
        ],
        progress: AchievementProgress(current: 2, target: 12),
        isHidden: true,
        displayOrder: 12,
      ),
    ];

    notifyListeners();
  }

  /// Get achievement by ID
  Achievement? getAchievementById(String achievementId) {
    try {
      return _achievements.firstWhere((a) => a.id == achievementId);
    } catch (e) {
      return null;
    }
  }

  /// Get achievements by category
  List<Achievement> getAchievementsByCategory(AchievementCategory category) {
    return _achievements.where((a) => a.category == category).toList();
  }

  /// Get achievements by rarity
  List<Achievement> getAchievementsByRarity(AchievementRarity rarity) {
    return _achievements.where((a) => a.rarity == rarity).toList();
  }

  /// Update achievement progress
  void updateProgress(String achievementId, int currentProgress) {
    final achievement = getAchievementById(achievementId);
    if (achievement == null) return;

    final newProgress = AchievementProgress(
      current: currentProgress,
      target: achievement.progress.target,
      completedAt: currentProgress >= achievement.progress.target
          ? DateTime.now()
          : null,
    );

    final updatedAchievement = achievement.copyWith(
      progress: newProgress,
      unlockedAt: currentProgress >= achievement.progress.target
          ? DateTime.now()
          : achievement.unlockedAt,
    );

    final index = _achievements.indexWhere((a) => a.id == achievementId);
    if (index != -1) {
      _achievements[index] = updatedAchievement;
      notifyListeners();
    }
  }

  /// Increment achievement progress
  void incrementProgress(String achievementId, int amount) {
    final achievement = getAchievementById(achievementId);
    if (achievement == null) return;

    final newProgress = achievement.progress.current + amount;
    updateProgress(achievementId, newProgress);
  }

  /// Unlock achievement
  bool unlockAchievement(String achievementId) {
    final achievement = getAchievementById(achievementId);
    if (achievement == null || achievement.isUnlocked) return false;

    updateProgress(achievementId, achievement.progress.target);
    return true;
  }

  /// Check if achievement prerequisites are met
  bool arePrerequisitesMet(String achievementId) {
    final achievement = getAchievementById(achievementId);
    if (achievement == null || achievement.prerequisites == null) return true;

    for (final prereqId in achievement.prerequisites!) {
      final prereq = getAchievementById(prereqId);
      if (prereq == null || !prereq.isUnlocked) {
        return false;
      }
    }

    return true;
  }

  /// Get achievements that can be unlocked
  List<Achievement> getUnlockableAchievements(int userLevel) {
    return _achievements.where((a) {
      if (a.isUnlocked) return false;
      if (a.requiredLevel != null && userLevel < a.requiredLevel!) return false;
      if (!arePrerequisitesMet(a.id)) return false;
      return true;
    }).toList();
  }

  /// Get achievements by search query
  List<Achievement> searchAchievements(String query) {
    final lowerQuery = query.toLowerCase();
    return visibleAchievements.where((a) {
      return a.title.toLowerCase().contains(lowerQuery) ||
          a.titleAr.contains(query) ||
          a.description.toLowerCase().contains(lowerQuery) ||
          a.descriptionAr.contains(query);
    }).toList();
  }

  /// Refresh achievements
  Future<void> refreshAchievements() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));

    _isLoading = false;
    notifyListeners();
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Get total achievement points
  int getTotalPoints() {
    return stats.totalPoints;
  }

  /// Get unlocked achievement points
  int getUnlockedPoints() {
    return stats.unlockedPoints;
  }

  /// Get achievement points percentage
  double getPointsPercentage() {
    return stats.pointsCompletionPercentage;
  }
}

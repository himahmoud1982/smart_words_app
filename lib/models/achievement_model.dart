import 'package:flutter/material.dart';

/// Achievement Category
enum AchievementCategory {
  gameplay,      // إنجازات اللعب
  social,        // إنجازات اجتماعية
  collection,    // إنجازات الجمع
  milestones,    // إنجازات المعالم
  special,       // إنجازات خاصة
}

/// Extension to get achievement category display names
extension AchievementCategoryExtension on AchievementCategory {
  String get displayName {
    switch (this) {
      case AchievementCategory.gameplay:
        return 'اللعب';
      case AchievementCategory.social:
        return 'اجتماعي';
      case AchievementCategory.collection:
        return 'الجمع';
      case AchievementCategory.milestones:
        return 'المعالم';
      case AchievementCategory.special:
        return 'خاص';
    }
  }

  String get displayNameEn {
    switch (this) {
      case AchievementCategory.gameplay:
        return 'Gameplay';
      case AchievementCategory.social:
        return 'Social';
      case AchievementCategory.collection:
        return 'Collection';
      case AchievementCategory.milestones:
        return 'Milestones';
      case AchievementCategory.special:
        return 'Special';
    }
  }

  String get emoji {
    switch (this) {
      case AchievementCategory.gameplay:
        return '🎮';
      case AchievementCategory.social:
        return '👥';
      case AchievementCategory.collection:
        return '📦';
      case AchievementCategory.milestones:
        return '🏆';
      case AchievementCategory.special:
        return '⭐';
    }
  }

  Color get color {
    switch (this) {
      case AchievementCategory.gameplay:
        return const Color(0xFF3B82F6); // Blue
      case AchievementCategory.social:
        return const Color(0xFF10B981); // Green
      case AchievementCategory.collection:
        return const Color(0xFFF59E0B); // Amber
      case AchievementCategory.milestones:
        return const Color(0xFF8B5CF6); // Purple
      case AchievementCategory.special:
        return const Color(0xFFEC4899); // Pink
    }
  }
}

/// Achievement Rarity
enum AchievementRarity {
  common,    // عادي
  rare,      // نادر
  epic,      // ملحمي
  legendary, // أسطوري
  mythic,    // أسطوري حصري
}

/// Extension to get achievement rarity display names
extension AchievementRarityExtension on AchievementRarity {
  String get displayName {
    switch (this) {
      case AchievementRarity.common:
        return 'عادي';
      case AchievementRarity.rare:
        return 'نادر';
      case AchievementRarity.epic:
        return 'ملحمي';
      case AchievementRarity.legendary:
        return 'أسطوري';
      case AchievementRarity.mythic:
        return 'أسطوري حصري';
    }
  }

  String get displayNameEn {
    switch (this) {
      case AchievementRarity.common:
        return 'Common';
      case AchievementRarity.rare:
        return 'Rare';
      case AchievementRarity.epic:
        return 'Epic';
      case AchievementRarity.legendary:
        return 'Legendary';
      case AchievementRarity.mythic:
        return 'Mythic';
    }
  }

  Color get color {
    switch (this) {
      case AchievementRarity.common:
        return const Color(0xFF9CA3AF); // Gray
      case AchievementRarity.rare:
        return const Color(0xFF3B82F6); // Blue
      case AchievementRarity.epic:
        return const Color(0xFF8B5CF6); // Purple
      case AchievementRarity.legendary:
        return const Color(0xFFF59E0B); // Gold
      case AchievementRarity.mythic:
        return const Color(0xFFEC4899); // Pink
    }
  }

  double get glowIntensity {
    switch (this) {
      case AchievementRarity.common:
        return 0.0;
      case AchievementRarity.rare:
        return 0.3;
      case AchievementRarity.epic:
        return 0.5;
      case AchievementRarity.legendary:
        return 0.7;
      case AchievementRarity.mythic:
        return 1.0;
    }
  }
}

/// Achievement Reward Type
enum AchievementRewardType {
  coins,
  gems,
  stars,
  experience,
  powerUps,
  specialItems,
  titles,
  avatars,
}

/// Extension to get achievement reward type display names
extension AchievementRewardTypeExtension on AchievementRewardType {
  String get displayName {
    switch (this) {
      case AchievementRewardType.coins:
        return 'عملات';
      case AchievementRewardType.gems:
        return 'جواهر';
      case AchievementRewardType.stars:
        return 'نجوم';
      case AchievementRewardType.experience:
        return 'خبرة';
      case AchievementRewardType.powerUps:
        return 'قوى خاصة';
      case AchievementRewardType.specialItems:
        return 'عناصر خاصة';
      case AchievementRewardType.titles:
        return 'ألقاب';
      case AchievementRewardType.avatars:
        return 'صور رمزية';
    }
  }

  String get displayNameEn {
    switch (this) {
      case AchievementRewardType.coins:
        return 'Coins';
      case AchievementRewardType.gems:
        return 'Gems';
      case AchievementRewardType.stars:
        return 'Stars';
      case AchievementRewardType.experience:
        return 'Experience';
      case AchievementRewardType.powerUps:
        return 'Power-ups';
      case AchievementRewardType.specialItems:
        return 'Special Items';
      case AchievementRewardType.titles:
        return 'Titles';
      case AchievementRewardType.avatars:
        return 'Avatars';
    }
  }

  String get emoji {
    switch (this) {
      case AchievementRewardType.coins:
        return '🪙';
      case AchievementRewardType.gems:
        return '💎';
      case AchievementRewardType.stars:
        return '⭐';
      case AchievementRewardType.experience:
        return '📈';
      case AchievementRewardType.powerUps:
        return '⚡';
      case AchievementRewardType.specialItems:
        return '🎁';
      case AchievementRewardType.titles:
        return '🏷️';
      case AchievementRewardType.avatars:
        return '👤';
    }
  }
}

/// Achievement Reward
class AchievementReward {
  final AchievementRewardType type;
  final int amount;
  final String? itemId;
  final String? itemName;
  final String? itemNameAr;

  AchievementReward({
    required this.type,
    required this.amount,
    this.itemId,
    this.itemName,
    this.itemNameAr,
  });

  factory AchievementReward.fromJson(Map<String, dynamic> json) {
    return AchievementReward(
      type: AchievementRewardType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => AchievementRewardType.coins,
      ),
      amount: json['amount'] as int,
      itemId: json['itemId'] as String?,
      itemName: json['itemName'] as String?,
      itemNameAr: json['itemNameAr'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'amount': amount,
      if (itemId != null) 'itemId': itemId,
      if (itemName != null) 'itemName': itemName,
      if (itemNameAr != null) 'itemNameAr': itemNameAr,
    };
  }
}

/// Achievement Progress
class AchievementProgress {
  final int current;
  final int target;
  final DateTime? completedAt;

  AchievementProgress({
    required this.current,
    required this.target,
    this.completedAt,
  });

  factory AchievementProgress.fromJson(Map<String, dynamic> json) {
    return AchievementProgress(
      current: json['current'] as int,
      target: json['target'] as int,
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'current': current,
      'target': target,
      if (completedAt != null) 'completedAt': completedAt!.toIso8601String(),
    };
  }

  /// Get progress percentage (0.0 to 1.0)
  double get progress {
    if (target == 0) return 0.0;
    return (current / target).clamp(0.0, 1.0);
  }

  /// Check if achievement is completed
  bool get isCompleted => current >= target;

  /// Get remaining amount
  int get remaining => (target - current).clamp(0, target);
}

/// Achievement Model
class Achievement {
  final String id;
  final String title;
  final String titleAr;
  final String description;
  final String descriptionAr;
  final AchievementCategory category;
  final AchievementRarity rarity;
  final String icon;
  final String? iconUrl;
  final List<AchievementReward> rewards;
  final AchievementProgress progress;
  final bool isHidden;
  final bool isSecret;
  final String? hint;
  final String? hintAr;
  final int? requiredLevel;
  final List<String>? prerequisites;
  final DateTime? unlockedAt;
  final int? displayOrder;
  final String? itemName;
  final String? itemNameAr;

  Achievement({
    required this.id,
    required this.title,
    required this.titleAr,
    required this.description,
    required this.descriptionAr,
    required this.category,
    required this.rarity,
    required this.icon,
    this.iconUrl,
    required this.rewards,
    required this.progress,
    this.isHidden = false,
    this.isSecret = false,
    this.hint,
    this.hintAr,
    this.requiredLevel,
    this.prerequisites,
    this.unlockedAt,
    this.displayOrder,
    this.itemName,
    this.itemNameAr,
  });

  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      id: json['id'] as String,
      title: json['title'] as String,
      titleAr: json['titleAr'] as String,
      description: json['description'] as String,
      descriptionAr: json['descriptionAr'] as String,
      category: AchievementCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => AchievementCategory.gameplay,
      ),
      rarity: AchievementRarity.values.firstWhere(
        (e) => e.name == json['rarity'],
        orElse: () => AchievementRarity.common,
      ),
      icon: json['icon'] as String,
      iconUrl: json['iconUrl'] as String?,
      rewards: (json['rewards'] as List)
          .map((r) => AchievementReward.fromJson(r as Map<String, dynamic>))
          .toList(),
      progress: AchievementProgress.fromJson(
        json['progress'] as Map<String, dynamic>,
      ),
      isHidden: json['isHidden'] as bool? ?? false,
      isSecret: json['isSecret'] as bool? ?? false,
      hint: json['hint'] as String?,
      hintAr: json['hintAr'] as String?,
      requiredLevel: json['requiredLevel'] as int?,
      prerequisites: json['prerequisites'] != null
          ? List<String>.from(json['prerequisites'] as List)
          : null,
      unlockedAt: json['unlockedAt'] != null
          ? DateTime.parse(json['unlockedAt'] as String)
          : null,
      displayOrder: json['displayOrder'] as int?,
      itemName: json['itemName'] as String?,
      itemNameAr: json['itemNameAr'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'titleAr': titleAr,
      'description': description,
      'descriptionAr': descriptionAr,
      'category': category.name,
      'rarity': rarity.name,
      'icon': icon,
      if (iconUrl != null) 'iconUrl': iconUrl,
      'rewards': rewards.map((r) => r.toJson()).toList(),
      'progress': progress.toJson(),
      'isHidden': isHidden,
      'isSecret': isSecret,
      if (hint != null) 'hint': hint,
      if (hintAr != null) 'hintAr': hintAr,
      if (requiredLevel != null) 'requiredLevel': requiredLevel,
      if (prerequisites != null) 'prerequisites': prerequisites,
      if (unlockedAt != null) 'unlockedAt': unlockedAt!.toIso8601String(),
      if (displayOrder != null) 'displayOrder': displayOrder,
    };
  }

  /// Check if achievement is unlocked
  bool get isUnlocked => progress.isCompleted;

  /// Check if achievement is visible to user
  bool get isVisible => !isHidden || isUnlocked;

  /// Check if achievement can be displayed
  bool get canDisplay => isVisible && !isSecret;

  /// Get formatted progress text
  String get formattedProgress {
    return '${progress.current}/${progress.target}';
  }

  /// Get formatted progress percentage
  String get formattedProgressPercentage {
    return '${(progress.progress * 100).toInt()}%';
  }

  /// Create a copy with modified fields
  Achievement copyWith({
    String? id,
    String? title,
    String? titleAr,
    String? description,
    String? descriptionAr,
    AchievementCategory? category,
    AchievementRarity? rarity,
    String? icon,
    String? iconUrl,
    List<AchievementReward>? rewards,
    AchievementProgress? progress,
    bool? isHidden,
    bool? isSecret,
    String? hint,
    String? hintAr,
    int? requiredLevel,
    List<String>? prerequisites,
    DateTime? unlockedAt,
    int? displayOrder,
  }) {
    return Achievement(
      id: id ?? this.id,
      title: title ?? this.title,
      titleAr: titleAr ?? this.titleAr,
      description: description ?? this.description,
      descriptionAr: descriptionAr ?? this.descriptionAr,
      category: category ?? this.category,
      rarity: rarity ?? this.rarity,
      icon: icon ?? this.icon,
      iconUrl: iconUrl ?? this.iconUrl,
      rewards: rewards ?? this.rewards,
      progress: progress ?? this.progress,
      isHidden: isHidden ?? this.isHidden,
      isSecret: isSecret ?? this.isSecret,
      hint: hint ?? this.hint,
      hintAr: hintAr ?? this.hintAr,
      requiredLevel: requiredLevel ?? this.requiredLevel,
      prerequisites: prerequisites ?? this.prerequisites,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      displayOrder: displayOrder ?? this.displayOrder,
    );
  }
}

/// Achievement Category Stats
class AchievementCategoryStats {
  final AchievementCategory category;
  final int total;
  final int completed;
  final int inProgress;

  AchievementCategoryStats({
    required this.category,
    required this.total,
    required this.completed,
    required this.inProgress,
  });

  /// Get completion percentage
  double get completionPercentage {
    if (total == 0) return 0.0;
    return completed / total;
  }

  /// Get formatted completion percentage
  String get formattedCompletionPercentage {
    return '${(completionPercentage * 100).toInt()}%';
  }
}

/// Overall Achievement Stats
class AchievementStats {
  final int totalAchievements;
  final int unlockedAchievements;
  final int inProgressAchievements;
  final int lockedAchievements;
  final List<AchievementCategoryStats> categoryStats;
  final int totalPoints;
  final int unlockedPoints;

  AchievementStats({
    required this.totalAchievements,
    required this.unlockedAchievements,
    required this.inProgressAchievements,
    required this.lockedAchievements,
    required this.categoryStats,
    required this.totalPoints,
    required this.unlockedPoints,
  });

  /// Get overall completion percentage
  double get overallCompletionPercentage {
    if (totalAchievements == 0) return 0.0;
    return unlockedAchievements / totalAchievements;
  }

  /// Get formatted overall completion percentage
  String get formattedOverallCompletionPercentage {
    return '${(overallCompletionPercentage * 100).toInt()}%';
  }

  /// Get points completion percentage
  double get pointsCompletionPercentage {
    if (totalPoints == 0) return 0.0;
    return unlockedPoints / totalPoints;
  }
}

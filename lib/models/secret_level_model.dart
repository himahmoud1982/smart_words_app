// ═══════════════════════════════════════════════════════════════
// 🗝️ SECRET LEVEL MODEL - نموذج المستويات السرية
// ═══════════════════════════════════════════════════════════════

/// Represents a secret level that can be unlocked through special conditions
class SecretLevel {
  final String id;
  final int unlockLevel;
  final String unlockCondition; // 'stars_3', 'perfect_time', 'special_word', 'combo_master'
  final String hint;
  final bool isDiscovered;
  final bool isCompleted;
  final Map<String, dynamic> rewards;

  SecretLevel({
    required this.id,
    required this.unlockLevel,
    required this.unlockCondition,
    required this.hint,
    this.isDiscovered = false,
    this.isCompleted = false,
    this.rewards = const {'coins': 100, 'xp': 500, 'gems': 5},
  });

  /// Check if the secret level can be unlocked based on user progress
  bool canUnlock({
    required int stars,
    required int? bestTime,
    required int comboCount,
  }) {
    switch (unlockCondition) {
      case 'stars_3':
        return stars >= 3;
      case 'perfect_time':
        return stars >= 3 && bestTime != null && bestTime < 30;
      case 'combo_master':
        return comboCount >= 10;
      case 'special_word':
        return stars >= 2; // Simplified condition
      default:
        return false;
    }
  }

  SecretLevel copyWith({
    String? id,
    int? unlockLevel,
    String? unlockCondition,
    String? hint,
    bool? isDiscovered,
    bool? isCompleted,
    Map<String, dynamic>? rewards,
  }) {
    return SecretLevel(
      id: id ?? this.id,
      unlockLevel: unlockLevel ?? this.unlockLevel,
      unlockCondition: unlockCondition ?? this.unlockCondition,
      hint: hint ?? this.hint,
      isDiscovered: isDiscovered ?? this.isDiscovered,
      isCompleted: isCompleted ?? this.isCompleted,
      rewards: rewards ?? this.rewards,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'unlockLevel': unlockLevel,
      'unlockCondition': unlockCondition,
      'hint': hint,
      'isDiscovered': isDiscovered,
      'isCompleted': isCompleted,
      'rewards': rewards,
    };
  }

  factory SecretLevel.fromJson(Map<String, dynamic> json) {
    return SecretLevel(
      id: json['id'] as String,
      unlockLevel: json['unlockLevel'] as int,
      unlockCondition: json['unlockCondition'] as String,
      hint: json['hint'] as String,
      isDiscovered: json['isDiscovered'] as bool? ?? false,
      isCompleted: json['isCompleted'] as bool? ?? false,
      rewards: json['rewards'] as Map<String, dynamic>? ?? {'coins': 100, 'xp': 500},
    );
  }
}

/// Predefined secret levels for the game
class SecretLevelsData {
  static List<SecretLevel> getAllSecretLevels() {
    return [
      SecretLevel(
        id: 'secret_1',
        unlockLevel: 5,
        unlockCondition: 'stars_3',
        hint: 'احصل على 3 نجوم في المستوى 5',
      ),
      SecretLevel(
        id: 'secret_2',
        unlockLevel: 10,
        unlockCondition: 'perfect_time',
        hint: 'أكمل المستوى 10 بـ 3 نجوم في أقل من 30 ثانية',
      ),
      SecretLevel(
        id: 'secret_3',
        unlockLevel: 15,
        unlockCondition: 'combo_master',
        hint: 'احصل على 10 combos متتالية في المستوى 15',
      ),
      SecretLevel(
        id: 'secret_4',
        unlockLevel: 20,
        unlockCondition: 'special_word',
        hint: 'اكتشف الكلمة السرية في المستوى 20',
      ),
      SecretLevel(
        id: 'secret_5',
        unlockLevel: 25,
        unlockCondition: 'perfect_time',
        hint: 'أكمل المستوى 25 بسرعة قياسية',
      ),
    ];
  }

  static SecretLevel? getSecretLevelById(String id) {
    return getAllSecretLevels().firstWhere(
      (level) => level.id == id,
      orElse: () => throw Exception('Secret level not found: $id'),
    );
  }

  static List<SecretLevel> getSecretLevelsForChapter(int chapterNumber) {
    final startLevel = (chapterNumber - 1) * 10 + 1;
    final endLevel = chapterNumber * 10;
    
    return getAllSecretLevels().where((level) {
      return level.unlockLevel >= startLevel && level.unlockLevel <= endLevel;
    }).toList();
  }
}

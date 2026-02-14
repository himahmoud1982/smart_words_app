import 'package:cloud_firestore/cloud_firestore.dart';

// ═══════════════════════════════════════════════════════════════
// 🎭 USER ROLES
// ═══════════════════════════════════════════════════════════════

enum UserRole {
  user,      // مستخدم عادي
  moderator, // مشرف
  admin,     // أدمن
}

extension UserRoleExtension on UserRole {
  String get value {
    switch (this) {
      case UserRole.admin:
        return 'admin';
      case UserRole.moderator:
        return 'moderator';
      case UserRole.user:
      default:
        return 'user';
    }
  }

  static UserRole fromString(String? value) {
    switch (value?.toLowerCase()) {
      case 'admin':
        return UserRole.admin;
      case 'moderator':
        return UserRole.moderator;
      case 'user':
      default:
        return UserRole.user;
    }
  }

  bool get isAdmin => this == UserRole.admin;
  bool get isModerator => this == UserRole.moderator || this == UserRole.admin;
}

// ═══════════════════════════════════════════════════════════════
// 👤 USER MODEL
// ═══════════════════════════════════════════════════════════════

class UserModel {
  final String uid;
  final UserRole role;
  final UserProfile profile;
  final UserCurrency currency;
  final UserEnergy energy;
  final UserProgress progress;
  final UserPurchases? purchases;

  UserModel({
    required this.uid,
    this.role = UserRole.user,
    required this.profile,
    required this.currency,
    required this.energy,
    required this.progress,
    this.purchases,
  });

  // Convenience getters
  bool get isAdmin => role.isAdmin;
  bool get isModerator => role.isModerator;
  
  // Access profile properties directly
  String get id => uid;
  String get username => profile.username;
  int get totalScore => profile.totalScore;
  int get currentLevel => profile.level;
  int get totalStars => progress.totalStars;

  // Create default user
  factory UserModel.createDefault(String uid) {
    return UserModel(
      uid: uid,
      role: UserRole.user,
      profile: UserProfile.createDefault(),
      currency: UserCurrency.createDefault(),
      energy: UserEnergy.createDefault(),
      progress: UserProgress.createDefault(),
      purchases: null,
    );
  }

  // From Firestore
  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;
    if (data == null) {
      return UserModel.createDefault(doc.id);
    }

    return UserModel(
      uid: doc.id,
      role: UserRoleExtension.fromString(data['role']),
      profile: UserProfile.fromMap(data['profile'] ?? {}),
      currency: UserCurrency.fromMap(data['currency'] ?? {}),
      energy: UserEnergy.fromMap(data['energy'] ?? {}),
      progress: UserProgress.fromMap(data['progress'] ?? {}),
      purchases: data['purchases'] != null
          ? UserPurchases.fromMap(data['purchases'])
          : null,
    );
  }

  // To Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'role': role.value,
      'profile': profile.toMap(),
      'currency': currency.toMap(),
      'energy': energy.toMap(),
      'progress': progress.toMap(),
      if (purchases != null) 'purchases': purchases!.toMap(),
    };
  }

  // Copy with
  UserModel copyWith({
    String? uid,
    UserRole? role,
    UserProfile? profile,
    UserCurrency? currency,
    UserEnergy? energy,
    UserProgress? progress,
    UserPurchases? purchases,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      role: role ?? this.role,
      profile: profile ?? this.profile,
      currency: currency ?? this.currency,
      energy: energy ?? this.energy,
      progress: progress ?? this.progress,
      purchases: purchases ?? this.purchases,
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 📝 USER PROFILE
// ═══════════════════════════════════════════════════════════════

class UserProfile {
  final String username;
  final String? avatar; // Emoji or avatar ID
  final String? photoURL; // Real photo URL from Firebase Auth or uploaded
  final int level;
  final int currentXP;
  final int maxXP;
  final int totalScore;
  final DateTime createdAt;
  final DateTime lastLogin;
  final String preferredLanguage; // 'ar', 'en'
  final String preferredPuzzleLang; // 'ar', 'en', 'both', 'random'
  final String? referralCode;
  final int referralsCount;
  final String? referredBy;

  UserProfile({
    required this.username,
    this.avatar,
    this.photoURL,
    required this.level,
    this.currentXP = 0,
    required this.maxXP,
    required this.totalScore,
    required this.createdAt,
    required this.lastLogin,
    this.preferredLanguage = 'ar',
    this.preferredPuzzleLang = 'ar',
    this.referralCode,
    this.referralsCount = 0,
    this.referredBy,
  });

  factory UserProfile.createDefault() {
    int level = 1;
    return UserProfile(
      username: 'Player${DateTime.now().millisecondsSinceEpoch % 10000}',
      level: level,
      currentXP: 0,
      maxXP: level * 100 + 500,
      totalScore: 0,
      createdAt: DateTime.now(),
      lastLogin: DateTime.now(),
      preferredLanguage: 'ar',
      preferredPuzzleLang: 'ar',
    );
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    int level = map['level'] ?? 1;
    return UserProfile(
      username: map['username'] ?? 'Player',
      avatar: map['avatar'],
      photoURL: map['photo_url'],
      level: level,
      currentXP: map['current_xp'] ?? 0,
      maxXP: map['max_xp'] ?? (level * 100 + 500),
      totalScore: map['total_score'] ?? 0,
      createdAt: _parseDateTime(map['created_at']),
      lastLogin: _parseDateTime(map['last_login']),
      preferredLanguage: map['preferred_language'] ?? 'ar',
      preferredPuzzleLang: map['preferred_puzzle_lang'] ?? 'ar',
      referralCode: map['referral_code'],
      referralsCount: map['referrals_count'] ?? 0,
      referredBy: map['referred_by'],
    );
  }

  /// Helper to parse DateTime from Timestamp or String
  static DateTime _parseDateTime(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is Timestamp) return value.toDate();
    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (_) {
        return DateTime.now();
      }
    }
    return DateTime.now();
  }

  Map<String, dynamic> toMap() {
    return {
      'username': username,
      if (avatar != null) 'avatar': avatar,
      if (photoURL != null) 'photo_url': photoURL,
      'level': level,
      'current_xp': currentXP,
      'max_xp': maxXP,
      'total_score': totalScore,
      'created_at': Timestamp.fromDate(createdAt),
      'last_login': Timestamp.fromDate(lastLogin),
      'preferred_language': preferredLanguage,
      'preferred_puzzle_lang': preferredPuzzleLang,
      if (referralCode != null) 'referral_code': referralCode,
      'referrals_count': referralsCount,
      if (referredBy != null) 'referred_by': referredBy,
    };
  }

  UserProfile copyWith({
    String? username,
    String? avatar,
    String? photoURL,
    int? level,
    int? currentXP,
    int? maxXP,
    int? totalScore,
    DateTime? createdAt,
    DateTime? lastLogin,
    String? preferredLanguage,
    String? preferredPuzzleLang,
    String? referralCode,
    int? referralsCount,
    String? referredBy,
  }) {
    return UserProfile(
      username: username ?? this.username,
      avatar: avatar ?? this.avatar,
      photoURL: photoURL ?? this.photoURL,
      level: level ?? this.level,
      currentXP: currentXP ?? this.currentXP,
      maxXP: maxXP ?? this.maxXP,
      totalScore: totalScore ?? this.totalScore,
      createdAt: createdAt ?? this.createdAt,
      lastLogin: lastLogin ?? this.lastLogin,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      preferredPuzzleLang: preferredPuzzleLang ?? this.preferredPuzzleLang,
      referralCode: referralCode ?? this.referralCode,
      referralsCount: referralsCount ?? this.referralsCount,
      referredBy: referredBy ?? this.referredBy,
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 💰 USER CURRENCY
// ═══════════════════════════════════════════════════════════════

class UserCurrency {
  final int coins;
  final int diamonds;
  final int arenaTickets; // تذاكر الساحة
  final DateTime lastUpdated;

  UserCurrency({
    required this.coins,
    required this.diamonds,
    this.arenaTickets = 0,
    required this.lastUpdated,
  });

  factory UserCurrency.createDefault() {
    return UserCurrency(
      coins: 100, // بداية بـ 100 ذهب
      diamonds: 0,
      arenaTickets: 2, // البداية بـ 2 تذاكر مجانية
      lastUpdated: DateTime.now(),
    );
  }

  factory UserCurrency.fromMap(Map<String, dynamic> map) {
    return UserCurrency(
      coins: map['coins'] ?? 100,
      diamonds: map['diamonds'] ?? 0,
      arenaTickets: map['arena_tickets'] ?? 0,
      lastUpdated: (map['last_updated'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'coins': coins,
      'diamonds': diamonds,
      'arena_tickets': arenaTickets,
      'last_updated': Timestamp.fromDate(lastUpdated),
    };
  }

  UserCurrency copyWith({int? coins, int? diamonds, int? arenaTickets, DateTime? lastUpdated}) {
    return UserCurrency(
      coins: coins ?? this.coins,
      diamonds: diamonds ?? this.diamonds,
      arenaTickets: arenaTickets ?? this.arenaTickets,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  // Helper methods
  bool canAfford({int? coinCost, int? diamondCost}) {
    if (coinCost != null && coins < coinCost) return false;
    if (diamondCost != null && diamonds < diamondCost) return false;
    return true;
  }
}

// ═══════════════════════════════════════════════════════════════
// ❤️ USER ENERGY
// ═══════════════════════════════════════════════════════════════

class UserEnergy {
  final int currentHearts;
  final int maxHearts;
  final DateTime lastRefill;
  final DateTime? nextRefill;

  UserEnergy({
    required this.currentHearts,
    required this.maxHearts,
    required this.lastRefill,
    this.nextRefill,
  });

  factory UserEnergy.createDefault() {
    return UserEnergy(
      currentHearts: 5,
      maxHearts: 5,
      lastRefill: DateTime.now(),
      nextRefill: DateTime.now().add(const Duration(minutes: 15)),
    );
  }

  factory UserEnergy.fromMap(Map<String, dynamic> map) {
    return UserEnergy(
      currentHearts: map['current_hearts'] ?? 5,
      maxHearts: map['max_hearts'] ?? 5,
      lastRefill: (map['last_refill'] as Timestamp?)?.toDate() ?? DateTime.now(),
      nextRefill: (map['next_refill'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'current_hearts': currentHearts,
      'max_hearts': maxHearts,
      'last_refill': Timestamp.fromDate(lastRefill),
      if (nextRefill != null) 'next_refill': Timestamp.fromDate(nextRefill!),
    };
  }

  UserEnergy copyWith({
    int? currentHearts,
    int? maxHearts,
    DateTime? lastRefill,
    DateTime? nextRefill,
  }) {
    return UserEnergy(
      currentHearts: currentHearts ?? this.currentHearts,
      maxHearts: maxHearts ?? this.maxHearts,
      lastRefill: lastRefill ?? this.lastRefill,
      nextRefill: nextRefill ?? this.nextRefill,
    );
  }

  // Helper methods
  bool hasEnergy() => currentHearts > 0;
  bool isFull() => currentHearts >= maxHearts;
  int get missingHearts => maxHearts - currentHearts;
}

// ═══════════════════════════════════════════════════════════════
// 📊 USER PROGRESS
// ═══════════════════════════════════════════════════════════════

class UserProgress {
  final int currentLevel; // Saga Map Level Progress
  final int xpLevel;      // Experience Level (Total solved)
  final int totalPuzzlesSolved;
  final int totalPuzzlesAttempted;
  final double winRate;
  final double averageTime;
  final int totalHintsUsed;
  final int totalSkips;
  final int bestStreak;
  final int currentStreak;
  final int maxComboCount;
  final DateTime? lastPlayed;
  // Saga Progress: Map of level index to star count (1-3)
  final Map<int, int> levelStars; 
  final Map<int, int> levelHighScores;
  final Map<int, int> levelBestTimes;
  final List<int> claimedMilestones; // Newly added: List of milestone level numbers claimed
  final Map<String, dynamic> activeLevelSessions; // 💾 New: Level Number -> Session Data
  final ArenaState? currentArenaRun; // 🏟️ New: Current Arena Status
  final int eloRating; // ⚔️ New: Skill rating for matchmaking
  final Map<int, String> chosenPaths; // 🛣️ New: Level Number -> Path Type ('safe' or 'danger')
  final double victoryVaultProgress; // 🏆 Progress towards opening the vault (0.0 - 1.0)
  final int winStreak; // 🔥 Current winning streak
  final List<String> rareItems; // 💎 List of rare item IDs earned
  final List<String> worldEventsSeen; // 🌍 IDs of world events the user has participated in
  final Map<String, DailyQuestState> dailyQuests;
  final DateTime? lastQuestReset;
  final bool starterPackAvailable; // 💎 Starter Pack availability
  final DateTime? starterPackExpiresAt; // ⏰ When starter pack offer expires

  UserProgress({
    required this.currentLevel,
    required this.xpLevel,
    required this.totalPuzzlesSolved,
    required this.totalPuzzlesAttempted,
    required this.winRate,
    required this.averageTime,
    required this.totalHintsUsed,
    required this.totalSkips,
    required this.bestStreak,
    required this.currentStreak,
    this.maxComboCount = 0,
    this.lastPlayed,
    this.levelStars = const {},
    this.levelHighScores = const {},
    this.levelBestTimes = const {},
    this.claimedMilestones = const [],
    this.activeLevelSessions = const {},
    this.currentArenaRun,
    this.eloRating = 1000,
    this.chosenPaths = const {},
    this.victoryVaultProgress = 0.0,
    this.winStreak = 0,
    this.rareItems = const [],
    this.worldEventsSeen = const [],
    this.dailyQuests = const {},
    this.lastQuestReset,
    this.starterPackAvailable = true, // Default: available for new users
    this.starterPackExpiresAt,
  });

  // Convenience getter for total stars across all levels
  int get totalStars => levelStars.values.fold(0, (sum, stars) => sum + stars);

  factory UserProgress.createDefault() {
    return UserProgress(
      currentLevel: 1,
      xpLevel: 1,
      totalPuzzlesSolved: 0,
      totalPuzzlesAttempted: 0,
      winRate: 0.0,
      averageTime: 0.0,
      totalHintsUsed: 0,
      totalSkips: 0,
      bestStreak: 0,
      currentStreak: 0,
      lastPlayed: null,
      levelStars: const {},
      levelHighScores: const {},
      levelBestTimes: const {},
      claimedMilestones: const [],
      activeLevelSessions: const {},
      currentArenaRun: null,
      dailyQuests: const {},
      lastQuestReset: null,
    );
  }

  factory UserProgress.fromMap(Map<String, dynamic> map) {
    Map<int, int> parseLevelStats(dynamic value) {
      if (value is Map) {
        return value.map((k, v) => MapEntry(int.parse(k.toString()), int.parse(v.toString())));
      }
      return {};
    }

    // Migration: If xp_level is missing, this is an old user whose 'current_level' 
    // was actually their experience level. We'll move it to xpLevel and reset currentLevel for Saga.
    int sagaLevel = map['current_level'] ?? 1;
    int? xpLevelInMap = map['xp_level'];
    int finalXPLevel;

    if (xpLevelInMap == null) {
      finalXPLevel = sagaLevel; // Old current_level was the XP level
      sagaLevel = 1;           // Reset saga to beginning for the new tracking system
    } else {
      finalXPLevel = xpLevelInMap;
    }

    // Parse daily quests
    Map<String, DailyQuestState> dailyQuests = {};
    if (map['daily_quests'] != null) {
      (map['daily_quests'] as Map<String, dynamic>).forEach((key, value) {
        dailyQuests[key] = DailyQuestState.fromMap(value);
      });
    }

    return UserProgress(
      currentLevel: sagaLevel,
      xpLevel: finalXPLevel,
      totalPuzzlesSolved: map['total_puzzles_solved'] ?? 0,
      totalPuzzlesAttempted: map['total_puzzles_attempted'] ?? 0,
      winRate: (map['win_rate'] ?? 0.0).toDouble(),
      averageTime: (map['average_time'] ?? 0.0).toDouble(),
      totalHintsUsed: map['total_hints_used'] ?? 0,
      totalSkips: map['total_skips'] ?? 0,
      bestStreak: map['best_streak'] ?? 0,
      currentStreak: map['current_streak'] ?? 0,
      lastPlayed: (map['last_played'] as Timestamp?)?.toDate(),
      levelStars: parseLevelStats(map['level_stars']),
      levelHighScores: parseLevelStats(map['level_high_scores']),
      levelBestTimes: parseLevelStats(map['level_best_times']),
      claimedMilestones: List<int>.from(map['claimed_milestones'] ?? []),
      activeLevelSessions: Map<String, dynamic>.from(map['active_level_sessions'] ?? {}),
      currentArenaRun: map['current_arena_run'] != null 
          ? ArenaState.fromMap(map['current_arena_run']) 
          : null,
      eloRating: map['elo_rating'] ?? 1000,
      chosenPaths: (map['chosen_paths'] as Map?)?.map((k, v) => MapEntry(int.parse(k.toString()), v.toString())) ?? {},
      victoryVaultProgress: (map['victory_vault_progress'] ?? 0.0).toDouble(),
      winStreak: map['win_streak'] ?? 0,
      rareItems: List<String>.from(map['rare_items'] ?? []),
      worldEventsSeen: List<String>.from(map['world_events_seen'] ?? []),
      dailyQuests: dailyQuests,
      lastQuestReset: (map['last_quest_reset'] as Timestamp?)?.toDate(),
      starterPackAvailable: map['starter_pack_available'] ?? true,
      starterPackExpiresAt: (map['starter_pack_expires_at'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'current_level': currentLevel, // This will now represent Max Saga Level
      'xp_level': xpLevel, // New field for XP level if we want to store it explicitly
      'total_puzzles_solved': totalPuzzlesSolved,
      'total_puzzles_attempted': totalPuzzlesAttempted,
      'win_rate': winRate,
      'average_time': averageTime,
      'total_hints_used': totalHintsUsed,
      'total_skips': totalSkips,
      'best_streak': bestStreak,
      'current_streak': currentStreak,
      'level_stars': levelStars.map((k, v) => MapEntry(k.toString(), v)),
      'level_high_scores': levelHighScores.map((k, v) => MapEntry(k.toString(), v)),
      'level_best_times': levelBestTimes.map((k, v) => MapEntry(k.toString(), v)),
      'claimed_milestones': claimedMilestones,
      'active_level_sessions': activeLevelSessions,
      'current_arena_run': currentArenaRun?.toMap(),
      'elo_rating': eloRating,
      'chosen_paths': chosenPaths.map((k, v) => MapEntry(k.toString(), v)),
      'victory_vault_progress': victoryVaultProgress,
      'win_streak': winStreak,
      'rare_items': rareItems,
      'world_events_seen': worldEventsSeen,
      'daily_quests': dailyQuests.map((k, v) => MapEntry(k, v.toMap())),
      if (lastQuestReset != null) 'last_quest_reset': Timestamp.fromDate(lastQuestReset!),
      if (lastPlayed != null) 'last_played': Timestamp.fromDate(lastPlayed!),
      'starter_pack_available': starterPackAvailable,
      if (starterPackExpiresAt != null) 'starter_pack_expires_at': Timestamp.fromDate(starterPackExpiresAt!),
    };
  }

  UserProgress copyWith({
    int? currentLevel,
    int? xpLevel,
    int? totalPuzzlesSolved,
    int? totalPuzzlesAttempted,
    double? winRate,
    double? averageTime,
    int? totalHintsUsed,
    int? totalSkips,
    int? bestStreak,
    int? currentStreak,
    DateTime? lastPlayed,
    Map<int, int>? levelStars,
    Map<int, int>? levelHighScores,
    Map<int, int>? levelBestTimes,
    List<int>? claimedMilestones,
    Map<String, dynamic>? activeLevelSessions,
    ArenaState? currentArenaRun,
    int? eloRating,
    Map<int, String>? chosenPaths,
    double? victoryVaultProgress,
    int? winStreak,
    List<String>? rareItems,
    List<String>? worldEventsSeen,
    Map<String, DailyQuestState>? dailyQuests,
    DateTime? lastQuestReset,
    bool? starterPackAvailable,
    DateTime? starterPackExpiresAt,
  }) {
    return UserProgress(
      currentLevel: currentLevel ?? this.currentLevel,
      xpLevel: xpLevel ?? this.xpLevel,
      totalPuzzlesSolved: totalPuzzlesSolved ?? this.totalPuzzlesSolved,
      totalPuzzlesAttempted: totalPuzzlesAttempted ?? this.totalPuzzlesAttempted,
      winRate: winRate ?? this.winRate,
      averageTime: averageTime ?? this.averageTime,
      totalHintsUsed: totalHintsUsed ?? this.totalHintsUsed,
      totalSkips: totalSkips ?? this.totalSkips,
      bestStreak: bestStreak ?? this.bestStreak,
      currentStreak: currentStreak ?? this.currentStreak,
      lastPlayed: lastPlayed ?? this.lastPlayed,
      levelStars: levelStars ?? this.levelStars,
      levelHighScores: levelHighScores ?? this.levelHighScores,
      levelBestTimes: levelBestTimes ?? this.levelBestTimes,
      claimedMilestones: claimedMilestones ?? this.claimedMilestones,
      activeLevelSessions: activeLevelSessions ?? this.activeLevelSessions,
      currentArenaRun: currentArenaRun ?? this.currentArenaRun,
      eloRating: eloRating ?? this.eloRating,
      chosenPaths: chosenPaths ?? this.chosenPaths,
      victoryVaultProgress: victoryVaultProgress ?? this.victoryVaultProgress,
      winStreak: winStreak ?? this.winStreak,
      rareItems: rareItems ?? this.rareItems,
      worldEventsSeen: worldEventsSeen ?? this.worldEventsSeen,
      dailyQuests: dailyQuests ?? this.dailyQuests,
      lastQuestReset: lastQuestReset ?? this.lastQuestReset,
      starterPackAvailable: starterPackAvailable ?? this.starterPackAvailable,
      starterPackExpiresAt: starterPackExpiresAt ?? this.starterPackExpiresAt,
    );
  }
}


// ═══════════════════════════════════════════════════════════════
// 🏟️ ARENA STATE
// ═══════════════════════════════════════════════════════════════

class ArenaState {
  final int currentWins;
  final int currentLosses;
  final bool isActive;
  final DateTime startedAt;

  ArenaState({
    this.currentWins = 0,
    this.currentLosses = 0,
    this.isActive = true,
    required this.startedAt,
  });

  factory ArenaState.fromMap(Map<String, dynamic> map) {
    return ArenaState(
      currentWins: map['current_wins'] ?? 0,
      currentLosses: map['current_losses'] ?? 0,
      isActive: map['is_active'] ?? true,
      startedAt: (map['started_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'current_wins': currentWins,
      'current_losses': currentLosses,
      'is_active': isActive,
      'started_at': Timestamp.fromDate(startedAt),
    };
  }

  ArenaState copyWith({
    int? currentWins,
    int? currentLosses,
    bool? isActive,
    DateTime? startedAt,
  }) {
    return ArenaState(
      currentWins: currentWins ?? this.currentWins,
      currentLosses: currentLosses ?? this.currentLosses,
      isActive: isActive ?? this.isActive,
      startedAt: startedAt ?? this.startedAt,
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 💳 USER PURCHASES
// ═══════════════════════════════════════════════════════════════

class UserPurchases {
  final bool removeAds;
  final DateTime? removeAdsPurchasedAt;
  final bool isPremium;
  final DateTime? premiumPurchasedAt;
  final double totalSpentUsd;
  final List<String> purchasedItems;

  UserPurchases({
    required this.removeAds,
    this.removeAdsPurchasedAt,
    this.isPremium = false,
    this.premiumPurchasedAt,
    required this.totalSpentUsd,
    required this.purchasedItems,
  });

  factory UserPurchases.fromMap(Map<String, dynamic> map) {
    return UserPurchases(
      removeAds: map['remove_ads'] ?? false,
      removeAdsPurchasedAt: (map['remove_ads_purchased_at'] as Timestamp?)?.toDate(),
      isPremium: map['is_premium'] ?? false,
      premiumPurchasedAt: (map['premium_purchased_at'] as Timestamp?)?.toDate(),
      totalSpentUsd: (map['total_spent_usd'] ?? 0.0).toDouble(),
      purchasedItems: List<String>.from(map['purchased_items'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'remove_ads': removeAds,
      if (removeAdsPurchasedAt != null)
        'remove_ads_purchased_at': Timestamp.fromDate(removeAdsPurchasedAt!),
      'is_premium': isPremium,
      if (premiumPurchasedAt != null)
        'premium_purchased_at': Timestamp.fromDate(premiumPurchasedAt!),
      'total_spent_usd': totalSpentUsd,
      'purchased_items': purchasedItems,
    };
  }
}

// ═══════════════════════════════════════════════════════════════
// 📜 DAILY QUEST STATE
// ═══════════════════════════════════════════════════════════════

class DailyQuestState {
  final String id;
  final int currentProgress;
  final int target;
  final bool isClaimed;
  final DateTime lastUpdated;

  DailyQuestState({
    required this.id,
    required this.currentProgress,
    required this.target,
    required this.isClaimed,
    required this.lastUpdated,
  });

  factory DailyQuestState.fromMap(Map<String, dynamic> map) {
    return DailyQuestState(
      id: map['id'] ?? '',
      currentProgress: map['current_progress'] ?? 0,
      target: map['target'] ?? 0,
      isClaimed: map['is_claimed'] ?? false,
      lastUpdated: map['last_updated'] != null 
          ? (map['last_updated'] is Timestamp ? (map['last_updated'] as Timestamp).toDate() : DateTime.parse(map['last_updated'].toString()))
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'current_progress': currentProgress,
      'target': target,
      'is_claimed': isClaimed,
      'last_updated': Timestamp.fromDate(lastUpdated),
    };
  }

  DailyQuestState copyWith({
    String? id,
    int? currentProgress,
    int? target,
    bool? isClaimed,
    DateTime? lastUpdated,
  }) {
    return DailyQuestState(
      id: id ?? this.id,
      currentProgress: currentProgress ?? this.currentProgress,
      target: target ?? this.target,
      isClaimed: isClaimed ?? this.isClaimed,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}

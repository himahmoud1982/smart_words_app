import 'package:cloud_firestore/cloud_firestore.dart';

// ═══════════════════════════════════════════════════════════════
// ⚙️ GAME CONFIG MODEL
// ═══════════════════════════════════════════════════════════════

class GameConfig {
  final GameSettings gameSettings;
  final MonetizationSettings monetization;
  final int configVersion;
  final DateTime updatedAt;

  GameConfig({
    required this.gameSettings,
    required this.monetization,
    required this.configVersion,
    required this.updatedAt,
  });

  factory GameConfig.fromFirestore(Map<String, dynamic> data) {
    return GameConfig(
      gameSettings: GameSettings.fromMap(data['game_settings'] ?? {}),
      monetization: MonetizationSettings.fromMap(data['monetization'] ?? {}),
      configVersion: (data['config_version'] as num?)?.toInt() ?? 1,
      updatedAt: (data['updated_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'game_settings': gameSettings.toMap(),
      'monetization': monetization.toMap(),
      'config_version': configVersion,
      'updated_at': Timestamp.fromDate(updatedAt),
    };
  }
}

// ═══════════════════════════════════════════════════════════════
// 🎮 GAME SETTINGS
// ═══════════════════════════════════════════════════════════════

class GameSettings {
  final EnergySystem energySystem;
  final GameRules gameRules;
  final DifficultySettings difficultySettings;
  final List<int> speedBonusTiers;
  final Map<String, dynamic> gameModes;
  final int puzzlesPerLevel;
  final int bossPuzzlesPerLevel;
  final int quickPlayBatchSize;

  GameSettings({
    required this.energySystem,
    required this.gameRules,
    required this.difficultySettings,
    required this.speedBonusTiers,
    this.gameModes = const {},
    this.puzzlesPerLevel = 3,
    this.bossPuzzlesPerLevel = 7,
    this.quickPlayBatchSize = 10,
  });

  factory GameSettings.fromMap(Map<String, dynamic> map) {
    print('📦 RAW GAME SETTINGS MAP: $map');
    // Legacy support: merge 'points' into 'difficulty_settings' if they are separate
    final diffData = Map<String, dynamic>.from(map['difficulty_settings'] ?? map['difficulty'] ?? {});
    final pointsData = map['points'] as Map<String, dynamic>?;

    if (pointsData != null) {
      for (var level in ['easy', 'medium', 'hard']) {
        if (pointsData.containsKey(level)) {
          final levelMap = Map<String, dynamic>.from(diffData[level] ?? {});
          if (levelMap['points'] == null) {
            levelMap['points'] = pointsData[level];
            diffData[level] = levelMap;
          }
        }
      }
    }

    return GameSettings(
      energySystem: EnergySystem.fromMap(map['energy_system'] ?? {}),
      gameRules: GameRules.fromMap(map['game_rules'] ?? {}),
      difficultySettings: DifficultySettings.fromMap(diffData),
      speedBonusTiers: (map['speed_bonus_tiers'] as List<dynamic>?)?.map((e) => (e as num).toInt()).toList() ?? [100, 75, 50, 25, 10],
      gameModes: Map<String, dynamic>.from(map['game_modes'] ?? {}),
      puzzlesPerLevel: (map['puzzles_per_level'] as num?)?.toInt() ?? 3,
      bossPuzzlesPerLevel: (map['boss_puzzles_per_level'] as num?)?.toInt() ?? 7,
      quickPlayBatchSize: (map['quick_play_batch_size'] as num?)?.toInt() ?? 10,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'energy_system': energySystem.toMap(),
      'game_rules': gameRules.toMap(),
      'difficulty_settings': difficultySettings.toMap(),
      'speed_bonus_tiers': speedBonusTiers,
      'game_modes': gameModes,
      'puzzles_per_level': puzzlesPerLevel,
      'boss_puzzles_per_level': bossPuzzlesPerLevel,
      'quick_play_batch_size': quickPlayBatchSize,
    };
  }
}

// ═══════════════════════════════════════════════════════════════
// ❤️ ENERGY SYSTEM
// ═══════════════════════════════════════════════════════════════

class EnergySystem {
  final int maxHearts;
  final int refillTimeMinutes;
  final int heartsPerRefill;
  final bool enabled;
  final EnergyConstraints constraints;

  EnergySystem({
    required this.maxHearts,
    required this.refillTimeMinutes,
    required this.heartsPerRefill,
    required this.enabled,
    required this.constraints,
  });

  factory EnergySystem.fromMap(Map<String, dynamic> map) {
    return EnergySystem(
      maxHearts: map['max_hearts'] ?? 5,
      refillTimeMinutes: map['refill_time_minutes'] ?? 15,
      heartsPerRefill: map['hearts_per_refill'] ?? 1,
      enabled: map['enabled'] ?? true,
      constraints: EnergyConstraints.fromMap(map['constraints'] ?? {}),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'max_hearts': maxHearts,
      'refill_time_minutes': refillTimeMinutes,
      'hearts_per_refill': heartsPerRefill,
      'enabled': enabled,
      'constraints': constraints.toMap(),
    };
  }

  // Calculate next refill time
  DateTime calculateNextRefill(DateTime lastRefill) {
    return lastRefill.add(Duration(minutes: refillTimeMinutes));
  }

  // Check if can refill
  bool canRefill(DateTime lastRefill) {
    final nextRefill = calculateNextRefill(lastRefill);
    return DateTime.now().isAfter(nextRefill);
  }
}

class EnergyConstraints {
  final int refillTimeMin;
  final int refillTimeMax;
  final int maxHeartsMin;
  final int maxHeartsMax;

  EnergyConstraints({
    required this.refillTimeMin,
    required this.refillTimeMax,
    required this.maxHeartsMin,
    required this.maxHeartsMax,
  });

  factory EnergyConstraints.fromMap(Map<String, dynamic> map) {
    return EnergyConstraints(
      refillTimeMin: map['refill_time_min'] ?? 5,
      refillTimeMax: map['refill_time_max'] ?? 60,
      maxHeartsMin: map['max_hearts_min'] ?? 3,
      maxHeartsMax: map['max_hearts_max'] ?? 10,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'refill_time_min': refillTimeMin,
      'refill_time_max': refillTimeMax,
      'max_hearts_min': maxHeartsMin,
      'max_hearts_max': maxHeartsMax,
    };
  }
}

// ═══════════════════════════════════════════════════════════════
// 📏 GAME RULES
// ═══════════════════════════════════════════════════════════════

class GameRules {
  final int hintCostCoins;
  final int skipCostCoins;
  final int adRewardCoins;
  static const int defaultDailyBonus = 50;
  static const int defaultDailyChallengeAttempts = 5;
  final int dailyBonusCoins;
  final int energyCostCoins;
  final int dailyChallengeAttempts;

  GameRules({
    required this.hintCostCoins,
    required this.skipCostCoins,
    required this.adRewardCoins,
    required this.dailyBonusCoins,
    required this.energyCostCoins,
    required this.dailyChallengeAttempts,
  });

  factory GameRules.fromMap(Map<String, dynamic> map) {
    return GameRules(
      hintCostCoins: (map['hint_cost_coins'] as num?)?.toInt() ?? 50,
      skipCostCoins: (map['skip_cost_coins'] as num?)?.toInt() ?? 100,
      adRewardCoins: (map['ad_reward_coins'] as num?)?.toInt() ?? 25,
      dailyBonusCoins: (map['daily_bonus_coins'] as num?)?.toInt() ?? 50,
      energyCostCoins: (map['energy_cost_coins'] as num?)?.toInt() ?? 30,
      dailyChallengeAttempts: (map['daily_challenge_attempts'] as num?)?.toInt() ?? 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'hint_cost_coins': hintCostCoins,
      'skip_cost_coins': skipCostCoins,
      'ad_reward_coins': adRewardCoins,
      'daily_bonus_coins': dailyBonusCoins,
      'energy_cost_coins': energyCostCoins,
      'daily_challenge_attempts': dailyChallengeAttempts,
    };
  }
}

// ═══════════════════════════════════════════════════════════════
// ⭐ DIFFICULTY SETTINGS
// ═══════════════════════════════════════════════════════════════

class DifficultySettings {
  final DifficultyLevel easy;
  final DifficultyLevel medium;
  final DifficultyLevel hard;

  DifficultySettings({
    required this.easy,
    required this.medium,
    required this.hard,
  });

  factory DifficultySettings.fromMap(Map<String, dynamic> map) {
    return DifficultySettings(
      easy: DifficultyLevel.fromMap(map['easy'] ?? {}),
      medium: DifficultyLevel.fromMap(map['medium'] ?? {}),
      hard: DifficultyLevel.fromMap(map['hard'] ?? {}),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'easy': easy.toMap(),
      'medium': medium.toMap(),
      'hard': hard.toMap(),
    };
  }

  DifficultyLevel getLevel(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'easy':
        return easy;
      case 'medium':
        return medium;
      case 'hard':
        return hard;
      default:
        return easy;
    }
  }
}

class DifficultyLevel {
  final int timeLimit; // 0 = unlimited
  final int points;

  DifficultyLevel({
    required this.timeLimit,
    required this.points,
  });

  factory DifficultyLevel.fromMap(Map<String, dynamic> map) {
    return DifficultyLevel(
      timeLimit: (map['time_limit'] as num?)?.toInt() ?? 120,
      points: (map['points'] as num?)?.toInt() ?? 10,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'time_limit': timeLimit,
      'points': points,
    };
  }

  bool get hasTimeLimit => timeLimit > 0;
}

// ═══════════════════════════════════════════════════════════════
// 💰 MONETIZATION SETTINGS
// ═══════════════════════════════════════════════════════════════

class MonetizationSettings {
  final IAPPrices iapPrices;
  final AdSettings adSettings;

  MonetizationSettings({
    required this.iapPrices,
    required this.adSettings,
  });

  factory MonetizationSettings.fromMap(Map<String, dynamic> map) {
    return MonetizationSettings(
      iapPrices: IAPPrices.fromMap(map['iap_prices'] ?? {}),
      adSettings: AdSettings.fromMap(map['ad_settings'] ?? {}),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'iap_prices': iapPrices.toMap(),
      'ad_settings': adSettings.toMap(),
    };
  }
}

// ═══════════════════════════════════════════════════════════════
// 💳 IAP PRICES
// ═══════════════════════════════════════════════════════════════

class IAPPrices {
  final ProductPrice removeAds;
  final ProductPrice starterPack;
  final List<DiamondPack> diamondPacks;

  IAPPrices({
    required this.removeAds,
    required this.starterPack,
    required this.diamondPacks,
  });

  factory IAPPrices.fromMap(Map<String, dynamic> map) {
    return IAPPrices(
      removeAds: ProductPrice.fromMap(map['remove_ads'] ?? {}),
      starterPack: ProductPrice.fromMap(map['starter_pack'] ?? {}),
      diamondPacks: (map['diamond_packs'] as List<dynamic>?)
          ?.map((e) => DiamondPack.fromMap(e as Map<String, dynamic>))
          .toList() ??
          [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'remove_ads': removeAds.toMap(),
      'starter_pack': starterPack.toMap(),
      'diamond_packs': diamondPacks.map((e) => e.toMap()).toList(),
    };
  }
}

class ProductPrice {
  final double priceUsd;
  final int? diamonds;
  final int? coins;

  ProductPrice({
    required this.priceUsd,
    this.diamonds,
    this.coins,
  });

  factory ProductPrice.fromMap(Map<String, dynamic> map) {
    return ProductPrice(
      priceUsd: (map['price_usd'] as num?)?.toDouble() ?? 0.0,
      diamonds: (map['diamonds'] as num?)?.toInt() ?? 0,
      coins: (map['coins'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'price_usd': priceUsd,
      if (diamonds != null) 'diamonds': diamonds,
      if (coins != null) 'coins': coins,
    };
  }
}

class DiamondPack {
  final int amount;
  final double price;
  final String? bonus;

  DiamondPack({
    required this.amount,
    required this.price,
    this.bonus,
  });

  factory DiamondPack.fromMap(Map<String, dynamic> map) {
    return DiamondPack(
      amount: (map['amount'] as num?)?.toInt() ?? 0,
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      bonus: map['bonus'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'amount': amount,
      'price': price,
      if (bonus != null) 'bonus': bonus,
    };
  }
}

// ═══════════════════════════════════════════════════════════════
// 📺 AD SETTINGS
// ═══════════════════════════════════════════════════════════════

class AdSettings {
  final int rewardedAdFrequency;
  final int interstitialFrequency;
  final bool enabled;

  AdSettings({
    required this.rewardedAdFrequency,
    required this.interstitialFrequency,
    required this.enabled,
  });

  factory AdSettings.fromMap(Map<String, dynamic> map) {
    return AdSettings(
      rewardedAdFrequency: (map['rewarded_ad_frequency'] as num?)?.toInt() ?? 3,
      interstitialFrequency: (map['interstitial_frequency'] as num?)?.toInt() ?? 5,
      enabled: map['enabled'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'rewarded_ad_frequency': rewardedAdFrequency,
      'interstitial_frequency': interstitialFrequency,
      'enabled': enabled,
    };
  }
}
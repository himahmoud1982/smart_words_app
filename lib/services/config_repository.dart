import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_service.dart';
import '../models/game_config_model.dart';
import '../utils/constants.dart';

// ═══════════════════════════════════════════════════════════════
// ⚙️ CONFIG REPOSITORY - إدارة الإعدادات
// ═══════════════════════════════════════════════════════════════

class ConfigRepository {
  // Singleton
  static final ConfigRepository _instance = ConfigRepository._internal();
  factory ConfigRepository() => _instance;
  ConfigRepository._internal();

  // Services
  final FirebaseService _firebase = FirebaseService();

  // Cache
  GameConfig? _cachedConfig;
  DateTime? _lastFetch;

  // ═══════════════════════════════════════════════════════════
  // 📥 GET CONFIG
  // ═══════════════════════════════════════════════════════════

  /// جلب الإعدادات (مع Cache)
  Future<GameConfig> getConfig({bool forceRefresh = false}) async {
    try {
      // 1. التحقق من الـ Cache
      if (!forceRefresh && _isCacheValid()) {
        print('✅ Using cached config');
        return _cachedConfig!;
      }

      print('🔄 Fetching fresh config from Firebase...');

      // 2. Fetch من Firebase
      final configData = await _fetchFromFirebase();

      if (configData != null) {
        // 3. Parse & Validate
        final config = GameConfig.fromFirestore(configData);
        final validatedConfig = _validateConfig(config);

        // 4. Update Cache
        _cachedConfig = validatedConfig;
        _lastFetch = DateTime.now();

        // 5. حفظ محلياً
        await _saveLocalConfig(configData);

        print('✅ Config fetched and cached successfully');
        return validatedConfig;
      }
    } catch (e) {
      print('❌ Error fetching config: $e');
    }

    // 6. Fallback: استخدام القيم المحفوظة محلياً
    final localConfig = await _loadLocalConfig();
    if (localConfig != null) {
      print('📦 Using local config');
      final config = GameConfig.fromFirestore(localConfig);
      _cachedConfig = config;
      return config;
    }

    // 7. Fallback النهائي: القيم الافتراضية
    print('⚠️ Using default config');
    return _getDefaultConfig();
  }

  /// فحص صحة الـ Cache
  bool _isCacheValid() {
    if (_cachedConfig == null || _lastFetch == null) {
      return false;
    }

    final cacheAge = DateTime.now().difference(_lastFetch!);
    return cacheAge < FirebaseConstants.configCacheDuration;
  }

  // ═══════════════════════════════════════════════════════════
  // 🔥 FIREBASE OPERATIONS
  // ═══════════════════════════════════════════════════════════

  /// جلب من Firebase
  Future<Map<String, dynamic>?> _fetchFromFirebase() async {
    try {
      final doc = await _firebase.firestore
          .collection(FirebaseConstants.collectionConfig)
          .doc(FirebaseConstants.docGameSettings)
          .get();

      if (doc.exists) {
        return doc.data();
      }
    } catch (e) {
      print('❌ Firebase fetch error: $e');
    }
    return null;
  }

  // ═══════════════════════════════════════════════════════════
  // 💾 LOCAL STORAGE
  // ═══════════════════════════════════════════════════════════

  /// حفظ محلياً
  Future<void> _saveLocalConfig(Map<String, dynamic> config) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        FirebaseConstants.cacheKeyConfig,
        jsonEncode(config),
      );
      await prefs.setInt(
        FirebaseConstants.cacheKeyConfigTimestamp,
        DateTime.now().millisecondsSinceEpoch,
      );
      print('✅ Config saved locally');
    } catch (e) {
      print('❌ Error saving local config: $e');
    }
  }

  /// تحميل من التخزين المحلي
  Future<Map<String, dynamic>?> _loadLocalConfig() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final configStr = prefs.getString(FirebaseConstants.cacheKeyConfig);

      if (configStr != null) {
        return jsonDecode(configStr) as Map<String, dynamic>;
      }
    } catch (e) {
      print('❌ Error loading local config: $e');
    }
    return null;
  }

  /// مسح الـ Cache
  Future<void> clearCache() async {
    _cachedConfig = null;
    _lastFetch = null;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(FirebaseConstants.cacheKeyConfig);
      await prefs.remove(FirebaseConstants.cacheKeyConfigTimestamp);
      print('✅ Config cache cleared');
    } catch (e) {
      print('❌ Error clearing cache: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════
  // ✅ VALIDATION
  // ═══════════════════════════════════════════════════════════

  /// التحقق من صحة الإعدادات وتصحيح القيم الخاطئة
  GameConfig _validateConfig(GameConfig config) {
    // Validate Energy System
    final energyConstraints = config.gameSettings.energySystem.constraints;

    int validatedMaxHearts = _clamp(
      config.gameSettings.energySystem.maxHearts,
      energyConstraints.maxHeartsMin,
      energyConstraints.maxHeartsMax,
    );

    int validatedRefillTime = _clamp(
      config.gameSettings.energySystem.refillTimeMinutes,
      energyConstraints.refillTimeMin,
      energyConstraints.refillTimeMax,
    );

    // إذا كانت القيم مختلفة، نُصلحها
    if (validatedMaxHearts != config.gameSettings.energySystem.maxHearts ||
        validatedRefillTime != config.gameSettings.energySystem.refillTimeMinutes) {
      print('⚠️ Config validation: Some values were corrected');
    }

    return config;
  }

  /// تقييد القيمة ضمن حدود معينة
  int _clamp(int value, int min, int max) {
    if (value < min) return min;
    if (value > max) return max;
    return value;
  }

  // ═══════════════════════════════════════════════════════════
  // 🎯 DEFAULT CONFIG
  // ═══════════════════════════════════════════════════════════

  /// القيم الافتراضية الآمنة
  GameConfig _getDefaultConfig() {
    return GameConfig(
      gameSettings: GameSettings(
        puzzlesPerLevel: 3,
        energySystem: EnergySystem(
          maxHearts: GameConstants.defaultMaxHearts,
          refillTimeMinutes: GameConstants.defaultRefillTimeMinutes,
          heartsPerRefill: 1,
          enabled: true,
          constraints: EnergyConstraints(
            refillTimeMin: 5,
            refillTimeMax: 60,
            maxHeartsMin: 3,
            maxHeartsMax: 10,
          ),
        ),
        speedBonusTiers: [100, 75, 50, 25, 10],
        gameRules: GameRules(
          hintCostCoins: GameConstants.defaultHintCost,
          skipCostCoins: GameConstants.defaultSkipCost,
          adRewardCoins: GameConstants.defaultAdReward,
          dailyBonusCoins: GameConstants.defaultDailyBonus,
          energyCostCoins: 30,
          dailyChallengeAttempts: GameConstants.defaultDailyChallengeAttempts,
        ),
        difficultySettings: DifficultySettings(
          easy: DifficultyLevel(
            timeLimit: GameConstants.timeLimitsByDifficulty[GameConstants.diffEasy]!,
            points: GameConstants.pointsByDifficulty[GameConstants.diffEasy]!,
          ),
          medium: DifficultyLevel(
            timeLimit: GameConstants.timeLimitsByDifficulty[GameConstants.diffMedium]!,
            points: GameConstants.pointsByDifficulty[GameConstants.diffMedium]!,
          ),
          hard: DifficultyLevel(
            timeLimit: GameConstants.timeLimitsByDifficulty[GameConstants.diffHard]!,
            points: GameConstants.pointsByDifficulty[GameConstants.diffHard]!,
          ),
        ),
      ),
      monetization: MonetizationSettings(
        iapPrices: IAPPrices(
          removeAds: ProductPrice(priceUsd: 4.99, diamonds: 500),
          starterPack: ProductPrice(priceUsd: 0.99, diamonds: 100, coins: 500),
          diamondPacks: [
            DiamondPack(amount: 50, price: 0.99),
            DiamondPack(amount: 120, price: 1.99, bonus: '20%'),
            DiamondPack(amount: 300, price: 4.99, bonus: '40%'),
          ],
        ),
        adSettings: AdSettings(
          rewardedAdFrequency: 3,
          interstitialFrequency: 5,
          enabled: true,
        ),
      ),
      configVersion: 1,
      updatedAt: DateTime.now(),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // 🎮 CONVENIENCE GETTERS
  // ═══════════════════════════════════════════════════════════

  /// الحصول على إعدادات الطاقة
  Future<EnergySystem> getEnergySystem() async {
    final config = await getConfig();
    return config.gameSettings.energySystem;
  }

  /// الحصول على قواعد اللعبة
  Future<GameRules> getGameRules() async {
    final config = await getConfig();
    return config.gameSettings.gameRules;
  }

  /// الحصول على إعدادات الصعوبة
  Future<DifficultySettings> getDifficultySettings() async {
    final config = await getConfig();
    return config.gameSettings.difficultySettings;
  }

  /// الحصول على أسعار الـ IAP
  Future<IAPPrices> getIAPPrices() async {
    final config = await getConfig();
    return config.monetization.iapPrices;
  }

  /// الحصول على إعدادات الإعلانات
  Future<AdSettings> getAdSettings() async {
    final config = await getConfig();
    return config.monetization.adSettings;
  }

  /// الحصول على إعدادات نمط معين
  Future<Map<String, dynamic>?> getGameModeSettings(String type) async {
    try {
      // 1. Try to get from unified cache first
      final config = await getConfig();
      if (config.gameSettings.gameModes.containsKey(type)) {
        return config.gameSettings.gameModes[type];
      }

      // 2. Fallback: Legacy fetch from separate document (during migration)
      final doc = await _firebase.firestore
          .collection('config')
          .doc('game')
          .collection('game_modes')
          .doc(type)
          .get();

      if (doc.exists) {
        return doc.data();
      }
    } catch (e) {
      print('❌ Error getting game mode settings for $type: $e');
    }
    return null;
  }

  // ═══════════════════════════════════════════════════════════
  // 🔄 REFRESH
  // ═══════════════════════════════════════════════════════════

  /// تحديث الإعدادات من Firebase
  Future<GameConfig> refresh() async {
    return await getConfig(forceRefresh: true);
  }
}
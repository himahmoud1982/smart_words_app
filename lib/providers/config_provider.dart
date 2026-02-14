import 'package:flutter/material.dart';
import '../models/game_config_model.dart';
import '../services/config_repository.dart';
import '../services/puzzle_repository.dart';

// ═══════════════════════════════════════════════════════════════
// ⚙️ CONFIG PROVIDER - إدارة الإعدادات
// ═══════════════════════════════════════════════════════════════

class ConfigProvider extends ChangeNotifier {
  final ConfigRepository _configRepo = ConfigRepository();

  GameConfig? _config;
  bool _isLoading = false;
  String? _error;
  Map<String, dynamic> _puzzleCounts = {};

  // Getters
  GameConfig? get config => _config;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoaded => _config != null;
  Map<String, dynamic> get puzzleCounts => _puzzleCounts;

  // Convenience getters
  EnergySystem? get energySystem => _config?.gameSettings.energySystem;
  GameRules? get gameRules => _config?.gameSettings.gameRules;
  DifficultySettings? get difficultySettings => _config?.gameSettings.difficultySettings;
  IAPPrices? get iapPrices => _config?.monetization.iapPrices;
  AdSettings? get adSettings => _config?.monetization.adSettings;
  List<int> get speedBonusTiers => _config?.gameSettings.speedBonusTiers ?? [100, 75, 50, 25, 10];

  // ═══════════════════════════════════════════════════════════
  // 🚀 INITIALIZATION
  // ═══════════════════════════════════════════════════════════

  /// تحميل الإعدادات
  Future<void> loadConfig({bool forceRefresh = false}) async {
    if (_isLoading) return;

    _setLoading(true);
    _error = null;

    try {
      print('📥 Loading config...');

      final results = await Future.wait([
        _configRepo.getConfig(forceRefresh: forceRefresh),
        PuzzleRepository().getDetailedPuzzleCounts(),
      ]);

      _config = results[0] as GameConfig;
      _puzzleCounts = results[1] as Map<String, dynamic>;

      print('✅ Config and counts loaded successfully');
      print('   - Total Puzzles: ${_puzzleCounts['total']}');
      print('   - Energy: ${_config?.gameSettings.energySystem.maxHearts} hearts');
      print('   - Refill: ${_config?.gameSettings.energySystem.refillTimeMinutes} min');
      print('   - Hint cost: ${_config?.gameSettings.gameRules.hintCostCoins} coins');

      notifyListeners();
    } catch (e) {
      _error = e.toString();
      print('❌ Error loading config: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// تحديث الإعدادات
  Future<void> refreshConfig() async {
    await loadConfig(forceRefresh: true);
  }

  // ═══════════════════════════════════════════════════════════
  // 💰 CURRENCY HELPERS
  // ═══════════════════════════════════════════════════════════

  /// تكلفة التلميح
  int get hintCost => gameRules?.hintCostCoins ?? 50;

  /// تكلفة التخطي
  int get skipCost => gameRules?.skipCostCoins ?? 100;

  /// مكافأة الإعلان
  int get adReward => gameRules?.adRewardCoins ?? 100;

  /// المكافأة اليومية
  int get dailyBonus => gameRules?.dailyBonusCoins ?? 50;

  /// حد محاولات التحدي اليومي
  int get dailyChallengeAttempts => gameRules?.dailyChallengeAttempts ?? 5;

  /// تكلفة الطاقة (شراء قلب واحد)
  int get energyCost => gameRules?.energyCostCoins ?? 30;

  // ═══════════════════════════════════════════════════════════
  // ❤️ ENERGY HELPERS
  // ═══════════════════════════════════════════════════════════

  /// الحد الأقصى للقلوب
  int get maxHearts => energySystem?.maxHearts ?? 5;

  /// وقت التجديد (بالدقائق)
  int get refillTimeMinutes => energySystem?.refillTimeMinutes ?? 15;

  /// عدد القلوب لكل تجديد
  int get heartsPerRefill => energySystem?.heartsPerRefill ?? 1;

  /// هل نظام الطاقة مفعّل
  bool get isEnergySystemEnabled => energySystem?.enabled ?? true;

  /// حساب وقت التجديد التالي
  DateTime calculateNextRefill(DateTime lastRefill) {
    return energySystem?.calculateNextRefill(lastRefill) ??
        lastRefill.add(Duration(minutes: refillTimeMinutes));
  }

  /// فحص إذا يمكن التجديد
  bool canRefill(DateTime lastRefill) {
    return energySystem?.canRefill(lastRefill) ?? false;
  }

  // ═══════════════════════════════════════════════════════════
  // ⭐ DIFFICULTY HELPERS
  // ═══════════════════════════════════════════════════════════

  /// الحصول على إعدادات صعوبة معينة
  DifficultyLevel? getDifficulty(String difficulty) {
    return difficultySettings?.getLevel(difficulty);
  }

  /// وقت اللعب المحدد (0 = غير محدود)
  int getTimeLimit(String difficulty) {
    return getDifficulty(difficulty)?.timeLimit ?? 0;
  }

  /// النقاط الأساسية
  int getBasePoints(String difficulty) {
    return getDifficulty(difficulty)?.points ?? 10;
  }

  /// فحص إذا كان هناك وقت محدد
  bool hasTimeLimit(String difficulty) {
    return getDifficulty(difficulty)?.hasTimeLimit ?? false;
  }

  // ═══════════════════════════════════════════════════════════
  // 💳 IAP HELPERS
  // ═══════════════════════════════════════════════════════════

  /// سعر إزالة الإعلانات
  double get removeAdsPrice => iapPrices?.removeAds.priceUsd ?? 4.99;

  /// سعر الحزمة الابتدائية
  double get starterPackPrice => iapPrices?.starterPack.priceUsd ?? 0.99;

  /// حزم الماس
  List<DiamondPack> get diamondPacks => iapPrices?.diamondPacks ?? [];

  /// الحصول على حزمة ماس حسب الكمية
  DiamondPack? getDiamondPack(int amount) {
    return diamondPacks.firstWhere(
          (pack) => pack.amount == amount,
      orElse: () => DiamondPack(amount: 50, price: 0.99),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // 📺 AD HELPERS
  // ═══════════════════════════════════════════════════════════

  /// هل الإعلانات مفعّلة
  bool get areAdsEnabled => adSettings?.enabled ?? true;

  /// تكرار إعلانات المكافأة
  int get rewardedAdFrequency => adSettings?.rewardedAdFrequency ?? 3;

  /// تكرار الإعلانات المقاطعة
  int get interstitialFrequency => adSettings?.interstitialFrequency ?? 5;

  /// فحص إذا يجب عرض إعلان مقاطع
  bool shouldShowInterstitial(int levelCount) {
    if (!areAdsEnabled) return false;
    return levelCount > 0 && levelCount % interstitialFrequency == 0;
  }

  Future<Map<String, dynamic>?> getGameModeSettings(String type) async {
    return await _configRepo.getGameModeSettings(type);
  }

  /// الحصول على إعدادات Word Builder بشكل آمن مع Fallbacks
  Future<Map<String, dynamic>> getWordBuilderSettings() async {
    try {
      final settings = await getGameModeSettings('word_builder');
      final wbSettings = settings?['settings'] as Map<String, dynamic>? ?? {};

      return {
        'hint_penalty_points': wbSettings['hint_penalty_points'] ?? 5,
        'no_hint_bonus_points': wbSettings['no_hint_bonus_points'] ?? 20,
        'bonus_word_reward': wbSettings['bonus_word_reward'] ?? 2,
        'diagonal_bonus_points': wbSettings['diagonal_bonus_points'] ?? 10,
        'points_per_word': wbSettings['points_per_word'] ?? 10,
      };
    } catch (e) {
      print('⚠️ Error parsing Word Builder settings, using fallbacks: $e');
      return {
        'hint_penalty_points': 5,
        'no_hint_bonus_points': 20,
        'bonus_word_reward': 2,
        'diagonal_bonus_points': 10,
        'points_per_word': 10,
      };
    }
  }

  // ═══════════════════════════════════════════════════════════
  // 🔄 REFRESH
  // ═══════════════════════════════════════════════════════════

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  /// مسح الـ Cache
  Future<void> clearCache() async {
    await _configRepo.clearCache();
    _config = null;
    notifyListeners();
  }

  /// إعادة تعيين
  void reset() {
    _config = null;
    _isLoading = false;
    _error = null;
    _puzzleCounts = {};
    notifyListeners();
  }

  /// الحصول على عدد الألغاز حسب المعايير
  int getCount({String? type, String? diff, String? lang}) {
    if (type != null && diff != null && lang != null) {
      return _puzzleCounts['languages']?['${type}_${diff}_$lang'] ?? 0;
    } else if (type != null && diff != null) {
      return _puzzleCounts['difficulties']?['${type}_$diff'] ?? 0;
    } else if (type != null) {
      return _puzzleCounts['types']?['$type'] ?? 0;
    }
    return _puzzleCounts['total'] ?? 0;
  }
}